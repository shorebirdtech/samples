import 'package:material_ui/material_ui.dart';

import '../flights/flight.dart';
import '../flights/flight_times.dart';
import '../theme.dart';
import '../widgets.dart';

class FlightStatusPage extends StatelessWidget {
  const FlightStatusPage({super.key, required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final flight = booking.flight;
    final origin = flight.origin;
    final steps = [
      _Step(
        icon: Icons.how_to_reg_outlined,
        title: 'Check-in closes',
        time: clockAt(
          flight.departure.subtract(const Duration(hours: 1)),
          origin,
        ),
        detail: booking.checkedIn ? 'You\'re checked in' : 'Not checked in',
      ),
      _Step(
        icon: Icons.door_front_door_outlined,
        title: 'Boarding starts',
        time: boardingTime(flight),
        detail: 'Group ${booking.boardingGroup} · Gate ${flight.gate ?? 'TBA'}',
      ),
      _Step(
        icon: Icons.lock_clock_outlined,
        title: 'Gate closes',
        time: clockAt(flight.gateCloses, origin),
      ),
      _Step(
        icon: Icons.flight_takeoff,
        title: 'Departs ${origin.code}',
        time: clockAt(flight.departure, origin),
        detail: '${origin.name} · Terminal ${flight.terminal ?? '—'}',
      ),
      _Step(
        icon: Icons.flight_land,
        title: 'Arrives ${flight.destination.code}',
        time: clockAt(flight.arrival, flight.destination),
        detail:
            '${flight.destination.name} · '
            '${dateAt(flight.arrival, flight.destination)}',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(flight.number)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Brand.navy,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      dateAt(flight.departure, origin),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    StatusChip(status: flight.status, onDark: true),
                  ],
                ),
                const SizedBox(height: 20),
                RouteHeader(flight: flight),
                const SizedBox(height: 16),
                Text(
                  '${durationLabel(flight.duration)} · ${flight.aircraft}',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  for (var i = 0; i < steps.length; i++)
                    _StepTile(step: steps[i], last: i == steps.length - 1),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'All times are local to each airport.',
            style: const TextStyle(color: Colors.blueGrey),
          ),
        ],
      ),
    );
  }
}

class _Step {
  const _Step({
    required this.icon,
    required this.title,
    required this.time,
    this.detail,
  });

  final IconData icon;
  final String title;
  final String time;
  final String? detail;
}

class _StepTile extends StatelessWidget {
  const _StepTile({required this.step, required this.last});

  final _Step step;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(width: 16),
          Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Brand.sand,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(step.icon, size: 20, color: Brand.navy),
              ),
              if (!last)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: Brand.sky.withValues(alpha: 0.4),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 14, bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  if (step.detail case final detail?) ...[
                    const SizedBox(height: 2),
                    Text(
                      detail,
                      style: const TextStyle(
                        color: Colors.blueGrey,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 14, right: 16),
            child: Text(
              step.time,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
            ),
          ),
        ],
      ),
    );
  }
}
