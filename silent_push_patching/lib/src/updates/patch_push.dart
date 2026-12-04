import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../firebase_options.dart';
import 'patch_downloader.dart';
import 'patch_log.dart';

/// The FCM topic every install subscribes to. `tool/send_patch_push.dart`
/// sends to it after a new patch is published.
const patchTopic = 'shorebird-patches';

/// The `type` value in the data payload that marks a patch announcement.
const patchMessageType = 'shorebird_patch';

/// Whether [message] announces a new patch.
bool isPatchMessage(RemoteMessage message) =>
    message.data['type'] == patchMessageType;

/// Handles a data-only message while the app is in the background or not
/// running.
///
/// On Android, firebase_messaging starts a Flutter engine without UI in the
/// app's process to run this function. With a Shorebird release, that engine
/// is the Shorebird engine, so the updater works here too. The function
/// awaits the download so the process stays alive until the patch is on disk.
///
/// A patch loads only when the app's process starts, and Android often keeps
/// this process alive after the handler returns. If the user opened the app
/// then, they'd get the old code. So once a patch is downloaded, and no UI is
/// running in this process, the handler ends the process; the user's next
/// open is a cold start that runs the patch.
///
/// It must be a top-level function marked as an entry point, or release builds
/// strip it.
@pragma('vm:entry-point')
Future<void> onBackgroundPatchMessage(RemoteMessage message) async {
  if (!isPatchMessage(message)) return;
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final log = PatchLog();
  final entry = await PatchDownloader(record: log.add)
      .run(PatchTrigger.pushInBackground);
  if (shouldEndBackgroundProcess(entry, uiRunning: _uiRunning)) {
    await log.add(
      PatchLogEntry(
        time: DateTime.now(),
        trigger: PatchTrigger.pushInBackground,
        result:
            'Ended the background process so the next open starts on '
            'patch ${entry.nextPatch}.',
        runningPatch: entry.runningPatch,
        nextPatch: entry.nextPatch,
      ),
    );
    // Return first so firebase_messaging marks the message as handled, then
    // exit unless the user opened the app in the meantime.
    Timer(_exitDelay, () {
      if (!_uiRunning) exit(0);
    });
  }
}

const _exitDelay = Duration(seconds: 2);

/// Whether the background handler should end the process after [entry].
///
/// Only when a patch is waiting for a cold start and no UI is running in the
/// process: ending the process under a visible app would close it.
bool shouldEndBackgroundProcess(
  PatchLogEntry entry, {
  required bool uiRunning,
}) {
  return !uiRunning && entry.nextPatch != entry.runningPatch;
}

/// Registered by the UI isolate so the background handler, which runs in a
/// different isolate of the same process, can tell whether the app is open.
const _uiPortName = 'silent_push_patching.ui';
ReceivePort? _uiPort;

bool get _uiRunning => IsolateNameServer.lookupPortByName(_uiPortName) != null;

/// Marks the app's UI as running in this process. Call first thing in
/// `main`, before any `await`, so the window in which the background handler
/// could end a process the user is opening is only the engine's start-up.
/// It needs no binding or plugin, only `dart:ui`.
void markUiRunning() {
  final port = _uiPort ??= ReceivePort();
  IsolateNameServer.removePortNameMapping(_uiPortName);
  IsolateNameServer.registerPortWithName(port.sendPort, _uiPortName);
}

/// Clears [markUiRunning], for when the UI's engine is shutting down while
/// the process lives on.
void markUiStopped() {
  IsolateNameServer.removePortNameMapping(_uiPortName);
}

/// Registers [onBackgroundPatchMessage]. Call before `runApp`.
void registerBackgroundPatchHandler() {
  FirebaseMessaging.onBackgroundMessage(onBackgroundPatchMessage);
}

/// Subscribes this install to [patchTopic] and calls [onPatchMessage] for
/// patch announcements that arrive while the app is on screen.
///
/// Data-only messages show no notification, so the app doesn't need the
/// notification permission.
Future<void> listenForPatchMessages(
  void Function(RemoteMessage message) onPatchMessage,
) async {
  FirebaseMessaging.onMessage.where(isPatchMessage).listen(onPatchMessage);
  await FirebaseMessaging.instance.subscribeToTopic(patchTopic);
}
