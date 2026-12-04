import 'package:material_ui/material_ui.dart';

import 'flights/flight.dart';
import 'theme.dart';

/// `BLR ✈ SFO`, with the cities underneath.
class RouteHeader extends StatelessWidget {
  const RouteHeader({
    super.key,
    required this.flight,
    this.color = Colors.white,
    this.codeSize = 40,
  });

  final Flight flight;
  final Color color;
  final double codeSize;

  @override
  Widget build(BuildContext context) {
    final muted = color.withValues(alpha: 0.7);
    Widget end(Airport airport, CrossAxisAlignment alignment) {
      return Column(
        crossAxisAlignment: alignment,
        children: [
          Text(
            airport.code,
            style: TextStyle(
              color: color,
              fontSize: codeSize,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
              height: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(airport.city, style: TextStyle(color: muted, fontSize: 13)),
        ],
      );
    }

    return Row(
      children: [
        end(flight.origin, CrossAxisAlignment.start),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(child: _Dashes(color: muted)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Transform.rotate(
                    angle: 1.5708,
                    child: Icon(Icons.flight, color: color, size: 22),
                  ),
                ),
                Expanded(child: _Dashes(color: muted)),
              ],
            ),
          ),
        ),
        end(flight.destination, CrossAxisAlignment.end),
      ],
    );
  }
}

class _Dashes extends StatelessWidget {
  const _Dashes({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = (constraints.maxWidth / 8).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < count; i++)
              Container(width: 4, height: 1.5, color: color),
          ],
        );
      },
    );
  }
}

/// A small label above a value, as on a boarding pass.
class Field extends StatelessWidget {
  const Field({
    super.key,
    required this.label,
    required this.value,
    this.alignment = CrossAxisAlignment.start,
    this.highlight = false,
  });

  final String label;
  final String value;
  final CrossAxisAlignment alignment;

  /// Draws the value in the accent colour.
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            letterSpacing: 0.8,
            fontWeight: FontWeight.w600,
            color: Brand.sky,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: highlight ? Brand.coral : Brand.navy,
          ),
        ),
      ],
    );
  }
}

/// A rounded chip for flight status.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status, this.onDark = false});

  final FlightStatus status;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      FlightStatus.onTime || FlightStatus.boarding => Brand.success,
      FlightStatus.scheduled => Brand.sky,
      FlightStatus.landed => Colors.blueGrey,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: onDark ? Colors.white : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

/// The Plover Air wordmark.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.color = Brand.navy});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: Brand.coral,
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.flight_takeoff,
            color: Colors.white,
            size: 18,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          'Plover Air',
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w800,
            fontSize: 18,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}
