// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'fees_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class FeesTextsEn extends FeesTexts {
  FeesTextsEn([String locale = 'en']) : super(locale);

  @override
  String get aCharge => 'A charge';

  @override
  String get aGroup => 'a group';

  @override
  String aMonthAmount(String amount) {
    return '$amount a month';
  }

  @override
  String askDue(String amount, String name, String what, String date) {
    return 'A reminder that $amount for $name, $what, is due on $date. Thank you.';
  }

  @override
  String askDueNow(String amount, String name, String what) {
    return 'A reminder that $amount for $name, $what, is due now. Thank you.';
  }

  @override
  String get askHello => 'Hello.';

  @override
  String askHelloFrom(String account) {
    return 'Hello, this is $account.';
  }

  @override
  String askLate(String amount, String name, String what) {
    return 'A reminder that $amount is overdue for $name: $what. Please pay it at your earliest. Thank you.';
  }

  @override
  String askNext(String amount, String name, String month, String date) {
    return 'A reminder that $amount for $name, the fee for $month, is due on $date. Thank you.';
  }

  @override
  String askPaid(String name) {
    return 'Thank you: the fees for $name are paid in full.';
  }

  @override
  String get cashBookNone => 'Add an Expense Tracker or a Shop to keep this money in a cash book too.';

  @override
  String get changeBack => 'Back to the group\'s fee';

  @override
  String changeMoved(String group) {
    return 'Moved to $group';
  }

  @override
  String get changeMovedOther => 'Moved to another group';

  @override
  String changeOwn(String amount) {
    return '$amount a month, their own fee';
  }

  @override
  String get changes => 'Changes';

  @override
  String changeSince(String month) {
    return 'From $month';
  }

  @override
  String get changeTakeBack => 'Take back this change';

  @override
  String get changeTakeBackDo => 'Take back';

  @override
  String changeTakeBackText(String month) {
    return 'From $month it goes back to what it was before.';
  }

  @override
  String get changeTakeBackTitle => 'Take back this change?';

  @override
  String get chargeAdd => 'Add charge';

  @override
  String get chargeAddFirst => 'Add a charge, such as admission or an exam fee';

  @override
  String get chargeAddOne => 'Add a charge';

  @override
  String get chargeAmountMissing => 'Enter the amount';

  @override
  String get chargeDelete => 'Delete this charge';

  @override
  String get chargeDeleteLine => 'The Cash In line of that receipt is changed or removed too.';

  @override
  String chargeDeletePaid(String what, String amount, String paid) {
    return '$what, $amount, and the $paid paid towards it.';
  }

  @override
  String chargeDeleteText(String what, String amount) {
    return '$what, $amount.';
  }

  @override
  String get chargeDeleteTitle => 'Delete this charge?';

  @override
  String chargeEach(int count, String group) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Each of the $count members in $group owes it once, until it is paid.',
      one: 'Each of the 1 member in $group owes it once, until it is paid.',
    );
    return '$_temp0';
  }

  @override
  String get chargeEachAmount => 'Amount for each member';

  @override
  String chargeFor(String name) {
    return 'A charge for $name';
  }

  @override
  String chargeNobody(String group) {
    return 'Nobody is in $group now.';
  }

  @override
  String get chargeOnce => 'Owed once, on top of the monthly fee, until it is paid.';

  @override
  String get chargeOwedFrom => 'Owed from';

  @override
  String chargeOwedFromDay(String date) {
    return 'Owed from $date';
  }

  @override
  String chargePaid(String amount) {
    return '$amount paid';
  }

  @override
  String get charges => 'Charges';

  @override
  String chargeSince(String date) {
    return 'since $date';
  }

  @override
  String chargesOwed(String amount) {
    return '$amount owed';
  }

  @override
  String get chargesText => 'One-time charges, such as admission or an exam fee, are owed on top of the monthly fee.';

  @override
  String get chargeWhat => 'What for';

  @override
  String get chargeWhatHint => 'Admission, exam fee';

  @override
  String get chargeWhatMissing => 'Say what it is for';

  @override
  String get collect => 'Collect fee';

  @override
  String get collectAmount => 'Amount received';

  @override
  String get collectAmountMissing => 'Enter the fee received';

  @override
  String collectMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get collectMonthsTitle => 'Months';

  @override
  String get collectNobodyFound => 'No member found.';

  @override
  String get collectNoMember => 'Add a member first.';

  @override
  String get collectNothingAfter => 'Nothing owed after this.';

  @override
  String get collectNothingOwed => 'Nothing is owed.';

  @override
  String get collectOn => 'Received on';

  @override
  String collectOwedFor(String amount, String what) {
    return '$amount owed for $what.';
  }

  @override
  String collectPaidUp(String month, String date) {
    return 'Paid up. $month is due on $date.';
  }

  @override
  String collectPaidUpTo(String month) {
    return 'Paid up to $month after this.';
  }

  @override
  String collectPart(String what) {
    return '$what, part';
  }

  @override
  String get collectPays => 'This pays';

  @override
  String collectRest(String month) {
    return '$month, the rest';
  }

  @override
  String collectStillOwed(String amount) {
    return 'Still owed after this: $amount';
  }

  @override
  String collectTooMuch(String amount) {
    return '$amount is more than the fees owed.';
  }

  @override
  String get collectWhoMissing => 'Choose a member';

  @override
  String dayToDay(String from, String to) {
    return '$from to $to';
  }

  @override
  String dueDate(String date) {
    return 'due $date';
  }

  @override
  String get dueEachMonth => 'Due each month on';

  @override
  String get dueJoiningDay => 'The day each member joined';

  @override
  String dueOnDay(String day) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        '1': 'The 1st',
        '2': 'The 2nd',
        '3': 'The 3rd',
        '21': 'The 21st',
        '22': 'The 22nd',
        '23': 'The 23rd',
        '31': 'The last day',
        'other': 'The ${day}th',
      },
    );
    return '$_temp0';
  }

  @override
  String get factOwnFee => 'Own fee';

  @override
  String get fee => 'Fee';

  @override
  String feeBack(String amount, String group) {
    return 'Back to $amount a month, the fee of $group, and any change to it from then on.';
  }

  @override
  String get feeChange => 'Change the fee';

  @override
  String feeEarlier(String month, String amount) {
    return '$month and earlier stay at $amount.';
  }

  @override
  String feeEditGroup(String amount) {
    return '$amount a month, the group\'s fee. For a discount or a new fee from a month, use Change the fee.';
  }

  @override
  String feeEditOwn(String amount) {
    return '$amount a month, a fee of their own. For a discount or a new fee from a month, use Change the fee.';
  }

  @override
  String get feeForEach => 'Monthly fee for each';

  @override
  String get feeFrom => 'From';

  @override
  String get feeFromFirst => 'From the first month.';

  @override
  String get feeGroupHelp => 'The group\'s fee. When it changes, theirs changes too.';

  @override
  String get feeMissing => 'Enter the monthly fee';

  @override
  String get feeMonthly => 'Monthly fee';

  @override
  String get feeNew => 'New monthly fee';

  @override
  String get feeNewMissing => 'Enter the new monthly fee';

  @override
  String feeNowGroup(String name, String amount, String group) {
    return '$name pays $amount a month now, the fee of $group.';
  }

  @override
  String feeNowOwn(String name, String amount) {
    return '$name pays $amount a month now, a fee of their own.';
  }

  @override
  String get feeOfGroup => 'The group\'s fee';

  @override
  String get feeOwn => 'Their own fee';

  @override
  String get feeOwnAmount => 'Their monthly fee';

  @override
  String get feeOwnHelp => 'A fee of their own. Changes to the group fee will not count for them.';

  @override
  String get feeOwnMissing => 'Enter their monthly fee';

  @override
  String get feeOwnText => 'A discount, a scholarship or a different fee. Changes to the group fee no longer count for them.';

  @override
  String get feePaidAhead => 'Money already paid for those months counts towards the new fee.';

  @override
  String get feeSave => 'Change fee';

  @override
  String firstFeeDue(String date) {
    return 'the first fee is due on $date';
  }

  @override
  String get group => 'Group';

  @override
  String get groupAdd => 'Add group';

  @override
  String get groupAllMembers => 'All members';

  @override
  String get groupCharge => 'A charge for everyone';

  @override
  String groupCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count groups',
      one: '1 group',
    );
    return '$_temp0';
  }

  @override
  String get groupDelete => 'Delete group';

  @override
  String get groupDeleteText => 'The group has no members, so nothing else is removed.';

  @override
  String get groupDeleteUsed => 'Delete group (it has members)';

  @override
  String get groupEdit => 'Edit group';

  @override
  String get groupFee => 'Monthly fee of the group';

  @override
  String groupFeeFixed(String amount) {
    return 'The fee is $amount a month now. To set a new fee from a month, use Change the fee.';
  }

  @override
  String get groupFeeMissing => 'Enter the monthly fee of the group';

  @override
  String groupFeeNow(String amount) {
    return 'The fee is $amount a month now.';
  }

  @override
  String groupFeeOwn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count with a fee of their own keep theirs.',
      one: '1 with a fee of their own keeps it.',
    );
    return '$_temp0';
  }

  @override
  String groupFeePay(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members pay the new fee.',
      one: '1 member pays the new fee.',
    );
    return '$_temp0';
  }

  @override
  String groupFeeTitle(String group) {
    return 'Change the fee of $group';
  }

  @override
  String get groupHint => 'Class 5, Morning batch, Gold plan';

  @override
  String groupMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String get groupNameMissing => 'Name the group, such as Class 5 or Morning batch';

  @override
  String get groupNew => 'New group';

  @override
  String get groupOptions => 'Group options';

  @override
  String groupOverdue(int count) {
    return '$count overdue';
  }

  @override
  String groupPaid(int count) {
    return '$count paid';
  }

  @override
  String get groups => 'Groups';

  @override
  String get groupsNone => 'No groups yet.';

  @override
  String get guideAdd => 'Press here to add your first member or student.';

  @override
  String get guideCollect => 'When someone pays, press here. You can take one month or several.';

  @override
  String get guideFee => 'Type what each member of it pays a month.';

  @override
  String get guideGroup => 'Type the class, batch or plan they are in, such as Class 5 or Morning.';

  @override
  String get guideMonth => 'This month at a glance: how much came in, and who has not paid yet.';

  @override
  String get guideName => 'Type the name of the member.';

  @override
  String get guideSave => 'Press to save the member.';

  @override
  String get homeAddFirst => 'Add a member';

  @override
  String get homeAddHint => 'Add a member or student (Ctrl+M)';

  @override
  String homeAll(int count) {
    return 'All $count';
  }

  @override
  String get homeAllGroups => 'All groups';

  @override
  String get homeCollectHint => 'Record a fee received (Ctrl+I)';

  @override
  String get homeEmpty => 'Every fee, month by month';

  @override
  String get homeEmptyText => 'Add your classes, batches or plans and the members in each. See at a glance who has paid this month and who has not, collect one month or several, give a receipt, and remind everyone who is late in a few taps.';

  @override
  String homeLeft(int count) {
    return 'Left $count';
  }

  @override
  String homeMembersPaid(int members, int paid) {
    String _temp0 = intl.Intl.pluralLogic(
      members,
      locale: localeName,
      other: '$paid of $members members have paid this month.',
      one: '$paid of 1 member has paid this month.',
    );
    return '$_temp0';
  }

  @override
  String get homeNobodyHere => 'No members here.';

  @override
  String get homeNobodyPays => 'No member pays this month yet.';

  @override
  String get homeNoMembers => 'No members yet. Add one, or paste a list of names.';

  @override
  String get homeNoneChosen => 'No member chosen';

  @override
  String get homeNoneChosenText => 'Choose a member on the list to see their months and payments.';

  @override
  String homeNotPaid(int count) {
    return 'Not paid $count';
  }

  @override
  String homeOfIn(String amount) {
    return 'of $amount in';
  }

  @override
  String homeOverdue(int count) {
    return 'Overdue $count';
  }

  @override
  String homePaid(int count) {
    return 'Paid $count';
  }

  @override
  String homePartPaid(int count) {
    return 'Part paid $count';
  }

  @override
  String homeRemind(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Send a reminder to all $count who owe',
      one: 'Send a reminder to the 1 who owes',
    );
    return '$_temp0';
  }

  @override
  String joined(String group, String date) {
    return 'Joined $group on $date.';
  }

  @override
  String joinedOwnFee(String group, String date, String amount) {
    return 'Joined $group on $date with a fee of their own of $amount.';
  }

  @override
  String joinsOn(String date) {
    return 'Joins $date';
  }

  @override
  String get leaveLastDay => 'Last day';

  @override
  String get leaveNothingOwed => 'Nothing will be owed.';

  @override
  String leaveOwed(String amount) {
    return 'Still owed then: $amount.';
  }

  @override
  String leaveOwedUpTo(String month) {
    return 'The fee is owed up to the end of $month and not after. Their history stays.';
  }

  @override
  String leaveTitle(String name) {
    return '$name is leaving';
  }

  @override
  String leavingOn(String date) {
    return 'Leaving $date';
  }

  @override
  String get member => 'Member';

  @override
  String get memberAdd => 'Add member';

  @override
  String get memberDelete => 'Delete member';

  @override
  String memberDeleteReceipts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The member and $count receipts will be removed, as if never entered. When a member leaves, use Member leaving instead to keep the history.',
      one: 'The member and 1 receipt will be removed, as if never entered. When a member leaves, use Member leaving instead to keep the history.',
    );
    return '$_temp0';
  }

  @override
  String get memberDeleteText => 'The member will be removed, as if never entered. When a member leaves, use Member leaving instead to keep the history.';

  @override
  String get memberEdit => 'Edit member';

  @override
  String get memberGoneText => 'This member was deleted from the account.';

  @override
  String get memberGroupHelp => 'From the start. To move them from a month on, use Move to another group.';

  @override
  String get memberJoinedIn => 'Joined in';

  @override
  String get memberJoinedOn => 'Joined on';

  @override
  String get memberLeaving => 'Member leaving';

  @override
  String get memberNameMissing => 'Enter the member\'s name';

  @override
  String get memberNotLeaving => 'Not leaving after all';

  @override
  String get memberOne => 'One member';

  @override
  String get memberOptions => 'Member options';

  @override
  String memberOwedFrom(String month) {
    return 'The fee is owed for every month from $month, the first one in full, and nothing before.';
  }

  @override
  String get memberPhoneHelp => 'Theirs or a parent\'s, for reminders and receipts on WhatsApp or by text message';

  @override
  String get members => 'Members';

  @override
  String get membersAdd => 'Add members';

  @override
  String membersAddCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count members',
    );
    return '$_temp0';
  }

  @override
  String membersListed(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members: $names',
      one: '1 member: $names',
    );
    return '$_temp0';
  }

  @override
  String get membersMissing => 'Paste or type one name on each line';

  @override
  String get membersNames => 'Names';

  @override
  String get membersNamesHelp => 'One name on each line. A phone number after a name is kept too.';

  @override
  String get membersNamesHint => 'Ali Raza 0300 1234567\nHina Malik\nUsman Tariq';

  @override
  String get membersPaste => 'Paste a list';

  @override
  String get monthByMonth => 'Month by month';

  @override
  String monthsLate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months late',
      one: '1 month late',
    );
    return '$_temp0';
  }

  @override
  String get move => 'Move';

  @override
  String moveDueJoined(String group) {
    return 'Fees in $group are due on the day each joined.';
  }

  @override
  String moveDueOn(String group, String day) {
    return 'Fees in $group are due on $day.';
  }

  @override
  String get moveNoGroup => 'There is no other group yet. Add one first.';

  @override
  String moveNow(String name, String group) {
    return '$name is in $group now.';
  }

  @override
  String moveOwnFee(String amount) {
    return 'They keep their own fee of $amount.';
  }

  @override
  String moveText(String month, String amount, String group) {
    return 'From $month they pay $amount a month, the fee of $group. Earlier months stay as they were.';
  }

  @override
  String moveTitle(String name) {
    return 'Move $name';
  }

  @override
  String get moveTo => 'To';

  @override
  String get moveToOther => 'Move to another group';

  @override
  String nextFee(String amount, String month) {
    return '$amount from $month';
  }

  @override
  String noteFee(String about) {
    return 'Fee: $about';
  }

  @override
  String get nothingOwedYet => 'nothing owed yet';

  @override
  String owedFee(String months) {
    return 'the fee for $months';
  }

  @override
  String owedFor(String what) {
    return 'owed for $what';
  }

  @override
  String get paidAhead => 'Paid ahead';

  @override
  String paidToEndOf(String month) {
    return 'to the end of $month';
  }

  @override
  String get paidUp => 'Paid up';

  @override
  String get payments => 'Payments';

  @override
  String get paymentsNone => 'No fee collected yet.';

  @override
  String get receipt => 'Fee receipt';

  @override
  String receiptChargePart(String what) {
    return '$what (part)';
  }

  @override
  String receiptChargeRest(String what) {
    return '$what (rest)';
  }

  @override
  String receiptCollected(String amount) {
    return 'Fee collected: $amount';
  }

  @override
  String get receiptDelete => 'Delete receipt';

  @override
  String get receiptDeleted => 'Receipt deleted';

  @override
  String get receiptDeletedText => 'This payment no longer counts.';

  @override
  String receiptDeleteText(String amount, String date) {
    return '$amount on $date no longer counts, and the months and charges it paid are owed again.';
  }

  @override
  String get receiptDeleteTitle => 'Delete this receipt?';

  @override
  String receiptMonth(String month) {
    return 'Fee for $month';
  }

  @override
  String receiptMonthPart(String month) {
    return 'Fee for $month (part)';
  }

  @override
  String receiptMonthRest(String month) {
    return 'Fee for $month (rest)';
  }

  @override
  String get receiptMore => 'More than the fees owed';

  @override
  String remindMany(int count, String month, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members have not paid the $month fee, $amount in all',
    );
    return '$_temp0';
  }

  @override
  String remindOne(String name, String month, String amount) {
    return '$name has not paid the $month fee, $amount';
  }

  @override
  String get remindSubject => 'Fee reminder';

  @override
  String get reportDue => 'Due';

  @override
  String get reportFor => 'For';

  @override
  String get reportLeft => 'left';

  @override
  String get reportMembersOwing => 'Members owing';

  @override
  String get reportNobodyOwes => 'No member owes a fee.';

  @override
  String get reportNoGroup => 'No group';

  @override
  String get reportNotLate => 'Not late';

  @override
  String get reportOwed => 'Owed';

  @override
  String get reportOwedInAll => 'Owed in all';

  @override
  String get reportPaid => 'Paid';

  @override
  String get searchHint => 'Search by name or phone';

  @override
  String since(String date) {
    return 'Since $date';
  }

  @override
  String get statusLeft => 'Left';

  @override
  String terms(String fee, String day) {
    return '$fee a month, due on $day';
  }

  @override
  String termsJoined(String fee) {
    return '$fee a month, due on the day each joined';
  }

  @override
  String get theirGroup => 'their group';

  @override
  String get tileAMonth => 'a month';

  @override
  String tileChargesOwed(String charges) {
    return '$charges owed';
  }

  @override
  String get tileLeft => 'left';

  @override
  String get tileOwed => 'owed';

  @override
  String get usualAdmission => 'Admission';

  @override
  String get usualAnnual => 'Annual charges';

  @override
  String get usualBooks => 'Books';

  @override
  String get usualExam => 'Exam fee';

  @override
  String get usualLate => 'Late fee';

  @override
  String get usualRegistration => 'Registration';

  @override
  String get usualTrip => 'Trip';

  @override
  String get usualUniform => 'Uniform';
}
