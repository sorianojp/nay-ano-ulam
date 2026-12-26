import 'package:material_ui/material_ui.dart';

/// The app's own icons: thin round lines on a grid of 24 by 24.
///
/// Each drawing is written like an SVG path, with capital letters only (M, L,
/// H, V, C, Q, A, Z), plus two of our own: `O x y r` is a circle and `D x y r`
/// is a filled dot.
enum Glyph {
  // The bottom bar
  cutlery(
    'M7 3 V21 M4 3 V7.5 A3 3 0 0 0 10 7.5 V3 '
    'M17 12 A2.6 4.5 0 0 1 17 3 A2.6 4.5 0 0 1 17 12 V21',
  ),
  calendar(
    'M6.5 5 H17.5 A2.5 2.5 0 0 1 20 7.5 V17.5 A2.5 2.5 0 0 1 17.5 20 H6.5 '
    'A2.5 2.5 0 0 1 4 17.5 V7.5 A2.5 2.5 0 0 1 6.5 5 Z '
    'M4 10 H20 M8.5 3 V6.5 M15.5 3 V6.5',
  ),
  bowl('M3 11 H21 A9 9 0 0 1 3 11 Z M6.5 11 A5.5 5.5 0 0 1 17.5 11'),
  bars('M5 20 V13 M12 20 V4 M19 20 V9'),

  // Actions
  plus('M12 5 V19 M5 12 H19'),
  minus('M5 12 H19'),
  close('M6 6 L18 18 M18 6 L6 18'),
  check('M5 12.5 L10 17.5 L19 7'),
  back('M20 12 H4 M10.5 5.5 L4 12 L10.5 18.5'),
  chevronRight('M9 5.5 L15.5 12 L9 18.5'),
  chevronDown('M5.5 9 L12 15.5 L18.5 9'),
  more('D12 5.5 1.3 D12 12 1.3 D12 18.5 1.3'),
  search('O10.5 10.5 6.5 M15.5 15.5 L20 20'),
  heart(
    'M12 20 C5.5 15.8 3.5 12 3.5 9 A4.4 4.4 0 0 1 12 7.3 '
    'A4.4 4.4 0 0 1 20.5 9 C20.5 12 18.5 15.8 12 20 Z',
  ),
  share('M12 15 V3.5 M7.5 8 L12 3.5 L16.5 8 M5 12.5 V20 H19 V12.5'),
  refresh('M19.5 12 A7.5 7.5 0 1 1 17 6.4 M17.4 2.8 V6.8 H13.4'),
  history('M4.5 12 A7.5 7.5 0 1 0 7 6.4 M6.6 2.8 V6.8 H10.6 M12 8 V12 L15 14'),
  clock('O12 12 8.5 M12 7 V12 L15.5 14'),
  gear(
    'M9.7 6 L9.9 3.3 L14.1 3.3 L14.3 6 L16.1 7.1 L18.5 5.8 L20.6 9.5 '
    'L18.3 11 L18.3 13 L20.6 14.5 L18.5 18.2 L16.1 16.9 L14.3 18 L14.1 '
    '20.7 L9.9 20.7 L9.7 18 L7.9 16.9 L5.5 18.2 L3.4 14.5 L5.7 13 L5.7 '
    '11 L3.4 9.5 L5.5 5.8 L7.9 7.1 Z O12 12 2.6',
  ),
  lock(
    'M7 10.5 H17 A2 2 0 0 1 19 12.5 V18.5 A2 2 0 0 1 17 20.5 H7 '
    'A2 2 0 0 1 5 18.5 V12.5 A2 2 0 0 1 7 10.5 Z '
    'M8 10.5 V7.5 A4 4 0 0 1 16 7.5 V10.5 M12 14.5 V16.5',
  ),
  save('M12 3.5 V15 M7.5 10.5 L12 15 L16.5 10.5 M4.5 16 V20 H19.5 V16'),
  folder(
    'M3.5 18 V6 A1.5 1.5 0 0 1 5 4.5 H9.5 L12 7.5 H19 A1.5 1.5 0 0 1 20.5 9 '
    'V18 A1.5 1.5 0 0 1 19 19.5 H5 A1.5 1.5 0 0 1 3.5 18 Z',
  ),
  listed('M4 6 H18 M4 12 H14 M4 18 H9 M13.5 17.5 L16 20 L20.5 14.5'),
  ballot('M4 13 H20 V20 H4 Z M8 13 V4 H16 V13 M10.3 8.3 L11.6 9.6 L14 6.9'),
  equal('M5 9 H19 M5 15 H19'),

