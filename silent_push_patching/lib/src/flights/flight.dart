/// An airport, with the fixed UTC offset it uses in December.
///
/// A real app would use a time zone database. Fixed offsets keep the sample
/// free of extra packages and are correct for the dates the sample uses.
class Airport {
  const Airport({
    required this.code,
    required this.city,
    required this.name,
    required this.utcOffset,
  });

  final String code;
  final String city;
  final String name;
  final Duration utcOffset;

  /// [utc] as a wall-clock time at this airport.
  ///
  /// The result is a UTC [DateTime] whose fields read as local time here.
  DateTime toLocal(DateTime utc) => utc.toUtc().add(utcOffset);
}

abstract final class Airports {
  static const blr = Airport(
    code: 'BLR',
    city: 'Bengaluru',
    name: 'Kempegowda International',
    utcOffset: Duration(hours: 5, minutes: 30),
  );
  static const sfo = Airport(
    code: 'SFO',
    city: 'San Francisco',
    name: 'San Francisco International',
    utcOffset: Duration(hours: -8),
  );
  static const jfk = Airport(
    code: 'JFK',
    city: 'New York',
    name: 'John F. Kennedy International',
    utcOffset: Duration(hours: -5),
  );
  static const lhr = Airport(
    code: 'LHR',
    city: 'London',
    name: 'Heathrow',
    utcOffset: Duration.zero,
  );
  static const sin = Airport(
    code: 'SIN',
    city: 'Singapore',
    name: 'Changi',
    utcOffset: Duration(hours: 8),
  );
}

enum FlightStatus {
  scheduled('Scheduled'),
  onTime('On time'),
  boarding('Boarding'),
  landed('Landed');

  const FlightStatus(this.label);

  final String label;
}

enum Cabin {
  economy('Economy'),
  premiumEconomy('Premium Economy'),
  business('Business');

  const Cabin(this.label);

  final String label;
}

class Flight {
  const Flight({
    required this.number,
    required this.origin,
    required this.destination,
    required this.departure,
    required this.duration,
    required this.aircraft,
    required this.status,
    this.terminal,
    this.gate,
  });

  /// For example `PL 214`.
  final String number;
  final Airport origin;
  final Airport destination;

  /// Scheduled departure, in UTC.
  final DateTime departure;
  final Duration duration;
  final String aircraft;
  final FlightStatus status;
  final String? terminal;

  /// Null until the gate is assigned.
  final String? gate;

  /// Scheduled arrival, in UTC.
  DateTime get arrival => departure.add(duration);

  /// Boarding starts this long before departure.
  static const boardingWindow = Duration(minutes: 45);

  /// The gate closes this long before departure.
  static const gateClosingWindow = Duration(minutes: 15);

  /// When boarding starts, in UTC.
  DateTime get boardingStarts => departure.subtract(boardingWindow);

  /// When the gate closes, in UTC.
  DateTime get gateCloses => departure.subtract(gateClosingWindow);
}

class Passenger {
  const Passenger({
    required this.name,
    required this.loyaltyTier,
    required this.loyaltyNumber,
    required this.miles,
  });

  final String name;
  final String loyaltyTier;
  final String loyaltyNumber;
  final int miles;
}

/// One booked flight for the passenger.
class Booking {
  const Booking({
    required this.reference,
    required this.flight,
    required this.cabin,
    required this.seat,
    required this.boardingGroup,
    required this.checkedIn,
  });

  /// The booking reference, for example `K7Q2XM`.
  final String reference;
  final Flight flight;
  final Cabin cabin;
  final String seat;
  final int boardingGroup;
  final bool checkedIn;
}
