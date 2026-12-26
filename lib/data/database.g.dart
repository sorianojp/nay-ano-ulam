// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $DishesTable extends Dishes with TableInfo<$DishesTable, Dish> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DishesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameKeyMeta = const VerificationMeta(
    'nameKey',
  );
  @override
  late final GeneratedColumn<String> nameKey = GeneratedColumn<String>(
    'name_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Set<Meal>, String> meals =
      GeneratedColumn<String>(
        'meals',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Set<Meal>>($DishesTable.$convertermeals);
  @override
  late final GeneratedColumnWithTypeConverter<MainIngredient, String>
  mainIngredient = GeneratedColumn<String>(
    'main_ingredient',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<MainIngredient>($DishesTable.$convertermainIngredient);
  @override
  late final GeneratedColumnWithTypeConverter<CookingStyle, String> style =
      GeneratedColumn<String>(
        'style',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CookingStyle>($DishesTable.$converterstyle);
  static const VerificationMeta _favoriteMeta = const VerificationMeta(
    'favorite',
  );
  @override
  late final GeneratedColumn<bool> favorite = GeneratedColumn<bool>(
    'favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _hiddenMeta = const VerificationMeta('hidden');
  @override
  late final GeneratedColumn<bool> hidden = GeneratedColumn<bool>(
    'hidden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hidden" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String>
  ingredients = GeneratedColumn<String>(
    'ingredients',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  ).withConverter<List<String>>($DishesTable.$converteringredients);
  static const VerificationMeta _starterKeyMeta = const VerificationMeta(
    'starterKey',
  );
  @override
  late final GeneratedColumn<String> starterKey = GeneratedColumn<String>(
    'starter_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    nameKey,
    meals,
    mainIngredient,
    style,
    favorite,
    hidden,
    ingredients,
    starterKey,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dishes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Dish> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('name_key')) {
      context.handle(
        _nameKeyMeta,
        nameKey.isAcceptableOrUnknown(data['name_key']!, _nameKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_nameKeyMeta);
    }
    if (data.containsKey('favorite')) {
      context.handle(
        _favoriteMeta,
        favorite.isAcceptableOrUnknown(data['favorite']!, _favoriteMeta),
      );
    }
    if (data.containsKey('hidden')) {
      context.handle(
        _hiddenMeta,
        hidden.isAcceptableOrUnknown(data['hidden']!, _hiddenMeta),
      );
    }
    if (data.containsKey('starter_key')) {
      context.handle(
        _starterKeyMeta,
        starterKey.isAcceptableOrUnknown(data['starter_key']!, _starterKeyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Dish map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Dish(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      nameKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_key'],
      )!,
      meals: $DishesTable.$convertermeals.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}meals'],
        )!,
      ),
      mainIngredient: $DishesTable.$convertermainIngredient.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}main_ingredient'],
        )!,
      ),
      style: $DishesTable.$converterstyle.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}style'],
        )!,
      ),
      favorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favorite'],
      )!,
      hidden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hidden'],
      )!,
      ingredients: $DishesTable.$converteringredients.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}ingredients'],
        )!,
      ),
      starterKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}starter_key'],
      ),
    );
  }

  @override
  $DishesTable createAlias(String alias) {
    return $DishesTable(attachedDatabase, alias);
  }

  static TypeConverter<Set<Meal>, String> $convertermeals =
      const MealsConverter();
  static JsonTypeConverter2<MainIngredient, String, String>
  $convertermainIngredient = const EnumNameConverter<MainIngredient>(
    MainIngredient.values,
  );
  static JsonTypeConverter2<CookingStyle, String, String> $converterstyle =
      const EnumNameConverter<CookingStyle>(CookingStyle.values);
  static TypeConverter<List<String>, String> $converteringredients =
      const LinesConverter();
}

class Dish extends DataClass implements Insertable<Dish> {
  final int id;
  final String name;

  /// Lowercase name with single spaces. Stops the same dish being added twice.
  final String nameKey;
  final Set<Meal> meals;
  final MainIngredient mainIngredient;
  final CookingStyle style;
  final bool favorite;
  final bool hidden;

  /// What to buy for this dish.
  final List<String> ingredients;

  /// Set only for dishes that came with the app.
  final String? starterKey;
  const Dish({
    required this.id,
    required this.name,
    required this.nameKey,
    required this.meals,
    required this.mainIngredient,
    required this.style,
    required this.favorite,
    required this.hidden,
    required this.ingredients,
    this.starterKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['name_key'] = Variable<String>(nameKey);
    {
      map['meals'] = Variable<String>(
        $DishesTable.$convertermeals.toSql(meals),
      );
    }
    {
      map['main_ingredient'] = Variable<String>(
        $DishesTable.$convertermainIngredient.toSql(mainIngredient),
      );
    }
    {
      map['style'] = Variable<String>(
        $DishesTable.$converterstyle.toSql(style),
      );
    }
    map['favorite'] = Variable<bool>(favorite);
    map['hidden'] = Variable<bool>(hidden);
    {
      map['ingredients'] = Variable<String>(
        $DishesTable.$converteringredients.toSql(ingredients),
      );
    }
    if (!nullToAbsent || starterKey != null) {
      map['starter_key'] = Variable<String>(starterKey);
    }
    return map;
  }

  DishesCompanion toCompanion(bool nullToAbsent) {
    return DishesCompanion(
      id: Value(id),
      name: Value(name),
      nameKey: Value(nameKey),
      meals: Value(meals),
      mainIngredient: Value(mainIngredient),
      style: Value(style),
      favorite: Value(favorite),
      hidden: Value(hidden),
      ingredients: Value(ingredients),
      starterKey: starterKey == null && nullToAbsent
          ? const Value.absent()
          : Value(starterKey),
    );
  }

  factory Dish.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Dish(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      nameKey: serializer.fromJson<String>(json['nameKey']),
      meals: serializer.fromJson<Set<Meal>>(json['meals']),
      mainIngredient: $DishesTable.$convertermainIngredient.fromJson(
        serializer.fromJson<String>(json['mainIngredient']),
      ),
      style: $DishesTable.$converterstyle.fromJson(
        serializer.fromJson<String>(json['style']),
      ),
      favorite: serializer.fromJson<bool>(json['favorite']),
      hidden: serializer.fromJson<bool>(json['hidden']),
      ingredients: serializer.fromJson<List<String>>(json['ingredients']),
      starterKey: serializer.fromJson<String?>(json['starterKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'nameKey': serializer.toJson<String>(nameKey),
      'meals': serializer.toJson<Set<Meal>>(meals),
      'mainIngredient': serializer.toJson<String>(
        $DishesTable.$convertermainIngredient.toJson(mainIngredient),
      ),
      'style': serializer.toJson<String>(
        $DishesTable.$converterstyle.toJson(style),
      ),
      'favorite': serializer.toJson<bool>(favorite),
      'hidden': serializer.toJson<bool>(hidden),
      'ingredients': serializer.toJson<List<String>>(ingredients),
      'starterKey': serializer.toJson<String?>(starterKey),
    };
  }

  Dish copyWith({
    int? id,
    String? name,
    String? nameKey,
    Set<Meal>? meals,
    MainIngredient? mainIngredient,
    CookingStyle? style,
    bool? favorite,
    bool? hidden,
    List<String>? ingredients,
    Value<String?> starterKey = const Value.absent(),
  }) => Dish(
    id: id ?? this.id,
    name: name ?? this.name,
    nameKey: nameKey ?? this.nameKey,
    meals: meals ?? this.meals,
    mainIngredient: mainIngredient ?? this.mainIngredient,
    style: style ?? this.style,
    favorite: favorite ?? this.favorite,
    hidden: hidden ?? this.hidden,
    ingredients: ingredients ?? this.ingredients,
    starterKey: starterKey.present ? starterKey.value : this.starterKey,
  );
  Dish copyWithCompanion(DishesCompanion data) {
    return Dish(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      nameKey: data.nameKey.present ? data.nameKey.value : this.nameKey,
      meals: data.meals.present ? data.meals.value : this.meals,
      mainIngredient: data.mainIngredient.present
          ? data.mainIngredient.value
          : this.mainIngredient,
      style: data.style.present ? data.style.value : this.style,
      favorite: data.favorite.present ? data.favorite.value : this.favorite,
      hidden: data.hidden.present ? data.hidden.value : this.hidden,
      ingredients: data.ingredients.present
          ? data.ingredients.value
          : this.ingredients,
      starterKey: data.starterKey.present
          ? data.starterKey.value
          : this.starterKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Dish(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('nameKey: $nameKey, ')
          ..write('meals: $meals, ')
          ..write('mainIngredient: $mainIngredient, ')
          ..write('style: $style, ')
          ..write('favorite: $favorite, ')
          ..write('hidden: $hidden, ')
          ..write('ingredients: $ingredients, ')
          ..write('starterKey: $starterKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    nameKey,
    meals,
    mainIngredient,
    style,
    favorite,
    hidden,
    ingredients,
    starterKey,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Dish &&
          other.id == this.id &&
          other.name == this.name &&
          other.nameKey == this.nameKey &&
          other.meals == this.meals &&
          other.mainIngredient == this.mainIngredient &&
          other.style == this.style &&
          other.favorite == this.favorite &&
          other.hidden == this.hidden &&
          other.ingredients == this.ingredients &&
          other.starterKey == this.starterKey);
}

class DishesCompanion extends UpdateCompanion<Dish> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> nameKey;
  final Value<Set<Meal>> meals;
  final Value<MainIngredient> mainIngredient;
  final Value<CookingStyle> style;
  final Value<bool> favorite;
  final Value<bool> hidden;
  final Value<List<String>> ingredients;
  final Value<String?> starterKey;
  const DishesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.nameKey = const Value.absent(),
    this.meals = const Value.absent(),
    this.mainIngredient = const Value.absent(),
    this.style = const Value.absent(),
    this.favorite = const Value.absent(),
    this.hidden = const Value.absent(),
    this.ingredients = const Value.absent(),
    this.starterKey = const Value.absent(),
  });
  DishesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String nameKey,
    required Set<Meal> meals,
    required MainIngredient mainIngredient,
    required CookingStyle style,
    this.favorite = const Value.absent(),
    this.hidden = const Value.absent(),
    this.ingredients = const Value.absent(),
    this.starterKey = const Value.absent(),
  }) : name = Value(name),
       nameKey = Value(nameKey),
       meals = Value(meals),
       mainIngredient = Value(mainIngredient),
       style = Value(style);
  static Insertable<Dish> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? nameKey,
    Expression<String>? meals,
    Expression<String>? mainIngredient,
    Expression<String>? style,
    Expression<bool>? favorite,
    Expression<bool>? hidden,
    Expression<String>? ingredients,
    Expression<String>? starterKey,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (nameKey != null) 'name_key': nameKey,
      if (meals != null) 'meals': meals,
      if (mainIngredient != null) 'main_ingredient': mainIngredient,
      if (style != null) 'style': style,
      if (favorite != null) 'favorite': favorite,
      if (hidden != null) 'hidden': hidden,
      if (ingredients != null) 'ingredients': ingredients,
      if (starterKey != null) 'starter_key': starterKey,
    });
  }

  DishesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? nameKey,
    Value<Set<Meal>>? meals,
    Value<MainIngredient>? mainIngredient,
    Value<CookingStyle>? style,
    Value<bool>? favorite,
    Value<bool>? hidden,
    Value<List<String>>? ingredients,
    Value<String?>? starterKey,
  }) {
    return DishesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      nameKey: nameKey ?? this.nameKey,
      meals: meals ?? this.meals,
      mainIngredient: mainIngredient ?? this.mainIngredient,
      style: style ?? this.style,
      favorite: favorite ?? this.favorite,
      hidden: hidden ?? this.hidden,
      ingredients: ingredients ?? this.ingredients,
      starterKey: starterKey ?? this.starterKey,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (nameKey.present) {
      map['name_key'] = Variable<String>(nameKey.value);
    }
    if (meals.present) {
      map['meals'] = Variable<String>(
        $DishesTable.$convertermeals.toSql(meals.value),
      );
    }
    if (mainIngredient.present) {
      map['main_ingredient'] = Variable<String>(
        $DishesTable.$convertermainIngredient.toSql(mainIngredient.value),
      );
    }
    if (style.present) {
      map['style'] = Variable<String>(
        $DishesTable.$converterstyle.toSql(style.value),
      );
    }
    if (favorite.present) {
      map['favorite'] = Variable<bool>(favorite.value);
    }
    if (hidden.present) {
      map['hidden'] = Variable<bool>(hidden.value);
    }
    if (ingredients.present) {
      map['ingredients'] = Variable<String>(
        $DishesTable.$converteringredients.toSql(ingredients.value),
      );
    }
    if (starterKey.present) {
      map['starter_key'] = Variable<String>(starterKey.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DishesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('nameKey: $nameKey, ')
          ..write('meals: $meals, ')
          ..write('mainIngredient: $mainIngredient, ')
          ..write('style: $style, ')
          ..write('favorite: $favorite, ')
          ..write('hidden: $hidden, ')
          ..write('ingredients: $ingredients, ')
          ..write('starterKey: $starterKey')
          ..write(')'))
        .toString();
  }
}

