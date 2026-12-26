import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/day.dart';
import '../today/today_cards.dart';
import '../widgets/bar_title.dart';
import '../widgets/dish_picture.dart';
import '../widgets/empty_message.dart';
import '../widgets/inset.dart';
import '../widgets/line_icon.dart';
import 'month_card.dart';
import 'report.dart';
import '../words.dart';

/// Rows shown before "Ipakita lahat" is tapped.
const _shortList = 5;

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key, required this.database, required this.now});

  final AppDatabase database;
  final DateTime Function() now;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  late final Stream<List<LoggedDish>> _logs = widget.database.watchLogs();

  /// 0 is this month, 1 the month before, and so on.
  int _monthsAgo = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: BarTitle(tr('Report ng pagluluto', 'Cooking report')),
      ),
      body: StreamBuilder(
        stream: _logs,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return EmptyMessage(
              title: tr('Hindi mabuksan ang report', 'Cannot open the report'),
              body: tr(
                'Isara ang app at buksan ulit.',
                'Close the app and open it again.',
              ),
            );
          }
          final logs = snapshot.data;
          if (logs == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return _buildReport(logs, dayOf(widget.now()));
        },
      ),
    );
  }

  Widget _buildReport(List<LoggedDish> logs, DateTime today) {
    final month = DateTime.utc(today.year, today.month - _monthsAgo);
    final report = buildReport(logs, month: month);
    final often = [
      for (final item in report.dishes)
        if (item.times > 1) item,
    ];
    final late = _monthsAgo == 0
        ? dishesNotCookedLately(logs, today)
        : const <DishAge>[];
    final oldest = monthsOfCooking(logs, today);
    void show(int monthsAgo) {
      if (monthsAgo >= 0 && monthsAgo <= oldest) {
        setState(() => _monthsAgo = monthsAgo);
      }
    }

    return GestureDetector(
      // Swiping goes to another month, like the days in Plano.
      onHorizontalDragEnd: (drag) {
        final speed = drag.primaryVelocity ?? 0;
        if (speed.abs() > 200) show(_monthsAgo + (speed > 0 ? 1 : -1));
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom + 24,
        ),
        children: [
          Inset(
            child: Row(
              children: [
                IconButton(
                  tooltip: tr('Nakaraang buwan', 'Last month'),
                  onPressed: _monthsAgo < oldest
                      ? () => show(_monthsAgo + 1)
                      : null,
                  icon: const RotatedBox(
                    quarterTurns: 2,
                    child: LineIcon(Glyph.chevronRight, size: 20),
                  ),
                ),
                Expanded(
                  child: Text(
                    monthLabel(month),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: tr('Susunod na buwan', 'Next month'),
                  onPressed: _monthsAgo > 0 ? () => show(_monthsAgo - 1) : null,
                  icon: const LineIcon(Glyph.chevronRight, size: 20),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Inset(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                if (report.timesCooked == 0)
                  EmptyMessage(
                    title: tr('Wala pang luto rito', 'Nothing cooked yet'),
                    body: tr(
                      'Pagkatapos magluto, ilista ang ulam sa Ngayon. '
                          'Dito iyon bibilangin.',
                      'After cooking, list the dish in Today. It will be counted here.',
                    ),
                  )
                else ...[
                  TipCard(monthTip(report)),
                  MonthCard(
                    key: ValueKey(month),
                    month: month,
                    today: today,
                    cooked: dishesByDay(logs, month),
                  ),
                  _Ingredients(report.ingredients),
                ],
                if (often.isNotEmpty)
                  _DishList(
                    // Another month starts with the short list again.
                    key: ValueKey(('often', month)),
                    title: tr('Madalas lutuin', 'Cooked often'),
                    rows: [
                      for (final (:dish, :times) in often)
                        (
                          dish: dish,
                          text: tr(
                            '$times beses',
                            amount(times, 'time', 'times'),
                          ),
                        ),
                    ],
                  ),
                if (late.isNotEmpty)
                  _DishList(
                    key: const ValueKey('late'),
                    title: tr(
                      'Matagal nang hindi niluluto',
                      'Not cooked for a while',
                    ),
                    rows: [
                      for (final (:dish, :days) in late)
                        (
                          dish: dish,
                          text: tr(
                            '$days araw na',
                            '${amount(days, 'day', 'days')} ago',
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// How often each main ingredient was cooked, most often first.
class _Ingredients extends StatelessWidget {
  const _Ingredients(this.counts);

  final List<IngredientCount> counts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Text(
              tr('Mga niluto ninyo', 'What you cooked'),
              style: theme.textTheme.titleMedium,
            ),
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.4,
              child: Wrap(
                runSpacing: 14,
                children: [
                  for (final (:ingredient, :times) in counts)
                    MergeSemantics(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 68),
                        child: Column(
                          children: [
                            DishPicture(ingredient),
                            const SizedBox(height: 6),
                            Text(
                              ingredient.shortLabel,
                              style: theme.textTheme.labelMedium?.copyWith(
                                letterSpacing: 0,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              '$times',
                              semanticsLabel: tr(
                                '$times beses',
                                amount(times, 'time', 'times'),
                              ),
                              style: theme.textTheme.titleMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dishes with a number in words. Long lists start short.
class _DishList extends StatefulWidget {
  const _DishList({super.key, required this.title, required this.rows});

  final String title;
  final List<({Dish dish, String text})> rows;

  @override
  State<_DishList> createState() => _DishListState();
}

class _DishListState extends State<_DishList> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final rows = widget.rows;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title, style: Theme.of(context).textTheme.titleMedium),
            for (final (:dish, :text)
                in _showAll ? rows : rows.take(_shortList))
              MergeSemantics(
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    spacing: 12,
                    children: [
                      DishPicture(dish.mainIngredient, size: 40),
                      Expanded(
                        // Large text moves the number to a second line.
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 12,
                          children: [
                            Text(dish.name),
                            Text(
                              text,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (rows.length > _shortList)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: TextButton(
                  onPressed: () => setState(() => _showAll = !_showAll),
                  child: Text(
                    _showAll
                        ? tr('Paikliin', 'Show less')
                        : tr(
                            'Ipakita lahat (${rows.length})',
                            'Show all (${rows.length})',
                          ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
