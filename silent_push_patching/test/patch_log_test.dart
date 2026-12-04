import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:silent_push_patching/src/updates/patch_log.dart';

void main() {
  late PatchLog log;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    log = PatchLog(preferences: SharedPreferencesAsync());
  });

  PatchLogEntry entry(int minute, {int? running, int? next}) => PatchLogEntry(
    time: DateTime(2026, 12, 3, 10, minute),
    trigger: PatchTrigger.pushInBackground,
    result: 'result $minute',
    runningPatch: running,
    nextPatch: next,
  );

  test('reads entries back newest first', () async {
    await log.add(entry(1, next: 3));
    await log.add(entry(2, running: 3, next: 3));

    final entries = await log.read();

    expect(entries.map((e) => e.result), ['result 2', 'result 1']);
    expect(entries.last.runningPatch, isNull);
    expect(entries.last.nextPatch, 3);
    expect(entries.first.trigger, PatchTrigger.pushInBackground);
    expect(entries.first.time, DateTime(2026, 12, 3, 10, 2));
  });

  test('keeps only the newest 50 entries', () async {
    for (var i = 0; i < 55; i++) {
      await log.add(entry(i));
    }

    final entries = await log.read();

    expect(entries, hasLength(50));
    expect(entries.first.result, 'result 54');
    expect(entries.last.result, 'result 5');
  });

  test('keeps both entries when two isolates write at once', () async {
    await Future.wait([log.add(entry(1)), log.add(entry(2))]);

    final results = (await log.read()).map((e) => e.result);

    expect(results, unorderedEquals(['result 1', 'result 2']));
  });

  test('clear removes everything', () async {
    await log.add(entry(1));
    await log.clear();

    expect(await log.read(), isEmpty);
  });
}
