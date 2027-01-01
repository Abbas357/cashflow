// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'savings_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class SavingsTextsEn extends SavingsTexts {
  SavingsTextsEn([String locale = 'en']) : super(locale);

  @override
  String get add => 'Add';

  @override
  String get added => 'Added';

  @override
  String get behind => 'Behind';

  @override
  String cardDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String cardFinishedOn(String date) {
    return 'Finished on $date';
  }

  @override
  String get cardNoDate => 'No date set';

  @override
  String cardOf(String target) {
    return 'of $target';
  }

  @override
  String cardOver(String amount) {
    return '$amount over';
  }

  @override
  String cardPace(String amount) {
    return 'Pace: $amount by now';
  }

  @override
  String cardPassed(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Date passed $days days ago',
      one: 'Date passed 1 day ago',
    );
    return '$_temp0';
  }

  @override
  String cardPercent(int percent) {
    return '$percent% saved';
  }

  @override
  String cardPerMonth(String amount) {
    return 'About $amount a month';
  }

  @override
  String cardReachedOn(String date) {
    return 'Reached on $date';
  }

  @override
  String cardSave(String amount) {
    return 'save $amount';
  }

  @override
  String cardSaveMonthly(String amount) {
    return 'save $amount a month';
  }

  @override
  String get cardTargetReached => 'Target reached';

  @override
  String cardThereBy(String month) {
    return 'there by $month';
  }

  @override
  String get finished => 'Finished';

  @override
  String get formAdd => 'Add money';

  @override
  String get formAddedOn => 'Added on';

  @override
  String formAfter(String goal, String amount, int percent) {
    return '$goal will have $amount, $percent% of the target';
  }

  @override
  String get formAlreadyReached => 'Already reached';

  @override
  String formAtLeast(String amount) {
    return 'At least $amount: the rest is already taken out';
  }

  @override
  String get formChooseGoal => 'Choose a goal';

  @override
  String get formCreate => 'Create goal';

  @override
  String formDayOfMonth(String day) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        '1': '1st',
        '2': '2nd',
        '3': '3rd',
        '21': '21st',
        '22': '22nd',
        '23': '23rd',
        '31': '31st',
        'other': '${day}th',
      },
    );
    return '$_temp0 of the month';
  }

  @override
  String get formDeleteText => 'What is saved changes to match.';

  @override
  String get formEditAdded => 'Edit money added';

  @override
  String get formEditWithdrawn => 'Edit money withdrawn';

  @override
  String get formGoalDeleted => 'Deleted goal';

  @override
  String get formName => 'Goal name';

  @override
  String get formNameHint => 'A new phone, Hajj, a wedding';

  @override
  String get formNoDateText => 'With a date you see what to save each month and whether you are on track.';

  @override
  String get formNoTargetText => 'Enter the target to see what to save each month.';

  @override
  String get formOneYear => '1 year';

  @override
  String formOnly(String amount, String goal) {
    return 'Only $amount is saved in $goal';
  }

  @override
  String get formPicture => 'Picture';

  @override
  String get formReachBy => 'Reach it by';

  @override
  String get formReachByOptional => 'Reach it by (optional)';

  @override
  String get formRemind => 'Remind me to save';

  @override
  String get formRemindMonthly => 'Monthly';

  @override
  String get formRemindNo => 'No';

  @override
  String get formRemindOn => 'On the';

  @override
  String get formRemindShort => 'In shorter months, on the last day.';

  @override
  String formRemindText(String when, String time) {
    return '$when at $time, until the goal is reached.';
  }

  @override
  String get formRemindWeekly => 'Weekly';

  @override
  String formSaveBy(String amount, String date) {
    return 'Save $amount by $date';
  }

  @override
  String formSaveMonthly(String amount, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'Save $amount a month for $months months',
    );
    return '$_temp0';
  }

  @override
  String get formSavingFor => 'Saving for';

  @override
  String get formTakenOn => 'Taken out on';

  @override
  String get formTakenOut => 'Part of this money was taken out. Delete or lower that withdrawal first.';

  @override
  String get formTarget => 'Target amount';

  @override
  String get formTwoYears => '2 years';

  @override
  String formUpTo(String amount) {
    return 'Up to $amount can be taken out';
  }

  @override
  String get formWithdraw => 'Withdraw money';

  @override
  String get goal => 'Goal';

  @override
  String goalBehind(String amount) {
    return 'You are $amount behind the pace.';
  }

  @override
  String goalBy(String date) {
    return 'By $date';
  }

  @override
  String goalDatePassed(String date, String amount) {
    return 'The date passed on $date with $amount still to go. Change the date or keep saving.';
  }

  @override
  String get goalDaysLate => 'Days late';

  @override
  String get goalDaysLeft => 'Days left';

  @override
  String get goalDelete => 'Delete goal';

  @override
  String goalDeleteLines(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The goal and its $count lines will be removed from this account.',
      one: 'The goal and its 1 line will be removed from this account.',
    );
    return '$_temp0';
  }

  @override
  String get goalDeleteText => 'The goal will be removed from this account.';

  @override
  String get goalEdit => 'Edit goal';

  @override
  String get goalEditAll => 'Edit goal and reminder';

  @override
  String goalFinishedWith(String date, String amount) {
    return 'Finished on $date with $amount saved.';
  }

  @override
  String get goalGoneText => 'This goal was deleted from the account.';

  @override
  String get goalMarkFinished => 'Mark finished';

  @override
  String get goalNew => 'New goal';

  @override
  String get goalNoPace => 'Add money to see how fast you are saving and when you will get there.';

  @override
  String goalOver(String amount) {
    return '$amount more than the target.';
  }

  @override
  String get goalOverTarget => 'Over the target';

  @override
  String get goalOverTime => 'Saved over time';

  @override
  String goalPace(String amount, String month) {
    return 'You save about $amount a month. At this pace you reach it in $month.';
  }

  @override
  String goalRemindMonthly(String day) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        '1': '1st',
        '2': '2nd',
        '3': '3rd',
        '21': '21st',
        '22': '22nd',
        '23': '23rd',
        '31': '31st',
        'other': '${day}th',
      },
    );
    return 'Reminder: every month on the $_temp0';
  }

  @override
  String get goalRemindSet => 'Set a reminder to save';

  @override
  String goalRemindWeekly(String day) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        '1': 'monday',
        '2': 'tuesday',
        '3': 'wednesday',
        '4': 'thursday',
        '5': 'friday',
        '6': 'saturday',
        'other': 'sunday',
      },
    );
    return 'Reminder: every $_temp0';
  }

  @override
  String goalSaveBy(String amount, String date) {
    return 'Save $amount by $date to reach it.';
  }

  @override
  String goalSavedOf(String target) {
    return 'saved of $target';
  }

  @override
  String goalSaveMonthly(String amount, String date) {
    return 'Save $amount a month to reach it by $date.';
  }

  @override
  String goalStarted(String date) {
    return 'started $date';
  }

  @override
  String goalToday(String amount) {
    return 'Today is the day, with $amount still to go.';
  }

  @override
  String get goalWho => 'Who added what';

  @override
  String get goalWhoNobody => 'Nobody has added money yet.';

  @override
  String get goalYouReached => 'You reached it.';

  @override
  String goalYouReachedOn(String date) {
    return 'You reached it on $date.';
  }

  @override
  String get guideAdd => 'Press here to add your first goal, such as a phone, a trip or a safety fund.';

  @override
  String get guideGoal => 'Here is your goal, with what is saved so far. Press it to see every deposit or change it.';

  @override
  String get guideName => 'Type what you are saving for.';

  @override
  String get guidePut => 'Each time you put money aside, press here. The goal fills up as you go.';

  @override
  String get guideSave => 'Press to create the goal. You will see how far you have come.';

  @override
  String get guideTarget => 'Type how much you need in all.';

  @override
  String get homeAddGoal => 'Add a goal';

  @override
  String get homeAddHint => 'Put money towards a goal (Ctrl+I)';

  @override
  String get homeEmpty => 'Save towards something';

  @override
  String get homeEmptyText => 'Add a goal with a target amount and, if you like, a date. You will see how far you have come and what to put aside each month.';

  @override
  String get homeNothingSaved => 'Nothing is saved yet.';

  @override
  String get homeWithdrawHint => 'Take money out of a goal (Ctrl+O)';

  @override
  String get left => 'Left';

  @override
  String markAll(String goal, String amount) {
    return 'You reached $goal: $amount saved';
  }

  @override
  String markHalf(String goal, String amount, String target) {
    return 'Halfway to $goal: $amount of $target saved';
  }

  @override
  String markPercent(int percent, String goal, String amount, String target) {
    return '$percent% of $goal saved: $amount of $target';
  }

  @override
  String get noDate => 'No date';

  @override
  String get onTrack => 'On track';

  @override
  String get pictureBaby => 'Baby';

  @override
  String get pictureBusiness => 'Business';

  @override
  String get pictureCar => 'Car';

  @override
  String get pictureCelebration => 'Celebration';

  @override
  String get pictureEducation => 'Education';

  @override
  String get pictureEmergency => 'Emergency fund';

  @override
  String get pictureGift => 'Gift';

  @override
  String get pictureHajj => 'Hajj or Umrah';

  @override
  String get pictureHealth => 'Health';

  @override
  String get pictureHome => 'Home';

  @override
  String get pictureLaptop => 'Laptop';

  @override
  String get pictureMotorbike => 'Motorbike';

  @override
  String get picturePhone => 'Phone';

  @override
  String get pictureSavings => 'Savings';

  @override
  String get pictureTravel => 'Travel';

  @override
  String get pictureWedding => 'Wedding';

  @override
  String get reached => 'Reached';

  @override
  String get reachedKeep => 'Keep saving';

  @override
  String reachedText(String amount, String target) {
    return '$amount saved of $target. Mark it finished to keep it as it is, or keep saving.';
  }

  @override
  String reachedTitle(String goal) {
    return 'You reached $goal';
  }

  @override
  String remindMonthly(String day) {
    String _temp0 = intl.Intl.selectLogic(
      day,
      {
        '1': '1st',
        '2': '2nd',
        '3': '3rd',
        '21': '21st',
        '22': '22nd',
        '23': '23rd',
        '31': '31st',
        'other': '${day}th',
      },
    );
    return 'Every month on the $_temp0';
  }

  @override
  String get remindNone => 'No reminder';

  @override
  String remindSave(String goal, String amount) {
    return 'Time to save for $goal: $amount to go.';
  }

  @override
  String remindSavePace(String goal, String amount, String pace, String date) {
    return 'Time to save for $goal: $amount to go, $pace a month reaches it by $date.';
  }

  @override
  String remindWeekly(String day) {
    return 'Every $day';
  }

  @override
  String reportAbout(String date) {
    return 'About $date';
  }

  @override
  String get reportDatePassed => 'Date passed';

  @override
  String get reportDone => 'Done';

  @override
  String reportMonthly(String amount) {
    return '$amount a month';
  }

  @override
  String get reportNoGoals => 'No goals yet.';

  @override
  String get reportNothing => 'Nothing saved yet.';

  @override
  String get reportNothingInPeriod => 'Nothing saved in this period.';

  @override
  String get reportOpenGoals => 'Open goals';

  @override
  String get reportPace => 'Pace needed';

  @override
  String get reportReachBy => 'Reach by';

  @override
  String get reportSavedAll => 'Saved, all time';

  @override
  String reportSavedIn(String period) {
    return 'Saved in $period';
  }

  @override
  String get reportTakenOut => 'Taken out';

  @override
  String get saved => 'Saved';

  @override
  String savedOf(String amount, String target) {
    return '$amount saved of $target';
  }

  @override
  String get startCar => 'Car';

  @override
  String get startEducation => 'Education';

  @override
  String get startEmergency => 'Emergency fund';

  @override
  String get startHajj => 'Hajj';

  @override
  String get startHome => 'Home';

  @override
  String get startPhone => 'Phone';

  @override
  String get startTravel => 'Travel';

  @override
  String get startWedding => 'Wedding';

  @override
  String get stillToSave => 'Still to save';

  @override
  String get target => 'Target';

  @override
  String get totalSaved => 'Total saved';

  @override
  String get withdraw => 'Withdraw';

  @override
  String get withdrawn => 'Withdrawn';

  @override
  String get withdrew => 'Withdrew';
}
