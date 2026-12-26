import '../data/database.dart';
import '../data/day.dart';
import '../data/dish_types.dart';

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
    'Ano ang gusto ninyong ${meal.label.toLowerCase()} ${_when(day, today)}?',
    for (final (i, name) in dishNames.indexed) '${i + 1} - $name',
    'Mag-reply ng ${numbers.join(', ')} o $last.',
    'May iba kang gusto? I-reply ang pangalan ng ulam.',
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
  if (hasVotes) 'Salamat sa pagboto.',
].join('\n');

String _when(DateTime day, DateTime today) => switch (daysBetween(today, day)) {
  0 => 'ngayon',
  1 => 'bukas',
  _ => 'sa ${weekdayLabel(day)}',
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
