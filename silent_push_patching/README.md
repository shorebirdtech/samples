# Silent Push Patching

A Shorebird app normally downloads a new patch while the user has the app open,
and runs it on the launch after that. So the first launch after you publish a
patch still runs the old code.

This sample closes that gap on Android. After you publish a patch, you send a
**data-only** FCM message. Android wakes the app in the background, the app
downloads the patch, and the user's next launch is already on it.

```text
shorebird patch android ──► dart run tool/send_patch_push.dart
                                   │  data-only FCM message, no notification
                                   ▼
            Android starts a Flutter engine without UI in the app's process
            and runs onBackgroundPatchMessage() → ShorebirdUpdater().update()
                                   │  patch saved to disk
                                   ▼
               user opens the app ──► runs the new patch straight away
```

Android only. iOS has silent pushes too, but Apple throttles them and never
delivers them to an app the user force-quit; see [Limits](#limits).

## How it works

| File | What it does |
|---|---|
| [`lib/src/patch_push.dart`](lib/src/patch_push.dart) | Subscribes to the `shorebird-patches` topic and registers the background handler, a top-level `@pragma('vm:entry-point')` function. |
| [`lib/src/patch_downloader.dart`](lib/src/patch_downloader.dart) | Checks for a patch, awaits the download, and logs the result. Used for every trigger: app launch, push in the background, push on screen. |
| [`lib/src/patch_log.dart`](lib/src/patch_log.dart) | Saves each check on the device, so you can see what the background handler did while the app was closed. |
| [`tool/send_patch_push.dart`](tool/send_patch_push.dart) | Sends the data-only message through the FCM HTTP v1 API. |

`shorebird.yaml` sets `auto_update: false` so that every download goes through
`PatchDownloader` and shows up in the log with what triggered it. The app checks
on every launch itself, so it behaves like the default. In your own app you can
keep `auto_update: true` and just add the background handler.

The handler is the whole integration:

```dart
@pragma('vm:entry-point')
Future<void> onBackgroundPatchMessage(RemoteMessage message) async {
  if (message.data['type'] != 'shorebird_patch') return;
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final updater = ShorebirdUpdater();
  if (await updater.checkForUpdate() == UpdateStatus.outdated) {
    await updater.update(); // completes once the patch is on disk
  }
}
```

## Setup

The sample is wired to the Firebase project `shorebird-silent-push-demo` and
its own Shorebird app. To use your own, run `flutterfire configure
--platforms=android` and `shorebird init --force`.

To send pushes you need credentials for the FCM API, either:

- a service-account key: Firebase console → Project settings → Service
  accounts → **Generate new private key**, saved as
  `tool/service-account.json` (gitignored; never commit it), or
- an access token: `dart run tool/send_patch_push.dart --access-token
  "$(gcloud auth print-access-token)"`.

`dart run tool/send_patch_push.dart --dry-run` prints the message without
sending it.

## Demo

Use a real Android device or an emulator with Google Play services. Shorebird
only runs in release builds.

1. **Release.** `shorebird release android`, then install it:
   `shorebird preview` (or `adb install` the APK from
   `build/app/outputs/flutter-apk/`). Open the app once so it subscribes to
   the topic. The banner says **Release 1.0.0**.
2. **Close the app.** Swipe it away from Recents. Don't use **Force stop** in
   Settings: Android delivers no FCM messages to a force-stopped app.
3. **Patch.** Change `buildLabel` and `buildColor` in
   [`lib/src/build_info.dart`](lib/src/build_info.dart), then
   `shorebird patch android`.
4. **Push.** `dart run tool/send_patch_push.dart`.
5. **Open the app.** The banner shows the patch straight away. The log shows
   **Push, app closed or in background: Downloaded patch 1** from before you
   opened it.

For contrast, skip step 4: the first launch still shows the release, and the
log shows **App opened: Downloaded patch 1. It runs on the next cold start.**

## Limits

- **It's best effort, not guaranteed.** Keep the check on launch as the
  fallback.
- **New installs don't benefit.** A device gets pushes only after the app has
  run once and subscribed.
- **Force-stopped apps get nothing.** Some manufacturers' battery savers act
  like a force stop when the user swipes the app away.
- **Priority.** Normal-priority messages wait for the device to leave Doze.
  The script sends high priority, but FCM may lower the priority of apps whose
  high-priority messages never show a notification. Send one per patch, not
  more.
- **Time limit.** Android gives the background handler about 20 seconds.
  Patches are usually small, but a large one on a slow network may not finish.
  The next launch's check picks it up.
- **The process may stay alive.** After the handler finishes, Android often
  keeps the app's process cached. A patch is picked when the process starts,
  so if the user opens the app while that process is still alive, they get
  the patch one launch later. The status card's **Next cold start** row and
  the log show when this happens.
- **Fleet-wide pushes.** Every device downloads at once. For a large user
  base, add a random delay in the handler or split users across topics.
- **iOS** (not covered here): a silent push (`content-available: 1`,
  `apns-push-type: background`, priority 5) gives about 30 seconds of
  background time, but Apple limits how often it's delivered, delays it in Low
  Power Mode, and never delivers it after a force quit.
