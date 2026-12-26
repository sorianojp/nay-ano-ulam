import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/day.dart';
import '../data/dish_types.dart';
import '../widgets/dish_picture.dart';
import '../widgets/line_icon.dart';
import '../words.dart';

enum DishAction { edit, hide }

/// Shows what the family knows about [dish], and what can be done with it.
Future<DishAction?> showDishSheet(
  BuildContext context,
  Dish dish,
  List<MealLog> logs,
) => showModalBottomSheet<DishAction>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _DishSheet(dish, [
    for (final log in logs)
      if (log.dish == dish.id && !log.leftover) log.day,
  ]),
);

class _DishSheet extends StatelessWidget {
  const _DishSheet(this.dish, this.cookedOn);

  final Dish dish;
  final List<DateTime> cookedOn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    void close(DishAction action) => Navigator.of(context).pop(action);
    final meals = [
      for (final meal in Meal.values)
        if (dish.meals.contains(meal)) meal.label,
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: 16,
            children: [
              DishPicture(dish.mainIngredient, size: 64),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(dish.name, style: theme.textTheme.headlineSmall),
                    Text(
                      dish.kind,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildLine(context, Glyph.clock, meals.join(', ')),
          _buildLine(
            context,
            Glyph.pot,
            cookedOn.isEmpty
                ? tr(
                    'Wala pang nakalistang pagluluto',
                    'Not listed as cooked yet',
                  )
                : tr(
                    '${cookedOn.length} beses nang niluto. Huli noong '
                        '${dayLabel(cookedOn.reduce((a, b) => a.isAfter(b) ? a : b))}.',
                    'Cooked ${amount(cookedOn.length, 'time', 'times')}. Last on '
                        '${dayLabel(cookedOn.reduce((a, b) => a.isAfter(b) ? a : b))}.',
                  ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => close(DishAction.edit),
            child: Text(tr('I-edit', 'Edit')),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => close(DishAction.hide),
            child: Text(
              dish.hidden
                  ? tr('Ibalik sa listahan', 'Bring back to the list')
                  : tr('Itago', 'Hide'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLine(BuildContext context, Glyph icon, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      spacing: 12,
      children: [
        LineIcon(
          icon,
          size: 20,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
