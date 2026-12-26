import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/dish_types.dart';
import '../widgets/dish_picture.dart';
import '../widgets/empty_message.dart';
import '../widgets/section_title.dart';
import '../words.dart';

/// All dishes by meal, to tap the ones the family likes.
class FavoritePicker extends StatefulWidget {
  const FavoritePicker({
    super.key,
    required this.database,
    required this.meals,
    required this.chosen,
    required this.onChanged,
  });

  final AppDatabase database;

  /// Only dishes for these meals are shown.
  final Set<Meal> meals;

  /// Null until the saved favorites are known. Then [onChanged] gives them.
  final Set<int>? chosen;
  final ValueChanged<Set<int>> onChanged;

  @override
  State<FavoritePicker> createState() => _FavoritePickerState();
}

class _FavoritePickerState extends State<FavoritePicker> {
  List<Dish>? _dishes;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final dishes = await widget.database.getDishes();
      if (!mounted) return;
      setState(() {
        _dishes = dishes;
        _failed = false;
      });
      if (widget.chosen == null) {
        widget.onChanged({
          for (final dish in dishes)
            if (dish.favorite) dish.id,
        });
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return EmptyMessage(
        title: tr('Hindi mabuksan ang mga ulam', 'Cannot open the dishes'),
        body: tr(
          'May problema sa pagbukas ng listahan.',
          'There was a problem opening the list.',
        ),
        actionLabel: tr('Subukan ulit', 'Try again'),
        onAction: _load,
      );
    }
    final dishes = _dishes;
    final chosen = widget.chosen;
    if (dishes == null || chosen == null) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final shown = [
      for (final dish in dishes)
        if (!dish.hidden) dish,
    ]..sort((a, b) => a.nameKey.compareTo(b.nameKey));
    final groups = {
      tr('Almusal', 'Breakfast'): {Meal.almusal},
      tr('Tanghalian at hapunan', 'Lunch and dinner'): {
        Meal.tanghalian,
        Meal.hapunan,
      },
      tr('Merienda', 'Snack'): {Meal.merienda},
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final MapEntry(key: title, value: meals) in groups.entries)
          if (widget.meals.intersection(meals).isNotEmpty) ...[
            SectionTitle(title, top: 24),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final dish in shown)
                  if (dish.meals.intersection(meals).isNotEmpty)
                    FilterChip(
                      avatar: DishPicture(dish.mainIngredient, size: 24),
                      label: Text(dish.name),
                      selected: chosen.contains(dish.id),
                      onSelected: (on) => widget.onChanged(
                        on
                            ? {...chosen, dish.id}
                            : chosen.difference({dish.id}),
                      ),
                    ),
              ],
            ),
          ],
      ],
    );
  }
}
