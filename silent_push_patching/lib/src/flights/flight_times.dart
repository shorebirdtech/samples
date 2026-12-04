import 'flight.dart';

/// `08:25`: [utc] as a 24-hour clock time at [airport].
String clockAt(DateTime utc, Airport airport) => _clock(airport.toLocal(utc));

/// `Fri 4 Dec`: the date of [utc] at [airport].
String dateAt(DateTime utc, Airport airport) {
  final local = airport.toLocal(utc);
  return '${_weekdays[local.weekday - 1]} ${local.day} '
      '${_months[local.month - 1]}';
}

/// When boarding starts, as shown on the boarding pass and flight status.
///
/// Like every time on a ticket, it should read in the departure airport's
/// local time.
String boardingTime(Flight flight) {
  // TODO(Demo): show this in the departure airport's time zone:
  // return clockAt(flight.boardingStarts, flight.origin);
  return _clock(flight.boardingStarts);
}

/// `17h 30m`.
String durationLabel(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  if (hours == 0) return '${minutes}m';
  if (minutes == 0) return '${hours}h';
  return '${hours}h ${minutes}m';
}

String _clock(DateTime time) {
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(time.hour)}:${two(time.minute)}';
}

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];
