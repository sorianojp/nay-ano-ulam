// Draws the iPhone icon and opening screen from the pot of the Android icon.
//
//   flutter test tool/ios_pictures_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'plain_png.dart';

const _pot = 'android/app/src/main/res/drawable/ic_launcher_foreground.xml';
const _assets = 'ios/Runner/Assets.xcassets';

// The same as behind the Android icon.
const _background = Color(0xFFFFF1D6);
const _green = Color(0xFF2F6B3C);
const _lightGreen = Color(0xFF9BD3A2);

void main() {
  test('iPhone icon and opening screen', () async {
    // Every size that Xcode asks for. Apple refuses see-through icons.
    const icons = '$_assets/AppIcon.appiconset';
    final list = jsonDecode(
      File('$icons/Contents.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    for (final icon in (list['images'] as List).cast<Map<String, dynamic>>()) {
      final points = double.parse((icon['size'] as String).split('x').first);
      final scale = int.parse((icon['scale'] as String)[0]);
      final image = await _draw((points * scale).round(), 0.8, _background);
      await writePlainPng('$icons/${icon['filename']}', image);
    }

    for (final (name, scale) in [('', 1), ('@2x', 2), ('@3x', 3)]) {
      for (final (mode, steam) in [('', _green), ('Dark', _lightGreen)]) {
        final image = await _draw(160 * scale, 0.96, null, steam);
        final bytes = await image.toByteData(format: ImageByteFormat.png);
        File('$_assets/LaunchImage.imageset/LaunchImage$mode$name.png')
            .writeAsBytesSync(bytes!.buffer.asUint8List());
      }
    }
  });
}

/// [scale] is how much of the picture's width the pot takes up.
Future<Image> _draw(
  int size,
  double scale,
  Color? background, [
  Color steam = _green,
]) {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder);
  final side = size.toDouble();
  if (background != null) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, side, side),
      Paint()..color = background,
    );
  }
  canvas
    ..translate(side / 2, side / 2)
    ..scale(side * scale / 101)
    // The middle of the pot, with its steam.
    ..translate(-50, -45.5);

  final shapes = RegExp(r'<path\s([^>]*)/>', dotAll: true);
  for (final shape in shapes.allMatches(File(_pot).readAsStringSync())) {
    String? read(String name) =>
        RegExp('android:$name="([^"]*)"').firstMatch(shape[1]!)?[1];
    final path = _parse(read('pathData')!);
    final paint = Paint()..isAntiAlias = true;
    if (read('fillColor') case final color?) {
      paint.color = _color(color);
    } else {
      final color = _color(read('strokeColor')!);
      paint
        ..color = color == _green ? steam : color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = double.parse(read('strokeWidth')!);
    }
    canvas.drawPath(path, paint);
  }
  return recorder.endRecording().toImage(size, size);
}

Color _color(String hex) =>
    Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));

/// Reads the few commands that the Android icon uses.
Path _parse(String data) {
  final path = Path();
  for (final step in RegExp('([A-Z])([^A-Z]*)').allMatches(data)) {
    final n = [
      for (final number in RegExp(r'-?[\d.]+').allMatches(step[2]!))
        double.parse(number[0]!),
    ];
    switch (step[1]) {
      case 'M':
        path.moveTo(n[0], n[1]);
      case 'L':
        path.lineTo(n[0], n[1]);
      case 'C':
        path.cubicTo(n[0], n[1], n[2], n[3], n[4], n[5]);
      case 'A':
        for (var i = 0; i < n.length; i += 7) {
          path.arcToPoint(
            Offset(n[i + 5], n[i + 6]),
            radius: Radius.elliptical(n[i], n[i + 1]),
            largeArc: n[i + 3] == 1,
            clockwise: n[i + 4] == 1,
          );
        }
      case 'Z':
        path.close();
      default:
        throw FormatException('Unknown command', data);
    }
  }
  return path;
}
