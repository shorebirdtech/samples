import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';

import 'patch_downloader.dart';
import 'patch_log.dart';
import 'patch_push.dart';

/// What this process runs and what the next cold start will run.
typedef Patches = ({int? running, int? next});

/// Runs the patch check on launch, listens for patch pushes while the app is
/// open, and exposes the state for the App updates screen.
class UpdateController extends ChangeNotifier with WidgetsBindingObserver {
  UpdateController({ShorebirdUpdater? updater, PatchLog? log})
    : _updater = updater ?? ShorebirdUpdater(),
      _log = log ?? PatchLog();

  final ShorebirdUpdater _updater;
  final PatchLog _log;
  late final _downloader = PatchDownloader(updater: _updater, record: _log.add);

  List<PatchLogEntry> entries = const [];
  Patches? patches;
  String? version;
  String? pushStatus;
  bool checking = false;

  bool get updaterAvailable => _updater.isAvailable;

  /// Starts the launch check and push listener. Call once, after `runApp`.
  void start() {
    WidgetsBinding.instance.addObserver(this);
    PackageInfo.fromPlatform().then((info) {
      version = info.version;
      notifyListeners();
    });
    unawaited(check(PatchTrigger.appLaunch));
    unawaited(_listenForPushes());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The background handler may have written to the log while the app was
    // in the background.
    if (state == AppLifecycleState.resumed) unawaited(reload());
    // The activity is going away but Android may keep the process. Let the
    // background handler end it after a download.
    if (state == AppLifecycleState.detached) markUiStopped();
  }

  Future<void> check(PatchTrigger trigger) async {
    checking = true;
    notifyListeners();
    await _downloader.run(trigger);
    checking = false;
    await reload();
  }

  Future<void> reload() async {
    entries = await _log.read();
    patches = await _readPatches();
    notifyListeners();
  }

  Future<void> clear() async {
    await _log.clear();
    await reload();
  }

  Future<void> _listenForPushes() async {
    try {
      await listenForPatchMessages(
        (_) => unawaited(check(PatchTrigger.pushInForeground)),
      );
      pushStatus = 'Subscribed to "$patchTopic"';
    } catch (error) {
      pushStatus = 'Could not subscribe to "$patchTopic": $error';
    }
    notifyListeners();
  }

  /// Read from the updater rather than from an older log entry.
  Future<Patches?> _readPatches() async {
    if (!_updater.isAvailable) return null;
    try {
      return (
        running: (await _updater.readCurrentPatch())?.number,
        next: (await _updater.readNextPatch())?.number,
      );
    } on ReadPatchException {
      return null;
    }
  }
}
