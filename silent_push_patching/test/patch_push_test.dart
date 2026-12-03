import 'package:flutter_test/flutter_test.dart';
import 'package:silent_push_patching/src/updates/patch_log.dart';
import 'package:silent_push_patching/src/updates/patch_push.dart';

void main() {
  PatchLogEntry entry({int? running, int? next}) => PatchLogEntry(
    time: DateTime(2026, 12, 3),
    trigger: PatchTrigger.pushInBackground,
    result: '',
    runningPatch: running,
    nextPatch: next,
  );

  group('shouldEndBackgroundProcess', () {
    test('ends the process when a patch waits and no UI runs', () {
      expect(
        shouldEndBackgroundProcess(entry(next: 1), uiRunning: false),
        isTrue,
      );
      expect(
        shouldEndBackgroundProcess(
          entry(running: 1, next: 2),
          uiRunning: false,
        ),
        isTrue,
      );
    });

    test('keeps the process when the app is open', () {
      expect(
        shouldEndBackgroundProcess(entry(next: 1), uiRunning: true),
        isFalse,
      );
    });

    test('keeps the process when nothing new was downloaded', () {
      expect(
        shouldEndBackgroundProcess(
          entry(running: 1, next: 1),
          uiRunning: false,
        ),
        isFalse,
      );
      expect(shouldEndBackgroundProcess(entry(), uiRunning: false), isFalse);
    });
  });
}
