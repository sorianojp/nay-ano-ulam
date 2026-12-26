import 'package:drift/drift.dart';
import 'package:nay_ano_ulam/data/database.dart';

/// Saves things that only earlier versions of the app could. The app no longer
/// shows them, but it must never lose them.
extension OldData on AppDatabase {
  Future<void> addExtra(String name) =>
      into(extraGroceries).insert(ExtraGroceriesCompanion.insert(name: name));

  Future<void> setBought(String key, DateTime until) =>
      into(boughtIngredients).insert(BoughtIngredient(key: key, until: until));

  Future<void> setPesos(int id, int pesos) =>
      (update(mealLogs)..where((l) => l.id.equals(id))).write(
        MealLogsCompanion(pesos: Value(pesos)),
      );
}