  // Meals
  cup(
    'M4 9 H16 V15 A4 4 0 0 1 12 19 H8 A4 4 0 0 1 4 15 Z '
    'M16 10.5 H17.5 A2.5 2.5 0 0 1 17.5 15.5 H16 M8 3.5 V6 M12 3.5 V6',
  ),
  sun(
    'O12 12 4 M12 2.5 V4.5 M12 19.5 V21.5 M2.5 12 H4.5 M19.5 12 H21.5 '
    'M5.3 5.3 L6.7 6.7 M17.3 17.3 L18.7 18.7 M5.3 18.7 L6.7 17.3 '
    'M17.3 6.7 L18.7 5.3',
  ),
  cookie(
    'M12 3.5 A8.5 8.5 0 1 0 20.5 12 A4 4 0 0 1 16 8 A4 4 0 0 1 12 3.5 Z '
    'D9 10 0.9 D9.5 15.3 0.9 D14.8 14.5 0.9',
  ),
  globe(
    'O12 12 8.5 M3.5 12 H20.5 '
    'M12 3.5 C7.5 8 7.5 16 12 20.5 C16.5 16 16.5 8 12 3.5 Z',
  ),
  moon('M20 14.5 A8.5 8.5 0 1 1 9.5 4 A7.5 7.5 0 0 0 20 14.5 Z'),

  // Ways of cooking
  soup(
    'M3 12 H21 A9 9 0 0 1 3 12 Z M9 9 Q7.3 7.5 9 6 Q10.7 4.5 9 3 '
    'M15 9 Q13.3 7.5 15 6 Q16.7 4.5 15 3',
  ),
  sauce(
    'M12 2.5 C14 5.5 15.3 7 15.3 9 A3.3 3.3 0 0 1 8.7 9 C8.7 7 10 5.5 12 2.5 '
    'Z M3 15.5 H21 C20 18.8 17.5 20.5 14.5 20.5 H9.5 C6.5 20.5 4 18.8 3 15.5 Z',
  ),
  wok(
    'M2.5 12.5 H17 A7.25 7.25 0 0 1 2.5 12.5 Z M16.8 13.8 L21.8 11 '
    'D6 8.5 1.1 D9.8 5 1.1 D13.6 8.5 1.1',
  ),
  fryingPan(
    'M2.5 14 H16 L14.8 18.5 H3.7 Z M16 14 H22 M5.8 10.5 V8 M9.3 10.5 V5.5 '
    'M12.8 10.5 V8',
  ),
  skewer(
    'M3 21 L6.9 17.1 O8.8 15.2 2.7 O12.7 11.3 2.7 O16.6 7.4 2.7 '
    'M18.5 5.5 L21 3',
  ),
  coconut(
    'M3.5 9.5 A8.5 4 0 0 1 20.5 9.5 A8.5 4 0 0 1 3.5 9.5 Z '
    'M3.5 9.5 C3.5 15.5 7 20 12 20 C17 20 20.5 15.5 20.5 9.5 '
    'M7 9.6 A5 1.7 0 0 1 17 9.6 A5 1.7 0 0 1 7 9.6 Z',
  ),
  dots('D6 12 1.5 D12 12 1.5 D18 12 1.5'),

  // Main ingredients
  pig(
    'O12 13 7.5 M5.8 8.8 L5 4.5 L9.3 6 M18.2 8.8 L19 4.5 L14.7 6 '
    'M10.3 13.2 H13.7 A2 2 0 0 1 13.7 17.2 H10.3 A2 2 0 0 1 10.3 13.2 Z '
    'D9 10.6 0.8 D15 10.6 0.8 D10.8 15.2 0.6 D13.2 15.2 0.6',
  ),
  drumstick(
    'M8.7 13.9 C6.5 8.5 10.5 3.5 15 3.5 A5.5 5.5 0 0 1 20.5 9 '
    'C20.5 13.5 15.5 17.5 10.1 15.3 M8.7 13.9 L6.5 16.1 '
    'A1.9 1.9 0 1 0 5 19 A1.9 1.9 0 1 0 7.9 17.5 L10.1 15.3',
  ),
  cow(
    'M9 14 H15 A3 3 0 0 1 15 20 H9 A3 3 0 0 1 9 14 Z '
    'M8 14.2 L7 8 Q12 5.5 17 8 L16 14.2 '
    'M7 8 C4.5 8 3.5 6 4 3.5 M17 8 C19.5 8 20.5 6 20 3.5 '
    'D10 10.8 0.8 D14 10.8 0.8 D10 17 0.6 D14 17 0.6',
  ),
  fish(
    'M3 12 C6.5 6 13.5 6 17 12 C13.5 18 6.5 18 3 12 Z '
    'M17 12 L21 7.5 V16.5 Z D7.3 11 0.9',
  ),
  shrimp(
    'M20 8 C16 3.5 6 3.5 4.5 11 C3.5 17 8 20.5 13 19 C9.5 17.5 8.5 14.5 10 12 '
    'C11.5 9.5 16 10.5 20 8 Z M13 19 L17 17 M13 19 L16.5 21.3 '
    'M20 8 C21.3 6.3 21.3 4.6 20.3 3 M10 5.4 L11.4 10.5 M5 9.6 L9.4 13 '
    'D15.3 7.7 0.8',
  ),
  carrot(
    'M9 8.5 A4.6 4.6 0 0 1 15.5 15 C13 18 8 20 4 20 C4 16 6 11 9 8.5 Z '
    'M14.8 9.2 L19 5 M14.8 9.2 V4 M14.8 9.2 H20 M8.6 12.4 L10.6 14.4',
  ),
  egg(
    'M12 3.5 C15.5 3.5 18.5 9 18.5 13.5 A6.5 6.5 0 0 1 5.5 13.5 '
    'C5.5 9 8.5 3.5 12 3.5 Z M8.8 13.5 A3.2 3.2 0 0 0 12 16.7',
  ),
  sprout(
    'M12 20.5 V11 C12 7 9 5 4.5 5 C4.5 9 7.5 11 12 11 '
    'M12 14 C12 10.5 14.5 8.5 19.5 8.5 C19.5 12 17 14 12 14',
  ),
  noodles(
    'M3 12 H21 A9 9 0 0 1 3 12 Z M7.5 12 V5.4 M11 12 V4.9 M14.5 12 V4.4 '
    'M4.5 5.8 L20 3.5',
  ),
  bread(
    'M7.5 5 H16.5 A3.6 3.6 0 0 1 18.5 11.6 V17.5 A2 2 0 0 1 16.5 19.5 H7.5 '
    'A2 2 0 0 1 5.5 17.5 V11.6 A3.6 3.6 0 0 1 7.5 5 Z',
  ),
  flan(
    'M8 7 H16 L18.5 16 H5.5 Z M3 19.5 H21 '
    'M6.9 11 Q8.6 13.2 10.3 11.5 Q12 9.8 13.7 11.5 Q15.4 13.2 17.1 11',
  ),
  pot(
    'M5 11 H19 V17 A3 3 0 0 1 16 20 H8 A3 3 0 0 1 5 17 Z '
    'M2.5 13.5 H5 M19 13.5 H21.5 M5 11 A7 4.5 0 0 1 19 11 M12 6.5 V4.5',
  );

