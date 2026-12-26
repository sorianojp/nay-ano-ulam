import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nay_ano_ulam/data/database.dart';
import 'package:nay_ano_ulam/data/dish_types.dart';
import 'package:nay_ano_ulam/vote/vote.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final today = DateTime.utc(2026, 12, 26);

  test('writes the message for the group chat', () {
    String message(List<String> names, int days) => voteMessage(
      names,
      meal: Meal.hapunan,
      day: today.add(Duration(days: days)),
      today: today,
    );
    expect(
      message(['Adobo', 'Bulalo', 'Tinola'], 0),
      'Ano ang gusto ninyong hapunan ngayon?\n'
      '1 - Adobo\n2 - Bulalo\n3 - Tinola\n'
      'Mag-reply ng 1, 2 o 3.\n'
      'May iba kang gusto? I-reply ang pangalan ng ulam.',
    );
    expect(message(['Adobo', 'Bulalo'], 1), contains('hapunan bukas?'));
    expect(message(['Adobo', 'Bulalo'], 1), contains('Mag-reply ng 1 o 2.'));
    expect(message(['Adobo', 'Bulalo'], 3), contains('sa Martes?'));
  });

  test('writes the result for the group chat', () {
    String result(int days, {bool hasVotes = true}) => resultMessage(
      'Bulalo',
      meal: Meal.hapunan,
      day: today.add(Duration(days: days)),
      today: today,
      hasVotes: hasVotes,
    );
    expect(result(0), 'Hapunan ngayon: Bulalo!\nSalamat sa pagboto.');
    expect(result(1, hasVotes: false), 'Hapunan bukas: Bulalo!');
    expect(result(3), startsWith('Hapunan sa Martes: Bulalo!'));
  });

  test('a dish from a reply joins the vote', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final ids = [for (final dish in (await db.getDishes()).take(4)) dish.id];
    Future<List<Vote>> all() => db.select(db.votes).get();
    await db.startVote(today, Meal.hapunan, ids.take(3).toList());
    await db.startVote(today, Meal.tanghalian, ids.take(2).toList());

    final added = (await db.addVoteChoice(today, Meal.hapunan, ids[3]))!;
    expect((added.number, added.count), (4, 1));
    // Twice changes nothing, such as with a double tap.
    expect(await db.addVoteChoice(today, Meal.hapunan, ids[3]), isNull);
    expect(await all(), hasLength(6));
    await db.removeVoteChoice(added);
    expect(await all(), hasLength(5));
  });

  test('counts votes and finds the leader', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final ids = [for (final dish in (await db.getDishes()).take(4)) dish.id];
    Future<List<VoteChoice>> choices() => db.watchVotes(today, today).first;

    await db.startVote(today, Meal.hapunan, [ids[2], ids[0], ids[1]]);
    // The order of the numbers in the message stays.
    expect(
      [for (final c in await choices()) c.dish.id],
      [ids[2], ids[0], ids[1]],
    );
    expect(leadingChoices(await choices()), isEmpty);

    await db.changeVote((await choices())[0].vote, -1);
    expect((await choices())[0].vote.count, 0);

    final first = (await choices())[0].vote;
    // Two fast taps from the same screen both count.
    await Future.wait([db.changeVote(first, 1), db.changeVote(first, 1)]);
    await db.changeVote((await choices())[1].vote, 1);
    expect(leadingChoices(await choices()).single.dish.id, ids[2]);
    await db.changeVote((await choices())[1].vote, 1);
    expect(leadingChoices(await choices()), hasLength(2));

    await db.startVote(today, Meal.tanghalian, [ids[0], ids[1]]);
    await db.startVote(today, Meal.hapunan, [ids[3], ids[1]]);
    final hapunan = [
      for (final c in await choices())
        if (c.vote.meal == Meal.hapunan) c,
    ];
    expect([for (final c in hapunan) c.vote.count], [0, 0]);
    expect(await choices(), hasLength(4));
  });
}
