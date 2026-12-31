// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'debt_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class DebtTextsEn extends DebtTexts {
  DebtTextsEn([String locale = 'en']) : super(locale);

  @override
  String get dueLater => 'Due later';

  @override
  String get dueThisWeek => 'Due this week';

  @override
  String get filterDueSoon => 'Due soon';

  @override
  String get filterOwing => 'Owing';

  @override
  String get formDeleteText => 'What is owed changes to match.';

  @override
  String get formDeleteTitle => 'Delete this line?';

  @override
  String get formDueBackOn => 'Due back on';

  @override
  String get formEditGiven => 'Edit money given';

  @override
  String get formEditPayment => 'Edit payment';

  @override
  String get formEditTaken => 'Edit money taken';

  @override
  String get formGive => 'Give money';

  @override
  String get formGivenOn => 'Given on';

  @override
  String get formIGave => 'I gave';

  @override
  String get formITook => 'I took';

  @override
  String formMoreThanOwed(String amount) {
    return '$amount more than is owed';
  }

  @override
  String get formNothingOwedYet => 'Nothing owed yet.';

  @override
  String get formOneMonth => '1 month';

  @override
  String get formOneWeek => '1 week';

  @override
  String get formPaidOn => 'Paid on';

  @override
  String get formPersonRemoved => 'Removed person';

  @override
  String get formRemindIfDate => 'With a date you are reminded the day before, on the day, and while it is overdue.';

  @override
  String formRemindWhen(String when) {
    return '$when. You will be reminded the day before, on the day, and while it is overdue.';
  }

  @override
  String get formReturnBy => 'You will return it by';

  @override
  String get formSettlesInFull => 'Settles it in full';

  @override
  String formStillOwed(String amount) {
    return '$amount will still be owed';
  }

  @override
  String get formTake => 'Take money';

  @override
  String get formTakenOn => 'Taken on';

  @override
  String get formTwoWeeks => '2 weeks';

  @override
  String get formWho => 'Who';

  @override
  String get formWhoMissing => 'Choose who';

  @override
  String formWhoOwesYou(String person, String amount) {
    return '$person: owes you $amount';
  }

  @override
  String formWhoYouOwe(String person, String amount) {
    return '$person: you owe $amount';
  }

  @override
  String get gave => 'Gave';

  @override
  String get give => 'Give';

  @override
  String get gotBack => 'Got back';

  @override
  String get guideAmount => 'Type how much you gave.';

  @override
  String get guideGive => 'Press here when you lend someone money.';

  @override
  String get guideName => 'Type the name of the person.';

  @override
  String get guidePerson => 'Here is the person, with what they owe. Press to see every line or remind them.';

  @override
  String get guideSave => 'Press to save it. Now you will not forget who owes you.';

  @override
  String get guideSettle => 'When money is paid back, all of it or a part, press here.';

  @override
  String get homeEmpty => 'Who owes what';

  @override
  String get homeEmptyText => 'Use Give when you lend money and Take when you borrow it. Add the day it is due back and you will be reminded.';

  @override
  String get homeGiveHint => 'I lent money (Ctrl+G)';

  @override
  String get homeIGave => 'I gave money';

  @override
  String get homeITook => 'I took money';

  @override
  String get homeNoOne => 'No one here';

  @override
  String homeNoOneIn(String filter) {
    return 'No one is in \"$filter\" right now.';
  }

  @override
  String get homeNoOneText => 'Try another name.';

  @override
  String get homePick => 'Pick a person';

  @override
  String get homePickText => 'What they owe, when it is due and every line show here.';

  @override
  String get homeSearchHint => 'Search people';

  @override
  String get homeSettleHint => 'Money came back';

  @override
  String get homeTakeHint => 'I borrowed money (Ctrl+T)';

  @override
  String get lineDone => 'Paid off';

  @override
  String lineDue(String date) {
    return 'Due $date';
  }

  @override
  String lineWasDue(String date) {
    return 'Was due $date';
  }

  @override
  String get nothingOwed => 'Nothing is owed either way.';

  @override
  String owesYou(String person, String amount) {
    return '$person owes you $amount';
  }

  @override
  String get paidBack => 'Paid back';

  @override
  String get personEdit => 'Edit name, phone and email';

  @override
  String get personEmailHelp => 'If they use Cash Flow with this email, they get a notification of what is owed and when.';

  @override
  String get personGoneText => 'This person was removed from the account.';

  @override
  String personNextDue(String date) {
    return 'Next due $date';
  }

  @override
  String get personRemove => 'Remove person';

  @override
  String personRemoveLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'They and their $count lines will be removed from this account.',
      one: 'They and their 1 line will be removed from this account.',
    );
    return '$_temp0';
  }

  @override
  String get personRemoveText => 'They will be removed from this account.';

  @override
  String remindCollect(String amount, String person, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Collect $amount from $person in $days days',
    );
    return '$_temp0';
  }

  @override
  String remindCollectToday(String amount, String person) {
    return 'Due today: collect $amount from $person';
  }

  @override
  String remindCollectTomorrow(String amount, String person) {
    return 'Collect $amount from $person tomorrow';
  }

  @override
  String reminderIsDue(String person, String amount, String date) {
    return 'Hi $person, a friendly reminder that $amount is due on $date. Thank you.';
  }

  @override
  String reminderNoDate(String person, String amount) {
    return 'Hi $person, a friendly reminder that $amount is still to be returned. Thank you.';
  }

  @override
  String reminderWasDue(String person, String amount, String date) {
    return 'Hi $person, a friendly reminder that $amount was due on $date. Thank you.';
  }

  @override
  String remindOwesYou(String late, String person, String amount) {
    return '$late: $person owes you $amount';
  }

  @override
  String remindReturn(String amount, String person, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Return $amount to $person in $days days',
    );
    return '$_temp0';
  }

  @override
  String remindReturnToday(String amount, String person) {
    return 'Due today: return $amount to $person';
  }

  @override
  String remindReturnTomorrow(String amount, String person) {
    return 'Return $amount to $person tomorrow';
  }

  @override
  String remindYouOwe(String late, String person, String amount) {
    return '$late: you owe $person $amount';
  }

  @override
  String reportGet(String amount) {
    return 'Get $amount';
  }

  @override
  String reportGive(String amount) {
    return 'Give $amount';
  }

  @override
  String get reportGiven => 'Given';

  @override
  String reportNet(String amount) {
    return 'Net $amount';
  }

  @override
  String get reportNoPeople => 'No people yet. Give or take money to start.';

  @override
  String get reportNothingLater => 'Nothing is due later.';

  @override
  String get reportNothingOverdue => 'Nothing is overdue.';

  @override
  String get reportNothingThisWeek => 'Nothing is due in the next seven days.';

  @override
  String get reportOverdueToGet => 'Overdue to get';

  @override
  String get reportOverdueToGive => 'Overdue to give';

  @override
  String get reportSettled => 'Settled';

  @override
  String get reportTaken => 'Taken';

  @override
  String reportToGet(String amount) {
    return 'To get $amount';
  }

  @override
  String reportToGive(String amount) {
    return 'To give $amount';
  }

  @override
  String get settle => 'Settle';

  @override
  String get settledPast => 'Settled';

  @override
  String get take => 'Take';

  @override
  String get took => 'Took';

  @override
  String get willGet => 'You will get';

  @override
  String get willGive => 'You will give';

  @override
  String youOwe(String person, String amount) {
    return 'You owe $person $amount';
  }
}
