import 'package:material_ui/material_ui.dart';

import '../data/day.dart';
import '../data/dish_types.dart';
import '../widgets/dish_picture.dart';
import '../widgets/line_icon.dart';
import '../words.dart';

/// What a day has: the main ingredient of its biggest meal, and all its dishes.
typedef DaySummary = ({
  DateTime day,
  MainIngredient? ingredient,
  bool hasVote,
  List<String> dishes,
});

/// The whole week in one row. Tapping a day shows its meals.
class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.days,
    required this.selected,
    required this.onSelected,
  });

  final List<DaySummary> days;
  final DateTime selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    // Seven days have to fit next to each other.
    maxScaleFactor: 1.2,
    child: Row(
      children: [
        for (final day in days) Expanded(child: _buildDay(context, day)),
      ],
    ),
  );

  Widget _buildDay(BuildContext context, DaySummary summary) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (:day, :ingredient, :hasVote, :dishes) = summary;
    final isSelected = day == selected;
    final color = isSelected ? colors.primary : colors.onSurfaceVariant;
    final what = dishes.isEmpty
        ? tr('wala pang ulam', 'no ulam yet')
        : dishes.join(', ');
    return Semantics(
      button: true,
      selected: isSelected,
      label: '${dayLabel(day)}: $what',
      excludeSemantics: true,
      onTap: () => onSelected(day),
      child: InkWell(
        key: ValueKey(day),
        borderRadius: BorderRadius.circular(16),
        onTap: () => onSelected(day),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: colors.primaryContainer.withValues(
              alpha: isSelected ? 1 : 0,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            spacing: 6,
            children: [
              Text(
                shortWeekday(day),
                style: theme.textTheme.labelMedium?.copyWith(
                  letterSpacing: 0,
                  color: color,
                ),
              ),
              if (ingredient != null)
                DishPicture(ingredient, size: 36)
              else
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? colors.surfaceContainerLow
                        : colors.surface,
                    shape: BoxShape.circle,
                  ),
                  child: hasVote
                      ? LineIcon(Glyph.ballot, size: 18, color: color)
                      : null,
                ),
              Text(
                '${day.day}',
                style: theme.textTheme.titleSmall?.copyWith(
                  color: isSelected ? colors.primary : colors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
