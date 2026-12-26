import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/day.dart';
import '../data/dish_types.dart';
import '../widgets/bar_title.dart';
import '../widgets/dish_picture.dart';
import '../widgets/empty_message.dart';
import '../widgets/group.dart';
import '../widgets/line_icon.dart';
import 'cooking_log.dart';
import 'today_cards.dart';
import '../words.dart';

/// For the family that forgot to save what they cooked yesterday.
class YesterdayScreen extends StatefulWidget {
  const YesterdayScreen({
    super.key,
    required this.database,
    required this.day,
    required this.meals,
  });

  final AppDatabase database;
  final DateTime day;
  final Set<Meal> meals;

  @override
  State<YesterdayScreen> createState() => _YesterdayScreenState();
}

class _YesterdayScreenState extends State<YesterdayScreen> with CookingLog {
  @override
  AppDatabase get database => widget.database;

  late final Stream<List<LoggedDish>> _logs = database.watchLogs(
    since: widget.day,
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: BarTitle(tr('Niluto kahapon', 'Yesterday'))),
      body: SafeArea(
        child: StreamBuilder(
          stream: _logs,
          builder: (context, logs) {
            if (logs.hasError) {
              return EmptyMessage(
                title: tr(
                  'Hindi mabuksan ang araw na ito',
                  'Cannot open this day',
                ),
                body: tr(
                  'Isara ang app at buksan ulit.',
                  'Close the app and open it again.',
                ),
              );
            }
            if (!logs.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            return _buildMeals([
              for (final item in logs.data!)
                if (item.log.day == widget.day) item,
            ]);
          },
        ),
      ),
    );
  }

  Widget _buildMeals(List<LoggedDish> logs) {
    // A meal with a dish is always shown, even when it is off in Settings.
    final meals = {...widget.meals, for (final item in logs) item.log.meal};
    final isDone = meals.every(
      (meal) => logs.any((item) => item.log.meal == meal),
    );
    return ListView(
      // Room to scroll the last meal clear of the "saved" message.
      padding: EdgeInsets.fromLTRB(
        16,
        4,
        16,
        MediaQuery.textScalerOf(context).scale(96),
      ),
      children: [
        TipCard((
          title: isDone
              ? tr('Kumpleto na!', 'All done!')
              : tr('Ano ang niluto ninyo?', 'What did you cook?'),
          body: dayLabel(widget.day),
          happy: isDone,
        )),
        const SizedBox(height: 12),
        Group(
          children: [
            for (final meal in Meal.values.where(meals.contains))
              _buildMeal(meal, [
                for (final item in logs)
                  if (item.log.meal == meal) item,
              ]),
          ],
        ),
      ],
    );
  }

  Widget _buildMeal(Meal meal, List<LoggedDish> cooked) {
    final theme = Theme.of(context);
    final label = Text(
      meal.label,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
    if (cooked.isEmpty) {
      return ListTile(
        key: ValueKey(meal),
        leading: RowIcon(mealIcon(meal)),
        title: label,
        subtitle: Text(
          tr('Ilista ang niluto', 'List what you cooked'),
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        trailing: LineIcon(
          Glyph.plus,
          size: 20,
          color: theme.colorScheme.primary,
        ),
        onTap: () => pickCooked(widget.day, meal, cooked),
      );
    }
    return Padding(
      key: ValueKey(meal),
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(left: 60), child: label),
          ...cookedDishes(widget.day, meal, cooked),
        ],
      ),
    );
  }
}
