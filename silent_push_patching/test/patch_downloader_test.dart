import 'package:flutter_test/flutter_test.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';
import 'package:silent_push_patching/src/updates/patch_downloader.dart';
import 'package:silent_push_patching/src/updates/patch_log.dart';

class _FakeUpdater implements ShorebirdUpdater {
  _FakeUpdater({
    this.isAvailable = true,
    this.status = UpdateStatus.upToDate,
    this.current,
    this.next,
    this.downloadable,
    this.checkError,
    this.updateError,
  });

  @override
  final bool isAvailable;
  final UpdateStatus status;
  int? current;
  int? next;

  /// The patch [update] downloads.
  final int? downloadable;
  final Object? checkError;
  final Object? updateError;
  int updateCalls = 0;

  @override
  Future<UpdateStatus> checkForUpdate({UpdateTrack? track}) async {
    if (checkError case final error?) throw error;
    return status;
  }

  @override
  Future<void> update({UpdateTrack? track}) async {
    updateCalls++;
    if (updateError case final error?) throw error;
    next = downloadable;
  }

  @override
  Future<Patch?> readCurrentPatch() async => _patch(current);

  @override
  Future<Patch?> readNextPatch() async => _patch(next);

  Patch? _patch(int? number) => number == null ? null : Patch(number: number);
}

void main() {
  final time = DateTime(2026, 12, 3, 10, 42);

  Future<(PatchLogEntry, List<PatchLogEntry>)> run(
    _FakeUpdater updater, [
    PatchTrigger trigger = PatchTrigger.pushInBackground,
  ]) async {
    final recorded = <PatchLogEntry>[];
    final entry = await PatchDownloader(
      updater: updater,
      record: (entry) async => recorded.add(entry),
      clock: () => time,
    ).run(trigger);
    return (entry, recorded);
  }

  test(
    'downloads an available patch and records it for the next start',
    () async {
      final updater = _FakeUpdater(
        status: UpdateStatus.outdated,
        current: 2,
        next: 2,
        downloadable: 3,
      );

      final (entry, recorded) = await run(updater);

      expect(updater.updateCalls, 1);
      expect(recorded, [entry]);
      expect(entry.trigger, PatchTrigger.pushInBackground);
      expect(entry.time, time);
      expect(entry.runningPatch, 2);
      expect(entry.nextPatch, 3);
      expect(entry.result, contains('Downloaded patch 3'));
    },
  );

  test('does not claim a download when update() returns without one', () async {
    // update() returns normally when another download is already running.
    final updater = _FakeUpdater(
      status: UpdateStatus.outdated,
      current: 2,
      next: 2,
      downloadable: 2,
    );

    final (entry, _) = await run(updater, PatchTrigger.appLaunch);

    expect(updater.updateCalls, 1);
    expect(entry.result, startsWith('No patch downloaded'));
  });

  test('does not download when up to date', () async {
    final updater = _FakeUpdater(current: 3, next: 3);

    final (entry, _) = await run(updater, PatchTrigger.appLaunch);

    expect(updater.updateCalls, 0);
    expect(entry.result, 'No new patch.');
  });

  test('reports a patch already waiting for a cold start', () async {
    final updater = _FakeUpdater(
      status: UpdateStatus.restartRequired,
      current: 2,
      next: 3,
    );

    final (entry, _) = await run(updater);

    expect(updater.updateCalls, 0);
    expect(entry.nextPatch, 3);
    expect(entry.result, contains('already downloaded'));
  });

  test('records a failed download instead of throwing', () async {
    final updater = _FakeUpdater(
      status: UpdateStatus.outdated,
      updateError: const UpdateException(
        message: 'network down',
        reason: UpdateFailureReason.downloadFailed,
      ),
    );

    final (entry, recorded) = await run(updater);

    expect(recorded, hasLength(1));
    expect(entry.result, 'Download failed: network down');
  });

  test('records a failed check instead of throwing', () async {
    final updater = _FakeUpdater(checkError: Exception('timeout'));

    final (entry, _) = await run(updater);

    expect(entry.result, startsWith('Check failed:'));
  });

  test('explains when the updater is unavailable', () async {
    final updater = _FakeUpdater(isAvailable: false);

    final (entry, _) = await run(updater);

    expect(entry.result, contains('shorebird release'));
  });
}
