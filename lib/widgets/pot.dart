import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The friendly clay pot that talks to the family. Drawn by us in code, on a
/// grid of 100 by 100.
class Pot extends StatelessWidget {
  const Pot({super.key, this.size = 88, this.happy = false});

  final double size;

  /// Smiling eyes and steam, when the food is ready.
  final bool happy;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _PotPainter(happy, Theme.of(context).colorScheme.primary),
    ),
  );
}

class _PotPainter extends CustomPainter {
  const _PotPainter(this.happy, this.steam);

  final bool happy;
  final Color steam;

  static const _clay = Color(0xFFCF7A4F);
  static const _light = Color(0xFFE09A72);
  static const _dark = Color(0xFFA9552F);
  static const _ink = Color(0xFF3A2016);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100, size.height / 100);
    final fill = Paint();
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Steam, or the empty air above the lid.
    if (happy) {
      line
        ..color = steam.withValues(alpha: 0.55)
        ..strokeWidth = 3;
      for (final x in [36.0, 64.0]) {
        canvas.drawPath(
          Path()
            ..moveTo(x, 19)
            ..cubicTo(x - 6, 14, x + 6, 10, x, 4),
          line,
        );
      }
    }

    // Handles, behind the body.
    line
      ..color = _dark
      ..strokeWidth = 5;
    canvas.drawCircle(const Offset(13, 60), 7, line);
    canvas.drawCircle(const Offset(87, 60), 7, line);

    // Lid.
    canvas.drawCircle(const Offset(50, 22), 5.5, fill..color = _dark);
    canvas.drawPath(
      Path()
        ..moveTo(21, 43)
        ..cubicTo(26, 20, 74, 20, 79, 43)
        ..close(),
      fill..color = _light,
    );

    // Body and rim.
    canvas.drawPath(
      Path()
        ..moveTo(18, 45)
        ..cubicTo(6, 72, 22, 96, 50, 96)
        ..cubicTo(78, 96, 94, 72, 82, 45)
        ..close(),
      fill..color = _clay,
    );
    canvas.drawRRect(
      RRect.fromLTRBR(14, 40, 86, 49, const Radius.circular(4.5)),
      fill..color = _dark,
    );

    // Face.
    fill.color = const Color(0x66F2B8A0);
    canvas.drawCircle(const Offset(27, 77), 5, fill);
    canvas.drawCircle(const Offset(73, 77), 5, fill);
    line
      ..color = _ink
      ..strokeWidth = 3;
    for (final x in [37.0, 63.0]) {
      if (happy) {
        canvas.drawArc(
          Rect.fromCircle(center: Offset(x, 69), radius: 6),
          math.pi,
          math.pi,
          false,
          line,
        );
      } else {
        canvas.drawCircle(Offset(x, 66), 8.5, fill..color = Colors.white);
        canvas.drawCircle(Offset(x, 66.5), 5.2, fill..color = _ink);
        canvas.drawCircle(Offset(x + 2, 64), 1.8, fill..color = Colors.white);
      }
    }
    canvas.drawArc(
      Rect.fromCenter(
        center: const Offset(50, 76),
        width: happy ? 16 : 11,
        height: happy ? 13 : 8,
      ),
      0.15,
      math.pi - 0.3,
      false,
      line,
    );
  }

  @override
  bool shouldRepaint(_PotPainter old) =>
      old.happy != happy || old.steam != steam;
}
