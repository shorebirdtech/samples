import 'package:shorebird_code_push/shorebird_code_push.dart';

import 'patch_log.dart';

/// Checks for a new patch, downloads it, and records what happened.
///
/// The same code runs for every trigger: when the user opens the app, and when
/// a data-only push wakes it in the background. A downloaded patch is used
/// from the next cold start of the app's process.
class PatchDownloader {
  PatchDownloader({
    ShorebirdUpdater? updater,
    Future<void> Function(PatchLogEntry entry)? record,
    DateTime Function()? clock,
  }) : _updater = updater ?? ShorebirdUpdater(),
       _record = record ?? PatchLog().add,
       _clock = clock ?? DateTime.now;

  final ShorebirdUpdater _updater;
  final Future<void> Function(PatchLogEntry entry) _record;
  final DateTime Function() _clock;

  /// Checks for a patch and downloads it if there is one.
  ///
  /// The returned future completes once the patch is fully downloaded, so a
  /// background handler can await it before Android stops the process.
  /// Never throws: failures are recorded in the log instead.
  Future<PatchLogEntry> run(PatchTrigger trigger) async {
    final result = await _checkAndDownload();
    final entry = PatchLogEntry(
      time: _clock(),
      trigger: trigger,
      result: result,
      runningPatch: await _readPatch(_updater.readCurrentPatch),
      nextPatch: await _readPatch(_updater.readNextPatch),
    );
    await _record(entry);
    return entry;
  }

  Future<String> _checkAndDownload() async {
    if (!_updater.isAvailable) {
      return 'Updater unavailable. Build with `shorebird release`, '
          'not `flutter run`.';
    }
    try {
      switch (await _updater.checkForUpdate()) {
        case UpdateStatus.outdated:
          final before = await _readPatch(_updater.readNextPatch);
          await _updater.update();
          final next = await _readPatch(_updater.readNextPatch);
          // update() also returns normally when another download is already
          // running, e.g. the background handler's while the app opens.
          if (next == null || next == before) {
            return 'No patch downloaded. Another download may still be '
                'running.';
          }
          return 'Downloaded patch $next. It runs on the next cold start.';
        case UpdateStatus.restartRequired:
          return 'A patch is already downloaded. It runs on the next cold '
              'start.';
        case UpdateStatus.upToDate:
          return 'No new patch.';
        case UpdateStatus.unavailable:
          return 'Updater unavailable.';
      }
    } on UpdateException catch (error) {
      return 'Download failed: ${error.message}';
    } catch (error) {
      // Covers network errors thrown by checkForUpdate, so a background
      // handler never fails silently.
      return 'Check failed: $error';
    }
  }

  Future<int?> _readPatch(Future<Patch?> Function() read) async {
    try {
      return (await read())?.number;
    } on ReadPatchException {
      return null;
    }
  }
}
