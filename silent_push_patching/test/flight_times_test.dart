import 'package:flutter_test/flutter_test.dart';
import 'package:silent_push_patching/src/flights/flight.dart';
import 'package:silent_push_patching/src/flights/flight_times.dart';
import 'package:silent_push_patching/src/flights/trips.dart';

void main() {
  // 3 Dec 2026, 21:00 in Bengaluru.
  final now = DateTime.utc(2026, 12, 3, 15, 30);
  final next = Trips(now: now).next.flight;

  test('the next flight leaves tomorrow at 08:25 in Bengaluru', () {
    expect(next.origin, Airports.blr);
    expect(dateAt(next.departure, next.origin), 'Fri 4 Dec');
    expect(clockAt(next.departure, next.origin), '08:25');
    expect(next.departure, DateTime.utc(2026, 12, 4, 2, 55));
  });

  test('arrival is shown in the destination time zone', () {
    // 02:55 UTC + 17h35m = 20:30 UTC = 12:30 in San Francisco.
    expect(clockAt(next.arrival, next.destination), '12:30');
    expect(dateAt(next.arrival, next.destination), 'Fri 4 Dec');
  });

  test('gate closes 15 minutes before departure, local time', () {
    expect(clockAt(next.gateCloses, next.origin), '08:10');
  });

  test(
    'boarding time is shown in the departure airport time zone',
    () {
      expect(boardingTime(next), '07:40');
    },
    // Release 1.0.0 ships showing it in UTC (02:10). See DEMO.md.
    skip: 'Fails until the demo fix in lib/src/flights/flight_times.dart',
  );

  test('durationLabel', () {
    expect(durationLabel(const Duration(hours: 17, minutes: 35)), '17h 35m');
    expect(durationLabel(const Duration(hours: 5)), '5h');
    expect(durationLabel(const Duration(minutes: 50)), '50m');
  });
}
