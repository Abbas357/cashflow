// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'clinic_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ClinicTextsEn extends ClinicTexts {
  ClinicTextsEn([String locale = 'en']) : super(locale);

  @override
  String get amountMissing => 'Enter the amount';

  @override
  String askDues(int count, String name, String clinic, String amount, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hello $name, a reminder from $clinic: $amount is still to pay for $count visits since $date. Thank you.',
      one: 'Hello $name, a reminder from $clinic: $amount is still to pay for your visit of $date. Thank you.',
    );
    return '$_temp0';
  }

  @override
  String askNext(String name, String clinic, String date) {
    return 'Hello $name, a reminder from $clinic: your next visit is on $date. Thank you.';
  }

  @override
  String get cashBookNone => 'Add an Expense Tracker or a Shop to keep this money in a cash book too.';

  @override
  String get charged => 'Charged';

  @override
  String get close => 'Close the day';

  @override
  String get closeAll => 'All collected';

  @override
  String get closeCash => 'Cash collected';

  @override
  String get closeCosts => 'Less costs paid from the cash';

  @override
  String get closeCounted => 'Counted in the drawer (optional)';

  @override
  String get closeCountedHelp => 'Count the cash to check it.';

  @override
  String get closeDoctors => 'Less paid to doctors from the cash';

  @override
  String get closeDrawer => 'Cash in the drawer';

  @override
  String get closeMatches => 'It matches.';

  @override
  String closeMore(String amount) {
    return '$amount more than it should be.';
  }

  @override
  String get closeNothing => 'Nothing collected';

  @override
  String closeOwed(String owed, String discounts) {
    return 'Owed for this day\'s visits: $owed. Discounts given: $discounts.';
  }

  @override
  String closeShort(String amount) {
    return '$amount short.';
  }

  @override
  String closeWith(String amount) {
    return 'Close the day: $amount in cash';
  }

  @override
  String get consultation => 'Consultation';

  @override
  String get cost => 'Cost';

  @override
  String get costAdd => 'Add a cost';

  @override
  String costDeleteText(String what, String amount, String date) {
    return '$what, $amount on $date.';
  }

  @override
  String get costDeleteTitle => 'Delete this cost?';

  @override
  String get costEdit => 'Edit cost';

  @override
  String get costLineElsewhere => 'Already a Cash Out line in a cash book that is not on this device. That line stays as it is.';

  @override
  String get costPower => 'Power';

  @override
  String get costRent => 'Rent';

  @override
  String get costs => 'Costs';

  @override
  String get costsCollected => 'Collected from patients';

  @override
  String costsCount(int count) {
    return 'Costs  $count';
  }

  @override
  String get costsDoctors => 'Paid to doctors';

  @override
  String get costsLeft => 'Left for the clinic';

  @override
  String costsNone(String period) {
    return 'No costs in $period';
  }

  @override
  String get costsShort => 'Short by';

  @override
  String get costStaff => 'Staff';

  @override
  String get costSupplies => 'Supplies';

  @override
  String get costWhat => 'What for';

  @override
  String get costWhatMissing => 'Say what it was for';

  @override
  String get day => 'Day';

  @override
  String get dayAfter => 'Day after';

  @override
  String get dayBefore => 'Day before';

  @override
  String get dayChoose => 'Tap to choose a day';

  @override
  String get details => 'Clinic details';

  @override
  String get detailsDays => 'Follow up days';

  @override
  String get detailsDaysHelp => 'A patient seen again within these days is offered the follow up fee. 0 for never.';

  @override
  String get detailsName => 'Clinic name';

  @override
  String get discount => 'Discount';

  @override
  String get discounts => 'Discounts';

  @override
  String get doctor => 'Doctor';

  @override
  String get doctorAdd => 'Add a doctor';

  @override
  String doctorAhead(String amount) {
    return 'Paid ahead by $amount';
  }

  @override
  String get doctorCharged => 'charged';

  @override
  String get doctorGone => 'No longer here';

  @override
  String get doctorGoneText => 'Not offered for new visits. Their visits and share stay.';

  @override
  String get doctorInside => 'the doctor';

  @override
  String doctorLeft(String name) {
    return '$name (left)';
  }

  @override
  String get doctorNameHint => 'Dr Ayesha Khan';

  @override
  String get doctorNameMissing => 'Enter the doctor\'s name';

  @override
  String doctorOwed(String amount) {
    return 'Owed to them now: $amount';
  }

  @override
  String get doctorOwedNothing => 'Nothing owed to them';

  @override
  String get doctorPaid => 'paid to them';

  @override
  String doctorPatients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'patients',
    );
    return '$_temp0';
  }

  @override
  String get doctorPay => 'Pay doctor';

  @override
  String get doctorRemoveText => 'They are no longer offered for a visit.';

  @override
  String get doctors => 'Doctors';

  @override
  String get doctorsAndShares => 'Doctors and shares';

  @override
  String get doctorShare => 'their share';

  @override
  String get doctorShareNew => 'A new share counts for visits from now on. Visits already taken keep the share they were taken with.';

  @override
  String get doctorsNone => 'No doctors yet';

  @override
  String get doctorsNoneText => 'Add each doctor who sees patients, with their share.';

  @override
  String doctorsPaidIn(String period) {
    return 'Paid to doctors in $period';
  }

  @override
  String get doctorTheirShare => 'Their share';

  @override
  String dueBack(int count) {
    return 'Due back this day  $count';
  }

  @override
  String dueBackLine(String patient, String doctor) {
    return '$patient, to see $doctor';
  }

  @override
  String dueBackToday(int count) {
    return 'Due back today  $count';
  }

  @override
  String dueNextIn(int days, String patient, String doctor) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Due back in $days days: $patient, to see $doctor',
      one: 'Due back tomorrow: $patient, to see $doctor',
    );
    return '$_temp0';
  }

  @override
  String dueNotice(String patient, String doctor) {
    return 'Due back today: $patient, to see $doctor';
  }

  @override
  String editNamed(String name) {
    return 'Edit $name';
  }

  @override
  String get fee => 'Fee';

  @override
  String get fees => 'Fees';

  @override
  String get followUp => 'Follow up';

  @override
  String get fromCash => 'from the cash';

  @override
  String get guideConsultation => 'Type the fee of a consultation. The other fees can wait.';

  @override
  String get guideDay => 'The day at a glance: the patients, the fees taken and what is still owed.';

  @override
  String get guideDoctor => 'Type the name of the doctor who sees the patients.';

  @override
  String get guideSave => 'Press to start your clinic.';

  @override
  String get guideSetup => 'Press here to set up your clinic.';

  @override
  String get guideVisit => 'When a patient comes, press here. They get the next token.';

  @override
  String homeAll(int count) {
    return 'All  $count';
  }

  @override
  String get homeAllDues => 'All dues';

  @override
  String get homeChargedToday => 'Charged today';

  @override
  String get homeCollected => 'collected';

  @override
  String get homeDiscounts => 'discounts';

  @override
  String get homeEmpty => 'Run your clinic';

  @override
  String get homeEmptyText => 'Add your doctors and their share, and your services with their fees. Then take each patient with a token, collect fees, and see what each doctor is owed.';

  @override
  String get homeNobody => 'No patient on this day.';

  @override
  String get homeNobodyToday => 'No patient yet today.';

  @override
  String get homeNoPatients => 'No patients';

  @override
  String get homeNoVisit => 'No visit chosen';

  @override
  String get homeNoVisitText => 'Choose a token to see the visit and the patient\'s earlier visits.';

  @override
  String homePatients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'patients',
      one: 'patient',
    );
    return '$_temp0';
  }

  @override
  String get homeReceiveHelp => 'Record money received (Ctrl+I)';

  @override
  String homeTokens(int count) {
    return 'Tokens  $count';
  }

  @override
  String homeTokensWaiting(int count, int waiting) {
    return 'Tokens  $count, $waiting waiting';
  }

  @override
  String get homeVisitHelp => 'Take a patient (Ctrl+N)';

  @override
  String get next => 'Next visit';

  @override
  String get nextMonth => '1 month';

  @override
  String nextOn(String date) {
    return 'Next visit $date';
  }

  @override
  String get nextPick => 'Pick a day';

  @override
  String get nextRemind => 'Remind about the next visit';

  @override
  String nextReminded(String date) {
    return 'You are reminded on that day: $date.';
  }

  @override
  String get nextSubject => 'Your next visit';

  @override
  String get nextThreeDays => '3 days';

  @override
  String get nextTwoWeeks => '2 weeks';

  @override
  String get nextWeek => '1 week';

  @override
  String get none => 'None';

  @override
  String noteCost(String what) {
    return 'Clinic: $what';
  }

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String notePayment(String patient) {
    return 'Clinic: $patient';
  }

  @override
  String notePaymentWith(String patient, String note) {
    return 'Clinic: $patient, $note';
  }

  @override
  String notePayout(String doctor) {
    return 'Clinic: paid to $doctor';
  }

  @override
  String notePayoutWith(String doctor, String note) {
    return 'Clinic: paid to $doctor, $note';
  }

  @override
  String noteVisit(String patient, String doctor) {
    return 'Clinic: $patient, $doctor';
  }

  @override
  String get notHere => 'Not here';

  @override
  String get owed => 'Owed';

  @override
  String owedAmount(String amount) {
    return '$amount owed';
  }

  @override
  String get owedInside => 'owed';

  @override
  String get owedNobody => 'Nobody owes anything.';

  @override
  String get owing => 'Patients who owe';

  @override
  String owingInAll(String amount, String date) {
    return 'Owes $amount in all, since $date.';
  }

  @override
  String get owingNone => 'Nobody owes';

  @override
  String get owingNoneText => 'Every visit is paid for.';

  @override
  String owingSince(String date) {
    return 'since $date';
  }

  @override
  String owingSum(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count patients owe $amount. The longest owing first.',
      one: '1 patient owes $amount. The longest owing first.',
    );
    return '$_temp0';
  }

  @override
  String get paid => 'Paid';

  @override
  String get paidBy => 'Paid by';

  @override
  String get paidFromCash => 'Paid from the cash drawer';

  @override
  String get paidFromCashText => 'Taken off the cash when the day is closed.';

  @override
  String get paidOn => 'Paid on';

  @override
  String get patient => 'Patient';

  @override
  String get patients => 'Patients';

  @override
  String patientsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count patients',
      one: '1 patient',
    );
    return '$_temp0';
  }

  @override
  String get pay => 'Pay';

  @override
  String payAhead(String amount) {
    return '$amount more than owed: it counts ahead.';
  }

  @override
  String get payAmount => 'Amount paid';

  @override
  String get payAmountMissing => 'Enter the amount paid';

  @override
  String get payFree => 'Free';

  @override
  String get payFreeInside => 'free';

  @override
  String get payments => 'Payments';

  @override
  String get payNoteHint => 'For the first half of the month';

  @override
  String get payNothing => 'Nothing charged';

  @override
  String get payNothingInside => 'nothing charged';

  @override
  String get payOwedNothing => 'Nothing is owed to them now.';

  @override
  String get payPaidInside => 'paid';

  @override
  String get payPartInside => 'part paid';

  @override
  String payTakeText(String amount, String name, String date) {
    return '$amount paid to $name on $date. What is owed to them goes up again.';
  }

  @override
  String payTitle(String name) {
    return 'Pay $name';
  }

  @override
  String get receipt => 'Receipt';

  @override
  String receiptAge(String name, String age) {
    return '$name, age $age';
  }

  @override
  String get receiptEarlier => 'earlier visits';

  @override
  String receiptInBook(String book) {
    return 'Also a Cash In line in $book.';
  }

  @override
  String receiptInBookGone(String book) {
    return 'Its Cash In line was deleted in $book.';
  }

  @override
  String receiptLine(String date, String services) {
    return 'Visit of $date, $services';
  }

  @override
  String receiptMethodsNext(String methods, String date) {
    return '$methods. Next visit $date';
  }

  @override
  String receiptOfVisit(String date) {
    return 'Visit of $date';
  }

  @override
  String get receiptPayment => 'Payment receipt';

  @override
  String receiptReceived(String amount) {
    return 'Received: $amount';
  }

  @override
  String receiptSeen(String doctor, String date, String time) {
    return '$doctor, $date at $time';
  }

  @override
  String get receiptTakeBack => 'Take back this payment';

  @override
  String get receiptTaken => 'Payment taken back';

  @override
  String get receiptTakenText => 'This payment no longer counts.';

  @override
  String receiptTakeText(String amount, String date, String name) {
    return '$amount on $date no longer counts, and $name owes it again.';
  }

  @override
  String receiptTakeTextLine(String amount, String date, String name, String book) {
    return '$amount on $date no longer counts, and $name owes it again. Its Cash In line in $book goes too.';
  }

  @override
  String get receiptVisit => 'Visit receipt';

  @override
  String get receive => 'Receive payment';

  @override
  String get receiveAmount => 'Amount received';

  @override
  String get receiveAmountMissing => 'Enter the amount received';

  @override
  String get receiveFrom => 'From';

  @override
  String get receiveNobody => 'No patient owes anything.';

  @override
  String get receiveNoteHint => 'A reference';

  @override
  String get receiveOldest => 'Oldest visit first';

  @override
  String get receiveOn => 'Received on';

  @override
  String receiveOver(String name, String amount) {
    return 'More than $name owes: at most $amount';
  }

  @override
  String receiveOwes(int count, String amount, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Owes $amount for $count visits since $date',
      one: 'Owes $amount for 1 visit since $date',
    );
    return '$_temp0';
  }

  @override
  String receivePart(String date, String doctor) {
    return '$date, $doctor (part)';
  }

  @override
  String get receiveSearch => 'Find by name or phone';

  @override
  String get receiveStill => 'Still owed after this';

  @override
  String get refuseDoctorGone => 'This doctor is no longer here.';

  @override
  String get refuseDoctorName => 'A doctor needs a name.';

  @override
  String get refuseDoctorUsed => 'This doctor has visits or payments, so they stay. Mark them as no longer here instead.';

  @override
  String get refuseNoPatient => 'A visit needs a patient.';

  @override
  String get refuseNoService => 'A visit needs at least one service.';

  @override
  String get refuseOver => 'More than the visit charges.';

  @override
  String get refusePaid => 'Money was paid on this visit. Take the payment back first.';

  @override
  String refusePaidMore(String paid, String charged) {
    return '$paid is paid on this visit, more than the $charged it would charge. Take a payment back first.';
  }

  @override
  String get refuseReceiveNothing => 'Nothing to receive. Check the amount and try again.';

  @override
  String get refuseReceiveOver => 'More than the patient owes. Check the amount and try again.';

  @override
  String get refuseShare => 'A share is at most 100%.';

  @override
  String removeTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get reportDoctorsOwed => 'Owed to doctors now';

  @override
  String get reportDoctorsShare => 'Doctors\' share';

  @override
  String get reportGiven => 'Services given';

  @override
  String get reportMostGiven => 'Most given';

  @override
  String get reportNoDoctors => 'No doctors yet.';

  @override
  String reportNoServices(String period) {
    return 'No services given in $period.';
  }

  @override
  String reportNoVisits(String period) {
    return 'No visits in $period.';
  }

  @override
  String get reportOwedThem => 'Owed to them now';

  @override
  String get reportOwing => 'Patients owing';

  @override
  String get reportOwingLong => 'Owing over 30 days';

  @override
  String get reportPaidThem => 'Paid to them';

  @override
  String get reportShare => 'Share';

  @override
  String get reportShareRule => 'Share rule';

  @override
  String get reportSince => 'Since';

  @override
  String get reportTimes => 'Times';

  @override
  String get seen => 'Seen';

  @override
  String get seenMark => 'Mark seen';

  @override
  String get seenTap => 'Seen. Tap to mark waiting';

  @override
  String get seenUndo => 'Back to waiting';

  @override
  String get service => 'Service';

  @override
  String get serviceAdd => 'Add a service';

  @override
  String get serviceFeeHelp => 'It can be changed on each visit';

  @override
  String get serviceNameHint => 'Consultation, dressing, ECG';

  @override
  String get serviceNameMissing => 'Enter its name';

  @override
  String get serviceNone => 'No service';

  @override
  String serviceNoShare(String service) {
    return '$service (no share)';
  }

  @override
  String get serviceNotShared => 'no doctor\'s share';

  @override
  String get serviceOffered => 'Offered';

  @override
  String get serviceOfferedText => 'The consultation is filled in on every new visit, and the follow up in its place for a patient seen within the follow up days.';

  @override
  String get serviceRemoved => 'removed';

  @override
  String get serviceRemoveText => 'It is no longer offered. Earlier visits keep it with its fee.';

  @override
  String get services => 'Services';

  @override
  String get servicesAndFees => 'Services and fees';

  @override
  String get serviceShare => 'The doctor\'s share applies';

  @override
  String get serviceShared => 'doctor\'s share applies';

  @override
  String get serviceShareText => 'Off for a test or supplies the clinic keeps whole';

  @override
  String get servicesNone => 'No services';

  @override
  String get servicesNoneText => 'Add each service you charge for, with its fee.';

  @override
  String get serviceWhenChosen => 'When chosen';

  @override
  String get setUp => 'Set up the clinic';

  @override
  String get setUpClinic => 'The clinic';

  @override
  String get setUpClinicText => 'Printed at the top of every receipt.';

  @override
  String get setUpDoctorMissing => 'Add at least one doctor';

  @override
  String get setUpDoctorName => 'Doctor\'s name';

  @override
  String get setUpDoctorsText => 'How each doctor\'s share is worked out. The owner usually takes no share.';

  @override
  String get setUpKeeps => 'This account keeps money only: patients\' names, phone numbers, ages and visits. It has no place for a diagnosis, a prescription or a test result.';

  @override
  String get setUpServicesText => 'Change the names and fees, or clear a name to leave it out. More can be added later.';

  @override
  String get setUpStart => 'Start';

  @override
  String get shareFixed => 'Per patient';

  @override
  String get shareFixedHelp => 'For each patient charged anything, never more than was charged.';

  @override
  String get shareFixedLabel => 'Amount per patient';

  @override
  String shareIsFixed(String amount) {
    return '$amount a patient';
  }

  @override
  String shareIsPercent(String percent) {
    return '$percent% of what is charged';
  }

  @override
  String get shareMissing => 'Enter the share';

  @override
  String get shareNone => 'No share';

  @override
  String shareOfDoctor(String doctor, String rule) {
    return '$doctor\'s share, $rule';
  }

  @override
  String get sharePercent => 'Percent';

  @override
  String get sharePercentHelp => 'Of what each patient is charged after the discount, on the services the share applies to.';

  @override
  String get sharePercentLabel => 'Percent of the fees';

  @override
  String get shareTooMuch => 'At most 100%';

  @override
  String get starterDressing => 'Dressing';

  @override
  String get starterInjection => 'Injection';

  @override
  String get starterMe => 'Me';

  @override
  String get starterTest => 'Test';

  @override
  String get takeBack => 'Take back';

  @override
  String get takeBackTitle => 'Take back this payment?';

  @override
  String token(int number) {
    return 'Token $number';
  }

  @override
  String get tokenBadge => 'TOKEN';

  @override
  String get visit => 'Visit';

  @override
  String visitAge(String age) {
    return 'Age $age';
  }

  @override
  String get visitAgeOptional => 'Age (optional)';

  @override
  String visitAt(String date, String time) {
    return '$date at $time';
  }

  @override
  String get visitDelete => 'Delete visit';

  @override
  String visitDeleteText(String name, int number, String date) {
    return '$name, Token $number on $date. The tokens after it move up by one.';
  }

  @override
  String get visitDeleteTitle => 'Delete this visit?';

  @override
  String get visitDiscountOptional => 'Discount (optional)';

  @override
  String get visitDoctorAndTime => 'Doctor and time';

  @override
  String get visitDoctorFirst => 'Add a doctor first';

  @override
  String get visitDoctorMissing => 'Choose the doctor';

  @override
  String visitEarlier(int count) {
    return 'Earlier visits  $count';
  }

  @override
  String get visitEdit => 'Edit visit';

  @override
  String get visitFirst => 'First visit';

  @override
  String visitFollowUp(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Within $days days, so the follow up fee is offered.',
    );
    return '$_temp0';
  }

  @override
  String get visitFollowUpFee => 'Follow up fee';

  @override
  String get visitFree => 'Free visit';

  @override
  String get visitFreeText => 'Counts as a patient, charges nothing and gives no share';

  @override
  String get visitFullFee => 'Full fee';

  @override
  String get visitGone => 'This visit is no longer here.';

  @override
  String get visitKeeps => 'A visit keeps money only: no diagnosis, prescription or test result is written here.';

  @override
  String visitLast(String date, String doctor) {
    return 'Last seen $date by $doctor.';
  }

  @override
  String visitLastOwes(String date, String doctor, String amount) {
    return 'Last seen $date by $doctor, still owes $amount.';
  }

  @override
  String get visitNew => 'New visit';

  @override
  String visitOverpaid(String amount) {
    return 'Paid $amount more than charged. It was probably changed after a payment; check it, or take a payment back.';
  }

  @override
  String get visitPaidAll => 'All of it';

  @override
  String get visitPaidBefore => 'Paid before';

  @override
  String get visitPaidLater => 'Pays later';

  @override
  String get visitPaidNow => 'Paid now';

  @override
  String get visitPaidNowHelp => 'Leave it empty if the patient pays later: it is kept as owed.';

  @override
  String visitPaidOver(String amount) {
    return 'More than the visit charges: at most $amount';
  }

  @override
  String visitPaidWith(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'with $count more visits',
    );
    return '$_temp0';
  }

  @override
  String get visitPatientMissing => 'Enter the patient\'s name';

  @override
  String get visits => 'Visits';

  @override
  String get visitSave => 'Save visit';

  @override
  String visitsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count visits',
      one: '1 visit',
    );
    return '$_temp0';
  }

  @override
  String get visitServicesMissing => 'Choose at least one service';

  @override
  String get visitTokenHelp => 'The token comes from the order of the day\'s patients for this doctor.';

  @override
  String get visitWhyDiscount => 'Reason for the discount';

  @override
  String get visitWhyFree => 'Why it is free';

  @override
  String get visitWhyHint => 'Staff, family, poor patient';

  @override
  String get waiting => 'Waiting';
}
