/// These names are saved in the database. Labels can change, but renaming a
/// value would break dishes that are already saved.
enum Meal {
  almusal('Almusal'),
  tanghalian('Tanghalian'),
  merienda('Merienda'),
  hapunan('Hapunan');

  const Meal(this.label);
  final String label;
}

enum MainIngredient {
  baboy('Baboy'),
  manok('Manok'),
  baka('Baka'),
  isda('Isda'),
  seafood('Hipon at seafood'),
  gulay('Gulay'),
  itlog('Itlog'),
  tokwaMunggo('Tokwa o munggo'),
  noodles('Noodles'),
  kanin('Kanin o lugaw'),
  tinapay('Tinapay'),
  matamis('Matamis o kakanin'),
  iba('Iba pa');

  const MainIngredient(this.label);
  final String label;

  /// Fits under an icon.
  String get shortLabel => switch (this) {
    seafood => 'Hipon',
    tokwaMunggo => 'Tokwa',
    kanin => 'Kanin',
    matamis => 'Matamis',
    _ => label,
  };
}

enum CookingStyle {
  sabaw('May sabaw'),
  sarsa('May sarsa'),
  ginisa('Ginisa'),
  prito('Prito'),
  ihaw('Ihaw'),
  gata('May gata'),
  iba('Iba pa');

  const CookingStyle(this.label);
  final String label;
}

/// For showing one dish for a whole day.
const biggestMealFirst = [
  Meal.hapunan,
  Meal.tanghalian,
  Meal.almusal,
  Meal.merienda,
];
