import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../data/dish_types.dart';
import '../data/phone.dart';
import '../today/dish_picker_screen.dart';
import '../today/tip.dart';
import '../today/today_cards.dart';
import '../widgets/amount_bar.dart';
import '../widgets/ask_sheet.dart';
import '../widgets/bar_title.dart';
import '../widgets/dish_picture.dart';
import '../widgets/empty_message.dart';
import '../widgets/line_icon.dart';
import 'vote.dart';
import '../words.dart';

/// Where one person enters the replies from the group chat.
class VoteScreen extends StatefulWidget {
  const VoteScreen({
    super.key,
    required this.database,
    required this.meal,
    required this.day,
    required this.today,
  });

  final AppDatabase database;
  final Meal meal;
  final DateTime day;
  final DateTime today;

  @override
  State<VoteScreen> createState() => _VoteScreenState();
}

class _VoteScreenState extends State<VoteScreen> {
  late final _votes = widget.database.watchVotes(widget.day, widget.day);

  Future<void> _choose(Dish dish, {required bool hasVotes}) async {
    final VoteScreen(:database, :meal, :day, :today) = widget;
    await database.setPlan(day, meal, dish.id);
    if (!mounted) return;
    // The vote is over, so there is nothing to undo in it.
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final tellsFamily = await askSheet(
      context,
      title: tr('${dish.name} ang napili!', '${dish.name} wins!'),
      body: tr(
        'Sabihin sa group chat para alam ng lahat.',
        'Tell the group chat so everyone knows.',
      ),
      answer: (tr('Ipaalam sa pamilya', 'Tell the family'), true),
      others: [(tr('Huwag na', 'No need'), false)],
    );
    if (tellsFamily ?? false) {
      await _share(
        resultMessage(
          dish.name,
          meal: meal,
          day: day,
          today: today,
          hasVotes: hasVotes,
        ),
      );
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _sendAgain(List<VoteChoice> choices) => _share(
    voteMessage(
      [for (final choice in choices) choice.dish.name],
      meal: widget.meal,
      day: widget.day,
      today: widget.today,
    ),
  );

  Future<void> _share(String text) async {
    try {
      await phone.shareText(text);
    } catch (_) {
      _say(tr('Hindi maipadala. Subukan ulit.', 'It was not sent. Try again.'));
    }
  }

  /// For a reply that names another dish.
  Future<void> _addChoice(List<VoteChoice> choices) async {
    final VoteScreen(:database, :meal, :day) = widget;
    final picked = await Navigator.of(context).push<PickedDish>(
      MaterialPageRoute(
        builder: (_) => DishPickerScreen(
          database: database,
          meal: meal,
          title: tr('Ano ang gusto nila?', 'What do they want?'),
          exclude: {for (final choice in choices) choice.dish.id},
        ),
      ),
    );
    if (picked == null) return;
    final added = await database.addVoteChoice(day, meal, picked.dish.id);
    if (added == null) return;
    _say(
      tr('Idinagdag: ${picked.dish.name}', 'Added: ${picked.dish.name}'),
      undo: () => database.removeVoteChoice(added),
    );
  }

  void _say(String text, {VoidCallback? undo}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          persist: false,
          action: undo == null
              ? null
              : SnackBarAction(label: 'Undo', onPressed: undo),
        ),
      );
  }

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _votes,
    builder: (context, snapshot) {
      final choices = [
        for (final choice in snapshot.data ?? const <VoteChoice>[])
          if (choice.vote.meal == widget.meal) choice,
      ];
      final leading = leadingChoices(choices);
      final winner = leading.length == 1 ? leading.first : null;
      return Scaffold(
        appBar: AppBar(
          title: BarTitle(
            tr(
              'Boto para sa ${widget.meal.label.toLowerCase()}',
              'Votes for ${widget.meal.label.toLowerCase()}',
            ),
          ),
        ),
        // Only a winner gets the big button. Here, a message floats above it.
        bottomNavigationBar: winner == null
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: FilledButton(
                    onPressed: () => _choose(winner.dish, hasVotes: true),
                    child: Text(tr('Panalo, ito na', 'Choose the winner')),
                  ),
                ),
              ),
        body: SafeArea(
          child: snapshot.hasError
              ? EmptyMessage(
                  title: tr(
                    'Hindi mabuksan ang botohan',
                    'Cannot open the vote',
                  ),
                  body: tr(
                    'Isara ang app at buksan ulit.',
                    'Close the app and open it again.',
                  ),
                )
              : !snapshot.hasData
              ? const Center(child: CircularProgressIndicator())
              : _buildChoices(choices, leading, winner),
        ),
      );
    },
  );

  Widget _buildChoices(
    List<VoteChoice> choices,
    List<VoteChoice> leading,
    VoteChoice? winner,
  ) {
    final total = [for (final choice in choices) choice.vote.count]
        .fold(0, (sum, count) => sum + count);
    final wide = TextButton.styleFrom(minimumSize: const Size.fromHeight(48));
    return ListView(
      // Room to scroll the last button clear of a message.
      padding: EdgeInsets.fromLTRB(
        16,
        4,
        16,
        MediaQuery.textScalerOf(context).scale(96),
      ),
      children: [
        TipCard(_tip(winner, isTied: leading.length > 1)),
        const SizedBox(height: 12),
        for (final choice in choices) ...[
          _buildChoice(
            choice,
            wins: choice == winner,
            leads: leading.contains(choice),
            total: total,
          ),
          const SizedBox(height: 12),
        ],
        TextButton.icon(
          style: wide,
          onPressed: () => _addChoice(choices),
          icon: const LineIcon(Glyph.plus),
          label: Text(
            tr('May gustong ibang ulam', 'Someone wants another dish'),
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          style: wide,
          onPressed: () => _sendAgain(choices),
          icon: const LineIcon(Glyph.share),
          label: Text(tr('Ipadala ulit ang tanong', 'Send the question again')),
        ),
      ],
    );
  }

  Tip _tip(VoteChoice? winner, {required bool isTied}) => winner != null
      ? (
          title: tr(
            'Lamang ang ${winner.dish.name}!',
            '${winner.dish.name} is leading!',
          ),
          body: tr(
            '${winner.vote.count} boto na.',
            '${amount(winner.vote.count, 'vote', 'votes')} so far.',
          ),
          happy: true,
        )
      : isTied
      ? (
          title: tr('Tabla!', 'It is a tie!'),
          body: tr('Kayo na ang pumili.', 'You choose.'),
          happy: false,
        )
      : (
          title: tr('Bilangin ang mga reply', 'Count the replies'),
          body: tr(
            'Ilagay dito ang boto mula sa group chat.',
            'Enter the votes from the group chat here.',
          ),
          happy: false,
        );

  Widget _buildChoice(
    VoteChoice choice, {
    required bool wins,
    required bool leads,
    required int total,
  }) {
    final theme = Theme.of(context);
    final (:vote, :dish) = choice;
    final buttonStyle = IconButton.styleFrom(
      backgroundColor: theme.colorScheme.primaryContainer,
      foregroundColor: theme.colorScheme.primary,
      disabledBackgroundColor: theme.colorScheme.surface,
    );
    return Card(
      shape: leads
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: theme.colorScheme.primary, width: 1.5),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              spacing: 12,
              children: [
                DishPicture(dish.mainIngredient),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      Text(
                        '${vote.number}. ${dish.name}',
                        style: theme.textTheme.titleMedium,
                      ),
                      AmountBar(total == 0 ? 0 : vote.count / total, height: 6),
                    ],
                  ),
                ),
              ],
            ),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 24,
              runSpacing: 8,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      style: buttonStyle,
                      tooltip: tr(
                        'Bawasan ang boto sa ${dish.name}',
                        'Remove a vote for ${dish.name}',
                      ),
                      onPressed: vote.count == 0
                          ? null
                          : () => widget.database.changeVote(vote, -1),
                      icon: const LineIcon(Glyph.minus),
                    ),
                    // The buttons stay in place when the count gets longer.
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 56),
                      child: Text(
                        '${vote.count}',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                    IconButton(
                      style: buttonStyle,
                      tooltip: tr(
                        'Dagdagan ang boto sa ${dish.name}',
                        'Add a vote for ${dish.name}',
                      ),
                      onPressed: () => widget.database.changeVote(vote, 1),
                      icon: const LineIcon(Glyph.plus),
                    ),
                  ],
                ),
                if (!wins)
                  TextButton(
                    onPressed: () => _choose(dish, hasVotes: total > 0),
                    child: Text(tr('Ito na', 'Pick this')),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
