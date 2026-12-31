// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'committee_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class CommitteeTextsEn extends CommitteeTexts {
  CommitteeTextsEn([String locale = 'en']) : super(locale);

  @override
  String cellMissing(String name, int round, String state, String amount) {
    return '$name, round $round: $state, $amount to pay';
  }

  @override
  String cellPaid(String name, int round, String state) {
    return '$name, round $round: $state';
  }

  @override
  String cellTakes(String line) {
    return '$line. Takes the pot.';
  }

  @override
  String get collect => 'Collect';

  @override
  String collectAllPaid(int round) {
    return 'Everyone has paid round $round.';
  }

  @override
  String collectAmount(String amount) {
    return 'Collect $amount';
  }

  @override
  String collectDone(String name, int round) {
    return '$name has paid round $round';
  }

  @override
  String get collectFrom => 'From';

  @override
  String collectFull(int round) {
    return 'Pays round $round in full';
  }

  @override
  String get collecting => 'Collecting';

  @override
  String collectPart(String name, String amount, String left) {
    return '$name paid $amount. $left still to pay.';
  }

  @override
  String collectPartHelp(String amount) {
    return 'A part payment: $amount will still be missing';
  }

  @override
  String collectTooMuch(String amount) {
    return 'More than the $amount still to pay';
  }

  @override
  String get committeeEdit => 'Edit the committee';

  @override
  String get committeeSetUp => 'Set up the committee';

  @override
  String get drawAgain => 'Draw again';

  @override
  String drawAgainLine(String name) {
    return '$name, drawn again';
  }

  @override
  String get drawAgainText => 'The result stays unless you draw again. The history will show that this round was redrawn, and by whom.';

  @override
  String drawAgainTitle(int round) {
    return 'Draw round $round again?';
  }

  @override
  String drawBy(String name, String date) {
    return 'By $name, $date';
  }

  @override
  String get drawFailed => 'Could not draw this round.';

  @override
  String drawLastOne(int round, String name) {
    return 'Round $round goes to $name, the last share left, with no spin.';
  }

  @override
  String get drawMemberRemoved => 'A member removed';

  @override
  String drawNext(int round) {
    return 'Next: round $round';
  }

  @override
  String get drawOneLeft => 'One share left: it takes this round with no spin.';

  @override
  String get draws => 'Draws';

  @override
  String drawShares(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shares on the wheel, each with the same chance',
    );
    return '$_temp0';
  }

  @override
  String get drawSpinning => 'Spinning…';

  @override
  String get drawStart => 'Start';

  @override
  String drawTakes(String amount, int round, String date) {
    return 'takes the pot of $amount in round $round, $date';
  }

  @override
  String get drawWaiting => 'Waiting for the draw';

  @override
  String everyDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Every $days days',
      one: 'Every day',
    );
    return '$_temp0';
  }

  @override
  String get everyNDays => 'Every N days';

  @override
  String get finished => 'Finished';

  @override
  String finishedOwed(String names) {
    return 'Still owed: $names';
  }

  @override
  String finishedText(String date) {
    return 'Every share has taken the pot once. The last pot was paid out on $date.';
  }

  @override
  String finishedTotals(String collected, String paidOut, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$collected collected and $paidOut paid out over $count rounds.',
    );
    return '$_temp0';
  }

  @override
  String get formChanged => 'The committee changed while this was open. Close it and open it again to see it.';

  @override
  String get formDays => 'Days between rounds';

  @override
  String get formDaysMissing => 'Enter the days between rounds';

  @override
  String get formFirstDay => 'First collection day';

  @override
  String get formFixed => 'Fixed once money has been collected';

  @override
  String get formHowOften => 'How often';

  @override
  String get formMembersFixed => 'Members are fixed once money has been collected. Tap a name to change it or the phone.';

  @override
  String get formMembersHelp => 'A member can hold more than one share: they pay and take the pot once for each.';

  @override
  String get formMembersMissing => 'Add at least two members';

  @override
  String get formOrder => 'Who takes the pot when';

  @override
  String get formShare => 'Each share pays a round';

  @override
  String get formShareLess => 'One share less';

  @override
  String get formShareMore => 'One share more';

  @override
  String get formStart => 'Start the committee';

  @override
  String formSummaryDays(int count, String share, String days, String pot, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shares of $share every $days days: a pot of $pot each round, $count rounds from $from to $to.',
      one: '1 share of $share every $days days: a pot of $pot each round, 1 round from $from to $to.',
    );
    return '$_temp0';
  }

  @override
  String get formSummaryEmpty => 'Enter the amount and add the members to see the pot and the rounds.';

  @override
  String formSummaryMonthly(int count, String share, String pot, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shares of $share monthly: a pot of $pot each round, $count rounds from $from to $to.',
      one: '1 share of $share monthly: a pot of $pot each round, 1 round from $from to $to.',
    );
    return '$_temp0';
  }

  @override
  String formSummaryWeekly(int count, String share, String pot, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shares of $share weekly: a pot of $pot each round, $count rounds from $from to $to.',
      one: '1 share of $share weekly: a pot of $pot each round, 1 round from $from to $to.',
    );
    return '$_temp0';
  }

  @override
  String get guideAmount => 'Type what each share pays every round.';

  @override
  String get guideCollect => 'When a member pays, press here.';

  @override
  String get guideMembers => 'Type a name and press Add, once for each member. You need two or more.';

  @override
  String get guideRound => 'This round at a glance: who has paid, and who takes the pot.';

  @override
  String get guideSetUp => 'Press here to set up your committee.';

  @override
  String get guideStart => 'Press to start the committee.';

  @override
  String get homeAllTaken => 'Finished: every share has taken the pot';

  @override
  String homeCollectHint(int round) {
    return 'Mark a member paid for round $round (Ctrl+I)';
  }

  @override
  String get homeEmpty => 'Run a committee';

  @override
  String get homeEmptyText => 'Everyone pays each round and one member takes the pot. Set the amount, add the members, and decide who takes it when: by hand, or by spinning the wheel.';

  @override
  String get homeEmptyViewer => 'The committee is not set up yet. It shows here once the owner sets it up.';

  @override
  String get homeFinished => 'The committee is finished.';

  @override
  String get homeNotSetUp => 'The committee is not set up yet.';

  @override
  String homePayOutHint(int round) {
    return 'Hand over the pot of round $round (Ctrl+O)';
  }

  @override
  String lineOwed(String amount) {
    return '$amount still owed';
  }

  @override
  String linePaid(int paid, int count) {
    return '$paid of $count paid';
  }

  @override
  String lineTakes(String name) {
    return '$name takes the pot';
  }

  @override
  String get lineToDraw => 'Drawn at its round';

  @override
  String lineTook(String name, String amount) {
    return '$name took $amount';
  }

  @override
  String mailRound(String committee, int round) {
    return '$committee: round $round';
  }

  @override
  String mailTurn(String committee) {
    return '$committee: your turn';
  }

  @override
  String get memberAllPaid => 'all paid';

  @override
  String memberCollect(String amount, int round) {
    return 'Collect $amount for round $round';
  }

  @override
  String get memberEdit => 'Edit name and phone';

  @override
  String memberLate(String amount) {
    return '$amount late';
  }

  @override
  String memberPaid(String amount) {
    return '$amount paid';
  }

  @override
  String memberPaidInAll(String amount) {
    return '$amount paid in all';
  }

  @override
  String memberPays(String amount) {
    return 'pays $amount a round';
  }

  @override
  String memberRoundsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds left',
      one: '1 round left',
    );
    return '$_temp0';
  }

  @override
  String get members => 'Members';

  @override
  String memberShares(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name ($count shares)',
    );
    return '$_temp0';
  }

  @override
  String memberTakesIn(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Takes the pot in rounds $rounds',
      one: 'Takes the pot in round $rounds',
    );
    return '$_temp0';
  }

  @override
  String memberTakesInMore(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Takes the pot in rounds $rounds, and one to draw',
      one: 'Takes the pot in round $rounds, and one to draw',
    );
    return '$_temp0';
  }

  @override
  String get memberTook => 'Took the pot';

  @override
  String memberTookIn(int count, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Took the pot in rounds $rounds',
      one: 'Took the pot in round $rounds',
    );
    return '$_temp0';
  }

  @override
  String memberTookMore(int taken) {
    String _temp0 = intl.Intl.pluralLogic(
      taken,
      locale: localeName,
      other: 'Took $taken pots; more to draw',
      one: 'Took one pot; more to draw',
    );
    return '$_temp0';
  }

  @override
  String memberTookOf(int taken, String rounds) {
    String _temp0 = intl.Intl.pluralLogic(
      taken,
      locale: localeName,
      other: 'Took $taken pots; pots in rounds $rounds',
      one: 'Took one pot; pots in rounds $rounds',
    );
    return '$_temp0';
  }

  @override
  String messageDue(String name, String committee, String amount, int round, String date) {
    return 'Hi $name, a reminder from $committee: your payment of $amount for round $round is due on $date. Thank you.';
  }

  @override
  String messageLate(String name, String committee, String amount, int round, String date) {
    return 'Hi $name, a reminder from $committee: your payment of $amount for round $round was due on $date. Thank you.';
  }

  @override
  String messagePartDue(String name, String committee, String amount, int round, String date) {
    return 'Hi $name, a reminder from $committee: $amount is still to pay for round $round due on $date. Thank you.';
  }

  @override
  String messagePartLate(String name, String committee, String amount, int round, String date) {
    return 'Hi $name, a reminder from $committee: $amount is still to pay for round $round was due on $date. Thank you.';
  }

  @override
  String messageResult(String committee, int round, int count, String name, String amount, String date) {
    return '$committee, round $round of $count: $name takes the pot of $amount on $date.';
  }

  @override
  String messageResultNobody(String committee, int round, int count, String amount, String date) {
    return '$committee, round $round of $count: no one yet takes the pot of $amount on $date.';
  }

  @override
  String messageTurn(String name, String committee, int round, String amount, String date) {
    return 'Hi $name, good news from $committee: round $round is your turn. You take the pot of $amount on $date.';
  }

  @override
  String get notDrawnYet => 'Not drawn yet';

  @override
  String get orderChanged => 'The rounds changed while this was open. Close it and open it again to see them.';

  @override
  String get orderDrawAll => 'Draw it all now';

  @override
  String get orderDrawAllText => 'Spin the wheel for every round now, one after another';

  @override
  String get orderDrawEach => 'Draw each round';

  @override
  String get orderDrawEachText => 'Spin the wheel at each round to pick who takes it';

  @override
  String get orderHand => 'By hand';

  @override
  String get orderHandText => 'Put the members in order yourself';

  @override
  String get orderHelp => 'Drag a member to another round. Rounds already paid out stay where they are.';

  @override
  String get orderOfPot => 'Order of taking the pot';

  @override
  String get orderSave => 'Save the order';

  @override
  String get orderSend => 'Send the order';

  @override
  String get orderSet => 'Set the order';

  @override
  String orderSubject(String committee) {
    return '$committee: the order';
  }

  @override
  String orderTitle(String committee, String amount) {
    return '$committee: who takes the pot of $amount';
  }

  @override
  String get paidOn => 'Paid on';

  @override
  String get paidOut => 'Paid out';

  @override
  String get paidOutOn => 'Paid out on';

  @override
  String paymentDeleteText(String amount, int round) {
    return '$amount will no longer count as paid for round $round.';
  }

  @override
  String get paymentDeleteTitle => 'Delete this payment?';

  @override
  String get payOut => 'Pay out';

  @override
  String payOutAmount(String amount) {
    return 'Pay out $amount';
  }

  @override
  String payOutDone(int round) {
    return 'Round $round paid out';
  }

  @override
  String payOutFull(String amount) {
    return 'The full pot is $amount';
  }

  @override
  String get payOutHanded => 'Handed over';

  @override
  String get payOutLast => 'The last pot is paid out: the committee is finished';

  @override
  String payOutMissing(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members have not paid all of this round ($amount missing). You can still pay out; what they owe stays on the list.',
      one: '1 member has not paid all of this round ($amount missing). You can still pay out; what they owe stays on the list.',
    );
    return '$_temp0';
  }

  @override
  String payOutRound(int round) {
    return 'Pay out round $round';
  }

  @override
  String payOutTakes(int round) {
    return 'takes the pot of round $round';
  }

  @override
  String get payOutUndo => 'Undo the payout';

  @override
  String payOutUndoText(int round) {
    return 'Round $round will show as not paid out yet.';
  }

  @override
  String get payOutUndoTitle => 'Undo the payout?';

  @override
  String get potEachRound => 'Pot each round';

  @override
  String remindLate(int days, String round, String names, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Round $round was due $days days ago. Not paid yet: $names ($amount).',
      one: 'Round $round was due 1 day ago. Not paid yet: $names ($amount).',
    );
    return '$_temp0';
  }

  @override
  String remindOn(int round, String date, String amount) {
    return 'Round $round is collected on $date. $amount to come in.';
  }

  @override
  String remindToday(int round, String names, String amount) {
    return 'Round $round is collected today. Not paid yet: $names ($amount).';
  }

  @override
  String remindTomorrow(int round, String amount) {
    return 'Round $round is collected tomorrow. $amount to come in.';
  }

  @override
  String get reportBehind => 'Behind';

  @override
  String get reportCollectOn => 'Collect on';

  @override
  String get reportMember => 'Member';

  @override
  String get reportMembersBehind => 'Members behind';

  @override
  String get reportNoMembers => 'No members yet.';

  @override
  String get reportPart => 'Part';

  @override
  String reportRoundsSpan(int from, int to) {
    return 'Rounds $from to $to';
  }

  @override
  String get reportTakenBy => 'Taken by';

  @override
  String reportToTake(String name) {
    return '$name, to take';
  }

  @override
  String get reportUpToDate => 'Up to date';

  @override
  String get resultSend => 'Send the result';

  @override
  String get round => 'Round';

  @override
  String get roundAllPaid => 'Everyone has paid this round.';

  @override
  String roundCollected(String pot) {
    return 'of $pot collected';
  }

  @override
  String roundCollectedOf(String amount, String pot) {
    return '$amount of $pot collected';
  }

  @override
  String roundDay(String date) {
    return 'Collection day $date';
  }

  @override
  String roundDrawnBy(String name, String date) {
    return 'Drawn by $name, $date';
  }

  @override
  String get roundEveryonePaid => 'Everyone has paid';

  @override
  String get roundGone => 'This round is gone.';

  @override
  String roundHanded(String amount, String date) {
    return '$amount handed over on $date';
  }

  @override
  String get roundLastShare => 'The last share left, with no spin';

  @override
  String get roundNoDraw => 'Not drawn yet: the wheel picks who takes this round.';

  @override
  String get roundNoTaker => 'No one is set for this round yet.';

  @override
  String get roundNotPaid => 'Not paid yet';

  @override
  String get roundNotSetYet => 'Not set yet';

  @override
  String roundOf(int number, int count) {
    return 'Round $number of $count';
  }

  @override
  String roundOn(int number, String date) {
    return 'Round $number, $date';
  }

  @override
  String roundPaidOutOn(String date) {
    return 'Paid out on $date';
  }

  @override
  String roundPartLine(String paid, String owed, String missing) {
    return '$paid of $owed, $missing missing';
  }

  @override
  String get roundReady => 'Ready to pay out';

  @override
  String get roundRedrawn => 'This round was drawn more than once; every draw is listed below.';

  @override
  String get roundSetInOrder => 'Set in the order';

  @override
  String roundSharesPaid(int paid, int count) {
    return '$paid of $count shares paid';
  }

  @override
  String roundShort(int number) {
    return 'R$number';
  }

  @override
  String get roundsPaidOut => 'Rounds paid out';

  @override
  String roundTitle(int number) {
    return 'Round $number';
  }

  @override
  String shares(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shares',
      one: '1 share',
    );
    return '$_temp0';
  }

  @override
  String get someoneRemoved => 'Someone removed';

  @override
  String get spinWheel => 'Spin the wheel';

  @override
  String get takesPot => 'Takes the pot';

  @override
  String tellTitle(String name) {
    return 'Tell $name';
  }

  @override
  String get tellTurn => 'Tell them it is their turn';

  @override
  String get theCommittee => 'The committee';

  @override
  String get toBeDrawn => 'to be drawn';

  @override
  String toPay(String amount) {
    return '$amount to pay';
  }

  @override
  String toPayShares(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount to pay for $count shares',
    );
    return '$_temp0';
  }
}
