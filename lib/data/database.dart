import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'day.dart';
import 'dish_types.dart';
import 'ingredients.dart';
import 'starter_dishes.dart';

part 'database.g.dart';

const defaultDaysBeforeRepeat = 7;

/// Saves a set of meals as text, such as "tanghalian,hapunan".
class MealsConverter extends TypeConverter<Set<Meal>, String> {
  const MealsConverter();

  @override
  Set<Meal> fromSql(String fromDb) {
    final names = fromDb.split(',');
    return Meal.values.where((meal) => names.contains(meal.name)).toSet();
  }

  @override
  String toSql(Set<Meal> value) =>
      Meal.values.where(value.contains).map((meal) => meal.name).join(',');
}

/// Saves when each meal is eaten, in minutes after midnight, such as
/// "420,720,900,1080".
class MealTimesConverter extends TypeConverter<Map<Meal, int>, String> {
  const MealTimesConverter();

  @override
  Map<Meal, int> fromSql(String fromDb) {
    final times = [for (final text in fromDb.split(',')) int.parse(text)];
    return {for (final meal in Meal.values) meal: times[meal.index]};
  }

  @override
  String toSql(Map<Meal, int> value) =>
      [for (final meal in Meal.values) value[meal]].join(',');
}

/// Saves a list as text with one item on each line.
class LinesConverter extends TypeConverter<List<String>, String> {
  const LinesConverter();

  @override
  List<String> fromSql(String fromDb) =>
      fromDb.isEmpty ? const [] : fromDb.split('\n');

  @override
  String toSql(List<String> value) => value.join('\n');
}

@DataClassName('Dish')
class Dishes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: maxDishName)();

  /// Lowercase name with single spaces. Stops the same dish being added twice.
  TextColumn get nameKey => text().unique()();
  TextColumn get meals => text().map(const MealsConverter())();
  TextColumn get mainIngredient => textEnum<MainIngredient>()();
  TextColumn get style => textEnum<CookingStyle>()();
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();
  BoolColumn get hidden => boolean().withDefault(const Constant(false))();

  // The app no longer shows this, [MealLogs.pesos], [BoughtIngredients] and
  // [ExtraGroceries]. They stay so nothing the family saved gets lost, and
  // older backups still open.
  /// What to buy for this dish.
  TextColumn get ingredients =>
      text().map(const LinesConverter()).withDefault(const Constant(''))();

  /// Set only for dishes that came with the app.
  TextColumn get starterKey => text().nullable().unique()();
}

/// A dish the family ate. Leftovers are kept too, but they do not count as
/// cooked again.
class MealLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get dish => integer().references(Dishes, #id)();
  TextColumn get day => text().map(const DayConverter())();
  TextColumn get meal => textEnum<Meal>()();
  BoolColumn get leftover => boolean().withDefault(const Constant(false))();

  /// Amount spent in whole pesos. Null when the family did not enter one.
  IntColumn get pesos => integer().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {day, meal, dish},
  ];
}

/// The dish picked for a meal, before it is cooked.
class MealPlans extends Table {
  TextColumn get day => text().map(const DayConverter())();
  TextColumn get meal => textEnum<Meal>()();
  IntColumn get dish => integer().references(Dishes, #id)();

  @override
  Set<Column> get primaryKey => {day, meal};
}

/// Ingredients the family already bought, and the last day that covers. An
/// ingredient comes back to the list when a later day needs it.
class BoughtIngredients extends Table {
  /// The ingredient in small letters.
  TextColumn get key => text()();
  TextColumn get until => text().map(const DayConverter())();

  @override
  Set<Column> get primaryKey => {key};
}

/// Things to buy that the family typed in.
class ExtraGroceries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  BoolColumn get bought => boolean().withDefault(const Constant(false))();
}

/// The family's replies to "which of these three?". Each row is one choice.
class Votes extends Table {
  TextColumn get day => text().map(const DayConverter())();
  TextColumn get meal => textEnum<Meal>()();

  /// The number the family replies with, starting from 1.
  IntColumn get number => integer()();
  IntColumn get dish => integer().references(Dishes, #id)();
  IntColumn get count => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {day, meal, number};
}

/// Always has exactly one row.
@DataClassName('FamilySettings')
class Settings extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();

  /// Meals the family plans at home.
  TextColumn get meals => text()
      .map(const MealsConverter())
      .withDefault(const Constant('almusal,tanghalian,merienda,hapunan'))();
  IntColumn get daysBeforeRepeat => integer().withDefault(const Constant(7))();

