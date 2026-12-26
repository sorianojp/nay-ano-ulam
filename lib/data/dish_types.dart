import '../words.dart';

/// These names are saved in the database. Labels can change, but renaming a
/// value would break dishes that are already saved.
enum Meal {
  almusal('Almusal', 'Breakfast'),
  tanghalian('Tanghalian', 'Lunch'),
  merienda('Merienda', 'Snack'),
  hapunan('Hapunan', 'Dinner');

  const Meal(this._filipino, this._english);
  final String _filipino;
  final String _english;

  String get label => tr(_filipino, _english);
}

enum MainIngredient {
  baboy('Baboy', 'Pork'),
  manok('Manok', 'Chicken'),
  baka('Baka', 'Beef'),
  isda('Isda', 'Fish'),
  seafood('Hipon at seafood', 'Seafood'),
  gulay('Gulay', 'Vegetables'),
  itlog('Itlog', 'Egg'),
  tokwaMunggo('Tokwa o munggo', 'Tofu or beans'),
  noodles('Noodles', 'Noodles'),
  kanin('Kanin o lugaw', 'Rice or porridge'),
  tinapay('Tinapay', 'Bread'),
  matamis('Matamis o kakanin', 'Sweets'),
  iba('Iba pa', 'Other');

  const MainIngredient(this._filipino, this._english);
  final String _filipino;
  final String _english;

  String get label => tr(_filipino, _english);

  /// Fits under an icon.
  String get shortLabel => switch (this) {
    seafood => tr('Hipon', 'Seafood'),
    gulay => tr('Gulay', 'Veggies'),
    tokwaMunggo => tr('Tokwa', 'Tofu'),
    kanin => tr('Kanin', 'Rice'),
    matamis => tr('Matamis', 'Sweets'),
    _ => label,
  };
}

enum CookingStyle {
  sabaw('May sabaw', 'Soup'),
  sarsa('May sarsa', 'Saucy'),
  ginisa('Ginisa', 'Stir-fried'),
  prito('Prito', 'Fried'),
  ihaw('Ihaw', 'Grilled'),
  gata('May gata', 'Coconut milk'),
  iba('Iba pa', 'Other');

  const CookingStyle(this._filipino, this._english);
  final String _filipino;
  final String _english;

  String get label => tr(_filipino, _english);
}

/// For showing one dish for a whole day.
const biggestMealFirst = [
  Meal.hapunan,
  Meal.tanghalian,
  Meal.almusal,
  Meal.merienda,
];
