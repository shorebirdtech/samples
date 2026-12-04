# Plover Air demo script

Release 1.1.0 of Plover Air ships with a boarding-pass bug. This script shows
the bug, fixes it, and gets the fix onto the phone **while the app is closed**,
so the first time the passenger opens the app, the boarding pass is right. It
takes about five minutes.

It works the same on stage and on a client call (share the phone screen with
`scrcpy`).

## The bug

Sam is flying PL 214 from Bengaluru to San Francisco tomorrow morning. The
flight departs at **08:25** and boarding starts 45 minutes earlier, at
**07:40**. The boarding pass and flight status say boarding starts at
**02:10**.

Every other time on the pass is converted to the airport's local time.
Boarding time is shown in UTC:

```dart
// lib/src/flights/flight_times.dart
String boardingTime(Flight flight) {
  // TODO(Demo): show this in the departure airport's time zone:
  // return clockAt(flight.boardingStarts, flight.origin);
  return _clock(flight.boardingStarts);
}
```

The point to make: people open a boarding-pass app once, at the gate. A
normal patch downloads during that open and applies on the *next* one, which is
too late. Here the fix is downloaded overnight, before they open the app.

## One-time setup

You need an Android device or an emulator with Google Play services, the
[Shorebird CLI](https://docs.shorebird.dev/getting-started/), and FCM
credentials in `tool/service-account.json` (see the [README](README.md#setup)).

1. Create the release, the one with the bug, and install it:

   ```sh
   shorebird release android
   shorebird preview
   ```

2. Open the app once so it subscribes to the update topic. Check **Profile →
   App updates**: **Update pushes** should say *Subscribed*.

## Running the demo

**1. Show the app.** Trips shows the next trip, BLR → SFO, departing 08:25.
Tap **Boarding pass**. Point at **Boarding 02:10**, next to **Departs 08:25**.
Open **Flight status** from Trips: boarding at 02:10, before check-in even
closes at 07:25.

**2. Close the app.** Swipe it away from Recents. Don't use **Force stop** in
Settings: Android delivers no pushes to a force-stopped app. "It's the night
before the flight. Sam's phone is in their pocket."

**3. Fix it.** In `lib/src/flights/flight_times.dart`, replace the body of
`boardingTime` with the commented line:

```dart
String boardingTime(Flight flight) {
  return clockAt(flight.boardingStarts, flight.origin);
}
```

Optionally remove the `skip:` from the boarding-time test in
`test/flight_times_test.dart` and run `flutter test` to show it now passes.

**4. Ship it.**

```sh
shorebird patch android
dart run tool/send_patch_push.dart
```

No notification appears: the message is data-only. Within about 20 seconds
the phone downloads the patch in the background. If you're mirroring the
screen, nothing visible happens, which is the point.

**5. Open the app "at the gate".** Go to **Boarding pass**: **Boarding
07:40**. It's right on the first open, with no restart.

**6. Show what happened.** **Profile → App updates** lists, newest first:

- **App opened**: running patch 1, no new patch.
- **Push, app closed or in background**: *Ended the background process so the
  next open starts on patch 1.*
- **Push, app closed or in background**: *Downloaded patch 1.*

The two push entries are timestamped before the app was opened.

## For contrast

To show what happens without the push, skip `send_patch_push.dart` in step 4.
The first open still shows 02:10, and App updates shows **App opened:
Downloaded patch 1. It runs on the next cold start.** Close and reopen the app
to see 07:40.

## Resetting

`git checkout lib/src/flights/flight_times.dart` puts the bug back. To demo
again on the same device, either make a new release (bump `version` in
`pubspec.yaml`) or roll the patch back in the Shorebird console and reinstall.
