import 'package:material_ui/material_ui.dart';

import '../flights/flight.dart';
import '../flights/flight_times.dart';
import '../flights/trips.dart';
import '../theme.dart';
import '../widgets.dart';
import 'boarding_code.dart';

class BoardingPassPage extends StatelessWidget {
  const BoardingPassPage({super.key, required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final flight = booking.flight;
    return Scaffold(
      appBar: AppBar(title: const Text('Boarding pass')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          _Ticket(booking: booking),
          const SizedBox(height: 20),
          Row(
            children: [
              const Icon(Icons.info_outline, size: 18, color: Colors.blueGrey),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Gate closes at ${clockAt(flight.gateCloses, flight.origin)}. '
                  'Times are local to ${flight.origin.city}.',
                  style: const TextStyle(color: Colors.blueGrey),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Ticket extends StatelessWidget {
  const _Ticket({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final flight = booking.flight;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        color: Colors.white,
        child: Column(
          children: [
            Container(
              color: Brand.navy,
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Wordmark(color: Colors.white),
                      const Spacer(),
                      Text(
                        flight.number,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  RouteHeader(flight: flight, codeSize: 44),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Column(
                children: [
                  _Row([
                    Field(label: 'Passenger', value: Trips.passenger.name),
                    Field(
                      label: 'Date',
                      value: dateAt(flight.departure, flight.origin),
                      alignment: CrossAxisAlignment.end,
                    ),
                  ]),
                  _Row([
                    Field(
                      label: 'Boarding',
                      value: boardingTime(flight),
                      highlight: true,
                    ),
                    Field(
                      label: 'Departs',
                      value: clockAt(flight.departure, flight.origin),
                      alignment: CrossAxisAlignment.center,
                    ),
                    Field(
                      label: 'Arrives',
                      value: clockAt(flight.arrival, flight.destination),
                      alignment: CrossAxisAlignment.end,
                    ),
                  ]),
                  _Row([
                    Field(label: 'Gate', value: flight.gate ?? 'TBA'),
                    Field(
                      label: 'Seat',
                      value: booking.seat,
                      alignment: CrossAxisAlignment.center,
                    ),
                    Field(
                      label: 'Group',
                      value: '${booking.boardingGroup}',
                      alignment: CrossAxisAlignment.end,
                    ),
                  ]),
                  _Row([
                    Field(label: 'Terminal', value: flight.terminal ?? '—'),
                    Field(
                      label: 'Cabin',
                      value: booking.cabin.label,
                      alignment: CrossAxisAlignment.end,
                    ),
                  ]),
                ],
              ),
            ),
            const _Perforation(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              child: Column(
                children: [
                  BoardingCode(data: '${booking.reference}${flight.number}'),
                  const SizedBox(height: 12),
                  Text(
                    'Booking ${booking.reference}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

/// The tear line between the details and the code, with a notch each side.
class _Perforation extends StatelessWidget {
  const _Perforation();

  @override
  Widget build(BuildContext context) {
    const notch = 24.0;
    Widget hole() => Container(
      width: notch,
      height: notch,
      decoration: const BoxDecoration(
        color: Brand.sand,
        shape: BoxShape.circle,
      ),
    );
    return SizedBox(
      height: notch,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(left: -notch / 2, child: hole()),
          Positioned(right: -notch / 2, child: hole()),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final count = (constraints.maxWidth / 10).floor();
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (var i = 0; i < count; i++)
                        Container(
                          width: 5,
                          height: 1.5,
                          color: Brand.sky.withValues(alpha: 0.6),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