class $MealLogsTable extends MealLogs with TableInfo<$MealLogsTable, MealLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _dishMeta = const VerificationMeta('dish');
  @override
  late final GeneratedColumn<int> dish = GeneratedColumn<int>(
    'dish',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES dishes (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> day =
      GeneratedColumn<String>(
        'day',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MealLogsTable.$converterday);
  @override
  late final GeneratedColumnWithTypeConverter<Meal, String> meal =
      GeneratedColumn<String>(
        'meal',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Meal>($MealLogsTable.$convertermeal);
  static const VerificationMeta _leftoverMeta = const VerificationMeta(
    'leftover',
  );
  @override
  late final GeneratedColumn<bool> leftover = GeneratedColumn<bool>(
    'leftover',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("leftover" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pesosMeta = const VerificationMeta('pesos');
  @override
  late final GeneratedColumn<int> pesos = GeneratedColumn<int>(
    'pesos',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, dish, day, meal, leftover, pesos];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<MealLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('dish')) {
      context.handle(
        _dishMeta,
        dish.isAcceptableOrUnknown(data['dish']!, _dishMeta),
      );
    } else if (isInserting) {
      context.missing(_dishMeta);
    }
    if (data.containsKey('leftover')) {
      context.handle(
        _leftoverMeta,
        leftover.isAcceptableOrUnknown(data['leftover']!, _leftoverMeta),
      );
    }
    if (data.containsKey('pesos')) {
      context.handle(
        _pesosMeta,
        pesos.isAcceptableOrUnknown(data['pesos']!, _pesosMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {day, meal, dish},
  ];
  @override
  MealLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      dish: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dish'],
      )!,
      day: $MealLogsTable.$converterday.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}day'],
        )!,
      ),
      meal: $MealLogsTable.$convertermeal.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}meal'],
        )!,
      ),
      leftover: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}leftover'],
      )!,
      pesos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pesos'],
      ),
    );
  }

  @override
  $MealLogsTable createAlias(String alias) {
    return $MealLogsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterday = const DayConverter();
  static JsonTypeConverter2<Meal, String, String> $convertermeal =
      const EnumNameConverter<Meal>(Meal.values);
}

class MealLog extends DataClass implements Insertable<MealLog> {
  final int id;
  final int dish;
  final DateTime day;
  final Meal meal;
  final bool leftover;

  /// Amount spent in whole pesos. Null when the family did not enter one.
  final int? pesos;
  const MealLog({
    required this.id,
    required this.dish,
    required this.day,
    required this.meal,
    required this.leftover,
    this.pesos,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['dish'] = Variable<int>(dish);
    {
      map['day'] = Variable<String>($MealLogsTable.$converterday.toSql(day));
    }
    {
      map['meal'] = Variable<String>($MealLogsTable.$convertermeal.toSql(meal));
    }
    map['leftover'] = Variable<bool>(leftover);
    if (!nullToAbsent || pesos != null) {
      map['pesos'] = Variable<int>(pesos);
    }
    return map;
  }

  MealLogsCompanion toCompanion(bool nullToAbsent) {
    return MealLogsCompanion(
      id: Value(id),
      dish: Value(dish),
      day: Value(day),
      meal: Value(meal),
      leftover: Value(leftover),
      pesos: pesos == null && nullToAbsent
          ? const Value.absent()
          : Value(pesos),
    );
  }

  factory MealLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealLog(
      id: serializer.fromJson<int>(json['id']),
      dish: serializer.fromJson<int>(json['dish']),
      day: serializer.fromJson<DateTime>(json['day']),
      meal: $MealLogsTable.$convertermeal.fromJson(
        serializer.fromJson<String>(json['meal']),
      ),
      leftover: serializer.fromJson<bool>(json['leftover']),
      pesos: serializer.fromJson<int?>(json['pesos']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'dish': serializer.toJson<int>(dish),
      'day': serializer.toJson<DateTime>(day),
      'meal': serializer.toJson<String>(
        $MealLogsTable.$convertermeal.toJson(meal),
      ),
      'leftover': serializer.toJson<bool>(leftover),
      'pesos': serializer.toJson<int?>(pesos),
    };
  }

  MealLog copyWith({
    int? id,
    int? dish,
    DateTime? day,
    Meal? meal,
    bool? leftover,
    Value<int?> pesos = const Value.absent(),
  }) => MealLog(
    id: id ?? this.id,
    dish: dish ?? this.dish,
    day: day ?? this.day,
    meal: meal ?? this.meal,
    leftover: leftover ?? this.leftover,
    pesos: pesos.present ? pesos.value : this.pesos,
  );
  MealLog copyWithCompanion(MealLogsCompanion data) {
    return MealLog(
      id: data.id.present ? data.id.value : this.id,
      dish: data.dish.present ? data.dish.value : this.dish,
      day: data.day.present ? data.day.value : this.day,
      meal: data.meal.present ? data.meal.value : this.meal,
      leftover: data.leftover.present ? data.leftover.value : this.leftover,
      pesos: data.pesos.present ? data.pesos.value : this.pesos,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealLog(')
          ..write('id: $id, ')
          ..write('dish: $dish, ')
          ..write('day: $day, ')
          ..write('meal: $meal, ')
          ..write('leftover: $leftover, ')
          ..write('pesos: $pesos')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, dish, day, meal, leftover, pesos);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealLog &&
          other.id == this.id &&
          other.dish == this.dish &&
          other.day == this.day &&
          other.meal == this.meal &&
          other.leftover == this.leftover &&
          other.pesos == this.pesos);
}

class MealLogsCompanion extends UpdateCompanion<MealLog> {
  final Value<int> id;
  final Value<int> dish;
  final Value<DateTime> day;
  final Value<Meal> meal;
  final Value<bool> leftover;
  final Value<int?> pesos;
  const MealLogsCompanion({
    this.id = const Value.absent(),
    this.dish = const Value.absent(),
    this.day = const Value.absent(),
    this.meal = const Value.absent(),
    this.leftover = const Value.absent(),
    this.pesos = const Value.absent(),
  });
  MealLogsCompanion.insert({
    this.id = const Value.absent(),
    required int dish,
    required DateTime day,
    required Meal meal,
    this.leftover = const Value.absent(),
    this.pesos = const Value.absent(),
  }) : dish = Value(dish),
       day = Value(day),
       meal = Value(meal);
  static Insertable<MealLog> custom({
    Expression<int>? id,
    Expression<int>? dish,
    Expression<String>? day,
    Expression<String>? meal,
    Expression<bool>? leftover,
    Expression<int>? pesos,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dish != null) 'dish': dish,
      if (day != null) 'day': day,
      if (meal != null) 'meal': meal,
      if (leftover != null) 'leftover': leftover,
      if (pesos != null) 'pesos': pesos,
    });
  }

  MealLogsCompanion copyWith({
    Value<int>? id,
    Value<int>? dish,
    Value<DateTime>? day,
    Value<Meal>? meal,
    Value<bool>? leftover,
    Value<int?>? pesos,
  }) {
    return MealLogsCompanion(
      id: id ?? this.id,
      dish: dish ?? this.dish,
      day: day ?? this.day,
      meal: meal ?? this.meal,
      leftover: leftover ?? this.leftover,
      pesos: pesos ?? this.pesos,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (dish.present) {
      map['dish'] = Variable<int>(dish.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(
        $MealLogsTable.$converterday.toSql(day.value),
      );
    }
    if (meal.present) {
      map['meal'] = Variable<String>(
        $MealLogsTable.$convertermeal.toSql(meal.value),
      );
    }
    if (leftover.present) {
      map['leftover'] = Variable<bool>(leftover.value);
    }
    if (pesos.present) {
      map['pesos'] = Variable<int>(pesos.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealLogsCompanion(')
          ..write('id: $id, ')
          ..write('dish: $dish, ')
          ..write('day: $day, ')
          ..write('meal: $meal, ')
          ..write('leftover: $leftover, ')
          ..write('pesos: $pesos')
          ..write(')'))
        .toString();
  }
}

class $MealPlansTable extends MealPlans
    with TableInfo<$MealPlansTable, MealPlan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealPlansTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> day =
      GeneratedColumn<String>(
        'day',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MealPlansTable.$converterday);
  @override
  late final GeneratedColumnWithTypeConverter<Meal, String> meal =
      GeneratedColumn<String>(
        'meal',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Meal>($MealPlansTable.$convertermeal);
  static const VerificationMeta _dishMeta = const VerificationMeta('dish');
  @override
  late final GeneratedColumn<int> dish = GeneratedColumn<int>(
    'dish',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES dishes (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [day, meal, dish];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<MealPlan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('dish')) {
      context.handle(
        _dishMeta,
        dish.isAcceptableOrUnknown(data['dish']!, _dishMeta),
      );
    } else if (isInserting) {
      context.missing(_dishMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day, meal};
  @override
  MealPlan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealPlan(
      day: $MealPlansTable.$converterday.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}day'],
        )!,
      ),
      meal: $MealPlansTable.$convertermeal.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}meal'],
        )!,
      ),
      dish: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dish'],
      )!,
    );
  }

  @override
  $MealPlansTable createAlias(String alias) {
    return $MealPlansTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterday = const DayConverter();
  static JsonTypeConverter2<Meal, String, String> $convertermeal =
      const EnumNameConverter<Meal>(Meal.values);
}