  /// False until the first-open screens are done.
  BoolColumn get welcomed => boolean().withDefault(const Constant(false))();

  /// Not used anymore. Until version 6 this was the time of one reminder about
  /// the next meal.
  IntColumn get chooseReminder => integer().nullable()();

  /// Time of the daily reminder to list what was cooked, in minutes after
  /// midnight. Empty means the reminder is off.
  IntColumn get listReminder => integer().nullable()();

  /// When each meal is eaten. A later meal is never before an earlier one.
  TextColumn get mealTimes => text()
      .map(const MealTimesConverter())
      .withDefault(const Constant('420,720,900,1080'))();

  /// How many minutes before a meal the family is reminded. Empty means these
  /// reminders are off.
  IntColumn get remindBefore => integer().nullable()();

  /// Meals with a reminder. The ones the family does not plan are skipped.
  TextColumn get mealReminders => text()
      .map(const MealsConverter())
      .withDefault(const Constant('almusal,tanghalian,merienda,hapunan'))();

  /// Empty means the app is dark when the phone is.
  BoolColumn get darkMode => boolean().nullable()();
  BoolColumn get english => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// One choice in a family vote, together with its dish.
typedef VoteChoice = ({Vote vote, Dish dish});

/// A dish picked for a meal, together with the dish.
typedef PlannedDish = ({MealPlan plan, Dish dish});

/// A saved meal together with its dish.
typedef LoggedDish = ({MealLog log, Dish dish});

const maxDishName = 60;

/// Two hours leave time to go to the market and cook.
const defaultRemindBefore = 2 * 60;

String cleanDishName(String name) =>
    name.trim().replaceAll(RegExp(r'\s+'), ' ');

String dishNameKey(String name) => cleanDishName(name).toLowerCase();

/// Thrown when a dish with the same name is already saved.
class DuplicateDishException implements Exception {
  const DuplicateDishException(this.existing);
  final Dish existing;
}

@DriftDatabase(
  tables: [
    Dishes,
    MealLogs,
    MealPlans,
    BoughtIngredients,
    ExtraGroceries,
    Votes,
    Settings,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'nay_ano_ulam'));

