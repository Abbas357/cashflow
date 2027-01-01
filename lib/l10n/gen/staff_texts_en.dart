// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'staff_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class StaffTextsEn extends StaffTexts {
  StaffTextsEn([String locale = 'en']) : super(locale);

  @override
  String get adjustAbsenceHint => 'Sick, leave without pay';

  @override
  String get adjustAbsenceSave => 'Cut pay';

  @override
  String adjustAdded(String month) {
    return 'Added to the pay of $month.';
  }

  @override
  String adjustAdds(String amount) {
    return 'Adds $amount.';
  }

  @override
  String get adjustAmountMissing => 'Enter the amount';

  @override
  String get adjustBonus => 'Add a bonus';

  @override
  String get adjustBonusHint => 'Eid, Diwali, overtime, good work';

  @override
  String adjustCuts(String amount) {
    return 'Cuts $amount a day.';
  }

  @override
  String adjustCutsPart(String salary, String days, String amount) {
    return 'Cuts $salary ÷ $days days = $amount a day.';
  }

  @override
  String get adjustDaysHint => 'Week 1, the wedding season';

  @override
  String get adjustDaysMissing => 'Enter the number of days';

  @override
  String get adjustDaysSave => 'Add days';

  @override
  String get adjustDeduction => 'Add a deduction';

  @override
  String get adjustDeductionHint => 'Damage, a loss, a fine';

  @override
  String get adjustMonth => 'In the pay of';

  @override
  String adjustPays(String amount) {
    return 'Paid $amount a day.';
  }

  @override
  String adjustTakesOff(String amount) {
    return 'Takes off $amount.';
  }

  @override
  String adjustTooMany(String month, String days) {
    return '$month has $days days';
  }

  @override
  String get advance => 'Advance';

  @override
  String get advanceAmount => 'Advance given';

  @override
  String get advanceAmountMissing => 'Enter the advance given';

  @override
  String get advanceAtOnce => 'All at once';

  @override
  String get advanceDone => 'All taken off';

  @override
  String get advanceEach => 'Taken off each month';

  @override
  String get advanceEachHigh => 'Less than the advance, or take it all at once';

  @override
  String get advanceEachMissing => 'Enter what comes off each month';

  @override
  String advanceEarlier(String amount) {
    return '$amount of earlier advances is still to come off their pay.';
  }

  @override
  String get advanceFrom => 'From the pay of';

  @override
  String advanceGivenFor(String amount, String date, String reason) {
    return '$amount given $date, $reason';
  }

  @override
  String advanceGivenOn(String amount, String date) {
    return '$amount given $date';
  }

  @override
  String get advanceHow => 'Take it off their pay';

  @override
  String advanceLine(String book) {
    return 'Cash Out in $book';
  }

  @override
  String advanceOff(String month) {
    return 'Off the pay of $month';
  }

  @override
  String advanceOffEach(String amount, String from, String to) {
    return '$amount a month, $from to $to';
  }

  @override
  String get advanceOn => 'Given on';

  @override
  String get advanceOver => 'Over months';

  @override
  String advancePlan(int count, String amount, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount a month from $from to $to, $count months.',
    );
    return '$_temp0';
  }

  @override
  String advancePlanLast(int count, String amount, String from, String to, String last) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount a month from $from to $to, $count months, the last $last.',
    );
    return '$_temp0';
  }

  @override
  String get advanceReasonHint => 'Medical, a wedding, school fees';

  @override
  String get advances => 'Advances';

  @override
  String get advancesOut => 'Advances out';

  @override
  String advanceStill(String amount) {
    return '$amount still to come';
  }

  @override
  String advancesToTakeOff(String amount) {
    return '$amount to take off';
  }

  @override
  String get advanceTakeBack => 'Take back this advance';

  @override
  String backAbsence(num count, String days, String month, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$days days absent in $month, $amount off.',
    );
    return '$_temp0';
  }

  @override
  String backAdvance(String amount, String date) {
    return 'The advance of $amount given on $date.';
  }

  @override
  String backAdvanceAll(String amount) {
    return 'The whole advance of $amount, every month it comes off.';
  }

  @override
  String backBonus(String amount, String month) {
    return 'A bonus of $amount in $month.';
  }

  @override
  String backDays(num count, String days, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$days days worked in $month.',
    );
    return '$_temp0';
  }

  @override
  String backDeduction(String amount, String month) {
    return 'A deduction of $amount in $month.';
  }

  @override
  String backLineStays(String book) {
    return 'Its Cash Out line in $book stays: you cannot change that cash book.';
  }

  @override
  String backLineToo(String book) {
    return 'Its Cash Out line in $book is taken away too.';
  }

  @override
  String backPayment(String amount, String date, String month) {
    return '$amount paid on $date for $month.';
  }

  @override
  String get backPaymentTitle => 'Take back this payment?';

  @override
  String get backTitle => 'Take this back?';

  @override
  String get bonus => 'Bonus';

  @override
  String get bonusAdd => 'Add bonus';

  @override
  String get cashBookNone => 'Add an Expense Tracker or a Shop to keep salaries in a cash book too.';

  @override
  String changeFrom(String month) {
    return 'From $month';
  }

  @override
  String get changeTakeBack => 'Take back this change';

  @override
  String changeTakeBackText(String month) {
    return 'From $month the pay goes back to what it was before.';
  }

  @override
  String get changeTakeBackTitle => 'Take back this change?';

  @override
  String get dailyWage => 'Daily wage';

  @override
  String get daysAbsent => 'Days absent';

  @override
  String get daysUnit => 'days';

  @override
  String get daysWorked => 'Days worked';

  @override
  String get deduction => 'Deduction';

  @override
  String get deductionAdd => 'Add deduction';

  @override
  String get employee => 'Employee';

  @override
  String get employeeAdd => 'Add employee';

  @override
  String get employeeDelete => 'Delete employee';

  @override
  String get employeeDeleteAll => 'The employee, their payments, advances and changes will be removed, as if never entered. Lines already recorded in a cash book stay there. When someone leaves, use Employee leaving instead to keep the history.';

  @override
  String get employeeDeleteText => 'The employee will be removed, as if never entered. Lines already recorded in a cash book stay there. When someone leaves, use Employee leaving instead to keep the history.';

  @override
  String get employeeEdit => 'Edit employee';

  @override
  String factAdvance(String amount) {
    return '$amount advance to take off';
  }

  @override
  String factLeaving(String date) {
    return 'Leaving $date';
  }

  @override
  String factRaise(String amount, String month) {
    return '$amount from $month';
  }

  @override
  String factSince(String date) {
    return 'Since $date';
  }

  @override
  String factWorked(String from, String to) {
    return '$from to $to';
  }

  @override
  String figureNotYet(String month, String date) {
    return 'nothing for $month: joins $date';
  }

  @override
  String get figureOwed => 'still owed to them';

  @override
  String figurePaid(String month) {
    return 'for $month';
  }

  @override
  String get figureTheyOwe => 'they owe, taken off their next pay';

  @override
  String figureToPay(String month) {
    return 'to pay for $month';
  }

  @override
  String formCountedDays(String month) {
    return 'Pay is counted from $month, for the days worked.';
  }

  @override
  String formCountedMonth(String month) {
    return 'Pay is counted from $month, the whole month.';
  }

  @override
  String get formDayHelp => 'Paid for the days worked. Add the days worked each month.';

  @override
  String get formDayMissing => 'Enter the pay for one day';

  @override
  String get formFrom => 'Count pay from';

  @override
  String get formFromJoining => 'Every month from joining is counted, and what was not paid is owed.';

  @override
  String formFromLater(String month) {
    return 'Months before $month are not counted: they were settled before this account.';
  }

  @override
  String get formJoined => 'Joined on';

  @override
  String get formMonthHelp => 'Advances, deductions, bonuses and days absent change what each month pays.';

  @override
  String get formMonthMissing => 'Enter the monthly salary';

  @override
  String get formNameMissing => 'Enter the employee\'s name';

  @override
  String formPart(String day, String month, String days, String all) {
    return 'Joining on the $day: $month pays $days of its $all days.';
  }

  @override
  String formPartAmount(String day, String month, String days, String all, String amount) {
    return 'Joining on the $day: $month pays $days of its $all days, $amount.';
  }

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
  String get formPhoneHelp => 'For sending salary slips on WhatsApp or by text message';

  @override
  String get formRole => 'Role (optional)';

  @override
  String get formRoleHint => 'Cashier, Driver, Cook, Teacher';

  @override
  String get giveAdvance => 'Give advance';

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
  String get history => 'Month by month';

  @override
  String historyAbsent(num count, String days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$days days absent',
    );
    return '$_temp0';
  }

  @override
  String get historyAdvance => 'Advance off';

  @override
  String get historyAdvanceNext => 'advance off';

  @override
  String get historyChanges => 'Changes to the daily wage';

  @override
  String historyCounted(String month) {
    return 'Pay is counted from $month.';
  }

  @override
  String get historyDeduction => 'Deduction';

  @override
  String get historyDeductionNext => 'deduction';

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
  String historyPaidTotal(String amount) {
    return '$amount paid';
  }

  @override
  String historyPayable(String amount) {
    return '$amount payable';
  }

  @override
  String get historyRaises => 'Raises';

  @override
  String get homeAddFirst => 'Add an employee';

  @override
  String get homeAddHint => 'Add employee (Ctrl+M)';

  @override
  String get homeAdvanceHint => 'Money given now, taken off pay later (Ctrl+G)';

  @override
  String homeAll(int count) {
    return 'All $count';
  }

  @override
  String homeEmployeesPaid(int count, int paid, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$paid of $count employees are paid for $month.',
      one: '$paid of 1 employee is paid for $month.',
    );
    return '$_temp0';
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
  String get homeNobody => 'No employees here.';

  @override
  String get homeNoneChosen => 'No employee chosen';

  @override
  String get homeNoneChosenText => 'Choose an employee on the list to see their month and history.';

  @override
  String homeNothing(String month) {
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
  String homePartPaid(int count) {
    return 'Part paid $count';
  }

  @override
  String homePayDay(String date) {
    return 'Pay day $date';
  }

  @override
  String homePayEveryone(int count, String amount) {
    return 'Pay everyone: $count, $amount';
  }

  @override
  String get homePayHint => 'Record a salary paid (Ctrl+O)';

  @override
  String get homeToPay => 'To pay';

  @override
  String joinsOn(String date) {
    return 'Joins $date';
  }

  @override
  String get leaveDailyText => 'Paid for the days worked up to then. Their history stays.';

  @override
  String get leaveDay => 'Last day';

  @override
  String get leaveNothing => 'Nothing will be owed either way.';

  @override
  String leaveOwes(String amount) {
    return 'They will owe you $amount.';
  }

  @override
  String get leaveText => 'Paid up to that day and not after. Any advance still to come off is taken from the last pay. Their history stays.';

  @override
  String leaveTitle(String name) {
    return '$name is leaving';
  }

  @override
  String leaveToPay(String amount) {
    return 'Still to pay them then: $amount.';
  }

  @override
  String get leaving => 'Employee leaving';

  @override
  String get leavingNot => 'Not leaving after all';

  @override
  String lineAbsent(num count, String days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Absent $days days',
      one: 'Absent 1 day',
    );
    return '$_temp0';
  }

  @override
  String lineAdvancePart(String amount, int part, int parts) {
    return 'Advance of $amount, $part of $parts';
  }

  @override
  String lineAhead(String month) {
    return 'Paid ahead in $month';
  }

  @override
  String lineOwedFrom(String month) {
    return 'Still owed from $month';
  }

  @override
  String linePart(String days, String all) {
    return 'Salary for $days of $all days';
  }

  @override
  String linePayDays(num count, String days, String rate) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$days days at $rate',
      one: '1 day at $rate',
    );
    return '$_temp0';
  }

  @override
  String get monthAfter => 'Month after';

  @override
  String monthAhead(String month) {
    return 'Paid ahead, taken off $month';
  }

  @override
  String get monthBefore => 'Month before';

  @override
  String get monthChoose => 'Choose a month';

  @override
  String get monthlySalary => 'Monthly salary';

  @override
  String monthNotYet(String month) {
    return 'Pay starts in $month.';
  }

  @override
  String monthNotYetJoins(String month, String date) {
    return 'Pay starts in $month, when they join on $date.';
  }

  @override
  String get monthOwedLast => 'Still owed to them';

  @override
  String monthPaid(String date) {
    return 'Paid $date';
  }

  @override
  String monthPaidIn(String book) {
    return 'in $book';
  }

  @override
  String get netPayable => 'Net payable';

  @override
  String noteAdvance(String name) {
    return 'Advance: $name';
  }

  @override
  String noteAdvanceFor(String name, String reason) {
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
  String owesAmount(String amount) {
    return 'Owes $amount';
  }

  @override
  String get paidInFull => 'Paid in full';

  @override
  String get paidOn => 'Paid on';

  @override
  String get paneGoneText => 'This employee was deleted from the account.';

  @override
  String get paneOptions => 'Employee options';

  @override
  String get pay => 'Pay';

  @override
  String get payable => 'Payable';

  @override
  String payAfterAhead(String amount, String month) {
    return '$amount paid ahead, taken off $month.';
  }

  @override
  String payAfterFull(String month) {
    return 'Paid in full for $month.';
  }

  @override
  String payAfterLeft(String amount, String month) {
    return '$amount still owed, carried to $month.';
  }

  @override
  String payAllButton(int count, String amount) {
    return 'Pay $count, $amount';
  }

  @override
  String payAllDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Paid $count salaries',
      one: 'Salary paid',
    );
    return '$_temp0';
  }

  @override
  String get payAllLines => 'One Cash Out line for each salary.';

  @override
  String payAllNobody(String month) {
    return 'Everyone is paid for $month.';
  }

  @override
  String get payAllText => 'Each is paid what is still owed. Untick anyone to pay them on their own later.';

  @override
  String get payAlready => 'Paid already';

  @override
  String get payAmount => 'Amount paid';

  @override
  String get payAmountMissing => 'Enter the salary paid';

  @override
  String get payDay => 'Pay day';

  @override
  String payDayChoice(String day) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        '0': 'The last day of the month',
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
  String get payDayLabel => 'A month\'s salary is paid on';

  @override
  String get payDayText => 'Until then the main screen shows the month being paid, and a reminder comes on the day for anyone not paid.';

  @override
  String payDayTip(String day) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        '0': 'Pay day: the last day of the month',
        '1': 'Pay day: the 1st of the next month',
        '2': 'Pay day: the 2nd of the next month',
        '3': 'Pay day: the 3rd of the next month',
        '21': 'Pay day: the 21st of the next month',
        '22': 'Pay day: the 22nd of the next month',
        '23': 'Pay day: the 23rd of the next month',
        'other': 'Pay day: the ${day}th of the next month',
      },
    );
    return '$_temp0';
  }

  @override
  String get payEveryone => 'Pay everyone';

  @override
  String get payFor => 'Salary for';

  @override
  String get payForDay => 'Pay for one day';

  @override
  String get payNoteHint => 'Cash, bank transfer';

  @override
  String payOf(String per, String amount) {
    String _temp0 = intl.Intl.selectLogic(
      per,
      {
        'day': '$amount a day',
        'other': '$amount a month',
      },
    );
    return '$_temp0';
  }

  @override
  String get paySalary => 'Pay salary';

  @override
  String get raise => 'Raise salary';

  @override
  String get raiseDaily => 'Change the daily wage';

  @override
  String get raiseDayMissing => 'Enter the new pay for one day';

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
  String get raiseFrom => 'From';

  @override
  String get raiseFromFirst => 'From the first month.';

  @override
  String get raiseMonthMissing => 'Enter the new monthly salary';

  @override
  String get raiseNewDay => 'New pay for one day';

  @override
  String get raiseNewMonth => 'New monthly salary';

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
  String get raisePaid => 'Salary already paid for those months counts towards the new amount.';

  @override
  String get reasonOptional => 'Reason (optional)';

  @override
  String remindMany(int count, String month, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pay day: $count staff to pay for $month, $amount in all',
    );
    return '$_temp0';
  }

  @override
  String remindOne(String name, String month, String amount) {
    return 'Pay day: $name\'s salary for $month, $amount to pay';
  }

  @override
  String get reportBrought => 'Brought';

  @override
  String get reportDeducted => 'Deducted';

  @override
  String get reportGiven => 'Given';

  @override
  String get reportGivenInAll => 'Given in all';

  @override
  String get reportLeft => 'Left';

  @override
  String get reportLeftToPay => 'Left to pay';

  @override
  String reportNameJoins(String name, String date) {
    return '$name, joins $date';
  }

  @override
  String reportNameLeft(String name, String date) {
    return '$name, left $date';
  }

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
  String get salarySlip => 'Salary slip';

  @override
  String get searchHint => 'Search by name, role or phone';

  @override
  String get searchNone => 'No employee found.';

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
  String slipOwedCarried(String month) {
    return 'Still owed, carried to $month';
  }

  @override
  String slipPaid(String amount) {
    return 'Salary paid: $amount';
  }

  @override
  String slipPaidEach(String payments) {
    return 'Paid $payments';
  }

  @override
  String slipPaidOn(String amount, String date) {
    return '$amount on $date';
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
  String get statusLeft => 'Left';

  @override
  String get statusNothing => 'Nothing to pay';

  @override
  String get takeBack => 'Take back';

  @override
  String takenOffPay(String month) {
    return 'Taken off the pay of $month.';
  }

  @override
  String get theyOwe => 'They owe';

  @override
  String get underDay => 'a day';

  @override
  String get underLeft => 'left';

  @override
  String get underMonth => 'a month';

  @override
  String get underPaid => 'paid';

  @override
  String get underTheyOwe => 'they owe';

  @override
  String get underToPay => 'to pay';

  @override
  String get whoMissing => 'Choose an employee';

  @override
  String get whoNobody => 'Add an employee first.';

  @override
  String withReason(String what, String reason) {
    return '$what: $reason';
  }
}