class MealPlan extends DataClass implements Insertable<MealPlan> {
  final DateTime day;
  final Meal meal;
  final int dish;
  const MealPlan({required this.day, required this.meal, required this.dish});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['day'] = Variable<String>($MealPlansTable.$converterday.toSql(day));
    }
    {
      map['meal'] = Variable<String>(
        $MealPlansTable.$convertermeal.toSql(meal),
      );
    }
    map['dish'] = Variable<int>(dish);
    return map;
  }

  MealPlansCompanion toCompanion(bool nullToAbsent) {
    return MealPlansCompanion(
      day: Value(day),
      meal: Value(meal),
      dish: Value(dish),
    );
  }

  factory MealPlan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealPlan(
      day: serializer.fromJson<DateTime>(json['day']),
      meal: $MealPlansTable.$convertermeal.fromJson(
        serializer.fromJson<String>(json['meal']),
      ),
      dish: serializer.fromJson<int>(json['dish']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<DateTime>(day),
      'meal': serializer.toJson<String>(
        $MealPlansTable.$convertermeal.toJson(meal),
      ),
      'dish': serializer.toJson<int>(dish),
    };
  }

  MealPlan copyWith({DateTime? day, Meal? meal, int? dish}) => MealPlan(
    day: day ?? this.day,
    meal: meal ?? this.meal,
    dish: dish ?? this.dish,
  );
  MealPlan copyWithCompanion(MealPlansCompanion data) {
    return MealPlan(
      day: data.day.present ? data.day.value : this.day,
      meal: data.meal.present ? data.meal.value : this.meal,
      dish: data.dish.present ? data.dish.value : this.dish,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealPlan(')
          ..write('day: $day, ')
          ..write('meal: $meal, ')
          ..write('dish: $dish')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, meal, dish);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealPlan &&
          other.day == this.day &&
          other.meal == this.meal &&
          other.dish == this.dish);
}

