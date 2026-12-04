# Silent Push Patching: Plover Air

**Plover Air** is a flights app (trips, boarding pass, flight status and a
loyalty profile) that gets Shorebird patches to users before they open it.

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
                                   │  patch saved to disk, then the handler
                                   │  ends that process (no UI was running)
                                   ▼
        user opens the app ──► cold start ──► runs the new patch straight away
```

Why it matters for an airline: people open a boarding-pass app once, at the
gate. Release 1.1.0 shows the boarding time in UTC instead of the departure
airport's local time (boarding at 02:10 for an 08:25 departure). With this
sample, the fix reaches the passenger's phone overnight, and the first time they
open the app at the gate, the time is right. [DEMO.md](DEMO.md) is the demo
script.

Android only. iOS has silent pushes too, but Apple throttles them and never
delivers them to an app the user force-quit; see [Limits](#limits).

## How it works

| File | What it does |
|---|---|
| [`lib/src/updates/patch_push.dart`](lib/src/updates/patch_push.dart) | Subscribes to the `shorebird-patches` topic and registers the background handler, a top-level `@pragma('vm:entry-point')` function. After a download it ends the process; see [Why the handler ends the process](#why-the-handler-ends-the-process). |
| [`lib/src/updates/patch_downloader.dart`](lib/src/updates/patch_downloader.dart) | Checks for a patch, awaits the download, and logs the result. Used for every trigger: app launch, push in the background, push on screen. |
| [`lib/src/updates/patch_log.dart`](lib/src/updates/patch_log.dart) | Saves each check on the device. **Profile → App updates** shows them, including what the background handler did while the app was closed. |
| [`lib/src/updates/update_controller.dart`](lib/src/updates/update_controller.dart) | Runs the check on launch and listens for pushes while the app is open. |
| [`lib/src/flights/flight_times.dart`](lib/src/flights/flight_times.dart) | Formats flight times. The demo bug is here, marked `TODO(Demo)`. |
| [`tool/send_patch_push.dart`](tool/send_patch_push.dart) | Sends the data-only message through the FCM HTTP v1 API. |

`shorebird.yaml` sets `auto_update: false` so that every download goes through
`PatchDownloader` and shows up in App updates with what triggered it. The app checks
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
    // ...then end the process if no UI runs in it (see below).
  }
}
```

### Why the handler ends the process

A patch loads only when the app's process starts. After the handler returns,
Android usually keeps the process it started for the push alive, and when the
user opens the app, Android reuses that process. On a test emulator, opening
the app 12 seconds after the download still ran the old code, and only the
launch after that ran the patch.

So after a download, the handler ends its process with `exit(0)`, two seconds
after returning so firebase_messaging can mark the message handled first. The
next open is a cold start and runs the patch. It does this only when no UI runs
in the process: the UI isolate registers a port with `IsolateNameServer`, which
every isolate in the process can see, and removes it when the activity is
destroyed. If the app is open, the patch runs on the next cold start as usual.

`main()` registers that port before anything else, but there's still a gap of
a few hundred milliseconds while the engine starts. If the user taps the app at
the exact moment the two-second timer fires, the app can close as it opens. A
production app could close the gap natively, by checking for a started
activity before exiting.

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

See [DEMO.md](DEMO.md): release with the bug, close the app, publish the fix,
send the push, and open the app on the fixed boarding pass.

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
- **App in the background.** If the user left the app in the background
  (not swiped away), its UI is still in the process, so the handler doesn't
  end it. Returning to the app resumes the old code; the patch runs on the
  next cold start. **Next start** in App updates shows this.
- **Fleet-wide pushes.** Every device downloads at once. For a large user
  base, add a random delay in the handler or split users across topics.
- **iOS** (not covered here): a silent push (`content-available: 1`,
  `apns-push-type: background`, priority 5) gives about 30 seconds of
  background time, but Apple limits how often it's delivered, delays it in Low
  Power Mode, and never delivers it after a force quit.
