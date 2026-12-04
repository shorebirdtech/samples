import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// A square code drawn from [data], styled like the 2D code on a boarding
/// pass. It's decorative: scanners can't read it.
class BoardingCode extends StatelessWidget {
  const BoardingCode({super.key, required this.data, this.size = 160});

  final String data;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _BoardingCodePainter(data),
    );
  }
}

class _BoardingCodePainter extends CustomPainter {
  _BoardingCodePainter(this.data);

  final String data;

  static const _cells = 25;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / _cells;
    final paint = Paint()..color = const Color(0xFF0B2545);
    final random = Random(data.hashCode);

    bool inFinder(int x, int y) {
      bool near(int fx, int fy) =>
          x >= fx && x < fx + 8 && y >= fy && y < fy + 8;
      return near(0, 0) || near(_cells - 8, 0) || near(0, _cells - 8);
    }

    for (var y = 0; y < _cells; y++) {
      for (var x = 0; x < _cells; x++) {
        if (inFinder(x, y)) continue;
        if (random.nextBool()) {
          canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), paint);
        }
      }
    }

    void finder(int fx, int fy) {
      final outer = Rect.fromLTWH(fx * cell, fy * cell, cell * 7, cell * 7);
      canvas
        ..drawRect(outer, paint)
        ..drawRect(outer.deflate(cell), Paint()..color = Colors.white)
        ..drawRect(outer.deflate(cell * 2), paint);
    }

    finder(0, 0);
    finder(_cells - 7, 0);
    finder(0, _cells - 7);
  }

  @override
  bool shouldRepaint(_BoardingCodePainter oldDelegate) =>
      oldDelegate.data != data;
}
