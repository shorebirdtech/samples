import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../firebase_options.dart';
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
/// It must be a top-level function marked as an entry point, or release builds
/// strip it.
@pragma('vm:entry-point')
Future<void> onBackgroundPatchMessage(RemoteMessage message) async {
  if (!isPatchMessage(message)) return;
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await PatchDownloader().run(PatchTrigger.pushInBackground);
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
