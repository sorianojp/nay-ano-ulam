import 'package:material_ui/material_ui.dart';

import '../data/dish_types.dart';
import 'dish_picture.dart';
import 'line_icon.dart';

/// Chooses the meals a family plans at home. At least one always stays on.
class MealPicker extends StatelessWidget {
  const MealPicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.meals = Meal.values,
    this.times,
  });

  final Set<Meal> selected;
  final ValueChanged<Set<Meal>> onChanged;

  /// The meals to choose from.
  final List<Meal> meals;

  /// A time to show below each name.
  final Map<Meal, String>? times;

  @override
  Widget build(BuildContext context) {
    // Four columns leave no room for very large text.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.2,
      child: Row(
        children: [
          for (final meal in meals) Expanded(child: _buildMeal(context, meal)),
        ],
      ),
    );
  }

  Widget _buildMeal(BuildContext context, Meal meal) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isOn = selected.contains(meal);
    final isLast = isOn && selected.length == 1;
    return MergeSemantics(
      child: Semantics(
        checked: isOn,
        enabled: !isLast,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: isLast
              ? null
              : () => onChanged(
                  isOn ? selected.difference({meal}) : {...selected, meal},
                ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              spacing: 6,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 52,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isOn ? colors.primaryContainer : colors.surface,
                      ),
                      child: LineIcon(
                        mealIcon(meal),
                        color: isOn ? colors.primary : colors.onSurfaceVariant,
                      ),
                    ),
                    if (isOn)
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: colors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: LineIcon(
                            Glyph.check,
                            size: 12,
                            color: colors.onPrimary,
                          ),
                        ),
                      ),
                  ],
                ),
                Text(
                  meal.label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    letterSpacing: 0,
                    fontWeight: isOn ? FontWeight.w600 : FontWeight.w500,
                    color: isOn ? colors.primary : colors.onSurfaceVariant,
                  ),
                ),
                if (times?[meal] case final time?)
                  Text(
                    time,
                    style: theme.textTheme.labelMedium?.copyWith(
                      letterSpacing: 0,
                      fontWeight: FontWeight.w500,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
