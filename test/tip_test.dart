import 'package:flutter_test/flutter_test.dart';
import 'package:nay_ano_ulam/data/database.dart';
import 'package:nay_ano_ulam/data/dish_types.dart';
import 'package:nay_ano_ulam/today/tip.dart';

import 'report_test.dart' show ate, adobo, bangus, bulalo, dish, tinola;

void main() {
  final today = DateTime.utc(2026, 12, 26);

  Tip tip(
    List<LoggedDish> logs, {
    Dish? plan,
    bool hasVote = false,
    Meal meal = Meal.hapunan,
  }) => tipFor(
    meal: meal,
    isPlannedAtHome: true,
    plan: plan,
    hasVote: hasVote,
    logs: logs,
    today: today,
  );

  test('follows the meal from choosing to eating', () {
    expect(tip([]).title, 'Ano ang ulam ngayon?');
    expect(tip([], hasVote: true).title, 'Bumoboto pa ang pamilya');
    expect(
      tip([], hasVote: true, plan: adobo).title,
      'May ulam na para sa hapunan',
    );
    final cooked = tip([ate(adobo, '2026-12-26')], plan: adobo);
    expect((cooked.title, cooked.happy), ('Luto na ang hapunan!', true));
    // Dinner being ready says nothing about lunch.
    expect(
      tip([ate(adobo, '2026-12-26')], meal: Meal.tanghalian).happy,
      isFalse,
    );
  });

  test('points out the same main ingredient three times in 7 days', () {
    final logs = [
      ate(adobo, '2026-12-20'),
      ate(tinola, '2026-12-22'),
      ate(adobo, '2026-12-24'),
    ];
    expect(tip(logs).body, 'Manok: 3 beses na nitong 7 araw. Iba naman?');
    // December 19 is 7 days ago, so it no longer counts. Leftovers never do.
    expect(
      tip([
        ate(adobo, '2026-12-19'),
        ate(adobo, '2026-12-23', leftover: true),
        ...logs.skip(1),
      ]).body,
      isNot(contains('beses')),
    );
  });

  test('points out a week without a vegetable dish', () {
    final logs = [
      ate(adobo, '2026-12-21'),
      ate(bangus, '2026-12-22'),
      ate(bulalo, '2026-12-23'),
      ate(dish(8, 'Menudo', MainIngredient.baboy), '2026-12-24'),
    ];
    expect(tip(logs).body, contains('Wala pang ulam na gulay'));
    // Too few dishes to say anything.
    expect(tip(logs.take(3).toList()).body, isNot(contains('gulay')));
  });
}
