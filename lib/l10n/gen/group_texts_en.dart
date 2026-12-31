// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'group_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class GroupTextsEn extends GroupTexts {
  GroupTextsEn([String locale = 'en']) : super(locale);

  @override
  String afterGets(String name, String amount) {
    return '$name gets back $amount';
  }

  @override
  String afterOwes(String name, String amount) {
    return '$name owes $amount';
  }

  @override
  String afterSettled(String name) {
    return '$name is settled up';
  }

  @override
  String afterYouGet(String amount) {
    return 'You get back $amount';
  }

  @override
  String afterYouOwe(String amount) {
    return 'You owe $amount';
  }

  @override
  String get afterYouSettled => 'You are settled up';

  @override
  String get allEven => 'All even';

  @override
  String allFor(String name) {
    return 'All for $name';
  }

  @override
  String get allForSomeone => 'All for someone';

  @override
  String get allForYou => 'All for You';

  @override
  String get anotherDay => 'Another day';

  @override
  String get everyoneSettled => 'Everyone is settled up';

  @override
  String get everyoneSettledStop => 'Everyone is settled up.';

  @override
  String get expenseAdd => 'Add expense';

  @override
  String expenseAddsUp(String amount) {
    return 'Adds up to $amount';
  }

  @override
  String get expenseClearAll => 'Clear all';

  @override
  String get expenseDeleteText => 'Its amount comes off everyone\'s balance. This cannot be undone.';

  @override
  String get expenseDeleteTitle => 'Delete this expense?';

  @override
  String get expenseEdit => 'Edit expense';

  @override
  String get expenseEveryone => 'Everyone';

  @override
  String get expenseNoAmount => 'Enter the amount to see each part';

  @override
  String get expenseNoteHint => 'Anything to remember about it';

  @override
  String expensePaidFull(String amount) {
    return 'Paid in full: $amount';
  }

  @override
  String get expensePhoto => 'Photo of the bill';

  @override
  String expenses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses',
      one: '1 expense',
    );
    return '$_temp0';
  }

  @override
  String get expenseSave => 'Save expense';

  @override
  String get expenseSeveral => 'Several people';

  @override
  String get expenseSplit => 'Split';

  @override
  String get expenseWhat => 'What was it';

  @override
  String get expenseWhatHint => 'Dinner, fuel, the hotel';

  @override
  String get expenseWhatMissing => 'Say what it was';

  @override
  String get expenseWhen => 'When';

  @override
  String get getsBack => 'Gets back';

  @override
  String getsBackAmount(String amount) {
    return 'Gets back $amount';
  }

  @override
  String get guideExpense => 'When someone pays for the group, press here. It is shared between everyone.';

  @override
  String get guideName => 'Type a name and press Add, once for each person. You are in the group already.';

  @override
  String get guideOwes => 'Who owes whom shows here, in as few payments as possible.';

  @override
  String get guidePeople => 'Press here to add the people who share the costs.';

  @override
  String get guideStart => 'Press to start the group.';

  @override
  String get homeEmpty => 'Split costs with a group';

  @override
  String get homeEmptyText => 'Add the people on the trip, in the flat or at the dinner, then each expense and who paid it. Everyone sees who owes whom, in as few payments as possible.';

  @override
  String get homeEmptyViewer => 'The group is not set up yet. It shows here once the owner adds the people.';

  @override
  String get homeExpenseHint => 'What it was, who paid and who it is for (Ctrl+O)';

  @override
  String get homeLines => 'Expenses and payments';

  @override
  String get homeSettleHint => 'Record a payment between two people (Ctrl+I)';

  @override
  String get homeShare => 'Share with the group';

  @override
  String get left => 'Left';

  @override
  String lineAmounts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Split by amounts between $count',
    );
    return '$_temp0';
  }

  @override
  String get lineArriving => 'Arriving';

  @override
  String get lineBorrowed => 'You borrowed';

  @override
  String lineEqually(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Split equally between $count',
    );
    return '$_temp0';
  }

  @override
  String get lineLent => 'You lent';

  @override
  String get lineNotIn => 'Not in it';

  @override
  String get linePaidMine => 'Your part, paid';

  @override
  String linePercentage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Split by percentage between $count',
    );
    return '$_temp0';
  }

  @override
  String get linesEmpty => 'No expenses yet';

  @override
  String get linesEmptyText => 'Add the first one with Add expense: what it was, who paid and who it is for.';

  @override
  String get linesEmptyViewer => 'Expenses show here once someone adds them.';

  @override
  String lineShares(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Split by shares between $count',
    );
    return '$_temp0';
  }

  @override
  String mailSettle(String group) {
    return '$group: settling up';
  }

  @override
  String get me => 'Me';

  @override
  String get mineNothing => 'Nothing for you to pay or get back.';

  @override
  String get mineSettle => 'Settle up with the payments below.';

  @override
  String nameYou(String name) {
    return '$name (you)';
  }

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get oweEmpty => 'Add an expense and who owes whom shows here.';

  @override
  String get oweNobody => 'No one owes anyone.';

  @override
  String get oweRecord => 'Record';

  @override
  String get owes => 'Owes';

  @override
  String owesAmount(String amount) {
    return 'Owes $amount';
  }

  @override
  String get paidBy => 'Paid by';

  @override
  String paidLeft(String amount) {
    return '$amount not paid by anyone yet';
  }

  @override
  String paidMany(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people paid $amount',
    );
    return '$_temp0';
  }

  @override
  String paidMine(String amount) {
    return 'You paid $amount';
  }

  @override
  String paidName(String from, String to) {
    return '$from paid $to';
  }

  @override
  String paidOne(String name, String amount) {
    return '$name paid $amount';
  }

  @override
  String paidOver(String amount) {
    return '$amount paid more than the amount';
  }

  @override
  String paidTwo(String first, String second, String amount) {
    return '$first and $second paid $amount';
  }

  @override
  String paidYou(String name) {
    return '$name paid you';
  }

  @override
  String get paymentDeleteText => 'The two go back to owing what they did before it.';

  @override
  String get paymentDeleteTitle => 'Delete this payment?';

  @override
  String get paymentEdit => 'Edit payment';

  @override
  String get paymentRecord => 'Record payment';

  @override
  String payments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments',
      one: '1 payment',
    );
    return '$_temp0';
  }

  @override
  String pays(String from, String to) {
    return '$from pays $to';
  }

  @override
  String paysYou(String name) {
    return '$name pays you';
  }

  @override
  String get peopleAlways => 'Always in the group';

  @override
  String get peopleBack => 'Back in the group';

  @override
  String peopleBackDone(String name) {
    return '$name is back in the group.';
  }

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
    );
    return '$_temp0';
  }

  @override
  String peopleCountIn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people in the group',
    );
    return '$_temp0';
  }

  @override
  String get peopleInExpenses => 'In expenses';

  @override
  String get peopleInGroup => 'People in the group';

  @override
  String get peopleLeft => 'Mark as left';

  @override
  String peopleLeftDone(String name) {
    return '$name left the group. Their expenses and balance stay.';
  }

  @override
  String get peopleMissing => 'Add at least one other person';

  @override
  String get peopleNotYou => 'You are not in the list yet. Pick yourself on the main screen, or add yourself there.';

  @override
  String peopleRemoveText(String name) {
    return '$name has no expenses or payments, so nothing else changes.';
  }

  @override
  String get peopleSetUpElsewhere => 'The group was set up on another device. Close this to see it.';

  @override
  String get peopleStart => 'Start the group';

  @override
  String get peopleText => 'People can be added at any time. Someone with expenses cannot be removed: mark them as left, and they keep their expenses and balance.';

  @override
  String get peopleTextNew => 'Add everyone who shares the costs: friends on the trip, flatmates, the people at dinner. You are in it already.';

  @override
  String remindMe(String name, String group, String amount) {
    return 'Hi $name, for $group you owe me $amount. Thank you!';
  }

  @override
  String remindOther(String name, String group, String other, String amount) {
    return 'Hi $name, for $group you owe $other $amount. Thank you!';
  }

  @override
  String get reportByTitle => 'By title';

  @override
  String get reportExpenses => 'Expenses';

  @override
  String reportGot(String amount) {
    return 'Got $amount';
  }

  @override
  String get reportNobody => 'No one in the group yet.';

  @override
  String get reportNoExpenses => 'No expenses in this period.';

  @override
  String get reportOfTotal => 'Of the total';

  @override
  String get reportPays => 'Pays';

  @override
  String get reportPaysTo => 'To';

  @override
  String reportSent(String amount) {
    return 'Sent $amount';
  }

  @override
  String get reportSpent => 'Spent';

  @override
  String get reportTimes => 'Times';

  @override
  String get reportTitle => 'Title';

  @override
  String get reportToSettle => 'Who pays whom to settle';

  @override
  String get settleAfter => 'After this';

  @override
  String get settledUp => 'Settled up';

  @override
  String get settleFrom => 'Who paid';

  @override
  String get settleNobody => 'Add someone to the group first.';

  @override
  String get settleNoteHint => 'Cash, bank transfer';

  @override
  String get settleSame => 'Choose two different people';

  @override
  String settleSuggested(String amount) {
    return 'Suggested: $amount';
  }

  @override
  String get settleTo => 'Who got it';

  @override
  String get settleUp => 'Settle up';

  @override
  String get settleUse => 'Use it';

  @override
  String get setUp => 'Set up the group';

  @override
  String get share => 'Share';

  @override
  String shareLine(String amount) {
    return 'Share $amount';
  }

  @override
  String get sheetArriving => 'This expense is still arriving from another device. It counts once all of it is here.';

  @override
  String get sheetNote => 'Note';

  @override
  String get someoneRemoved => 'Someone removed';

  @override
  String get splitAmounts => 'Amounts';

  @override
  String get splitBelowZero => 'No part can be below zero';

  @override
  String get splitByPercentage => 'By percentage';

  @override
  String get splitByShares => 'By shares';

  @override
  String get splitEqually => 'Equally';

  @override
  String get splitExact => 'Exact amounts';

  @override
  String splitLeft(String amount) {
    return '$amount still to split';
  }

  @override
  String get splitNoAmount => 'Enter the amount first';

  @override
  String get splitNobody => 'Choose who it is split between';

  @override
  String get splitNoParts => 'Enter at least one amount';

  @override
  String get splitNoShare => 'Give at least one person a share';

  @override
  String splitOver(String amount) {
    return '$amount more than the amount';
  }

  @override
  String splitPercent(String percent) {
    return 'The percentages add up to $percent%, not 100%';
  }

  @override
  String get splitShares => 'Shares';

  @override
  String get stillArriving => 'Still arriving from another device';

  @override
  String summaryGetsBack(String name, String paid, String share, String amount) {
    return '$name: paid $paid, share $share, gets back $amount';
  }

  @override
  String summaryOwes(String name, String paid, String share, String amount) {
    return '$name: paid $paid, share $share, owes $amount';
  }

  @override
  String summaryPays(String from, String to, String amount) {
    return '$from pays $to $amount';
  }

  @override
  String get summarySend => 'Send a summary';

  @override
  String summarySettled(String name, String paid, String share) {
    return '$name: paid $paid, share $share, settled up';
  }

  @override
  String summarySubject(String group) {
    return '$group: who owes whom';
  }

  @override
  String summaryTotal(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Total spent: $amount ($count expenses)',
      one: 'Total spent: $amount (1 expense)',
    );
    return '$_temp0';
  }

  @override
  String get theGroup => 'The group';

  @override
  String get toSettle => 'To settle up';

  @override
  String get totalSpent => 'Total spent';

  @override
  String weightShares(num count, String number) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$number shares',
      one: '1 share',
    );
    return '$_temp0';
  }

  @override
  String get whichYou => 'Which one are you?';

  @override
  String get whichYouNone => 'I am not in the list';

  @override
  String get whichYouText => 'Pick yourself, and the group shows what you owe and what you get back.';

  @override
  String get whoOwes => 'Who owes whom';

  @override
  String get youAreOwed => 'You are owed';

  @override
  String get youOwe => 'You owe';

  @override
  String youPaidName(String name) {
    return 'You paid $name';
  }

  @override
  String youPay(String name) {
    return 'You pay $name';
  }

  @override
  String get yourShare => 'Your share';
}
