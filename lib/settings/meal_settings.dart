import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/dish_types.dart';
import '../data/meal_times.dart';
import '../widgets/dish_picture.dart';
import '../widgets/group.dart';
import 'pick_time.dart';

/// Which meals the family plans at home, and when they eat.
class MealSettings extends StatefulWidget {
  const MealSettings({super.key, required this.settings, required this.onSave});

  final FamilySettings settings;
  final ValueChanged<SettingsCompanion> onSave;

  @override
  State<MealSettings> createState() => _MealSettingsState();
}

class _MealSettingsState extends State<MealSettings> {
  @override
  Widget build(BuildContext context) =>
      Group(children: [for (final meal in Meal.values) _buildMeal(meal)]);

  /// A tap changes the time. The switch says if the family plans this meal.
  Widget _buildMeal(Meal meal) {
    final theme = Theme.of(context);
    final settings = widget.settings;
    final isOn = settings.meals.contains(meal);
    final isLast = isOn && settings.meals.length == 1;
    final name = meal.label.toLowerCase();
    return ListTile(
      key: ValueKey(meal),
      leading: RowIcon(mealIcon(meal)),
      title: Text(meal.label),
      subtitle: Text(
        isOn ? clockLabel(settings.mealTimes[meal]!) : 'Hindi pinaplano',
        style: isOn
            ? theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.primary,
              )
            : null,
      ),
      onTap: isOn ? () => _changeTime(meal) : null,
      trailing: Semantics(
        label: 'Pinaplano ang $name',
        child: Switch(
          value: isOn,
          onChanged: isLast
              ? null
              : (on) => widget.onSave(
                  SettingsCompanion(
                    meals: Value(
                      on
                          ? {...settings.meals, meal}
                          : settings.meals.difference({meal}),
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  Future<void> _changeTime(Meal meal) async {
    final minutes = await pickTime(
      context,
      widget.settings.mealTimes[meal]!,
      title: 'Anong oras ang ${meal.label.toLowerCase()}?',
    );
    if (minutes == null || !mounted) return;
    final settings = widget.settings;
    final clash = settings.clashAt(meal, minutes);
    if (clash == null) {
      final times = settings.withMealAt(meal, minutes);
      final listTime = settings.listTimeAfter(times);
      widget.onSave(
        SettingsCompanion(
          mealTimes: Value(times),
          listReminder: Value.absentIfNull(listTime),
        ),
      );
      if (listTime != null) {
        _say(
          'Inilipat din sa ${clockLabel(listTime)} ang paalalang ilista ang '
          'niluto.',
        );
      }
      return;
    }
    final order = clash.index < meal.index ? 'mas huli' : 'mas maaga';
    _say(
      'Dapat $order ang ${meal.label.toLowerCase()} kaysa sa '
      '${clash.label.toLowerCase()} '
      '(${clockLabel(settings.mealTimes[clash]!)}).',
    );
  }

  void _say(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