  const Glyph(this._drawing);

  final String _drawing;
}

/// Shows a [Glyph] in the size and color an [Icon] would have here.
class LineIcon extends StatelessWidget {
  const LineIcon(
    this.glyph, {
    super.key,
    this.size,
    this.color,
    this.filled = false,
    this.semanticLabel,
  });

  final Glyph glyph;
  final double? size;
  final Color? color;

  /// For something that is on, such as a favorite.
  final bool filled;

  /// Only needed when no words beside the icon say the same.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final size = this.size ?? theme.size ?? 24;
    final color = this.color ?? theme.color ?? Colors.black;
    return Semantics(
      label: semanticLabel,
      // Keeps its size where the space is larger, such as in a search field.
      child: SizedBox.square(
        dimension: size,
        child: Center(
          child: CustomPaint(
            size: Size.square(size),
            painter: _LinePainter(
              glyph,
              color.withValues(alpha: color.a * (theme.opacity ?? 1)),
              filled,
            ),
          ),
        ),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.glyph, this.color, this.filled);

  final Glyph glyph;
  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final (lines, dots) = _drawn[glyph] ??= _read(glyph._drawing);
    final scale = size.width / 24;
    final fill = Paint()..color = color;
    canvas
      ..save()
      ..scale(scale)
      ..drawPath(dots, fill)
      ..drawPath(
        lines,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          // Not too faint when small, and still thin when large.
          ..strokeWidth = (size.width / 15).clamp(1.5, 2.5) / scale
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    if (filled) canvas.drawPath(lines, fill);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.glyph != glyph || old.color != color || old.filled != filled;
}

final _drawn = <Glyph, (Path, Path)>{};
final _parts = RegExp(r'[A-Z]|-?[0-9.]+');

(Path, Path) _read(String drawing) {
  final parts = _parts.allMatches(drawing).map((m) => m[0]!).iterator;
  final lines = Path();
  final dots = Path();
  var (x, y) = (0.0, 0.0);
  double next() {
    parts.moveNext();
    return double.parse(parts.current);
  }

  void to(double newX, double newY) => (x, y) = (newX, newY);

  while (parts.moveNext()) {
    switch (parts.current) {
      case 'M':
        to(next(), next());
        lines.moveTo(x, y);
      case 'L':
        to(next(), next());
        lines.lineTo(x, y);
      case 'H':
        to(next(), y);
        lines.lineTo(x, y);
      case 'V':
        to(x, next());
        lines.lineTo(x, y);
      case 'C':
        final (x1, y1, x2, y2) = (next(), next(), next(), next());
        to(next(), next());
        lines.cubicTo(x1, y1, x2, y2, x, y);
      case 'Q':
        final (x1, y1) = (next(), next());
        to(next(), next());
        lines.quadraticBezierTo(x1, y1, x, y);
      case 'A':
        final radius = Radius.elliptical(next(), next());
        final (rotation, large, clockwise) = (next(), next(), next());
        to(next(), next());
        lines.arcToPoint(
          Offset(x, y),
          radius: radius,
          rotation: rotation,
          largeArc: large == 1,
          clockwise: clockwise == 1,
        );
      case 'O':
        final center = Offset(next(), next());
        lines.addOval(Rect.fromCircle(center: center, radius: next()));
      case 'D':
        final center = Offset(next(), next());
        dots.addOval(Rect.fromCircle(center: center, radius: next()));
      case 'Z':
        lines.close();
      case final other:
        throw FormatException('Unknown part of an icon', other);
    }
  }
  return (lines, dots);
}
