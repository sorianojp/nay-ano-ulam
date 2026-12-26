import 'package:flutter_test/flutter_test.dart';
import 'package:nay_ano_ulam/data/database.dart';
import 'package:nay_ano_ulam/data/dish_types.dart';
import 'package:nay_ano_ulam/report/report.dart';
import 'package:nay_ano_ulam/today/tip.dart';

Dish dish(int id, String name, MainIngredient main, {bool hidden = false}) =>
    Dish(
      id: id,
      name: name,
      nameKey: name.toLowerCase(),
      meals: {Meal.hapunan},
      mainIngredient: main,
      style: CookingStyle.iba,
      favorite: false,
      hidden: hidden,
      ingredients: const [],
    );

final adobo = dish(1, 'Adobo', MainIngredient.manok);
final tinola = dish(2, 'Tinola', MainIngredient.manok);
final bulalo = dish(3, 'Bulalo', MainIngredient.baka);
final pinakbet = dish(4, 'Pinakbet', MainIngredient.gulay);
final bangus = dish(5, 'Bangus', MainIngredient.isda);

var _id = 0;
LoggedDish ate(Dish dish, String day, {bool leftover = false}) => (
  log: MealLog(
    id: _id++,
    dish: dish.id,
    day: DateTime.parse('${day}T00:00:00Z'),
    meal: Meal.hapunan,
    leftover: leftover,
  ),
  dish: dish,
);

void main() {
  /// A hand-made 30 days: December 1 to 30, 2026. Counted by hand:
  /// Adobo 5, Tinola 3, Pinakbet 3, Bangus 2, Bulalo 1 = 14 cooked.
  /// Manok 8, gulay 3, isda 2, baka 1.
  final december = [
    ate(adobo, '2026-12-01'),
    ate(adobo, '2026-12-02', leftover: true),
    ate(tinola, '2026-12-03'),
    ate(pinakbet, '2026-12-05'),
    ate(bangus, '2026-12-07'),
    ate(adobo, '2026-12-09'),
    ate(tinola, '2026-12-11'),
    ate(pinakbet, '2026-12-12'),
    ate(bulalo, '2026-12-14'),
    ate(bulalo, '2026-12-15', leftover: true),
    ate(adobo, '2026-12-17'),
    ate(tinola, '2026-12-20'),
    ate(bangus, '2026-12-22'),
    ate(adobo, '2026-12-25'),
    ate(pinakbet, '2026-12-28'),
    ate(adobo, '2026-12-30'),
  ];
  // The months on both sides, to check the edges.
  final november = ate(bulalo, '2026-11-30');
  final january = ate(bangus, '2027-01-01');
  final all = [november, ...december, january];

  Map<String, int> dishes(CookingReport r) => {
    for (final d in r.dishes) d.dish.name: d.times,
  };

  void expectDecember(CookingReport report) {
    expect(report.timesCooked, 14);
    expect(dishes(report), {
      'Adobo': 5,
      'Pinakbet': 3,
      'Tinola': 3,
      'Bangus': 2,
      'Bulalo': 1,
    });
    expect(report.dishes.map((d) => d.dish.name), [
      'Adobo', 'Pinakbet', 'Tinola', 'Bangus', 'Bulalo', //
    ]);
    expect(report.ingredients, [
      (ingredient: MainIngredient.manok, times: 8),
      (ingredient: MainIngredient.gulay, times: 3),
      (ingredient: MainIngredient.isda, times: 2),
      (ingredient: MainIngredient.baka, times: 1),
    ]);
  }

  test('this month matches the 30 days counted by hand', () {
    expectDecember(
      buildReport([november, ...december], month: DateTime.utc(2026, 12)),
    );
  });

  test('months do not mix when the year changes', () {
    expectDecember(buildReport(all, month: DateTime.utc(2026, 12)));
    final now = buildReport(all, month: DateTime.utc(2027, 1));
    expect(dishes(now), {'Bangus': 1});
    expect(monthsOfCooking(all, DateTime.utc(2027, 1, 1)), 2);
    // A leftover is not cooking, so it does not add a month.
    expect(
      monthsOfCooking([
        ate(adobo, '2026-05-01', leftover: true),
      ], DateTime.utc(2027, 1, 1)),
      0,
    );
  });

  test('the pot names one or two favorites of a month', () {
    Tip tip(List<LoggedDish> logs) =>
        monthTip(buildReport(logs, month: DateTime.utc(2026, 12)));
    expect(tip(december).title, '14 beses kayong nagluto!');
    expect(tip(december).body, 'Pinakamadalas: Adobo, 5 beses.');
    final two = [
      for (final day in ['2026-12-01', '2026-12-09']) ...[
        ate(tinola, day),
        ate(adobo, day),
      ],
    ];
    expect(tip(two).body, 'Pinakamadalas: Adobo at Tinola, tig-2 beses.');
    expect(
      tip([
        ate(adobo, '2026-12-01'),
        ate(tinola, '2026-12-02'),
        ate(bulalo, '2026-12-03'),
      ]).body,
      'Iba-iba ang ulam ninyo.',
    );
  });

  test('the same month of another year is not this month', () {
    final report = buildReport([
      ate(adobo, '2025-12-10'),
    ], month: DateTime.utc(2026, 12));
    expect(report.timesCooked, 0);
    expect(report.dishes, isEmpty);
  });

  test('lists dishes not cooked in the last 14 days', () {
    // Counted by hand from December 30.
    final late = dishesNotCookedLately([
      november,
      ...december,
      ate(dish(6, 'Sisig', MainIngredient.baboy), '2026-12-15'),
      ate(dish(7, 'Menudo', MainIngredient.baboy), '2026-12-16'),
      ate(
        dish(8, 'Kare-kare', MainIngredient.baka, hidden: true),
        '2026-10-01',
      ),
    ], DateTime.utc(2026, 12, 30));
    expect(
      {for (final item in late) item.dish.name: item.days},
      {'Bulalo': 16, 'Sisig': 15},
    );
    expect(late.first.dish.name, 'Bulalo');
  });

  test('puts the dishes of a month on their days', () {
    final days = dishesByDay([
      ate(adobo, '2026-12-05'),
      ate(tinola, '2026-12-05'),
      ate(bangus, '2026-12-06', leftover: true),
      ate(bulalo, '2026-11-30'),
      ate(bulalo, '2025-12-05'),
    ], DateTime.utc(2026, 12));
    expect(days, {
      DateTime.utc(2026, 12, 5): [adobo, tinola],
    });
  });
}
