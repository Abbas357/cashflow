// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'rent_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class RentTextsEn extends RentTexts {
  RentTextsEn([String locale = 'en']) : super(locale);

  @override
  String get addressOptional => 'Address (optional)';

  @override
  String advanceHeld(String amount) {
    return 'Advance $amount held';
  }

  @override
  String advanceKept(String amount) {
    return 'Advance $amount, kept';
  }

  @override
  String advanceReturned(String amount) {
    return 'Advance $amount, returned';
  }

  @override
  String aMonthAmount(String amount) {
    return '$amount a month';
  }

  @override
  String askDue(String name, String unit, String amount, String months, String date) {
    return 'Hello $name, a reminder that the rent for $unit, $amount for $months, is due on $date. Thank you.';
  }

  @override
  String askDueRest(String name, String unit, String amount, String months, String date) {
    return 'Hello $name, a reminder that the rest of the rent for $unit, $amount for $months, is due on $date. Thank you.';
  }

  @override
  String askLate(String name, String unit, String amount, String months) {
    return 'Hello $name, this is a reminder that the rent for $unit is overdue: $amount for $months. Please pay it at your earliest. Thank you.';
  }

  @override
  String askLateRest(String name, String unit, String amount, String months) {
    return 'Hello $name, this is a reminder that the rest of the rent for $unit is overdue: $amount for $months. Please pay it at your earliest. Thank you.';
  }

  @override
  String askNext(String name, String unit, String amount, String month, String date) {
    return 'Hello $name, a reminder that the rent for $unit, $amount for $month, is due on $date. Thank you.';
  }

  @override
  String askPaid(String name, String unit) {
    return 'Hello $name, thank you: the rent for $unit is paid in full.';
  }

  @override
  String get cashBookNone => 'Add an Expense Tracker or a Shop to keep this money in a cash book too.';

  @override
  String changeEarlier(String month, String amount) {
    return '$month and earlier stay at $amount.';
  }

  @override
  String get changeFrom => 'From';

  @override
  String get changeFromFirst => 'From the first month.';

  @override
  String get changeMissing => 'Enter the new monthly rent';

  @override
  String get changeNew => 'New monthly rent';

  @override
  String changeNow(String name, String amount) {
    return '$name pays $amount a month now.';
  }

  @override
  String get changePaidAhead => 'Money already paid for those months counts towards the new rent.';

  @override
  String get changeRent => 'Change the rent';

  @override
  String get changes => 'Rent changes';

  @override
  String get changeSave => 'Change rent';

  @override
  String changeSince(String month) {
    return 'From $month';
  }

  @override
  String changeStarted(String amount, String month) {
    return 'Started at $amount in $month.';
  }

  @override
  String get changeTakeBack => 'Take back this change';

  @override
  String get changeTakeBackDo => 'Take back';

  @override
  String changeTakeBackText(String month) {
    return 'From $month the rent goes back to what it was before.';
  }

  @override
  String get changeTakeBackTitle => 'Take back this rent change?';

  @override
  String get collect => 'Collect rent';

  @override
  String get collectAmount => 'Amount received';

  @override
  String get collectAmountMissing => 'Enter the rent received';

  @override
  String get collectNoTenant => 'Add a tenant first.';

  @override
  String get collectNothingAfter => 'Nothing owed after this.';

  @override
  String get collectNothingOwed => 'Nothing is owed.';

  @override
  String get collectOn => 'Received on';

  @override
  String collectOwedFor(String amount, String months) {
    return '$amount owed for $months.';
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
  String collectPart(String month) {
    return '$month, part';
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
    return '$amount is more than the rent owed.';
  }

  @override
  String get collectWhoMissing => 'Choose a tenant';

  @override
  String get costAdd => 'Add cost';

  @override
  String get costAddFirst => 'Add a cost, such as a repair or tax';

  @override
  String get costAgent => 'Agent fee';

  @override
  String get costAmountMissing => 'Enter the amount';

  @override
  String get costCleaning => 'Cleaning';

  @override
  String get costDelete => 'Delete this cost';

  @override
  String costDeleteText(String what, String amount, String date) {
    return '$what, $amount on $date.';
  }

  @override
  String get costDeleteTitle => 'Delete this cost?';

  @override
  String get costElectrician => 'Electrician';

  @override
  String get costOn => 'Paid on';

  @override
  String get costPaint => 'Paint';

  @override
  String get costPlumbing => 'Plumbing';

  @override
  String get costRepair => 'Repair';

  @override
  String get costs => 'Costs';

  @override
  String get costTank => 'Water tank';

  @override
  String get costTax => 'Property tax';

  @override
  String costTitle(String unit) {
    return 'A cost on $unit';
  }

  @override
  String get costWhat => 'What for';

  @override
  String get costWhatHint => 'Repair, property tax';

  @override
  String get costWhatMissing => 'Say what it was for';

  @override
  String dayToDay(String from, String to) {
    return '$from to $to';
  }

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
  String get earlierHeld => 'advance held';

  @override
  String get earlierKept => 'advance kept';

  @override
  String get earlierOwes => 'owes';

  @override
  String get earlierReturned => 'advance returned';

  @override
  String get earned => 'Earned';

  @override
  String get earns => 'What it earns';

  @override
  String get earnsCollected => 'Rent collected';

  @override
  String get empty => 'Empty';

  @override
  String factNextRent(String amount, String month) {
    return '$amount from $month';
  }

  @override
  String factRent(String rent, String day) {
    return '$rent a month, due on $day';
  }

  @override
  String get fromAdvance => 'From the advance';

  @override
  String get guideAdd => 'Press here to add your first tenant, with the house, flat or shop they rent.';

  @override
  String get guideCollect => 'When a tenant pays, press here. You can give them a receipt.';

  @override
  String get guideMonth => 'This month at a glance: what is due, what came in and what is late.';

  @override
  String get guideName => 'Type the name of the tenant.';

  @override
  String get guideRent => 'Type the rent for one month.';

  @override
  String get guideSave => 'Press to save the tenant.';

  @override
  String get guideUnit => 'Type what you call the place, such as Flat 2 or Shop 5.';

  @override
  String get homeAddFirst => 'Add a tenant';

  @override
  String get homeAddHint => 'Put a tenant in a unit (Ctrl+T)';

  @override
  String homeAll(int count) {
    return 'All $count';
  }

  @override
  String get homeCollectHint => 'Record rent received (Ctrl+I)';

  @override
  String homeEarlierOwes(String amount) {
    return 'Earlier tenant owes $amount';
  }

  @override
  String get homeEmpty => 'Every rent, month by month';

  @override
  String get homeEmptyText => 'Add your houses, flats and shops with the tenant in each. See at a glance whose rent is in and whose is late, collect part or all of it, and give a receipt on the spot.';

  @override
  String homeEmptyUnits(int count) {
    return 'Empty $count';
  }

  @override
  String get homeNoTenantPays => 'No tenant pays this month yet.';

  @override
  String homeNotPaid(int count) {
    return 'Not paid $count';
  }

  @override
  String get homeNoUnits => 'No units here.';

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
  String homeTenantsPaid(int tenants, int paid) {
    String _temp0 = intl.Intl.pluralLogic(
      tenants,
      locale: localeName,
      other: '$paid of $tenants tenants have paid this month.',
      one: '$paid of 1 tenant has paid this month.',
    );
    return '$_temp0';
  }

  @override
  String leaveAdvance(String amount) {
    return 'The advance of $amount';
  }

  @override
  String get leaveKept => 'Kept';

  @override
  String get leaveLastDay => 'Last day';

  @override
  String get leaveNothingOwed => 'Nothing will be owed.';

  @override
  String leaveOwed(String amount, String months) {
    return 'Still owed then: $amount for $months.';
  }

  @override
  String leaveOwedUpTo(String month) {
    return 'Rent is owed up to the end of $month and not after. Their history stays.';
  }

  @override
  String get leaveReturned => 'Returned';

  @override
  String get leaveSave => 'Close tenancy';

  @override
  String leaveTitle(String name) {
    return '$name is leaving';
  }

  @override
  String leaveUseAdvance(String amount) {
    return 'Use $amount of it for the rent owed';
  }

  @override
  String get leaveUseAdvanceText => 'Recorded as rent paid from the advance';

  @override
  String leavingOn(String date) {
    return 'Leaving $date';
  }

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
  String get movedInOn => 'Moved in on';

  @override
  String movesIn(String date) {
    return 'Moves in $date';
  }

  @override
  String noteCost(String unit, String what) {
    return '$unit: $what';
  }

  @override
  String get noTenant => 'No tenant';

  @override
  String noteRent(String about) {
    return 'Rent: $about';
  }

  @override
  String get nothingOwedYet => 'nothing owed yet';

  @override
  String owedFor(String months) {
    return 'owed for $months';
  }

  @override
  String paidToEndOf(String month) {
    return 'to the end of $month';
  }

  @override
  String get paidUp => 'Paid up';

  @override
  String get paymentDelete => 'Delete payment';

  @override
  String get paymentDeleted => 'Payment deleted';

  @override
  String get paymentDeletedText => 'This payment no longer counts.';

  @override
  String paymentDeleteText(String amount, String date) {
    return '$amount on $date no longer counts, and the months it paid are owed again.';
  }

  @override
  String get paymentDeleteTitle => 'Delete this payment?';

  @override
  String get payments => 'Payments';

  @override
  String get paymentsNone => 'No rent collected yet.';

  @override
  String get receipt => 'Rent receipt';

  @override
  String receiptCollected(String amount) {
    return 'Rent collected: $amount';
  }

  @override
  String receiptMonth(String month) {
    return 'Rent for $month';
  }

  @override
  String receiptMonthPart(String month) {
    return 'Rent for $month (part)';
  }

  @override
  String receiptMonthRest(String month) {
    return 'Rent for $month (rest)';
  }

  @override
  String get receiptMore => 'More than the rent owed';

  @override
  String remindDue(String when, String amount, String name) {
    return '$when: rent of $amount from $name';
  }

  @override
  String remindDueUnit(String when, String amount, String name, String unit) {
    return '$when: rent of $amount from $name, $unit';
  }

  @override
  String remindLate(String late, String name, String amount) {
    return '$late: $name owes $amount rent';
  }

  @override
  String remindLateUnit(String late, String name, String amount, String unit) {
    return '$late: $name owes $amount rent, $unit';
  }

  @override
  String get remindSubject => 'Rent reminder';

  @override
  String get rent => 'Rent';

  @override
  String get reportFor => 'For';

  @override
  String get reportFromBefore => 'From before this month';

  @override
  String get reportLeft => 'left';

  @override
  String get reportLet => 'Let';

  @override
  String reportLetCount(int count) {
    return '$count let';
  }

  @override
  String get reportNobodyOwes => 'No tenant owes rent.';

  @override
  String get reportNotLate => 'Not late';

  @override
  String get reportNoUnits => 'No units yet. Add a unit to start.';

  @override
  String get reportOwed => 'Owed';

  @override
  String get reportOwedInAll => 'Owed in all';

  @override
  String get reportRent => 'Rent a month';

  @override
  String get reportSince => 'Since';

  @override
  String get reportStatus => 'Status';

  @override
  String get reportTenantsOwing => 'Tenants owing';

  @override
  String since(String date) {
    return 'Since $date';
  }

  @override
  String get tenant => 'Tenant';

  @override
  String get tenantAdd => 'Add tenant';

  @override
  String get tenantAdvance => 'Advance or security held (optional)';

  @override
  String get tenantDelete => 'Delete tenant';

  @override
  String tenantDeletePayments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The tenant and $count payments will be removed, as if never entered. When a tenant moves out, use Tenant leaving instead to keep the history.',
      one: 'The tenant and 1 payment will be removed, as if never entered. When a tenant moves out, use Tenant leaving instead to keep the history.',
    );
    return '$_temp0';
  }

  @override
  String get tenantDeleteText => 'The tenant will be removed, as if never entered. When a tenant moves out, use Tenant leaving instead to keep the history.';

  @override
  String get tenantDueOn => 'Due every month on';

  @override
  String get tenantEdit => 'Edit tenant';

  @override
  String get tenantGoneText => 'This tenant was deleted.';

  @override
  String get tenantLeaving => 'Tenant leaving';

  @override
  String get tenantNameMissing => 'Enter the tenant\'s name';

  @override
  String get tenantNotLeaving => 'Not leaving after all';

  @override
  String get tenantOptions => 'Tenant options';

  @override
  String tenantOwedFrom(String month) {
    return 'Rent is owed for every month from $month, the first one in full.';
  }

  @override
  String get tenantPhoneHelp => 'For sending reminders and receipts on WhatsApp or by text message';

  @override
  String get tenantRent => 'Monthly rent';

  @override
  String get tenantRentAtStart => 'Monthly rent at the start';

  @override
  String get tenantRentLater => 'Later changes to the rent stay as they are.';

  @override
  String get tenantRentMissing => 'Enter the monthly rent';

  @override
  String get tenantsBefore => 'Tenants before';

  @override
  String get tileAMonth => 'a month';

  @override
  String tileDue(String date) {
    return 'due $date';
  }

  @override
  String get tileLeft => 'left';

  @override
  String get tileOwed => 'owed';

  @override
  String get unit => 'Unit';

  @override
  String get unitAdd => 'Add unit';

  @override
  String get unitAddCost => 'Add a cost';

  @override
  String get unitDelete => 'Delete unit';

  @override
  String unitDeleteAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The unit, its costs and $count tenants with every payment will be removed. To keep the history when a tenant leaves, close the tenancy instead.',
      one: 'The unit, its costs and 1 tenant with every payment will be removed. To keep the history when a tenant leaves, close the tenancy instead.',
    );
    return '$_temp0';
  }

  @override
  String get unitDeleteText => 'The unit and its costs will be removed from this account.';

  @override
  String get unitEdit => 'Edit unit';

  @override
  String get unitGoneText => 'This unit was deleted from the account.';

  @override
  String get unitHint => 'Flat 2, House 14, Shop 3';

  @override
  String get unitNameMissing => 'Name the unit, such as Flat 2';

  @override
  String get unitNew => 'New unit';

  @override
  String get unitNoTenant => 'No tenant yet.';

  @override
  String get unitOptions => 'Unit options';

  @override
  String get unitTenantLeft => 'The last tenant left. It can take a new one.';

  @override
  String get yearAfter => 'Year after';

  @override
  String get yearBefore => 'Year before';

  @override
  String get yourUnit => 'your unit';
}
