// Makes the App Store screenshots from the real app with example dishes.
//
//   flutter test tool/ios_screenshots_test.dart
//
// They have no alarm, because an iPhone cannot ring one on the whole screen.
import 'dart:async';
import 'dart:ui' as ui;

import 'package:drift/drift.dart'
    show DatabaseConnection, Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nay_ano_ulam/data/database.dart';
import 'package:nay_ano_ulam/data/dish_types.dart';
import 'package:nay_ano_ulam/main.dart';
import 'package:nay_ano_ulam/theme.dart';
import 'package:nay_ano_ulam/vote/vote_screen.dart';

import 'plain_png.dart';

// The App Store asks for large and medium iPhones. All parts are drawn for the
// large size, then made smaller for the medium one.
const _size = Size(1290, 2796);
const _sizes = {'ios': _size, 'ios-medium': Size(1206, 2622)};
const _screen = Rect.fromLTWH(126, 540, 1038, 2136);
const _scale = 1038 / 393;

void main() {
  final iPhone = TargetPlatformVariant.only(TargetPlatform.iOS);

  testWidgets('App Store screenshots', (tester) async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final font = FontLoader(appFont);
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      font.addFont(rootBundle.load('fonts/GoogleSans-$weight.ttf'));
    }
    await font.load();
    tester.view.physicalSize = _screen.size;
    tester.view.devicePixelRatio = _scale;
    addTearDown(tester.view.reset);

    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    addTearDown(db.close);
    await db.saveSettings(const SettingsCompanion(welcomed: Value(true)));
    final ids = {for (final dish in await db.getDishes()) dish.name: dish.id};
    final today = DateTime.utc(2026, 12, 26);
    Future<void> cook(int day, Meal meal, String dish) =>
        db.addLog(DateTime.utc(2026, 12, day), meal, ids[dish]!);
    for (final (day, dish) in [
      (9, 'Sinigang na baboy'),
      (11, 'Adobong manok'),
      (13, 'Kare-kare'),
      (15, 'Tinolang manok'),
      (17, 'Adobong manok'),
      (18, 'Pritong tilapia'),
      (20, 'Bulalo'),
      (21, 'Tinolang manok'),
      (22, 'Kare-kare'),
      (23, 'Adobong manok'),
      (24, 'Pinakbet'),
      (25, 'Afritadang manok'),
    ]) {
      await cook(day, Meal.hapunan, dish);
    }
    await cook(26, Meal.almusal, 'Tapsilog');
    await cook(26, Meal.tanghalian, 'Afritadang manok');
    for (final (days, dish) in [
      (0, 'Bulalo'),
      (1, 'Kare-kare'),
      (2, 'Pritong tilapia'),
      (3, 'Pinakbet'),
      (4, 'Sinigang na baboy'),
    ]) {
      await db.setPlan(
        today.add(Duration(days: days)),
        Meal.hapunan,
        ids[dish]!,
      );
    }

    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    Future<void> shot(String name, String title, String subtitle) async {
      final view = tester.binding.renderViews.first;
      // ignore: invalid_use_of_protected_member
      final layer = view.layer! as OffsetLayer;
      await tester.runAsync(() async {
        final app = await layer.toImage(Offset.zero & _screen.size);
        for (final MapEntry(key: folder, value: size) in _sizes.entries) {
          await writePlainPng(
            'store/screenshots/$folder/$name.png',
            await _frame(app, title, subtitle, size),
          );
        }
      });
    }

    await tester.pumpWidget(
      NayAnoUlamApp(database: db, now: () => DateTime(2026, 12, 26, 16)),
    );
    await tester.pumpAndSettle();
    await shot('1_today', 'Ano ang ulam ngayon?', 'Isang tingin, alam na');

    await tap(find.text('Plano'));
    await shot('3_week', 'Planado ang linggo', 'Mula almusal hanggang hapunan');
    await tap(find.text('Report'));
    await shot('5_report', 'Tandaan ang niluto', 'Para hindi paulit-ulit');
    await tap(find.text('Ngayon'));

    await tap(find.text('Palitan'));
    await shot('2_ideas', 'Walang maisip?', 'May 3 ideya sa bawat kainan');

    await db.startVote(today, Meal.hapunan, [
      ids['Bulalo']!,
      ids['Kare-kare']!,
      ids['Pinakbet']!,
    ]);
    for (final (dish, count) in [('Bulalo', 3), ('Pinakbet', 1)]) {
      for (var i = 0; i < count; i++) {
        final votes = await db.select(db.votes).get();
        await db.changeVote(votes.singleWhere((v) => v.dish == ids[dish]), 1);
      }
    }
    unawaited(
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .push(
            MaterialPageRoute<void>(
              builder: (_) => VoteScreen(
                database: db,
                day: today,
                today: today,
                meal: Meal.hapunan,
              ),
            ),
          ),
    );
    await tester.pumpAndSettle();
    await shot('4_vote', 'Magbotohan', 'Itanong sa group chat ng pamilya');
    await tester.pumpWidget(const SizedBox());
  }, variant: iPhone);
}

/// Puts the app in a plain phone, below a title. The same look as the pictures
/// in `promo`.
Future<ui.Image> _frame(
  ui.Image app,
  String title,
  String subtitle,
  Size size,
) {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)
    ..drawRect(Offset.zero & size, Paint()..color = leafGreen)
    ..scale(size.width / _size.width);

  void text(String words, double top, double size, FontWeight weight) {
    TextPainter(
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
        text: TextSpan(
          text: words,
          style: TextStyle(
            fontFamily: appFont,
            fontSize: size,
            fontWeight: weight,
            color: Colors.white,
          ),
        ),
      )
      ..layout(minWidth: _size.width, maxWidth: _size.width)
      ..paint(canvas, Offset(0, top));
  }

  text(title, 170, 108, FontWeight.w700);
  text(subtitle, 338, 58, FontWeight.w400);

  final inside = RRect.fromRectAndRadius(_screen, const Radius.circular(90));
  canvas
    ..drawRRect(inside.inflate(18), Paint()..color = const Color(0xFF1B3D22))
    ..clipRRect(inside)
    ..drawImage(
      app,
      _screen.topLeft,
      Paint()..filterQuality = FilterQuality.medium,
    );
  return recorder.endRecording().toImage(
    size.width.round(),
    size.height.round(),
  );
}
