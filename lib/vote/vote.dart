import '../data/database.dart';
import '../data/day.dart';
import '../data/dish_types.dart';
import '../words.dart';

/// The message for the family's group chat.
String voteMessage(
  List<String> dishNames, {
  required Meal meal,
  required DateTime day,
  required DateTime today,
}) {
  final numbers = [for (var i = 1; i <= dishNames.length; i++) '$i'];
  final last = numbers.removeLast();
  return [
    tr(
      'Ano ang gusto ninyong ${meal.label.toLowerCase()} ${_when(day, today)}?',
      'What do you want for ${meal.label.toLowerCase()} '
          '${_when(day, today)}?',
    ),
    for (final (i, name) in dishNames.indexed) '${i + 1} - $name',
    tr(
      'Mag-reply ng ${numbers.join(', ')} o $last.',
      'Reply with ${numbers.join(', ')} or $last.',
    ),
    tr(
      'May iba kang gusto? I-reply ang pangalan ng ulam.',
      'Want something else? Reply with the name of the dish.',
    ),
  ].join('\n');
}

/// Tells the group chat what the family will eat.
String resultMessage(
  String dishName, {
  required Meal meal,
  required DateTime day,
  required DateTime today,
  required bool hasVotes,
}) => [
  '${meal.label} ${_when(day, today)}: $dishName!',
  if (hasVotes) tr('Salamat sa pagboto.', 'Thank you for voting.'),
].join('\n');

String _when(DateTime day, DateTime today) => switch (daysBetween(today, day)) {
  0 => tr('ngayon', 'today'),
  1 => tr('bukas', 'tomorrow'),
  _ => tr('sa ${weekdayLabel(day)}', 'on ${weekdayLabel(day)}'),
};

/// Choices with the most votes. More than one means a tie, and none means
/// nobody has voted yet.
List<VoteChoice> leadingChoices(List<VoteChoice> choices) {
  var most = 1;
  for (final choice in choices) {
    if (choice.vote.count > most) most = choice.vote.count;
  }
  return [
    for (final choice in choices)
      if (choice.vote.count == most) choice,
  ];
}
