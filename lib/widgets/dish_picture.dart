import 'package:material_ui/material_ui.dart';

import '../data/dish_types.dart';
import 'line_icon.dart';

Glyph ingredientIcon(MainIngredient ingredient) => switch (ingredient) {
  MainIngredient.baboy => Glyph.pig,
  MainIngredient.manok => Glyph.drumstick,
  MainIngredient.baka => Glyph.cow,
  MainIngredient.isda => Glyph.fish,
  MainIngredient.seafood => Glyph.shrimp,
  MainIngredient.gulay => Glyph.carrot,
  MainIngredient.itlog => Glyph.egg,
  MainIngredient.tokwaMunggo => Glyph.sprout,
  MainIngredient.noodles => Glyph.noodles,
  MainIngredient.kanin => Glyph.bowl,
  MainIngredient.tinapay => Glyph.bread,
  MainIngredient.matamis => Glyph.flan,
  MainIngredient.iba => Glyph.pot,
};

/// A soft color for behind an ingredient's icon, and a deep one of the same kind
/// for the icon itself. In the dark it is the other way around.
({Color behind, Color icon}) ingredientColors(
  MainIngredient ingredient,
  Brightness brightness,
) {
  final (double hue, double strength) = switch (ingredient) {
    MainIngredient.baboy => (350, 1),
    MainIngredient.manok => (32, 1),
    MainIngredient.baka => (18, 0.6),
    MainIngredient.isda => (205, 1),
    MainIngredient.seafood => (10, 1),
    MainIngredient.gulay => (125, 0.8),
    MainIngredient.itlog => (48, 1),
    MainIngredient.tokwaMunggo => (85, 0.9),
    MainIngredient.noodles => (40, 0.9),
    MainIngredient.kanin => (215, 0.35),
    MainIngredient.tinapay => (27, 0.7),
    MainIngredient.matamis => (322, 0.9),
    MainIngredient.iba => (265, 0.7),
  };
  Color color(double saturation, double lightness) =>
      HSLColor.fromAHSL(1, hue, saturation * strength, lightness).toColor();
  return brightness == Brightness.light
      ? (behind: color(0.75, 0.91), icon: color(0.55, 0.27))
      : (behind: color(0.35, 0.21), icon: color(0.6, 0.82));
}

Glyph styleIcon(CookingStyle style) => switch (style) {
  CookingStyle.sabaw => Glyph.soup,
  CookingStyle.sarsa => Glyph.sauce,
  CookingStyle.ginisa => Glyph.wok,
  CookingStyle.prito => Glyph.fryingPan,
  CookingStyle.ihaw => Glyph.skewer,
  CookingStyle.gata => Glyph.coconut,
  CookingStyle.iba => Glyph.dots,
};

Glyph mealIcon(Meal meal) => switch (meal) {
  Meal.almusal => Glyph.cup,
  Meal.tanghalian => Glyph.sun,
  Meal.merienda => Glyph.cookie,
  Meal.hapunan => Glyph.moon,
};

/// Shows a dish's main ingredient, so a dish is quick to spot in a list. The
/// ingredient is always written in words too.
class DishPicture extends StatelessWidget {
  const DishPicture(
    this.ingredient, {
    super.key,
    this.size = 44,
    this.done = false,
  });

  final MainIngredient ingredient;
  final double size;

  /// Adds a check for a dish that is already cooked.
  final bool done;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (:behind, :icon) = ingredientColors(ingredient, colors.brightness);
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(color: behind, shape: BoxShape.circle),
            child: LineIcon(
              ingredientIcon(ingredient),
              size: size * 0.55,
              color: icon,
            ),
          ),
          if (done)
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                ),
                child: LineIcon(Glyph.check, size: 12, color: colors.onPrimary),
              ),
            ),
        ],
      ),
    );
  }
}

/// A small dot in the place of a [DishPicture], for a day without a dish.
class NoDish extends StatelessWidget {
  const NoDish({super.key, required this.size, this.color});

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Center(
      child: Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color ?? Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
    ),
  );
}

/// An icon that takes as much room as a [DishPicture], so words line up.
class RowIcon extends StatelessWidget {
  const RowIcon(this.glyph, {super.key});

  final Glyph glyph;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 44,
    child: Center(
      child: LineIcon(
        glyph,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}

/// A green icon on soft green, for buttons and numbers.
class SoftIcon extends StatelessWidget {
  const SoftIcon(this.glyph, {super.key, this.size = 40});

  final Glyph glyph;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(size * 0.35),
      ),
      child: LineIcon(glyph, size: size * 0.55, color: colors.primary),
    );
  }
}