  @override
  int get schemaVersion => 8;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await into(settings).insert(const SettingsCompanion());
      await batch((b) {
        b.insertAll(dishes, [
          for (final dish in starterDishes)
            DishesCompanion.insert(
              name: dish.name,
              nameKey: dishNameKey(dish.name),
              meals: dish.meals,
              mainIngredient: dish.mainIngredient,
              style: dish.style,
              ingredients: Value(starterIngredients[dish.key]!),
              starterKey: Value(dish.key),
            ),
        ]);
      });
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(mealLogs);
        await m.createTable(mealPlans);
      } else if (from < 3) {
        // Version 1 gets this column from createTable above.
        await m.addColumn(mealLogs, mealLogs.pesos);
      }
      if (from < 4) {
        await m.addColumn(dishes, dishes.ingredients);
        await m.createTable(boughtIngredients);
        await m.createTable(extraGroceries);
        for (final MapEntry(:key, :value) in starterIngredients.entries) {
          await (update(dishes)..where((d) => d.starterKey.equals(key))).write(
            DishesCompanion(ingredients: Value(value)),
          );
        }
      }
      if (from < 5) {
        await m.createTable(votes);
        await m.createTable(settings);
        // Families already using the app do not need the first-open screens.
        await into(settings)
            .insert(const SettingsCompanion(welcomed: Value(true)));
      } else if (from < 6) {
        // Older versions get these columns from createTable above.
        await m.addColumn(settings, settings.chooseReminder);
        await m.addColumn(settings, settings.listReminder);
      }
      if (from >= 5 && from < 7) {
        await m.addColumn(settings, settings.mealTimes);
        await m.addColumn(settings, settings.remindBefore);
        await m.addColumn(settings, settings.mealReminders);
        await _replaceOldReminder();
      }
      if (from >= 5 && from < 8) {
        await m.addColumn(settings, settings.darkMode);
        await m.addColumn(settings, settings.english);
      }
    },
    beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'),
  );

  /// A family that had the one reminder about the next meal now gets one before
  /// each meal.
  Future<void> _replaceOldReminder() => customStatement(
    'UPDATE settings SET remind_before = $defaultRemindBefore, '
    'choose_reminder = NULL WHERE choose_reminder IS NOT NULL',
  );

  /// Every dish, hidden ones too, in A to Z order.
  Stream<List<Dish>> watchDishes() => (select(
    dishes,
  )..orderBy([(d) => OrderingTerm(expression: d.nameKey)])).watch();

  /// Adds a dish, or updates it when [id] is given.
  Future<void> saveDish({
    int? id,
    required String name,
    required Set<Meal> meals,
    required MainIngredient mainIngredient,
    required CookingStyle style,
    required bool favorite,
  }) {
    return transaction(() async {
      final key = dishNameKey(name);
      final same = await (select(
        dishes,
      )..where((d) => d.nameKey.equals(key))).getSingleOrNull();
      if (same != null && same.id != id) throw DuplicateDishException(same);

      final values = DishesCompanion(
        name: Value(cleanDishName(name)),
        nameKey: Value(key),
        meals: Value(meals),
        mainIngredient: Value(mainIngredient),
        style: Value(style),
        favorite: Value(favorite),
      );
      if (id == null) {
        await into(dishes).insert(values);
      } else {
        await (update(dishes)..where((d) => d.id.equals(id))).write(values);
      }
    });
  }

  Future<void> setFavorite(int id, bool favorite) =>
      (update(dishes)..where((d) => d.id.equals(id))).write(
        DishesCompanion(favorite: Value(favorite)),
      );

  Future<void> setHidden(int id, bool hidden) =>
      (update(dishes)..where((d) => d.id.equals(id))).write(
        DishesCompanion(hidden: Value(hidden)),
      );

  Future<List<Dish>> getDishes() => select(dishes).get();

  Future<List<MealLog>> getLogs() => select(mealLogs).get();

  /// Meals saved on [since] or later, or all of them, in the order they were
  /// added.
  Stream<List<LoggedDish>> watchLogs({DateTime? since}) {
    final query = select(mealLogs).join([
      innerJoin(dishes, dishes.id.equalsExp(mealLogs.dish)),
    ])..orderBy([OrderingTerm(expression: mealLogs.id)]);
    if (since != null) {
      query.where(
        mealLogs.day.isBiggerOrEqualValue(const DayConverter().toSql(since)),
      );
    }
    return query
        .map(
          (row) => (log: row.readTable(mealLogs), dish: row.readTable(dishes)),
        )
        .watch();
  }

  /// Dishes picked for [from] to [to] that are not eaten yet. A plan is done
  /// once anything is saved for the same meal.
  Selectable<PlannedDish> _openPlans(DateTime from, DateTime to) {
    const day = DayConverter();
    final query =
        select(mealPlans).join([
            innerJoin(dishes, dishes.id.equalsExp(mealPlans.dish)),
            leftOuterJoin(
              mealLogs,
              mealLogs.day.equalsExp(mealPlans.day) &
                  mealLogs.meal.equalsExp(mealPlans.meal),
            ),
          ])
          ..where(
            mealLogs.id.isNull() &
                mealPlans.day.isBetweenValues(day.toSql(from), day.toSql(to)),
          )
          ..orderBy([OrderingTerm(expression: mealPlans.day)]);
    return query.map(
      (row) => (plan: row.readTable(mealPlans), dish: row.readTable(dishes)),
    );
  }

  Stream<List<PlannedDish>> watchOpenPlans(DateTime from, DateTime to) =>
      _openPlans(from, to).watch();

  Future<List<PlannedDish>> getOpenPlans(DateTime from, DateTime to) =>
      _openPlans(from, to).get();

  Future<void> setPlan(DateTime day, Meal meal, int dishId) =>
      into(mealPlans)
          .insertOnConflictUpdate(MealPlan(day: day, meal: meal, dish: dishId));

  /// Adds plans for meals that have none yet.
  Future<void> addPlans(List<MealPlan> plans) => batch(
    (b) => b.insertAll(mealPlans, plans, mode: InsertMode.insertOrIgnore),
  );

  /// Removes these plans. A meal that got a different dish since is kept.
  Future<void> removePlans(List<MealPlan> plans) => batch((b) {
    for (final plan in plans) {
      b.deleteWhere(
        mealPlans,
        (p) =>
            p.day.equalsValue(plan.day) &
            p.meal.equalsValue(plan.meal) &
            p.dish.equals(plan.dish),
      );
    }
  });

  Stream<FamilySettings> watchSettings() => select(settings).watchSingle();

  Future<FamilySettings> getSettings() => select(settings).getSingle();

  Future<void> saveSettings(SettingsCompanion changes) =>
      update(settings).write(changes);

  /// Makes exactly these dishes the favorites.
  Future<void> setFavorites(Set<int> favorites) =>
      update(dishes)
          .write(DishesCompanion.custom(favorite: dishes.id.isIn(favorites)));

  /// Saves the last answers and closes the first-open screens. The family is
  /// reminded of the meals in [reminders], or of nothing when it is null.
  Future<void> finishWelcome(Set<int> favorites, {Set<Meal>? reminders}) =>
      transaction(() async {
        await setFavorites(favorites);
        await saveSettings(
          SettingsCompanion(
            welcomed: const Value(true),
            remindBefore: Value(reminders == null ? null : defaultRemindBefore),
            mealReminders: Value.absentIfNull(reminders),
          ),
        );
      });

  /// Starts a new vote. An older vote for the same meal is replaced.
  Future<void> startVote(DateTime day, Meal meal, List<int> dishIds) =>
      transaction(() async {
        await (delete(votes)
              ..where((v) => v.day.equalsValue(day) & v.meal.equalsValue(meal)))
            .go();
        await batch((b) {
          b.insertAll(votes, [
            for (final (i, dish) in dishIds.indexed)
              VotesCompanion.insert(
                day: day,
                meal: meal,
                number: i + 1,
                dish: dish,
              ),
          ]);
        });
      });

  /// Adds a dish somebody asked for in a reply, with their vote. Gives the new
  /// choice, or null when the dish is already one of them.
  Future<Vote?> addVoteChoice(
    DateTime day,
    Meal meal,
    int dishId,
  ) => transaction(() async {
    final choices = await (select(
      votes,
    )..where((v) => v.day.equalsValue(day) & v.meal.equalsValue(meal))).get();
    if (choices.any((vote) => vote.dish == dishId)) return null;
    final last = choices.fold(0, (n, v) => v.number > n ? v.number : n);
    return into(votes).insertReturning(
      VotesCompanion.insert(
        day: day,
        meal: meal,
        number: last + 1,
        dish: dishId,
        count: const Value(1),
      ),
    );
  });

  Future<void> removeVoteChoice(Vote vote) =>
      (delete(votes)..where(
            (v) =>
                v.day.equalsValue(vote.day) &
                v.meal.equalsValue(vote.meal) &
                v.number.equals(vote.number) &
                v.dish.equals(vote.dish),
          ))
          .go();

  /// Choices for every vote from [from] to [to], in the order they were sent.
  Stream<List<VoteChoice>> watchVotes(DateTime from, DateTime to) {
    const day = DayConverter();
    final query =
        select(votes).join([innerJoin(dishes, dishes.id.equalsExp(votes.dish))])
          ..where(votes.day.isBetweenValues(day.toSql(from), day.toSql(to)))
          ..orderBy([OrderingTerm(expression: votes.number)]);
    return query
        .map((row) => (vote: row.readTable(votes), dish: row.readTable(dishes)))
        .watch();
  }

  /// Adds [change] to a count, which never goes below zero.
  Future<void> changeVote(Vote vote, int change) =>
      (update(votes)..where(
            (v) =>
                v.day.equalsValue(vote.day) &
                v.meal.equalsValue(vote.meal) &
                v.number.equals(vote.number) &
                (v.count + Constant(change)).isBiggerOrEqualValue(0),
          ))
          .write(VotesCompanion.custom(count: votes.count + Constant(change)));

  /// Everything in the app as text, for a backup file.
  Future<String> exportBackup(DateTime now) => transaction(() async {
    return jsonEncode({
      'app': _backupMark,
      'version': schemaVersion,
      'saved': const DayConverter().toSql(dayOf(now)),
      'tables': {
        for (final table in allTables)
          table.actualTableName: [
            for (final row in await customSelect(
              'SELECT * FROM "${table.actualTableName}"',
            ).get())
              row.data,
          ],
      },
    });
  });

  /// Replaces everything in the app with [backup]. When anything is wrong with
  /// the file, nothing changes and this throws a [BackupException].
  Future<void> restoreBackup(Backup backup) async {
    try {
      await transaction(() async {
        // Checks the links between tables only at the end.
        await customStatement('PRAGMA defer_foreign_keys = ON');
        for (final table in allTables) {
          await customStatement('DELETE FROM "${table.actualTableName}"');
        }
        for (final table in allTables) {
          for (final row in backup._rows(table.actualTableName)) {
            // Only columns this app knows, so a file cannot run its own SQL.
            final columns = [
              for (final column in table.$columns)
                if (row.containsKey(column.name)) column.name,
            ];
            await customInsert(
              'INSERT INTO "${table.actualTableName}" '
              '(${columns.map((c) => '"$c"').join(', ')}) '
              'VALUES (${columns.map((_) => '?').join(', ')})',
              variables: [for (final c in columns) Variable(row[c])],
            );
          }
        }
        await _replaceOldReminder();
        // Reading everything once finds values the app does not understand.
        for (final table in allTables) {
          await select(table).get();
        }
        final FamilySettings(:meals, :listReminder, :mealTimes, :remindBefore) =
            await getSettings();
        final times = [?listReminder, ?remindBefore, ...mealTimes.values];
        final isInOrder = Meal.values
            .skip(1)
            .every(
              (meal) =>
                  mealTimes[Meal.values[meal.index - 1]]! <= mealTimes[meal]!,
            );
        if (meals.isEmpty ||
            !isInOrder ||
            times.any((t) => t < 0 || t >= 24 * 60)) {
          throw const BackupException(BackupProblem.damaged);
        }
      });
    } catch (_) {
      throw const BackupException(BackupProblem.damaged);
    }
    notifyUpdates({for (final table in allTables) TableUpdate.onTable(table)});
  }

  /// Saves that a dish was eaten and returns the id of the saved meal. Saving
  /// the same dish for the same meal twice, such as with a double tap, keeps
  /// only the first.
  Future<int> addLog(
    DateTime day,
    Meal meal,
    int dishId, {
    bool leftover = false,
  }) {
    return transaction(() async {
      final same =
          await (select(mealLogs)..where(
                (l) =>
                    l.day.equalsValue(day) &
                    l.meal.equalsValue(meal) &
                    l.dish.equals(dishId),
              ))
              .getSingleOrNull();
      return same?.id ??
          await into(mealLogs).insert(
            MealLogsCompanion.insert(
              dish: dishId,
              day: day,
              meal: meal,
              leftover: Value(leftover),
            ),
          );
    });
  }

  Future<void> removeLog(int id) =>
      (delete(mealLogs)..where((l) => l.id.equals(id))).go();

  Future<void> restoreLog(MealLog log) =>
      into(mealLogs).insert(log, mode: InsertMode.insertOrIgnore);

  Future<void> setLeftover(int id, bool leftover) =>
      (update(mealLogs)..where((l) => l.id.equals(id))).write(
        MealLogsCompanion(leftover: Value(leftover)),
      );
}

