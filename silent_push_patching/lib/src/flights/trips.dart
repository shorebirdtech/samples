import 'flight.dart';

/// The signed-in passenger and their bookings.
///
/// A real app would load these from the airline's API. Dates are relative to
/// today so the next flight is always tomorrow morning in Bengaluru.
class Trips {
  Trips({DateTime? now}) : _now = (now ?? DateTime.now()).toUtc();

  final DateTime _now;

  static const passenger = Passenger(
    name: 'Sam Rivera',
    loyaltyTier: 'Gold',
    loyaltyNumber: 'PC 4417 2093',
    miles: 42380,
  );

  /// Bookings that haven't flown yet, soonest first.
  late final List<Booking> upcoming = [
    Booking(
      reference: 'K7Q2XM',
      cabin: Cabin.premiumEconomy,
      seat: '22A',
      boardingGroup: 2,
      checkedIn: true,
      flight: Flight(
        number: 'PL 214',
        origin: Airports.blr,
        destination: Airports.sfo,
        departure: _at(Airports.blr, days: 1, hour: 8, minute: 25),
        duration: const Duration(hours: 17, minutes: 35),
        aircraft: 'Boeing 787-9',
        status: FlightStatus.onTime,
        terminal: '2',
        gate: '22',
      ),
    ),
    Booking(
      reference: 'R4N8TB',
      cabin: Cabin.economy,
      seat: '31F',
      boardingGroup: 4,
      checkedIn: false,
      flight: Flight(
        number: 'PL 31',
        origin: Airports.sfo,
        destination: Airports.jfk,
        departure: _at(Airports.sfo, days: 9, hour: 13, minute: 10),
        duration: const Duration(hours: 5, minutes: 30),
        aircraft: 'Airbus A321neo',
        status: FlightStatus.scheduled,
        terminal: '1',
      ),
    ),
  ];

  /// Bookings already flown, most recent first.
  late final List<Booking> past = [
    Booking(
      reference: 'D2H6WL',
      cabin: Cabin.economy,
      seat: '18C',
      boardingGroup: 3,
      checkedIn: true,
      flight: Flight(
        number: 'PL 9',
        origin: Airports.lhr,
        destination: Airports.blr,
        departure: _at(Airports.lhr, days: -32, hour: 21, minute: 40),
        duration: const Duration(hours: 9, minutes: 50),
        aircraft: 'Boeing 787-9',
        status: FlightStatus.landed,
        terminal: '5',
        gate: 'B41',
      ),
    ),
    Booking(
      reference: 'P9X3CE',
      cabin: Cabin.business,
      seat: '3A',
      boardingGroup: 1,
      checkedIn: true,
      flight: Flight(
        number: 'PL 112',
        origin: Airports.sin,
        destination: Airports.blr,
        departure: _at(Airports.sin, days: -61, hour: 10, minute: 5),
        duration: const Duration(hours: 4, minutes: 25),
        aircraft: 'Airbus A350-900',
        status: FlightStatus.landed,
        terminal: '3',
        gate: 'A12',
      ),
    ),
  ];

  /// The next booking, the one the boarding pass tab shows.
  Booking get next => upcoming.first;

  /// [hour]:[minute] local time at [airport], [days] after today there, in
  /// UTC.
  DateTime _at(
    Airport airport, {
    required int days,
    required int hour,
    required int minute,
  }) {
    final today = airport.toLocal(_now);
    final local = DateTime.utc(
      today.year,
      today.month,
      today.day + days,
      hour,
      minute,
    );
    return local.subtract(airport.utcOffset);
  }
}
