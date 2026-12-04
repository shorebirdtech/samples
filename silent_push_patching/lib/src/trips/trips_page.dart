import 'package:material_ui/material_ui.dart';

import '../flight_status/flight_status_page.dart';
import '../flights/flight.dart';
import '../flights/flight_times.dart';
import '../flights/trips.dart';
import '../theme.dart';
import '../widgets.dart';

class TripsPage extends StatelessWidget {
  const TripsPage({
    super.key,
    required this.trips,
    required this.onOpenBoardingPass,
  });

  final Trips trips;
  final VoidCallback onOpenBoardingPass;

  @override
  Widget build(BuildContext context) {
    final next = trips.next;
    return Scaffold(
      appBar: AppBar(
        title: const Wordmark(),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            '${_greeting()}, ${Trips.passenger.name.split(' ').first}',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'Your next trip is to ${next.flight.destination.city}.',
            style: const TextStyle(color: Colors.blueGrey),
          ),
          const SizedBox(height: 20),
          _NextTripCard(booking: next, onOpenBoardingPass: onOpenBoardingPass),
          const SizedBox(height: 28),
          const _SectionTitle('Upcoming'),
          for (final booking in trips.upcoming.skip(1))
            _TripTile(booking: booking),
          const SizedBox(height: 20),
          const _SectionTitle('Past trips'),
          for (final booking in trips.past) _TripTile(booking: booking),
        ],
      ),
    );
  }

  static String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }
}

class _NextTripCard extends StatelessWidget {
  const _NextTripCard({
    required this.booking,
    required this.onOpenBoardingPass,
  });

  final Booking booking;
  final VoidCallback onOpenBoardingPass;

  @override
  Widget build(BuildContext context) {
    final flight = booking.flight;
    const muted = TextStyle(color: Colors.white70, fontSize: 12);
    const strong = TextStyle(
      color: Colors.white,
      fontSize: 16,
      fontWeight: FontWeight.w700,
    );
    Widget fact(String label, String value) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: muted),
        const SizedBox(height: 2),
        Text(value, style: strong),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Brand.navy, Brand.navyLight],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Brand.navy.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '${flight.number} · ${booking.cabin.label}',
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
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              fact('Date', dateAt(flight.departure, flight.origin)),
              fact('Departs', clockAt(flight.departure, flight.origin)),
              fact('Terminal', flight.terminal ?? '—'),
              fact('Gate', flight.gate ?? 'TBA'),
            ],
          ),
          const SizedBox(height: 20),
          if (booking.checkedIn)
            FilledButton.icon(
              onPressed: onOpenBoardingPass,
              icon: const Icon(Icons.qr_code_2),
              label: const Text('Boarding pass'),
            )
          else
            FilledButton(onPressed: () {}, child: const Text('Check in')),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => FlightStatusPage(booking: booking),
              ),
            ),
            child: const Text('Flight status'),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleMedium
            ?.copyWith(fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _TripTile extends StatelessWidget {
  const _TripTile({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final flight = booking.flight;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => FlightStatusPage(booking: booking),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Brand.sand,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.flight, color: Brand.navy),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${flight.origin.city} → ${flight.destination.city}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${dateAt(flight.departure, flight.origin)} · '
                        '${flight.number} · '
                        '${clockAt(flight.departure, flight.origin)}',
                        style: const TextStyle(
                          color: Colors.blueGrey,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusChip(status: flight.status),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
