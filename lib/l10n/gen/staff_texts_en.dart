// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'staff_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class StaffTextsEn extends StaffTexts {
  StaffTextsEn([String locale = 'en']) : super(locale);

  @override
  String aDay(String amount) {
    return '$amount a day';
  }

  @override
  String get addBonus => 'Add bonus';

  @override
  String get addDeduction => 'Add deduction';

  @override
  String addedTo(String month) {
    return 'Added to the pay of $month.';
  }

  @override
  String get addEmployee => 'Add employee';

  @override
  String get addEmployeeFirst => 'Add an employee first.';

  @override
  String get addEmployeeHint => 'Add employee (Ctrl+M)';

  @override
  String addsToPay(String amount) {
    return 'Adds $amount.';
  }

  @override
  String get advance => 'Advance';

  @override
  String get advanceAllOff => 'All taken off';

  @override
  String get advanceAtOnce => 'All at once';

  @override
  String advanceDelete(String amount, String date) {
    return 'The advance of $amount given on $date.';
  }

  @override
  String advanceDeleteWhole(String amount) {
    return 'The whole advance of $amount, every month it comes off.';
  }

  @override
  String get advanceEach => 'Taken off each month';

  @override
  String get advanceEachMissing => 'Enter what comes off each month';

  @override
  String get advanceEachTooMuch => 'Less than the advance, or take it all at once';

  @override
  String advanceEarlier(String amount) {
    return '$amount of earlier advances is still to come off their pay.';
  }

  @override
  String get advanceFrom => 'From the pay of';

  @override
  String get advanceGive => 'Give advance';

  @override
  String get advanceGiveHint => 'Money given now, taken off pay later (Ctrl+G)';

  @override
  String get advanceGiven => 'Advance given';

  @override
  String advanceGivenOn(String amount, String date) {
    return '$amount given $date';
  }

  @override
  String get advanceGivenOnDay => 'Given on';

  @override
  String advanceGivenReason(String amount, String date, String reason) {
    return '$amount given $date, $reason';
  }

  @override
  String get advanceMissing => 'Enter the advance given';

  @override
  String advanceMonths(String amount, String from, String to) {
    return '$amount a month, $from to $to';
  }

  @override
  String advanceOff(String month) {
    return 'Off the pay of $month';
  }

  @override
  String get advanceOverMonths => 'Over months';

  @override
  String advancePart(String amount, int part, int parts) {
    return 'Advance of $amount, $part of $parts';
  }

  @override
  String get advanceReasonHint => 'Medical, a wedding, school fees';

  @override
  String get advances => 'Advances';

  @override
  String get advancesOut => 'Advances out';

  @override
  String advanceSpread(int count, String amount, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount a month from $from to $to, $count months.',
    );
    return '$_temp0';
  }

  @override
  String advanceSpreadLast(int count, String amount, String from, String to, String last) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount a month from $from to $to, $count months, the last $last.',
    );
    return '$_temp0';
  }

  @override
  String advanceStill(String amount) {
    return '$amount still to come';
  }

  @override
  String advancesToTakeOff(String amount) {
    return '$amount to take off';
  }

  @override
  String get advanceTake => 'Take it off their pay';

  @override
  String get advanceTakeBack => 'Take back this advance';

  @override
  String advanceToTakeOff(String amount) {
    return '$amount advance to take off';
  }

  @override
  String aMonth(String amount) {
    return '$amount a month';
  }

  @override
  String get amountMissing => 'Enter the amount';

  @override
  String amountPaid(String amount) {
    return '$amount paid';
  }

  @override
  String amountPayable(String amount) {
    return '$amount payable';
  }

  @override
  String get bonus => 'Bonus';

  @override
  String get bonusAdd => 'Add a bonus';

  @override
  String bonusDelete(String amount, String month) {
    return 'A bonus of $amount in $month.';
  }

  @override
  String get bonusHint => 'Eid, Diwali, overtime, good work';

  @override
  String carriedTo(String month) {
    return 'Still owed, carried to $month';
  }

  @override
  String get cashBookNone => 'Add an Expense Tracker or a Shop to keep salaries in a cash book too.';

  @override
  String cashOutIn(String account) {
    return 'Cash Out in $account';
  }

  @override
  String cashOutStays(String account) {
    return 'Its Cash Out line in $account stays: you cannot change that cash book.';
  }

  @override
  String cashOutTaken(String account) {
    return 'Its Cash Out line in $account is taken away too.';
  }

  @override
  String get changesDaily => 'Changes to the daily wage';

  @override
  String get changeTakeBack => 'Take back this change';

  @override
  String changeTakeBackText(String month) {
    return 'From $month the pay goes back to what it was before.';
  }

  @override
  String get changeTakeBackTitle => 'Take back this change?';

  @override
  String get choose => 'Choose an employee';

  @override
  String cutsDaily(String amount) {
    return 'Cuts $amount a day.';
  }

  @override
  String cutsMonthly(String salary, int days, String amount) {
    return 'Cuts $salary ÷ $days days = $amount a day.';
  }

  @override
  String get dailyWage => 'Daily wage';

  @override
  String get daysAbsent => 'Days absent';

  @override
  String daysAbsentDelete(String days, String month, String amount) {
    return '$days days absent in $month, $amount off.';
  }

  @override
  String get daysAbsentDo => 'Cut pay';

  @override
  String get daysAbsentHint => 'Sick, leave without pay';

  @override
  String get daysAfter => 'days';

  @override
  String get daysMissing => 'Enter the number of days';

  @override
  String daysTooMany(String month, int days) {
    return '$month has $days days';
  }

  @override
  String get daysWorked => 'Days worked';

  @override
  String daysWorkedDelete(String days, String month) {
    return '$days days worked in $month.';
  }

  @override
  String get daysWorkedDo => 'Add days';

  @override
  String get daysWorkedHint => 'Week 1, the wedding season';

  @override
  String get deduction => 'Deduction';

  @override
  String get deductionAdd => 'Add a deduction';

  @override
  String deductionDelete(String amount, String month) {
    return 'A deduction of $amount in $month.';
  }

  @override
  String get deductionHint => 'Damage, a loss, a fine';

  @override
  String get delete => 'Delete employee';

  @override
  String get deleteText => 'The employee will be removed, as if never entered. Lines already recorded in a cash book stay there. When someone leaves, use Employee leaving instead to keep the history.';

  @override
  String get deleteTextAll => 'The employee, their payments, advances and changes will be removed, as if never entered. Lines already recorded in a cash book stay there. When someone leaves, use Employee leaving instead to keep the history.';

  @override
  String deleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get edit => 'Edit employee';

  @override
  String get employee => 'Employee';

  @override
  String get formDailyMissing => 'Enter the pay for one day';

  @override
  String get formDailyText => 'Paid for the days worked. Add the days worked each month.';

  @override
  String get formFrom => 'Count pay from';

  @override
  String formFromDaily(String month) {
    return 'Pay is counted from $month, for the days worked.';
  }

  @override
  String get formFromFirst => 'Every month from joining is counted, and what was not paid is owed.';

  @override
  String formFromLater(String month) {
    return 'Months before $month are not counted: they were settled before this account.';
  }

  @override
  String formFromWhole(String month) {
    return 'Pay is counted from $month, the whole month.';
  }

  @override
  String formJoining(int day, String month, int days, int all) {
    return 'Joining on the $day: $month pays $days of its $all days.';
  }

  @override
  String formJoiningAmount(int day, String month, int days, int all, String amount) {
    return 'Joining on the $day: $month pays $days of its $all days, $amount.';
  }

  @override
  String get formMonthlyMissing => 'Enter the monthly salary';

  @override
  String get formMonthlyText => 'Advances, deductions, bonuses and days absent change what each month pays.';

  @override
  String get formNameMissing => 'Enter the employee\'s name';

  @override
  String forMonth(String month) {
    return 'for $month';
  }

  @override
  String get formPay => 'Pay';

  @override
  String formPayNow(String per, String amount) {
    String _temp0 = intl.Intl.selectLogic(
      per,
      {
        'day': '$amount a day. To change it from a month, use Raise salary.',
        'other': '$amount a month. To change it from a month, use Raise salary.',
      },
    );
    return '$_temp0';
  }

  @override
  String get formPerDay => 'Pay for one day';

  @override
  String get formPhoneText => 'For sending salary slips on WhatsApp or by text message';

  @override
  String get formRole => 'Role (optional)';

  @override
  String get formRoleHint => 'Cashier, Driver, Cook, Teacher';

  @override
  String fromMonth(String month) {
    return 'From $month';
  }

  @override
  String get gone => 'This employee was deleted from the account.';

  @override
  String get guideAdd => 'Press here to add the first person who works for you.';

  @override
  String get guideAdvance => 'If you give some of the salary early, press here. It is taken off on pay day.';

  @override
  String get guideEmployee => 'Here they are, with what is still to be paid. Press to add days absent, a bonus or a deduction.';

  @override
  String get guideName => 'Type their name.';

  @override
  String get guidePay => 'On pay day, press here. You can give a salary slip too.';

  @override
  String get guideSalary => 'Choose a monthly salary or a daily wage, and type how much it is.';

  @override
  String get guideSave => 'Press to save. Their pay is worked out for you every month.';

  @override
  String historyCounted(String month) {
    return 'Pay is counted from $month.';
  }

  @override
  String historyJoined(String per, String date, String amount) {
    String _temp0 = intl.Intl.selectLogic(
      per,
      {
        'day': 'Joined on $date at $amount a day.',
        'other': 'Joined on $date at $amount a month.',
      },
    );
    return '$_temp0';
  }

  @override
  String historyLeaving(String date) {
    return 'Leaving on $date.';
  }

  @override
  String historyLeft(String date) {
    return 'Left on $date.';
  }

  @override
  String get homeAddFirst => 'Add an employee';

  @override
  String homeAll(int count) {
    return 'All $count';
  }

  @override
  String get homeEmpty => 'Salaries without the sums';

  @override
  String get homeEmptyText => 'Add the people who work for you, on a monthly salary or a daily wage. Give advances, add bonuses, deductions and days absent, and see what each is owed on pay day. Pay one by one or everyone at once, and give a salary slip.';

  @override
  String homeLeft(int count) {
    return 'Left $count';
  }

  @override
  String get homeNone => 'No employees here.';

  @override
  String get homeNotChosen => 'No employee chosen';

  @override
  String get homeNotChosenText => 'Choose an employee on the list to see their month and history.';

  @override
  String homeNothingYet(String month) {
    return 'Nothing to pay for $month yet.';
  }

  @override
  String homeNotPaid(int count) {
    return 'Not paid $count';
  }

  @override
  String homeOfPaid(String amount) {
    return 'of $amount paid';
  }

  @override
  String homePaid(int count) {
    return 'Paid $count';
  }

  @override
  String homePaidOf(int count, int paid, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$paid of $count employees are paid for $month.',
      one: '$paid of 1 employee is paid for $month.',
    );
    return '$_temp0';
  }

  @override
  String homePartPaid(int count) {
    return 'Part paid $count';
  }

  @override
  String homePayDay(String date) {
    return 'Pay day $date';
  }

  @override
  String get inPayOf => 'In the pay of';

  @override
  String get joinedOn => 'Joined on';

  @override
  String joins(String date) {
    return 'Joins $date';
  }

  @override
  String get leaving => 'Employee leaving';

  @override
  String get leavingDaily => 'Paid for the days worked up to then. Their history stays.';

  @override
  String get leavingLastDay => 'Last day';

  @override
  String get leavingMonthly => 'Paid up to that day and not after. Any advance still to come off is taken from the last pay. Their history stays.';

  @override
  String get leavingNot => 'Not leaving after all';

  @override
  String get leavingNothing => 'Nothing will be owed either way.';

  @override
  String leavingOn(String date) {
    return 'Leaving $date';
  }

  @override
  String leavingOwed(String amount) {
    return 'Still to pay them then: $amount.';
  }

  @override
  String leavingOwes(String amount) {
    return 'They will owe you $amount.';
  }

  @override
  String leavingTitle(String name) {
    return '$name is leaving';
  }

  @override
  String get left => 'Left';

  @override
  String lineAbsent(int count, String days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Absent $days days',
      one: 'Absent $days day',
    );
    return '$_temp0';
  }

  @override
  String lineDays(int count, String days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$days days at $amount',
      one: '$days day at $amount',
    );
    return '$_temp0';
  }

  @override
  String lineOwedFrom(String month) {
    return 'Still owed from $month';
  }

  @override
  String linePaidAhead(String month) {
    return 'Paid ahead in $month';
  }

  @override
  String lineSalaryPart(String days, int all) {
    return 'Salary for $days of $all days';
  }

  @override
  String monthAdvance(String place) {
    String _temp0 = intl.Intl.selectLogic(
      place,
      {
        'first': 'Advance off',
        'other': 'advance off',
      },
    );
    return '$_temp0';
  }

  @override
  String monthBonus(String place) {
    String _temp0 = intl.Intl.selectLogic(
      place,
      {
        'first': 'Bonus',
        'other': 'bonus',
      },
    );
    return '$_temp0';
  }

  @override
  String get monthByMonth => 'Month by month';

  @override
  String get monthChoose => 'Choose a month';

  @override
  String monthDaysAbsent(String days) {
    return '$days days absent';
  }

  @override
  String monthDeduction(String place) {
    String _temp0 = intl.Intl.selectLogic(
      place,
      {
        'first': 'Deduction',
        'other': 'deduction',
      },
    );
    return '$_temp0';
  }

  @override
  String get monthlySalary => 'Monthly salary';

  @override
  String get monthNext => 'Month after';

  @override
  String get monthPrevious => 'Month before';

  @override
  String get netPayable => 'Net payable';

  @override
  String noteAdvance(String name) {
    return 'Advance: $name';
  }

  @override
  String noteAdvanceReason(String name, String reason) {
    return 'Advance: $name, $reason';
  }

  @override
  String noteSalary(String name, String month) {
    return 'Salary: $name, $month';
  }

  @override
  String noteSalaryWith(String name, String month, String note) {
    return 'Salary: $name, $month, $note';
  }

  @override
  String get notFound => 'No employee found.';

  @override
  String nothingFor(String month, String date) {
    return 'nothing for $month: joins $date';
  }

  @override
  String get nothingToPay => 'Nothing to pay';

  @override
  String get options => 'Employee options';

  @override
  String owes(String amount) {
    return 'Owes $amount';
  }

  @override
  String paidADay(String amount) {
    return 'Paid $amount a day.';
  }

  @override
  String paidAheadOff(String month) {
    return 'Paid ahead, taken off $month';
  }

  @override
  String get paidAlready => 'Paid already';

  @override
  String paidDate(String date) {
    return 'Paid $date';
  }

  @override
  String paidIn(String account) {
    return 'in $account';
  }

  @override
  String get paidInFull => 'Paid in full';

  @override
  String get paidOn => 'Paid on';

  @override
  String get pay => 'Pay salary';

  @override
  String get payableTotal => 'Payable';

  @override
  String payAfterAhead(String amount, String month) {
    return '$amount paid ahead, taken off $month.';
  }

  @override
  String payAfterFull(String month) {
    return 'Paid in full for $month.';
  }

  @override
  String payAfterOwed(String amount, String month) {
    return '$amount still owed, carried to $month.';
  }

  @override
  String get payAll => 'Pay everyone';

  @override
  String payAllChosen(int count, String amount) {
    return 'Pay $count, $amount';
  }

  @override
  String payAllCount(int count, String amount) {
    return 'Pay everyone: $count, $amount';
  }

  @override
  String payAllDone(String month) {
    return 'Everyone is paid for $month.';
  }

  @override
  String get payAllLines => 'One Cash Out line for each salary.';

  @override
  String get payAllText => 'Each is paid what is still owed. Untick anyone to pay them on their own later.';

  @override
  String get payAmount => 'Amount paid';

  @override
  String get payDay => 'Pay day';

  @override
  String payDayChoice(String day) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        '1': 'The 1st of the next month',
        '2': 'The 2nd of the next month',
        '3': 'The 3rd of the next month',
        '21': 'The 21st of the next month',
        '22': 'The 22nd of the next month',
        '23': 'The 23rd of the next month',
        'other': 'The ${day}th of the next month',
      },
    );
    return '$_temp0';
  }

  @override
  String get payDayChoiceLast => 'The last day of the month';

  @override
  String get payDayLabel => 'A month\'s salary is paid on';

  @override
  String payDayMany(int count, String month, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pay day: $count staff to pay for $month, $amount in all',
    );
    return '$_temp0';
  }

  @override
  String payDayOne(String name, String month, String amount) {
    return 'Pay day: $name\'s salary for $month, $amount to pay';
  }

  @override
  String get payDayText => 'Until then the main screen shows the month being paid, and a reminder comes on the day for anyone not paid.';

  @override
  String payDayTip(String day) {
    return 'Pay day: $day of the next month';
  }

  @override
  String get payDayTipLast => 'Pay day: the last day of the month';

  @override
  String get payFor => 'Salary for';

  @override
  String get payHint => 'Record a salary paid (Ctrl+O)';

  @override
  String paymentDelete(String amount, String date, String month) {
    return '$amount paid on $date for $month.';
  }

  @override
  String get paymentDeleteTitle => 'Take back this payment?';

  @override
  String get payMissing => 'Enter the salary paid';

  @override
  String get payNoteHint => 'Cash, bank transfer';

  @override
  String payStarts(String month) {
    return 'Pay starts in $month.';
  }

  @override
  String payStartsJoining(String month, String date) {
    return 'Pay starts in $month, when they join on $date.';
  }

  @override
  String get raise => 'Raise salary';

  @override
  String get raiseAlreadyPaid => 'Salary already paid for those months counts towards the new amount.';

  @override
  String get raiseDaily => 'Change the daily wage';

  @override
  String get raiseDailyMissing => 'Enter the new pay for one day';

  @override
  String get raiseDailyNew => 'New pay for one day';

  @override
  String raiseEarlier(String per, String month, String amount) {
    String _temp0 = intl.Intl.selectLogic(
      per,
      {
        'day': '$month and earlier stay at $amount a day.',
        'other': '$month and earlier stay at $amount a month.',
      },
    );
    return '$_temp0';
  }

  @override
  String get raiseFirstMonth => 'From the first month.';

  @override
  String get raiseFrom => 'From';

  @override
  String get raiseMissing => 'Enter the new monthly salary';

  @override
  String get raiseNew => 'New monthly salary';

  @override
  String raiseNow(String per, String name, String amount) {
    String _temp0 = intl.Intl.selectLogic(
      per,
      {
        'day': '$name is paid $amount a day now.',
        'other': '$name is paid $amount a month now.',
      },
    );
    return '$_temp0';
  }

  @override
  String get raises => 'Raises';

  @override
  String get reason => 'Reason (optional)';

  @override
  String get reportBrought => 'Brought';

  @override
  String get reportDeducted => 'Deducted';

  @override
  String get reportGiven => 'Given';

  @override
  String get reportGivenInAll => 'Given in all';

  @override
  String reportJoins(String name, String date) {
    return '$name, joins $date';
  }

  @override
  String get reportLeft => 'Left';

  @override
  String reportLeftOn(String name, String date) {
    return '$name, left $date';
  }

  @override
  String get reportLeftToPay => 'Left to pay';

  @override
  String get reportNoAdvances => 'No advances given.';

  @override
  String reportNobody(String month) {
    return 'No one is on the payroll in $month.';
  }

  @override
  String get reportOwedBack => 'Still owed back';

  @override
  String get reportOwing => 'Employees owing';

  @override
  String get reportPaidBack => 'Paid back';

  @override
  String get reportTap => 'Tap an employee to see their salary slip.';

  @override
  String get salary => 'Salary';

  @override
  String salaryFrom(String amount, String month) {
    return '$amount from $month';
  }

  @override
  String get searchHint => 'Search by name, role or phone';

  @override
  String since(String date) {
    return 'Since $date';
  }

  @override
  String get slip => 'Salary slip';

  @override
  String get slipNetPaid => 'Net paid';

  @override
  String get slipNone => 'No slip';

  @override
  String get slipNoneText => 'This employee is no longer in the account.';

  @override
  String slipOwedBy(String name, String month) {
    return 'Owed by $name, taken off $month';
  }

  @override
  String slipPaid(String payments) {
    return 'Paid $payments';
  }

  @override
  String slipPaidPart(String amount, String date) {
    return '$amount on $date';
  }

  @override
  String slipPaidTitle(String amount) {
    return 'Salary paid: $amount';
  }

  @override
  String get slipPaidTo => 'Paid to';

  @override
  String statusLate(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Not paid, $days days late',
      one: 'Not paid, 1 day late',
    );
    return '$_temp0';
  }

  @override
  String get stillOwedThem => 'Still owed to them';

  @override
  String get stillOwedThemUnder => 'still owed to them';

  @override
  String get takeBack => 'Take back';

  @override
  String get takeBackTitle => 'Take this back?';

  @override
  String takenOff(String month) {
    return 'Taken off the pay of $month.';
  }

  @override
  String takesOff(String amount) {
    return 'Takes off $amount.';
  }

  @override
  String get theyOwe => 'They owe';

  @override
  String get theyOweNext => 'they owe, taken off their next pay';

  @override
  String get tileADay => 'a day';

  @override
  String get tileAMonth => 'a month';

  @override
  String get tileLeft => 'left';

  @override
  String get tilePaid => 'paid';

  @override
  String get tileTheyOwe => 'they owe';

  @override
  String get tileToPay => 'to pay';

  @override
  String toastPaid(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Paid $count salaries',
      one: 'Salary paid',
    );
    return '$_temp0';
  }

  @override
  String get toPay => 'To pay';

  @override
  String toPayFor(String month) {
    return 'to pay for $month';
  }

  @override
  String worked(String from, String to) {
    return '$from to $to';
  }
}