extension DishWords on Dish {
  /// Such as "Manok · May sabaw".
  String get kind => [
    mainIngredient.label,
    if (style != CookingStyle.iba) style.label,
  ].join(' · ');
}

const _backupMark = 'nay-ano-ulam';

enum BackupProblem { notABackup, tooNew, damaged }

class BackupException implements Exception {
  const BackupException(this.problem);
  final BackupProblem problem;
}

/// A backup file that was opened but not loaded yet.
class Backup {
  const Backup._(this.saved, this._tables);

  /// Throws a [BackupException] when [text] is not a backup this version can
  /// read.
  factory Backup.parse(String text, {required int appVersion}) {
    try {
      final file = jsonDecode(text) as Map<String, Object?>;
      if (file['app'] != _backupMark) {
        throw const BackupException(BackupProblem.notABackup);
      }
      if (file['version'] as int > appVersion) {
        throw const BackupException(BackupProblem.tooNew);
      }
      final tables = (file['tables'] as Map<String, Object?>).map(
        (name, rows) => MapEntry(name, [
          for (final row in rows as List<Object?>) row as Map<String, Object?>,
        ]),
      );
      if (tables['dishes']!.isEmpty) {
        throw const BackupException(BackupProblem.damaged);
      }
      return Backup._(
        const DayConverter().fromSql(file['saved'] as String),
        tables,
      );
    } on BackupException {
      rethrow;
    } catch (_) {
      throw const BackupException(BackupProblem.notABackup);
    }
  }

  final DateTime saved;
  final Map<String, List<Map<String, Object?>>> _tables;

  List<Map<String, Object?>> _rows(String table) => _tables[table] ?? const [];

  int get dishCount => _rows('dishes').length;
  int get mealCount => _rows('meal_logs').length;
}