class MealPlansCompanion extends UpdateCompanion<MealPlan> {
  final Value<DateTime> day;
  final Value<Meal> meal;
  final Value<int> dish;
  final Value<int> rowid;
  const MealPlansCompanion({
    this.day = const Value.absent(),
    this.meal = const Value.absent(),
    this.dish = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MealPlansCompanion.insert({
    required DateTime day,
    required Meal meal,
    required int dish,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       meal = Value(meal),
       dish = Value(dish);
  static Insertable<MealPlan> custom({
    Expression<String>? day,
    Expression<String>? meal,
    Expression<int>? dish,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (meal != null) 'meal': meal,
      if (dish != null) 'dish': dish,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MealPlansCompanion copyWith({
    Value<DateTime>? day,
    Value<Meal>? meal,
    Value<int>? dish,
    Value<int>? rowid,
  }) {
    return MealPlansCompanion(
      day: day ?? this.day,
      meal: meal ?? this.meal,
      dish: dish ?? this.dish,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(
        $MealPlansTable.$converterday.toSql(day.value),
      );
    }
    if (meal.present) {
      map['meal'] = Variable<String>(
        $MealPlansTable.$convertermeal.toSql(meal.value),
      );
    }
    if (dish.present) {
      map['dish'] = Variable<int>(dish.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealPlansCompanion(')
          ..write('day: $day, ')
          ..write('meal: $meal, ')
          ..write('dish: $dish, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BoughtIngredientsTable extends BoughtIngredients
    with TableInfo<$BoughtIngredientsTable, BoughtIngredient> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BoughtIngredientsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> until =
      GeneratedColumn<String>(
        'until',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($BoughtIngredientsTable.$converteruntil);
  @override
  List<GeneratedColumn> get $columns => [key, until];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bought_ingredients';
  @override
  VerificationContext validateIntegrity(
    Insertable<BoughtIngredient> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  BoughtIngredient map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BoughtIngredient(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      until: $BoughtIngredientsTable.$converteruntil.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}until'],
        )!,
      ),
    );
  }

  @override
  $BoughtIngredientsTable createAlias(String alias) {
    return $BoughtIngredientsTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converteruntil = const DayConverter();
}

class BoughtIngredient extends DataClass
    implements Insertable<BoughtIngredient> {
  /// The ingredient in small letters.
  final String key;
  final DateTime until;
  const BoughtIngredient({required this.key, required this.until});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    {
      map['until'] = Variable<String>(
        $BoughtIngredientsTable.$converteruntil.toSql(until),
      );
    }
    return map;
  }

  BoughtIngredientsCompanion toCompanion(bool nullToAbsent) {
    return BoughtIngredientsCompanion(key: Value(key), until: Value(until));
  }

  factory BoughtIngredient.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BoughtIngredient(
      key: serializer.fromJson<String>(json['key']),
      until: serializer.fromJson<DateTime>(json['until']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'until': serializer.toJson<DateTime>(until),
    };
  }

  BoughtIngredient copyWith({String? key, DateTime? until}) =>
      BoughtIngredient(key: key ?? this.key, until: until ?? this.until);
  BoughtIngredient copyWithCompanion(BoughtIngredientsCompanion data) {
    return BoughtIngredient(
      key: data.key.present ? data.key.value : this.key,
      until: data.until.present ? data.until.value : this.until,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BoughtIngredient(')
          ..write('key: $key, ')
          ..write('until: $until')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, until);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BoughtIngredient &&
          other.key == this.key &&
          other.until == this.until);
}

class BoughtIngredientsCompanion extends UpdateCompanion<BoughtIngredient> {
  final Value<String> key;
  final Value<DateTime> until;
  final Value<int> rowid;
  const BoughtIngredientsCompanion({
    this.key = const Value.absent(),
    this.until = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BoughtIngredientsCompanion.insert({
    required String key,
    required DateTime until,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       until = Value(until);
  static Insertable<BoughtIngredient> custom({
    Expression<String>? key,
    Expression<String>? until,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (until != null) 'until': until,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BoughtIngredientsCompanion copyWith({
    Value<String>? key,
    Value<DateTime>? until,
    Value<int>? rowid,
  }) {
    return BoughtIngredientsCompanion(
      key: key ?? this.key,
      until: until ?? this.until,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (until.present) {
      map['until'] = Variable<String>(
        $BoughtIngredientsTable.$converteruntil.toSql(until.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BoughtIngredientsCompanion(')
          ..write('key: $key, ')
          ..write('until: $until, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExtraGroceriesTable extends ExtraGroceries
    with TableInfo<$ExtraGroceriesTable, ExtraGrocery> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExtraGroceriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _boughtMeta = const VerificationMeta('bought');
  @override
  late final GeneratedColumn<bool> bought = GeneratedColumn<bool>(
    'bought',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("bought" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, bought];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'extra_groceries';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExtraGrocery> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('bought')) {
      context.handle(
        _boughtMeta,
        bought.isAcceptableOrUnknown(data['bought']!, _boughtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExtraGrocery map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExtraGrocery(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      bought: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}bought'],
      )!,
    );
  }

  @override
  $ExtraGroceriesTable createAlias(String alias) {
    return $ExtraGroceriesTable(attachedDatabase, alias);
  }
}

class ExtraGrocery extends DataClass implements Insertable<ExtraGrocery> {
  final int id;
  final String name;
  final bool bought;
  const ExtraGrocery({
    required this.id,
    required this.name,
    required this.bought,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['bought'] = Variable<bool>(bought);
    return map;
  }

  ExtraGroceriesCompanion toCompanion(bool nullToAbsent) {
    return ExtraGroceriesCompanion(
      id: Value(id),
      name: Value(name),
      bought: Value(bought),
    );
  }

  factory ExtraGrocery.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExtraGrocery(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      bought: serializer.fromJson<bool>(json['bought']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'bought': serializer.toJson<bool>(bought),
    };
  }

  ExtraGrocery copyWith({int? id, String? name, bool? bought}) => ExtraGrocery(
    id: id ?? this.id,
    name: name ?? this.name,
    bought: bought ?? this.bought,
  );
  ExtraGrocery copyWithCompanion(ExtraGroceriesCompanion data) {
    return ExtraGrocery(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      bought: data.bought.present ? data.bought.value : this.bought,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExtraGrocery(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('bought: $bought')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, bought);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExtraGrocery &&
          other.id == this.id &&
          other.name == this.name &&
          other.bought == this.bought);
}

class ExtraGroceriesCompanion extends UpdateCompanion<ExtraGrocery> {
  final Value<int> id;
  final Value<String> name;
  final Value<bool> bought;
  const ExtraGroceriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.bought = const Value.absent(),
  });
  ExtraGroceriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.bought = const Value.absent(),
  }) : name = Value(name);
  static Insertable<ExtraGrocery> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<bool>? bought,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (bought != null) 'bought': bought,
    });
  }

  ExtraGroceriesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<bool>? bought,
  }) {
    return ExtraGroceriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      bought: bought ?? this.bought,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (bought.present) {
      map['bought'] = Variable<bool>(bought.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExtraGroceriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('bought: $bought')
          ..write(')'))
        .toString();
  }
}

class $VotesTable extends Votes with TableInfo<$VotesTable, Vote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VotesTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, String> day =
      GeneratedColumn<String>(
        'day',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($VotesTable.$converterday);
  @override
  late final GeneratedColumnWithTypeConverter<Meal, String> meal =
      GeneratedColumn<String>(
        'meal',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Meal>($VotesTable.$convertermeal);
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dishMeta = const VerificationMeta('dish');
  @override
  late final GeneratedColumn<int> dish = GeneratedColumn<int>(
    'dish',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES dishes (id)',
    ),
  );
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [day, meal, number, dish, count];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'votes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Vote> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('dish')) {
      context.handle(
        _dishMeta,
        dish.isAcceptableOrUnknown(data['dish']!, _dishMeta),
      );
    } else if (isInserting) {
      context.missing(_dishMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day, meal, number};
  @override
  Vote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Vote(
      day: $VotesTable.$converterday.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}day'],
        )!,
      ),
      meal: $VotesTable.$convertermeal.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}meal'],
        )!,
      ),
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      dish: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dish'],
      )!,
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
    );
  }

  @override
  $VotesTable createAlias(String alias) {
    return $VotesTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, String> $converterday = const DayConverter();
  static JsonTypeConverter2<Meal, String, String> $convertermeal =
      const EnumNameConverter<Meal>(Meal.values);
}

class Vote extends DataClass implements Insertable<Vote> {
  final DateTime day;
  final Meal meal;

  /// The number the family replies with, starting from 1.
  final int number;
  final int dish;
  final int count;
  const Vote({
    required this.day,
    required this.meal,
    required this.number,
    required this.dish,
    required this.count,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['day'] = Variable<String>($VotesTable.$converterday.toSql(day));
    }
    {
      map['meal'] = Variable<String>($VotesTable.$convertermeal.toSql(meal));
    }
    map['number'] = Variable<int>(number);
    map['dish'] = Variable<int>(dish);
    map['count'] = Variable<int>(count);
    return map;
  }

  VotesCompanion toCompanion(bool nullToAbsent) {
    return VotesCompanion(
      day: Value(day),
      meal: Value(meal),
      number: Value(number),
      dish: Value(dish),
      count: Value(count),
    );
  }

  factory Vote.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Vote(
      day: serializer.fromJson<DateTime>(json['day']),
      meal: $VotesTable.$convertermeal.fromJson(
        serializer.fromJson<String>(json['meal']),
      ),
      number: serializer.fromJson<int>(json['number']),
      dish: serializer.fromJson<int>(json['dish']),
      count: serializer.fromJson<int>(json['count']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<DateTime>(day),
      'meal': serializer.toJson<String>(
        $VotesTable.$convertermeal.toJson(meal),
      ),
      'number': serializer.toJson<int>(number),
      'dish': serializer.toJson<int>(dish),
      'count': serializer.toJson<int>(count),
    };
  }

  Vote copyWith({
    DateTime? day,
    Meal? meal,
    int? number,
    int? dish,
    int? count,
  }) => Vote(
    day: day ?? this.day,
    meal: meal ?? this.meal,
    number: number ?? this.number,
    dish: dish ?? this.dish,
    count: count ?? this.count,
  );
  Vote copyWithCompanion(VotesCompanion data) {
    return Vote(
      day: data.day.present ? data.day.value : this.day,
      meal: data.meal.present ? data.meal.value : this.meal,
      number: data.number.present ? data.number.value : this.number,
      dish: data.dish.present ? data.dish.value : this.dish,
      count: data.count.present ? data.count.value : this.count,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Vote(')
          ..write('day: $day, ')
          ..write('meal: $meal, ')
          ..write('number: $number, ')
          ..write('dish: $dish, ')
          ..write('count: $count')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, meal, number, dish, count);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Vote &&
          other.day == this.day &&
          other.meal == this.meal &&
          other.number == this.number &&
          other.dish == this.dish &&
          other.count == this.count);
}

class VotesCompanion extends UpdateCompanion<Vote> {
  final Value<DateTime> day;
  final Value<Meal> meal;
  final Value<int> number;
  final Value<int> dish;
  final Value<int> count;
  final Value<int> rowid;
  const VotesCompanion({
    this.day = const Value.absent(),
    this.meal = const Value.absent(),
    this.number = const Value.absent(),
    this.dish = const Value.absent(),
    this.count = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VotesCompanion.insert({
    required DateTime day,
    required Meal meal,
    required int number,
    required int dish,
    this.count = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       meal = Value(meal),
       number = Value(number),
       dish = Value(dish);
  static Insertable<Vote> custom({
    Expression<String>? day,
    Expression<String>? meal,
    Expression<int>? number,
    Expression<int>? dish,
    Expression<int>? count,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (meal != null) 'meal': meal,
      if (number != null) 'number': number,
      if (dish != null) 'dish': dish,
      if (count != null) 'count': count,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VotesCompanion copyWith({
    Value<DateTime>? day,
    Value<Meal>? meal,
    Value<int>? number,
    Value<int>? dish,
    Value<int>? count,
    Value<int>? rowid,
  }) {
    return VotesCompanion(
      day: day ?? this.day,
      meal: meal ?? this.meal,
      number: number ?? this.number,
      dish: dish ?? this.dish,
      count: count ?? this.count,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>($VotesTable.$converterday.toSql(day.value));
    }
    if (meal.present) {
      map['meal'] = Variable<String>(
        $VotesTable.$convertermeal.toSql(meal.value),
      );
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (dish.present) {
      map['dish'] = Variable<int>(dish.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VotesCompanion(')
          ..write('day: $day, ')
          ..write('meal: $meal, ')
          ..write('number: $number, ')
          ..write('dish: $dish, ')
          ..write('count: $count, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings
    with TableInfo<$SettingsTable, FamilySettings> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Set<Meal>, String> meals =
      GeneratedColumn<String>(
        'meals',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('almusal,tanghalian,merienda,hapunan'),
      ).withConverter<Set<Meal>>($SettingsTable.$convertermeals);
  static const VerificationMeta _daysBeforeRepeatMeta = const VerificationMeta(
    'daysBeforeRepeat',
  );
  @override
  late final GeneratedColumn<int> daysBeforeRepeat = GeneratedColumn<int>(
    'days_before_repeat',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(7),
  );
  static const VerificationMeta _welcomedMeta = const VerificationMeta(
    'welcomed',
  );
  @override
  late final GeneratedColumn<bool> welcomed = GeneratedColumn<bool>(
    'welcomed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("welcomed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _chooseReminderMeta = const VerificationMeta(
    'chooseReminder',
  );
  @override
  late final GeneratedColumn<int> chooseReminder = GeneratedColumn<int>(
    'choose_reminder',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _listReminderMeta = const VerificationMeta(
    'listReminder',
  );
  @override
  late final GeneratedColumn<int> listReminder = GeneratedColumn<int>(
    'list_reminder',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Map<Meal, int>, String>
  mealTimes = GeneratedColumn<String>(
    'meal_times',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('420,720,900,1080'),
  ).withConverter<Map<Meal, int>>($SettingsTable.$convertermealTimes);
  static const VerificationMeta _remindBeforeMeta = const VerificationMeta(
    'remindBefore',
  );
  @override
  late final GeneratedColumn<int> remindBefore = GeneratedColumn<int>(
    'remind_before',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Set<Meal>, String> mealReminders =
      GeneratedColumn<String>(
        'meal_reminders',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('almusal,tanghalian,merienda,hapunan'),
      ).withConverter<Set<Meal>>($SettingsTable.$convertermealReminders);
  static const VerificationMeta _darkModeMeta = const VerificationMeta(
    'darkMode',
  );
  @override
  late final GeneratedColumn<bool> darkMode = GeneratedColumn<bool>(
    'dark_mode',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("dark_mode" IN (0, 1))',
    ),
  );
  static const VerificationMeta _englishMeta = const VerificationMeta(
    'english',
  );
  @override
  late final GeneratedColumn<bool> english = GeneratedColumn<bool>(
    'english',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("english" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    meals,
    daysBeforeRepeat,
    welcomed,
    chooseReminder,
    listReminder,
    mealTimes,
    remindBefore,
    mealReminders,
    darkMode,
    english,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<FamilySettings> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('days_before_repeat')) {
      context.handle(
        _daysBeforeRepeatMeta,
        daysBeforeRepeat.isAcceptableOrUnknown(
          data['days_before_repeat']!,
          _daysBeforeRepeatMeta,
        ),
      );
    }
    if (data.containsKey('welcomed')) {
      context.handle(
        _welcomedMeta,
        welcomed.isAcceptableOrUnknown(data['welcomed']!, _welcomedMeta),
      );
    }
    if (data.containsKey('choose_reminder')) {
      context.handle(
        _chooseReminderMeta,
        chooseReminder.isAcceptableOrUnknown(
          data['choose_reminder']!,
          _chooseReminderMeta,
        ),
      );
    }
    if (data.containsKey('list_reminder')) {
      context.handle(
        _listReminderMeta,
        listReminder.isAcceptableOrUnknown(
          data['list_reminder']!,
          _listReminderMeta,
        ),
      );
    }
    if (data.containsKey('remind_before')) {
      context.handle(
        _remindBeforeMeta,
        remindBefore.isAcceptableOrUnknown(
          data['remind_before']!,
          _remindBeforeMeta,
        ),
      );
    }
    if (data.containsKey('dark_mode')) {
      context.handle(
        _darkModeMeta,
        darkMode.isAcceptableOrUnknown(data['dark_mode']!, _darkModeMeta),
      );
    }
    if (data.containsKey('english')) {
      context.handle(
        _englishMeta,
        english.isAcceptableOrUnknown(data['english']!, _englishMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FamilySettings map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FamilySettings(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      meals: $SettingsTable.$convertermeals.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}meals'],
        )!,
      ),
      daysBeforeRepeat: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}days_before_repeat'],
      )!,
      welcomed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}welcomed'],
      )!,
      chooseReminder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}choose_reminder'],
      ),
      listReminder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}list_reminder'],
      ),
      mealTimes: $SettingsTable.$convertermealTimes.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}meal_times'],
        )!,
      ),
      remindBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remind_before'],
      ),
      mealReminders: $SettingsTable.$convertermealReminders.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}meal_reminders'],
        )!,
      ),
      darkMode: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}dark_mode'],
      ),
      english: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}english'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }

  static TypeConverter<Set<Meal>, String> $convertermeals =
      const MealsConverter();
  static TypeConverter<Map<Meal, int>, String> $convertermealTimes =
      const MealTimesConverter();
  static TypeConverter<Set<Meal>, String> $convertermealReminders =
      const MealsConverter();
}

class FamilySettings extends DataClass implements Insertable<FamilySettings> {
  final int id;

  /// Meals the family plans at home.
  final Set<Meal> meals;
  final int daysBeforeRepeat;

  /// False until the first-open screens are done.
  final bool welcomed;

  /// Not used anymore. Until version 6 this was the time of one reminder about
  /// the next meal.
  final int? chooseReminder;

  /// Time of the daily reminder to list what was cooked, in minutes after
  /// midnight. Empty means the reminder is off.
  final int? listReminder;

  /// When each meal is eaten. A later meal is never before an earlier one.
  final Map<Meal, int> mealTimes;

  /// How many minutes before a meal the family is reminded. Empty means these
  /// reminders are off.
  final int? remindBefore;

  /// Meals with a reminder. The ones the family does not plan are skipped.
  final Set<Meal> mealReminders;

  /// Empty means the app is dark when the phone is.
  final bool? darkMode;
  final bool english;
  const FamilySettings({
    required this.id,
    required this.meals,
    required this.daysBeforeRepeat,
    required this.welcomed,
    this.chooseReminder,
    this.listReminder,
    required this.mealTimes,
    this.remindBefore,
    required this.mealReminders,
    this.darkMode,
    required this.english,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['meals'] = Variable<String>(
        $SettingsTable.$convertermeals.toSql(meals),
      );
    }
    map['days_before_repeat'] = Variable<int>(daysBeforeRepeat);
    map['welcomed'] = Variable<bool>(welcomed);
    if (!nullToAbsent || chooseReminder != null) {
      map['choose_reminder'] = Variable<int>(chooseReminder);
    }
    if (!nullToAbsent || listReminder != null) {
      map['list_reminder'] = Variable<int>(listReminder);
    }
    {
      map['meal_times'] = Variable<String>(
        $SettingsTable.$convertermealTimes.toSql(mealTimes),
      );
    }
    if (!nullToAbsent || remindBefore != null) {
      map['remind_before'] = Variable<int>(remindBefore);
    }
    {
      map['meal_reminders'] = Variable<String>(
        $SettingsTable.$convertermealReminders.toSql(mealReminders),
      );
    }
    if (!nullToAbsent || darkMode != null) {
      map['dark_mode'] = Variable<bool>(darkMode);
    }
    map['english'] = Variable<bool>(english);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      id: Value(id),
      meals: Value(meals),
      daysBeforeRepeat: Value(daysBeforeRepeat),
      welcomed: Value(welcomed),
      chooseReminder: chooseReminder == null && nullToAbsent
          ? const Value.absent()
          : Value(chooseReminder),
      listReminder: listReminder == null && nullToAbsent
          ? const Value.absent()
          : Value(listReminder),
      mealTimes: Value(mealTimes),
      remindBefore: remindBefore == null && nullToAbsent
          ? const Value.absent()
          : Value(remindBefore),
      mealReminders: Value(mealReminders),
      darkMode: darkMode == null && nullToAbsent
          ? const Value.absent()
          : Value(darkMode),
      english: Value(english),
    );
  }

  factory FamilySettings.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FamilySettings(
      id: serializer.fromJson<int>(json['id']),
      meals: serializer.fromJson<Set<Meal>>(json['meals']),
      daysBeforeRepeat: serializer.fromJson<int>(json['daysBeforeRepeat']),
      welcomed: serializer.fromJson<bool>(json['welcomed']),
      chooseReminder: serializer.fromJson<int?>(json['chooseReminder']),
      listReminder: serializer.fromJson<int?>(json['listReminder']),
      mealTimes: serializer.fromJson<Map<Meal, int>>(json['mealTimes']),
      remindBefore: serializer.fromJson<int?>(json['remindBefore']),
      mealReminders: serializer.fromJson<Set<Meal>>(json['mealReminders']),
      darkMode: serializer.fromJson<bool?>(json['darkMode']),
      english: serializer.fromJson<bool>(json['english']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'meals': serializer.toJson<Set<Meal>>(meals),
      'daysBeforeRepeat': serializer.toJson<int>(daysBeforeRepeat),
      'welcomed': serializer.toJson<bool>(welcomed),
      'chooseReminder': serializer.toJson<int?>(chooseReminder),
      'listReminder': serializer.toJson<int?>(listReminder),
      'mealTimes': serializer.toJson<Map<Meal, int>>(mealTimes),
      'remindBefore': serializer.toJson<int?>(remindBefore),
      'mealReminders': serializer.toJson<Set<Meal>>(mealReminders),
      'darkMode': serializer.toJson<bool?>(darkMode),
      'english': serializer.toJson<bool>(english),
    };
  }

  FamilySettings copyWith({
    int? id,
    Set<Meal>? meals,
    int? daysBeforeRepeat,
    bool? welcomed,
    Value<int?> chooseReminder = const Value.absent(),
    Value<int?> listReminder = const Value.absent(),
    Map<Meal, int>? mealTimes,
    Value<int?> remindBefore = const Value.absent(),
    Set<Meal>? mealReminders,
    Value<bool?> darkMode = const Value.absent(),
    bool? english,
  }) => FamilySettings(
    id: id ?? this.id,
    meals: meals ?? this.meals,
    daysBeforeRepeat: daysBeforeRepeat ?? this.daysBeforeRepeat,
    welcomed: welcomed ?? this.welcomed,
    chooseReminder: chooseReminder.present
        ? chooseReminder.value
        : this.chooseReminder,
    listReminder: listReminder.present ? listReminder.value : this.listReminder,
    mealTimes: mealTimes ?? this.mealTimes,
    remindBefore: remindBefore.present ? remindBefore.value : this.remindBefore,
    mealReminders: mealReminders ?? this.mealReminders,
    darkMode: darkMode.present ? darkMode.value : this.darkMode,
    english: english ?? this.english,
  );
  FamilySettings copyWithCompanion(SettingsCompanion data) {
    return FamilySettings(
      id: data.id.present ? data.id.value : this.id,
      meals: data.meals.present ? data.meals.value : this.meals,
      daysBeforeRepeat: data.daysBeforeRepeat.present
          ? data.daysBeforeRepeat.value
          : this.daysBeforeRepeat,
      welcomed: data.welcomed.present ? data.welcomed.value : this.welcomed,
      chooseReminder: data.chooseReminder.present
          ? data.chooseReminder.value
          : this.chooseReminder,
      listReminder: data.listReminder.present
          ? data.listReminder.value
          : this.listReminder,
      mealTimes: data.mealTimes.present ? data.mealTimes.value : this.mealTimes,
      remindBefore: data.remindBefore.present
          ? data.remindBefore.value
          : this.remindBefore,
      mealReminders: data.mealReminders.present
          ? data.mealReminders.value
          : this.mealReminders,
      darkMode: data.darkMode.present ? data.darkMode.value : this.darkMode,
      english: data.english.present ? data.english.value : this.english,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FamilySettings(')
          ..write('id: $id, ')
          ..write('meals: $meals, ')
          ..write('daysBeforeRepeat: $daysBeforeRepeat, ')
          ..write('welcomed: $welcomed, ')
          ..write('chooseReminder: $chooseReminder, ')
          ..write('listReminder: $listReminder, ')
          ..write('mealTimes: $mealTimes, ')
          ..write('remindBefore: $remindBefore, ')
          ..write('mealReminders: $mealReminders, ')
          ..write('darkMode: $darkMode, ')
          ..write('english: $english')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    meals,
    daysBeforeRepeat,
    welcomed,
    chooseReminder,
    listReminder,
    mealTimes,
    remindBefore,
    mealReminders,
    darkMode,
    english,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FamilySettings &&
          other.id == this.id &&
          other.meals == this.meals &&
          other.daysBeforeRepeat == this.daysBeforeRepeat &&
          other.welcomed == this.welcomed &&
          other.chooseReminder == this.chooseReminder &&
          other.listReminder == this.listReminder &&
          other.mealTimes == this.mealTimes &&
          other.remindBefore == this.remindBefore &&
          other.mealReminders == this.mealReminders &&
          other.darkMode == this.darkMode &&
          other.english == this.english);
}

class SettingsCompanion extends UpdateCompanion<FamilySettings> {
  final Value<int> id;
  final Value<Set<Meal>> meals;
  final Value<int> daysBeforeRepeat;
  final Value<bool> welcomed;
  final Value<int?> chooseReminder;
  final Value<int?> listReminder;
  final Value<Map<Meal, int>> mealTimes;
  final Value<int?> remindBefore;
  final Value<Set<Meal>> mealReminders;
  final Value<bool?> darkMode;
  final Value<bool> english;
  const SettingsCompanion({
    this.id = const Value.absent(),
    this.meals = const Value.absent(),
    this.daysBeforeRepeat = const Value.absent(),
    this.welcomed = const Value.absent(),
    this.chooseReminder = const Value.absent(),
    this.listReminder = const Value.absent(),
    this.mealTimes = const Value.absent(),
    this.remindBefore = const Value.absent(),
    this.mealReminders = const Value.absent(),
    this.darkMode = const Value.absent(),
    this.english = const Value.absent(),
  });
  SettingsCompanion.insert({
    this.id = const Value.absent(),
    this.meals = const Value.absent(),
    this.daysBeforeRepeat = const Value.absent(),
    this.welcomed = const Value.absent(),
    this.chooseReminder = const Value.absent(),
    this.listReminder = const Value.absent(),
    this.mealTimes = const Value.absent(),
    this.remindBefore = const Value.absent(),
    this.mealReminders = const Value.absent(),
    this.darkMode = const Value.absent(),
    this.english = const Value.absent(),
  });
  static Insertable<FamilySettings> custom({
    Expression<int>? id,
    Expression<String>? meals,
    Expression<int>? daysBeforeRepeat,
    Expression<bool>? welcomed,
    Expression<int>? chooseReminder,
    Expression<int>? listReminder,
    Expression<String>? mealTimes,
    Expression<int>? remindBefore,
    Expression<String>? mealReminders,
    Expression<bool>? darkMode,
    Expression<bool>? english,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (meals != null) 'meals': meals,
      if (daysBeforeRepeat != null) 'days_before_repeat': daysBeforeRepeat,
      if (welcomed != null) 'welcomed': welcomed,
      if (chooseReminder != null) 'choose_reminder': chooseReminder,
      if (listReminder != null) 'list_reminder': listReminder,
      if (mealTimes != null) 'meal_times': mealTimes,
      if (remindBefore != null) 'remind_before': remindBefore,
      if (mealReminders != null) 'meal_reminders': mealReminders,
      if (darkMode != null) 'dark_mode': darkMode,
      if (english != null) 'english': english,
    });
  }

  SettingsCompanion copyWith({
    Value<int>? id,
    Value<Set<Meal>>? meals,
    Value<int>? daysBeforeRepeat,
    Value<bool>? welcomed,
    Value<int?>? chooseReminder,
    Value<int?>? listReminder,
    Value<Map<Meal, int>>? mealTimes,
    Value<int?>? remindBefore,
    Value<Set<Meal>>? mealReminders,
    Value<bool?>? darkMode,
    Value<bool>? english,
  }) {
    return SettingsCompanion(
      id: id ?? this.id,
      meals: meals ?? this.meals,
      daysBeforeRepeat: daysBeforeRepeat ?? this.daysBeforeRepeat,
      welcomed: welcomed ?? this.welcomed,
      chooseReminder: chooseReminder ?? this.chooseReminder,
      listReminder: listReminder ?? this.listReminder,
      mealTimes: mealTimes ?? this.mealTimes,
      remindBefore: remindBefore ?? this.remindBefore,
      mealReminders: mealReminders ?? this.mealReminders,
      darkMode: darkMode ?? this.darkMode,
      english: english ?? this.english,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (meals.present) {
      map['meals'] = Variable<String>(
        $SettingsTable.$convertermeals.toSql(meals.value),
      );
    }
    if (daysBeforeRepeat.present) {
      map['days_before_repeat'] = Variable<int>(daysBeforeRepeat.value);
    }
    if (welcomed.present) {
      map['welcomed'] = Variable<bool>(welcomed.value);
    }
    if (chooseReminder.present) {
      map['choose_reminder'] = Variable<int>(chooseReminder.value);
    }
    if (listReminder.present) {
      map['list_reminder'] = Variable<int>(listReminder.value);
    }
    if (mealTimes.present) {
      map['meal_times'] = Variable<String>(
        $SettingsTable.$convertermealTimes.toSql(mealTimes.value),
      );
    }
    if (remindBefore.present) {
      map['remind_before'] = Variable<int>(remindBefore.value);
    }
    if (mealReminders.present) {
      map['meal_reminders'] = Variable<String>(
        $SettingsTable.$convertermealReminders.toSql(mealReminders.value),
      );
    }
    if (darkMode.present) {
      map['dark_mode'] = Variable<bool>(darkMode.value);
    }
    if (english.present) {
      map['english'] = Variable<bool>(english.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('id: $id, ')
          ..write('meals: $meals, ')
          ..write('daysBeforeRepeat: $daysBeforeRepeat, ')
          ..write('welcomed: $welcomed, ')
          ..write('chooseReminder: $chooseReminder, ')
          ..write('listReminder: $listReminder, ')
          ..write('mealTimes: $mealTimes, ')
          ..write('remindBefore: $remindBefore, ')
          ..write('mealReminders: $mealReminders, ')
          ..write('darkMode: $darkMode, ')
          ..write('english: $english')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DishesTable dishes = $DishesTable(this);
  late final $MealLogsTable mealLogs = $MealLogsTable(this);
  late final $MealPlansTable mealPlans = $MealPlansTable(this);
  late final $BoughtIngredientsTable boughtIngredients =
      $BoughtIngredientsTable(this);
  late final $ExtraGroceriesTable extraGroceries = $ExtraGroceriesTable(this);
  late final $VotesTable votes = $VotesTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    dishes,
    mealLogs,
    mealPlans,
    boughtIngredients,
    extraGroceries,
    votes,
    settings,
  ];
}

typedef $$DishesTableCreateCompanionBuilder = DishesCompanion Function({
  Value<int> id,
  required String name,
  required String nameKey,
  required Set<Meal> meals,
  required MainIngredient mainIngredient,
  required CookingStyle style,
  Value<bool> favorite,
  Value<bool> hidden,
  Value<List<String>> ingredients,
  Value<String?> starterKey,
});
typedef $$DishesTableUpdateCompanionBuilder = DishesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> nameKey,
  Value<Set<Meal>> meals,
  Value<MainIngredient> mainIngredient,
  Value<CookingStyle> style,
  Value<bool> favorite,
  Value<bool> hidden,
  Value<List<String>> ingredients,
  Value<String?> starterKey,
});

final class $$DishesTableReferences
    extends BaseReferences<_$AppDatabase, $DishesTable, Dish> {
  $$DishesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MealLogsTable, List<MealLog>> _mealLogsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.mealLogs,
    aliasName: 'dishes__id__meal_logs__dish',
  );

  $$MealLogsTableProcessedTableManager get mealLogsRefs {
    final manager = $$MealLogsTableTableManager(
      $_db,
      $_db.mealLogs,
    ).filter((f) => f.dish.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_mealLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MealPlansTable, List<MealPlan>>
  _mealPlansRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mealPlans,
    aliasName: 'dishes__id__meal_plans__dish',
  );

  $$MealPlansTableProcessedTableManager get mealPlansRefs {
    final manager = $$MealPlansTableTableManager(
      $_db,
      $_db.mealPlans,
    ).filter((f) => f.dish.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_mealPlansRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$VotesTable, List<Vote>> _votesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.votes,
    aliasName: 'dishes__id__votes__dish',
  );

  $$VotesTableProcessedTableManager get votesRefs {
    final manager = $$VotesTableTableManager(
      $_db,
      $_db.votes,
    ).filter((f) => f.dish.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_votesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DishesTableFilterComposer
    extends Composer<_$AppDatabase, $DishesTable> {
  $$DishesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameKey => $composableBuilder(
    column: $table.nameKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Set<Meal>, Set<Meal>, String> get meals =>
      $composableBuilder(
        column: $table.meals,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<MainIngredient, MainIngredient, String>
  get mainIngredient => $composableBuilder(
    column: $table.mainIngredient,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<CookingStyle, CookingStyle, String>
  get style => $composableBuilder(
    column: $table.style,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
  get ingredients => $composableBuilder(
    column: $table.ingredients,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get starterKey => $composableBuilder(
    column: $table.starterKey,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> mealLogsRefs(
    Expression<bool> Function($$MealLogsTableFilterComposer f) f,
  ) {
    final $$MealLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mealLogs,
      getReferencedColumn: (t) => t.dish,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealLogsTableFilterComposer(
            $db: $db,
            $table: $db.mealLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> mealPlansRefs(
    Expression<bool> Function($$MealPlansTableFilterComposer f) f,
  ) {
    final $$MealPlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mealPlans,
      getReferencedColumn: (t) => t.dish,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealPlansTableFilterComposer(
            $db: $db,
            $table: $db.mealPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> votesRefs(
    Expression<bool> Function($$VotesTableFilterComposer f) f,
  ) {
    final $$VotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.votes,
      getReferencedColumn: (t) => t.dish,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VotesTableFilterComposer(
            $db: $db,
            $table: $db.votes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DishesTableOrderingComposer
    extends Composer<_$AppDatabase, $DishesTable> {
  $$DishesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameKey => $composableBuilder(
    column: $table.nameKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meals => $composableBuilder(
    column: $table.meals,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mainIngredient => $composableBuilder(
    column: $table.mainIngredient,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get style => $composableBuilder(
    column: $table.style,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favorite => $composableBuilder(
    column: $table.favorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ingredients => $composableBuilder(
    column: $table.ingredients,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get starterKey => $composableBuilder(
    column: $table.starterKey,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DishesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DishesTable> {
  $$DishesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get nameKey =>
      $composableBuilder(column: $table.nameKey, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Set<Meal>, String> get meals =>
      $composableBuilder(column: $table.meals, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MainIngredient, String> get mainIngredient =>
      $composableBuilder(
        column: $table.mainIngredient,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<CookingStyle, String> get style =>
      $composableBuilder(column: $table.style, builder: (column) => column);

  GeneratedColumn<bool> get favorite =>
      $composableBuilder(column: $table.favorite, builder: (column) => column);

  GeneratedColumn<bool> get hidden =>
      $composableBuilder(column: $table.hidden, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get ingredients =>
      $composableBuilder(
        column: $table.ingredients,
        builder: (column) => column,
      );

  GeneratedColumn<String> get starterKey => $composableBuilder(
    column: $table.starterKey,
    builder: (column) => column,
  );

  Expression<T> mealLogsRefs<T extends Object>(
    Expression<T> Function($$MealLogsTableAnnotationComposer a) f,
  ) {
    final $$MealLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mealLogs,
      getReferencedColumn: (t) => t.dish,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.mealLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> mealPlansRefs<T extends Object>(
    Expression<T> Function($$MealPlansTableAnnotationComposer a) f,
  ) {
    final $$MealPlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mealPlans,
      getReferencedColumn: (t) => t.dish,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealPlansTableAnnotationComposer(
            $db: $db,
            $table: $db.mealPlans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> votesRefs<T extends Object>(
    Expression<T> Function($$VotesTableAnnotationComposer a) f,
  ) {
    final $$VotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.votes,
      getReferencedColumn: (t) => t.dish,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VotesTableAnnotationComposer(
            $db: $db,
            $table: $db.votes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DishesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DishesTable,
          Dish,
          $$DishesTableFilterComposer,
          $$DishesTableOrderingComposer,
          $$DishesTableAnnotationComposer,
          $$DishesTableCreateCompanionBuilder,
          $$DishesTableUpdateCompanionBuilder,
          (Dish, $$DishesTableReferences),
          Dish,
          PrefetchHooks Function({
            bool mealLogsRefs,
            bool mealPlansRefs,
            bool votesRefs,
          })
        > {
  $$DishesTableTableManager(_$AppDatabase db, $DishesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DishesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DishesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DishesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> nameKey = const Value.absent(),
                Value<Set<Meal>> meals = const Value.absent(),
                Value<MainIngredient> mainIngredient = const Value.absent(),
                Value<CookingStyle> style = const Value.absent(),
                Value<bool> favorite = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
                Value<List<String>> ingredients = const Value.absent(),
                Value<String?> starterKey = const Value.absent(),
              }) => DishesCompanion(
                id: id,
                name: name,
                nameKey: nameKey,
                meals: meals,
                mainIngredient: mainIngredient,
                style: style,
                favorite: favorite,
                hidden: hidden,
                ingredients: ingredients,
                starterKey: starterKey,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String nameKey,
                required Set<Meal> meals,
                required MainIngredient mainIngredient,
                required CookingStyle style,
                Value<bool> favorite = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
                Value<List<String>> ingredients = const Value.absent(),
                Value<String?> starterKey = const Value.absent(),
              }) => DishesCompanion.insert(
                id: id,
                name: name,
                nameKey: nameKey,
                meals: meals,
                mainIngredient: mainIngredient,
                style: style,
                favorite: favorite,
                hidden: hidden,
                ingredients: ingredients,
                starterKey: starterKey,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DishesTable, Dish>(table),
                  $$DishesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                mealLogsRefs = false,
                mealPlansRefs = false,
                votesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (mealLogsRefs) db.mealLogs,
                    if (mealPlansRefs) db.mealPlans,
                    if (votesRefs) db.votes,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (mealLogsRefs)
                        await $_getPrefetchedDataByColumns<
                          Dish,
                          $DishesTable,
                          MealLog,
                          $MealLogsTable
                        >(
                          currentTable: table,
                          referencedTable: $$DishesTableReferences
                              ._mealLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DishesTableReferences(
                                db,
                                table,
                                p0,
                              ).mealLogsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'dish',
                          typedResults: items,
                        ),
                      if (mealPlansRefs)
                        await $_getPrefetchedDataByColumns<
                          Dish,
                          $DishesTable,
                          MealPlan,
                          $MealPlansTable
                        >(
                          currentTable: table,
                          referencedTable: $$DishesTableReferences
                              ._mealPlansRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DishesTableReferences(
                                db,
                                table,
                                p0,
                              ).mealPlansRefs,
                          currentColumn: 'id',
                          referencedColumn: 'dish',
                          typedResults: items,
                        ),
                      if (votesRefs)
                        await $_getPrefetchedDataByColumns<
                          Dish,
                          $DishesTable,
                          Vote,
                          $VotesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DishesTableReferences
                              ._votesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DishesTableReferences(db, table, p0).votesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'dish',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DishesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DishesTable,
      Dish,
      $$DishesTableFilterComposer,
      $$DishesTableOrderingComposer,
      $$DishesTableAnnotationComposer,
      $$DishesTableCreateCompanionBuilder,
      $$DishesTableUpdateCompanionBuilder,
      (Dish, $$DishesTableReferences),
      Dish,
      PrefetchHooks Function({
        bool mealLogsRefs,
        bool mealPlansRefs,
        bool votesRefs,
      })
    >;
typedef $$MealLogsTableCreateCompanionBuilder = MealLogsCompanion Function({
  Value<int> id,
  required int dish,
  required DateTime day,
  required Meal meal,
  Value<bool> leftover,
  Value<int?> pesos,
});
typedef $$MealLogsTableUpdateCompanionBuilder = MealLogsCompanion Function({
  Value<int> id,
  Value<int> dish,
  Value<DateTime> day,
  Value<Meal> meal,
  Value<bool> leftover,
  Value<int?> pesos,
});

final class $$MealLogsTableReferences
    extends BaseReferences<_$AppDatabase, $MealLogsTable, MealLog> {
  $$MealLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DishesTable _dishTable(_$AppDatabase db) =>
      db.dishes.createAlias('meal_logs__dish__dishes__id');

  $$DishesTableProcessedTableManager get dish {
    final $_column = $_itemColumn<int>('dish')!;

    final manager = $$DishesTableTableManager(
      $_db,
      $_db.dishes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_dishTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MealLogsTableFilterComposer
    extends Composer<_$AppDatabase, $MealLogsTable> {
  $$MealLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get day =>
      $composableBuilder(
        column: $table.day,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Meal, Meal, String> get meal =>
      $composableBuilder(
        column: $table.meal,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get leftover => $composableBuilder(
    column: $table.leftover,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pesos => $composableBuilder(
    column: $table.pesos,
    builder: (column) => ColumnFilters(column),
  );

  $$DishesTableFilterComposer get dish {
    final $$DishesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dish,
      referencedTable: $db.dishes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DishesTableFilterComposer(
            $db: $db,
            $table: $db.dishes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MealLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $MealLogsTable> {
  $$MealLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meal => $composableBuilder(
    column: $table.meal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get leftover => $composableBuilder(
    column: $table.leftover,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pesos => $composableBuilder(
    column: $table.pesos,
    builder: (column) => ColumnOrderings(column),
  );

  $$DishesTableOrderingComposer get dish {
    final $$DishesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dish,
      referencedTable: $db.dishes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DishesTableOrderingComposer(
            $db: $db,
            $table: $db.dishes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MealLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MealLogsTable> {
  $$MealLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Meal, String> get meal =>
      $composableBuilder(column: $table.meal, builder: (column) => column);

  GeneratedColumn<bool> get leftover =>
      $composableBuilder(column: $table.leftover, builder: (column) => column);

  GeneratedColumn<int> get pesos =>
      $composableBuilder(column: $table.pesos, builder: (column) => column);

  $$DishesTableAnnotationComposer get dish {
    final $$DishesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dish,
      referencedTable: $db.dishes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DishesTableAnnotationComposer(
            $db: $db,
            $table: $db.dishes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MealLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MealLogsTable,
          MealLog,
          $$MealLogsTableFilterComposer,
          $$MealLogsTableOrderingComposer,
          $$MealLogsTableAnnotationComposer,
          $$MealLogsTableCreateCompanionBuilder,
          $$MealLogsTableUpdateCompanionBuilder,
          (MealLog, $$MealLogsTableReferences),
          MealLog,
          PrefetchHooks Function({bool dish})
        > {
  $$MealLogsTableTableManager(_$AppDatabase db, $MealLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MealLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MealLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MealLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> dish = const Value.absent(),
                Value<DateTime> day = const Value.absent(),
                Value<Meal> meal = const Value.absent(),
                Value<bool> leftover = const Value.absent(),
                Value<int?> pesos = const Value.absent(),
              }) => MealLogsCompanion(
                id: id,
                dish: dish,
                day: day,
                meal: meal,
                leftover: leftover,
                pesos: pesos,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int dish,
                required DateTime day,
                required Meal meal,
                Value<bool> leftover = const Value.absent(),
                Value<int?> pesos = const Value.absent(),
              }) => MealLogsCompanion.insert(
                id: id,
                dish: dish,
                day: day,
                meal: meal,
                leftover: leftover,
                pesos: pesos,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MealLogsTable, MealLog>(table),
                  $$MealLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({dish = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (dish) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.dish,
                        referencedTable: $$MealLogsTableReferences._dishTable(
                          db,
                        ),
                        referencedColumn: $$MealLogsTableReferences
                            ._dishTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MealLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MealLogsTable,
      MealLog,
      $$MealLogsTableFilterComposer,
      $$MealLogsTableOrderingComposer,
      $$MealLogsTableAnnotationComposer,
      $$MealLogsTableCreateCompanionBuilder,
      $$MealLogsTableUpdateCompanionBuilder,
      (MealLog, $$MealLogsTableReferences),
      MealLog,
      PrefetchHooks Function({bool dish})
    >;
typedef $$MealPlansTableCreateCompanionBuilder = MealPlansCompanion Function({
  required DateTime day,
  required Meal meal,
  required int dish,
  Value<int> rowid,
});
typedef $$MealPlansTableUpdateCompanionBuilder = MealPlansCompanion Function({
  Value<DateTime> day,
  Value<Meal> meal,
  Value<int> dish,
  Value<int> rowid,
});

final class $$MealPlansTableReferences
    extends BaseReferences<_$AppDatabase, $MealPlansTable, MealPlan> {
  $$MealPlansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DishesTable _dishTable(_$AppDatabase db) =>
      db.dishes.createAlias('meal_plans__dish__dishes__id');

  $$DishesTableProcessedTableManager get dish {
    final $_column = $_itemColumn<int>('dish')!;

    final manager = $$DishesTableTableManager(
      $_db,
      $_db.dishes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_dishTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MealPlansTableFilterComposer
    extends Composer<_$AppDatabase, $MealPlansTable> {
  $$MealPlansTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get day =>
      $composableBuilder(
        column: $table.day,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Meal, Meal, String> get meal =>
      $composableBuilder(
        column: $table.meal,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$DishesTableFilterComposer get dish {
    final $$DishesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dish,
      referencedTable: $db.dishes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DishesTableFilterComposer(
            $db: $db,
            $table: $db.dishes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MealPlansTableOrderingComposer
    extends Composer<_$AppDatabase, $MealPlansTable> {
  $$MealPlansTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meal => $composableBuilder(
    column: $table.meal,
    builder: (column) => ColumnOrderings(column),
  );

  $$DishesTableOrderingComposer get dish {
    final $$DishesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dish,
      referencedTable: $db.dishes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DishesTableOrderingComposer(
            $db: $db,
            $table: $db.dishes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MealPlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $MealPlansTable> {
  $$MealPlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<DateTime, String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Meal, String> get meal =>
      $composableBuilder(column: $table.meal, builder: (column) => column);

  $$DishesTableAnnotationComposer get dish {
    final $$DishesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dish,
      referencedTable: $db.dishes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DishesTableAnnotationComposer(
            $db: $db,
            $table: $db.dishes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MealPlansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MealPlansTable,
          MealPlan,
          $$MealPlansTableFilterComposer,
          $$MealPlansTableOrderingComposer,
          $$MealPlansTableAnnotationComposer,
          $$MealPlansTableCreateCompanionBuilder,
          $$MealPlansTableUpdateCompanionBuilder,
          (MealPlan, $$MealPlansTableReferences),
          MealPlan,
          PrefetchHooks Function({bool dish})
        > {
  $$MealPlansTableTableManager(_$AppDatabase db, $MealPlansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MealPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MealPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MealPlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> day = const Value.absent(),
                Value<Meal> meal = const Value.absent(),
                Value<int> dish = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MealPlansCompanion(
                day: day,
                meal: meal,
                dish: dish,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime day,
                required Meal meal,
                required int dish,
                Value<int> rowid = const Value.absent(),
              }) => MealPlansCompanion.insert(
                day: day,
                meal: meal,
                dish: dish,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MealPlansTable, MealPlan>(table),
                  $$MealPlansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({dish = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (dish) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.dish,
                        referencedTable: $$MealPlansTableReferences._dishTable(
                          db,
                        ),
                        referencedColumn: $$MealPlansTableReferences
                            ._dishTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MealPlansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MealPlansTable,
      MealPlan,
      $$MealPlansTableFilterComposer,
      $$MealPlansTableOrderingComposer,
      $$MealPlansTableAnnotationComposer,
      $$MealPlansTableCreateCompanionBuilder,
      $$MealPlansTableUpdateCompanionBuilder,
      (MealPlan, $$MealPlansTableReferences),
      MealPlan,
      PrefetchHooks Function({bool dish})
    >;
typedef $$BoughtIngredientsTableCreateCompanionBuilder =
    BoughtIngredientsCompanion Function({
      required String key,
      required DateTime until,
      Value<int> rowid,
    });
typedef $$BoughtIngredientsTableUpdateCompanionBuilder =
    BoughtIngredientsCompanion Function({
      Value<String> key,
      Value<DateTime> until,
      Value<int> rowid,
    });

class $$BoughtIngredientsTableFilterComposer
    extends Composer<_$AppDatabase, $BoughtIngredientsTable> {
  $$BoughtIngredientsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get until =>
      $composableBuilder(
        column: $table.until,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$BoughtIngredientsTableOrderingComposer
    extends Composer<_$AppDatabase, $BoughtIngredientsTable> {
  $$BoughtIngredientsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get until => $composableBuilder(
    column: $table.until,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BoughtIngredientsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BoughtIngredientsTable> {
  $$BoughtIngredientsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, String> get until =>
      $composableBuilder(column: $table.until, builder: (column) => column);
}

class $$BoughtIngredientsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BoughtIngredientsTable,
          BoughtIngredient,
          $$BoughtIngredientsTableFilterComposer,
          $$BoughtIngredientsTableOrderingComposer,
          $$BoughtIngredientsTableAnnotationComposer,
          $$BoughtIngredientsTableCreateCompanionBuilder,
          $$BoughtIngredientsTableUpdateCompanionBuilder,
          (
            BoughtIngredient,
            BaseReferences<
              _$AppDatabase,
              $BoughtIngredientsTable,
              BoughtIngredient
            >,
          ),
          BoughtIngredient,
          PrefetchHooks Function()
        > {
  $$BoughtIngredientsTableTableManager(
    _$AppDatabase db,
    $BoughtIngredientsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BoughtIngredientsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BoughtIngredientsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BoughtIngredientsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<DateTime> until = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BoughtIngredientsCompanion(
                key: key,
                until: until,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required DateTime until,
                Value<int> rowid = const Value.absent(),
              }) => BoughtIngredientsCompanion.insert(
                key: key,
                until: until,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BoughtIngredientsTable, BoughtIngredient>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $BoughtIngredientsTable,
                    BoughtIngredient
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BoughtIngredientsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BoughtIngredientsTable,
      BoughtIngredient,
      $$BoughtIngredientsTableFilterComposer,
      $$BoughtIngredientsTableOrderingComposer,
      $$BoughtIngredientsTableAnnotationComposer,
      $$BoughtIngredientsTableCreateCompanionBuilder,
      $$BoughtIngredientsTableUpdateCompanionBuilder,
      (
        BoughtIngredient,
        BaseReferences<
          _$AppDatabase,
          $BoughtIngredientsTable,
          BoughtIngredient
        >,
      ),
      BoughtIngredient,
      PrefetchHooks Function()
    >;
typedef $$ExtraGroceriesTableCreateCompanionBuilder =
    ExtraGroceriesCompanion Function({
      Value<int> id,
      required String name,
      Value<bool> bought,
    });
typedef $$ExtraGroceriesTableUpdateCompanionBuilder =
    ExtraGroceriesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<bool> bought,
    });

class $$ExtraGroceriesTableFilterComposer
    extends Composer<_$AppDatabase, $ExtraGroceriesTable> {
  $$ExtraGroceriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get bought => $composableBuilder(
    column: $table.bought,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExtraGroceriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExtraGroceriesTable> {
  $$ExtraGroceriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get bought => $composableBuilder(
    column: $table.bought,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExtraGroceriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExtraGroceriesTable> {
  $$ExtraGroceriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get bought =>
      $composableBuilder(column: $table.bought, builder: (column) => column);
}

class $$ExtraGroceriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExtraGroceriesTable,
          ExtraGrocery,
          $$ExtraGroceriesTableFilterComposer,
          $$ExtraGroceriesTableOrderingComposer,
          $$ExtraGroceriesTableAnnotationComposer,
          $$ExtraGroceriesTableCreateCompanionBuilder,
          $$ExtraGroceriesTableUpdateCompanionBuilder,
          (
            ExtraGrocery,
            BaseReferences<_$AppDatabase, $ExtraGroceriesTable, ExtraGrocery>,
          ),
          ExtraGrocery,
          PrefetchHooks Function()
        > {
  $$ExtraGroceriesTableTableManager(
    _$AppDatabase db,
    $ExtraGroceriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExtraGroceriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExtraGroceriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExtraGroceriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<bool> bought = const Value.absent(),
          }) => ExtraGroceriesCompanion(id: id, name: name, bought: bought),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<bool> bought = const Value.absent(),
              }) => ExtraGroceriesCompanion.insert(
                id: id,
                name: name,
                bought: bought,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExtraGroceriesTable, ExtraGrocery>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ExtraGroceriesTable,
                    ExtraGrocery
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExtraGroceriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExtraGroceriesTable,
      ExtraGrocery,
      $$ExtraGroceriesTableFilterComposer,
      $$ExtraGroceriesTableOrderingComposer,
      $$ExtraGroceriesTableAnnotationComposer,
      $$ExtraGroceriesTableCreateCompanionBuilder,
      $$ExtraGroceriesTableUpdateCompanionBuilder,
      (
        ExtraGrocery,
        BaseReferences<_$AppDatabase, $ExtraGroceriesTable, ExtraGrocery>,
      ),
      ExtraGrocery,
      PrefetchHooks Function()
    >;
typedef $$VotesTableCreateCompanionBuilder = VotesCompanion Function({
  required DateTime day,
  required Meal meal,
  required int number,
  required int dish,
  Value<int> count,
  Value<int> rowid,
});
typedef $$VotesTableUpdateCompanionBuilder = VotesCompanion Function({
  Value<DateTime> day,
  Value<Meal> meal,
  Value<int> number,
  Value<int> dish,
  Value<int> count,
  Value<int> rowid,
});

final class $$VotesTableReferences
    extends BaseReferences<_$AppDatabase, $VotesTable, Vote> {
  $$VotesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DishesTable _dishTable(_$AppDatabase db) =>
      db.dishes.createAlias('votes__dish__dishes__id');

  $$DishesTableProcessedTableManager get dish {
    final $_column = $_itemColumn<int>('dish')!;

    final manager = $$DishesTableTableManager(
      $_db,
      $_db.dishes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_dishTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$VotesTableFilterComposer extends Composer<_$AppDatabase, $VotesTable> {
  $$VotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<DateTime, DateTime, String> get day =>
      $composableBuilder(
        column: $table.day,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Meal, Meal, String> get meal =>
      $composableBuilder(
        column: $table.meal,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );

  $$DishesTableFilterComposer get dish {
    final $$DishesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dish,
      referencedTable: $db.dishes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DishesTableFilterComposer(
            $db: $db,
            $table: $db.dishes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VotesTableOrderingComposer
    extends Composer<_$AppDatabase, $VotesTable> {
  $$VotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meal => $composableBuilder(
    column: $table.meal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );

  $$DishesTableOrderingComposer get dish {
    final $$DishesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dish,
      referencedTable: $db.dishes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DishesTableOrderingComposer(
            $db: $db,
            $table: $db.dishes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $VotesTable> {
  $$VotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<DateTime, String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Meal, String> get meal =>
      $composableBuilder(column: $table.meal, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);

  $$DishesTableAnnotationComposer get dish {
    final $$DishesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dish,
      referencedTable: $db.dishes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DishesTableAnnotationComposer(
            $db: $db,
            $table: $db.dishes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VotesTable,
          Vote,
          $$VotesTableFilterComposer,
          $$VotesTableOrderingComposer,
          $$VotesTableAnnotationComposer,
          $$VotesTableCreateCompanionBuilder,
          $$VotesTableUpdateCompanionBuilder,
          (Vote, $$VotesTableReferences),
          Vote,
          PrefetchHooks Function({bool dish})
        > {
  $$VotesTableTableManager(_$AppDatabase db, $VotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> day = const Value.absent(),
                Value<Meal> meal = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<int> dish = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VotesCompanion(
                day: day,
                meal: meal,
                number: number,
                dish: dish,
                count: count,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime day,
                required Meal meal,
                required int number,
                required int dish,
                Value<int> count = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VotesCompanion.insert(
                day: day,
                meal: meal,
                number: number,
                dish: dish,
                count: count,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VotesTable, Vote>(table),
                  $$VotesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({dish = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (dish) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.dish,
                        referencedTable: $$VotesTableReferences._dishTable(db),
                        referencedColumn: $$VotesTableReferences
                            ._dishTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$VotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VotesTable,
      Vote,
      $$VotesTableFilterComposer,
      $$VotesTableOrderingComposer,
      $$VotesTableAnnotationComposer,
      $$VotesTableCreateCompanionBuilder,
      $$VotesTableUpdateCompanionBuilder,
      (Vote, $$VotesTableReferences),
      Vote,
      PrefetchHooks Function({bool dish})
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  Value<int> id,
  Value<Set<Meal>> meals,
  Value<int> daysBeforeRepeat,
  Value<bool> welcomed,
  Value<int?> chooseReminder,
  Value<int?> listReminder,
  Value<Map<Meal, int>> mealTimes,
  Value<int?> remindBefore,
  Value<Set<Meal>> mealReminders,
  Value<bool?> darkMode,
  Value<bool> english,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<int> id,
  Value<Set<Meal>> meals,
  Value<int> daysBeforeRepeat,
  Value<bool> welcomed,
  Value<int?> chooseReminder,
  Value<int?> listReminder,
  Value<Map<Meal, int>> mealTimes,
  Value<int?> remindBefore,
  Value<Set<Meal>> mealReminders,
  Value<bool?> darkMode,
  Value<bool> english,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Set<Meal>, Set<Meal>, String> get meals =>
      $composableBuilder(
        column: $table.meals,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get daysBeforeRepeat => $composableBuilder(
    column: $table.daysBeforeRepeat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get welcomed => $composableBuilder(
    column: $table.welcomed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chooseReminder => $composableBuilder(
    column: $table.chooseReminder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get listReminder => $composableBuilder(
    column: $table.listReminder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Map<Meal, int>, Map<Meal, int>, String>
  get mealTimes => $composableBuilder(
    column: $table.mealTimes,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get remindBefore => $composableBuilder(
    column: $table.remindBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Set<Meal>, Set<Meal>, String>
  get mealReminders => $composableBuilder(
    column: $table.mealReminders,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get darkMode => $composableBuilder(
    column: $table.darkMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get english => $composableBuilder(
    column: $table.english,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meals => $composableBuilder(
    column: $table.meals,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get daysBeforeRepeat => $composableBuilder(
    column: $table.daysBeforeRepeat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get welcomed => $composableBuilder(
    column: $table.welcomed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chooseReminder => $composableBuilder(
    column: $table.chooseReminder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get listReminder => $composableBuilder(
    column: $table.listReminder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mealTimes => $composableBuilder(
    column: $table.mealTimes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remindBefore => $composableBuilder(
    column: $table.remindBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mealReminders => $composableBuilder(
    column: $table.mealReminders,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get darkMode => $composableBuilder(
    column: $table.darkMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get english => $composableBuilder(
    column: $table.english,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Set<Meal>, String> get meals =>
      $composableBuilder(column: $table.meals, builder: (column) => column);

  GeneratedColumn<int> get daysBeforeRepeat => $composableBuilder(
    column: $table.daysBeforeRepeat,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get welcomed =>
      $composableBuilder(column: $table.welcomed, builder: (column) => column);

  GeneratedColumn<int> get chooseReminder => $composableBuilder(
    column: $table.chooseReminder,
    builder: (column) => column,
  );

  GeneratedColumn<int> get listReminder => $composableBuilder(
    column: $table.listReminder,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Map<Meal, int>, String> get mealTimes =>
      $composableBuilder(column: $table.mealTimes, builder: (column) => column);

  GeneratedColumn<int> get remindBefore => $composableBuilder(
    column: $table.remindBefore,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Set<Meal>, String> get mealReminders =>
      $composableBuilder(
        column: $table.mealReminders,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get darkMode =>
      $composableBuilder(column: $table.darkMode, builder: (column) => column);

  GeneratedColumn<bool> get english =>
      $composableBuilder(column: $table.english, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          FamilySettings,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            FamilySettings,
            BaseReferences<_$AppDatabase, $SettingsTable, FamilySettings>,
          ),
          FamilySettings,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<Set<Meal>> meals = const Value.absent(),
                Value<int> daysBeforeRepeat = const Value.absent(),
                Value<bool> welcomed = const Value.absent(),
                Value<int?> chooseReminder = const Value.absent(),
                Value<int?> listReminder = const Value.absent(),
                Value<Map<Meal, int>> mealTimes = const Value.absent(),
                Value<int?> remindBefore = const Value.absent(),
                Value<Set<Meal>> mealReminders = const Value.absent(),
                Value<bool?> darkMode = const Value.absent(),
                Value<bool> english = const Value.absent(),
              }) => SettingsCompanion(
                id: id,
                meals: meals,
                daysBeforeRepeat: daysBeforeRepeat,
                welcomed: welcomed,
                chooseReminder: chooseReminder,
                listReminder: listReminder,
                mealTimes: mealTimes,
                remindBefore: remindBefore,
                mealReminders: mealReminders,
                darkMode: darkMode,
                english: english,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<Set<Meal>> meals = const Value.absent(),
                Value<int> daysBeforeRepeat = const Value.absent(),
                Value<bool> welcomed = const Value.absent(),
                Value<int?> chooseReminder = const Value.absent(),
                Value<int?> listReminder = const Value.absent(),
                Value<Map<Meal, int>> mealTimes = const Value.absent(),
                Value<int?> remindBefore = const Value.absent(),
                Value<Set<Meal>> mealReminders = const Value.absent(),
                Value<bool?> darkMode = const Value.absent(),
                Value<bool> english = const Value.absent(),
              }) => SettingsCompanion.insert(
                id: id,
                meals: meals,
                daysBeforeRepeat: daysBeforeRepeat,
                welcomed: welcomed,
                chooseReminder: chooseReminder,
                listReminder: listReminder,
                mealTimes: mealTimes,
                remindBefore: remindBefore,
                mealReminders: mealReminders,
                darkMode: darkMode,
                english: english,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, FamilySettings>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, FamilySettings>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      FamilySettings,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (
        FamilySettings,
        BaseReferences<_$AppDatabase, $SettingsTable, FamilySettings>,
      ),
      FamilySettings,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$DishesTableTableManager get dishes =>
      $$DishesTableTableManager(_db, _db.dishes);
  $$MealLogsTableTableManager get mealLogs =>
      $$MealLogsTableTableManager(_db, _db.mealLogs);
  $$MealPlansTableTableManager get mealPlans =>
      $$MealPlansTableTableManager(_db, _db.mealPlans);
  $$BoughtIngredientsTableTableManager get boughtIngredients =>
      $$BoughtIngredientsTableTableManager(_db, _db.boughtIngredients);
  $$ExtraGroceriesTableTableManager get extraGroceries =>
      $$ExtraGroceriesTableTableManager(_db, _db.extraGroceries);
  $$VotesTableTableManager get votes =>
      $$VotesTableTableManager(_db, _db.votes);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
