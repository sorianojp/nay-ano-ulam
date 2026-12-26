import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/day.dart';
import '../widgets/dish_picture.dart';
import '../words.dart';

/// A month with a picture on the days the family cooked. Tapping such a day
/// shows what was cooked.
class MonthCard extends StatefulWidget {
  const MonthCard({
    super.key,
    required this.month,
    required this.today,
    required this.cooked,
  });

  /// Any day of the month to show.
  final DateTime month;
  final DateTime today;
  final Map<DateTime, List<Dish>> cooked;

  @override
  State<MonthCard> createState() => _MonthCardState();
}

class _MonthCardState extends State<MonthCard> {
  DateTime? _chosen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final DateTime(:year, :month) = widget.month;
    final first = DateTime.utc(year, month);
    final length = DateTime.utc(year, month + 1, 0).day;
    // The week starts on Sunday, like on most calendars at home.
    final blanks = first.weekday % 7;
    final weeks = ((blanks + length) / 7).ceil();
    final chosen = _chosen;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 16, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Seven columns leave no room for very large text.
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: Column(
                children: [
                  ExcludeSemantics(
                    child: Row(
                      children: [
                        for (var i = 0; i < 7; i++)
                          Expanded(
                            child: Text(
                              shortWeekday(
                                first.add(Duration(days: i - blanks)),
                              ),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelMedium?.copyWith(
                                letterSpacing: 0,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  for (var week = 0; week < weeks; week++)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < 7; i++)
                          Expanded(
                            child: switch (week * 7 + i - blanks + 1) {
                              final n when n < 1 || n > length =>
                                const SizedBox(),
                              final n => _buildDay(
                                DateTime.utc(year, month, n),
                              ),
                            },
                          ),
                      ],
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Text(
                chosen == null
                    ? tr(
                        'Pindutin ang araw para makita ang niluto.',
                        'Tap a day to see what you cooked.',
                      )
                    : '${dayLabel(chosen)}: '
                          '${[for (final dish in widget.cooked[chosen] ?? <Dish>[]) dish.name].join(', ')}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: chosen == null
                      ? theme.colorScheme.onSurfaceVariant
                      : theme.colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDay(DateTime day) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dishes = widget.cooked[day];
    final isChosen = dishes != null && day == _chosen;
    final isToday = day == widget.today;
    final content = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(vertical: 5),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: isChosen ? 1 : 0),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        spacing: 3,
        children: [
          Text(
            '${day.day}',
            style: theme.textTheme.labelMedium?.copyWith(
              letterSpacing: 0,
              fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
              color: isToday || isChosen
                  ? colors.primary
                  : dishes != null
                  ? colors.onSurface
                  : colors.onSurfaceVariant,
            ),
          ),
          if (dishes != null)
            DishPicture(dishes.first.mainIngredient, size: 32)
          else
            // Days still to come stay blank.
            NoDish(
              size: 32,
              color: day.isAfter(widget.today) ? Colors.transparent : null,
            ),
        ],
      ),
    );
    if (dishes == null) return ExcludeSemantics(child: content);
    return Semantics(
      button: true,
      selected: isChosen,
      label:
          '${dayLabel(day)}: ${[for (final dish in dishes) dish.name].join(', ')}',
      excludeSemantics: true,
      onTap: () => _choose(day),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _choose(day),
        child: content,
      ),
    );
  }

  void _choose(DateTime day) =>
      setState(() => _chosen = _chosen == day ? null : day);
}
