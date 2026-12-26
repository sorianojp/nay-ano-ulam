import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/dish_types.dart';
import '../widgets/dish_picture.dart';
import 'dish_picker_screen.dart';
import '../widgets/line_icon.dart';
import '../words.dart';

/// A dish cooked this many times in [repeatDays] days gets a gentle reminder.
const repeatCount = 3;
const repeatDays = 14;

/// Saving and changing what was cooked, for today and for yesterday.
mixin CookingLog<T extends StatefulWidget> on State<T> {
  AppDatabase get database;

  Future<void> pickCooked(
    DateTime day,
    Meal meal,
    List<LoggedDish> cooked,
  ) async {
    final picked = await Navigator.of(context).push<PickedDish>(
      MaterialPageRoute(
        builder: (_) => DishPickerScreen(
          database: database,
          meal: meal,
          title: tr('Ano ang niluto?', 'What did you cook?'),
          exclude: {for (final item in cooked) item.dish.id},
          askLeftover: true,
        ),
      ),
    );
    if (picked != null) {
      await markCooked(day, meal, picked.dish, leftover: picked.leftover);
    }
  }

  Future<void> markCooked(
    DateTime day,
    Meal meal,
    Dish dish, {
    bool leftover = false,
  }) async {
    final id = await database.addLog(day, meal, dish.id, leftover: leftover);
    HapticFeedback.mediumImpact();
    showSaved(
      tr(
        '${meal.label}: ${dish.name}. Na-save na.',
        '${meal.label}: ${dish.name}. Saved.',
      ),
      undo: () => database.removeLog(id),
    );
  }

  Future<void> _remove(LoggedDish item) async {
    await database.removeLog(item.log.id);
    showSaved(
      tr('Inalis ang ${item.dish.name}.', 'Removed ${item.dish.name}.'),
      undo: () => database.restoreLog(item.log),
    );
  }

  void showSaved(String text, {required VoidCallback undo}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          persist: false,
          action: SnackBarAction(label: 'Undo', onPressed: undo),
        ),
      );
  }

  /// What was cooked for one meal, and a button to add another dish.
  List<Widget> cookedDishes(
    DateTime day,
    Meal meal,
    List<LoggedDish> cooked, {
    Map<int, int> timesCooked = const {},
  }) => [
    for (final item in cooked)
      _CookedDish(
        item: item,
        timesCooked: timesCooked[item.dish.id] ?? 0,
        onLeftover: () => database.setLeftover(item.log.id, !item.log.leftover),
        onRemove: () => _remove(item),
      ),
    Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 12),
      child: TextButton.icon(
        onPressed: () => pickCooked(day, meal, cooked),
        icon: const LineIcon(Glyph.plus),
        label: Text(tr('May iba pang ulam', 'Add another dish')),
      ),
    ),
  ];
}

enum _CookedAction { leftover, remove }

class _CookedDish extends StatelessWidget {
  const _CookedDish({
    required this.item,
    required this.timesCooked,
    required this.onLeftover,
    required this.onRemove,
  });

  final LoggedDish item;
  final int timesCooked;
  final VoidCallback onLeftover;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final leftover = item.log.leftover;
    final note = leftover
        ? tr('Tirang ulam', 'Leftovers')
        : timesCooked >= repeatCount
        ? tr(
            '${item.dish.name} na naman? $timesCooked beses na sa $repeatDays araw.',
            '${item.dish.name} again? $timesCooked times in $repeatDays days.',
          )
        : tr('Luto na', 'Cooked');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: DishPicture(item.dish.mainIngredient, done: true),
      title: Text(
        item.dish.name,
        style: Theme.of(context).textTheme.titleLarge,
      ),
      subtitle: Text(note),
      trailing: PopupMenuButton<_CookedAction>(
        tooltip: tr(
          'Baguhin ang ${item.dish.name}',
          'Change ${item.dish.name}',
        ),
        icon: const LineIcon(Glyph.more),
        onSelected: (action) => switch (action) {
          _CookedAction.leftover => onLeftover(),
          _CookedAction.remove => onRemove(),
        },
        itemBuilder: (_) => [
          PopupMenuItem(
            value: _CookedAction.leftover,
            child: Text(
              leftover
                  ? tr('Bagong luto ito', 'This was freshly cooked')
                  : tr('Tirang ulam lang ito', 'These are leftovers'),
            ),
          ),
          PopupMenuItem(
            value: _CookedAction.remove,
            child: Text(tr('Alisin', 'Remove')),
          ),
        ],
      ),
    );
  }
}
