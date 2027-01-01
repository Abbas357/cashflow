// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'clinic_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class ClinicTextsEn extends ClinicTexts {
  ClinicTextsEn([String locale = 'en']) : super(locale);

  @override
  String get addDoctor => 'Add a doctor';

  @override
  String get addService => 'Add a service';

  @override
  String get amountMissing => 'Enter the amount';

  @override
  String get amountReceived => 'Amount received';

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
  String askNext(String name, String clinic, String day) {
    return 'Hello $name, a reminder from $clinic: your next visit is on $day. Thank you.';
  }

  @override
  String get cashBookNone => 'Add an Expense Tracker or a Shop to keep this money in a cash book too.';

  @override
  String cashNote(String name) {
    return 'Clinic: $name';
  }

  @override
  String cashNoteWith(String name, String what) {
    return 'Clinic: $name, $what';
  }

  @override
  String get charged => 'Charged';

  @override
  String get closeAll => 'All collected';

  @override
  String get closeCash => 'Cash collected';

  @override
  String get closeCosts => 'Less costs paid from the cash';

  @override
  String get closeCounted => 'Counted in the drawer (optional)';

  @override
  String get closeCountHelp => 'Count the cash to check it.';

  @override
  String get closeDay => 'Close the day';

  @override
  String get closeDrawer => 'Cash in the drawer';

  @override
  String get closeMatches => 'It matches.';

  @override
  String closeMore(String amount) {
    return '$amount more than it should be.';
  }

  @override
  String get closeNone => 'Nothing collected';

  @override
  String closeOwed(String owed, String discounts) {
    return 'Owed for this day\'s visits: $owed. Discounts given: $discounts.';
  }

  @override
  String closePatients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count patients',
      one: '1 patient',
    );
    return '$_temp0';
  }

  @override
  String get closePayouts => 'Less paid to doctors from the cash';

  @override
  String closeShort(String amount) {
    return '$amount short.';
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
  String get costMissing => 'Say what it was for';

  @override
  String get costPower => 'Power';

  @override
  String get costs => 'Costs';

  @override
  String get costsCollected => 'Collected from patients';

  @override
  String costsCount(int count) {
    return 'Costs  $count';
  }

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
  String get costsToDoctors => 'Paid to doctors';

  @override
  String get costSupplies => 'Supplies';

  @override
  String get costWhat => 'What for';

  @override
  String get dayAfter => 'Day after';

  @override
  String get dayBefore => 'Day before';

  @override
  String get dayChoose => 'Tap to choose a day';

  @override
  String get detailsDays => 'Follow up days';

  @override
  String get detailsDaysHelp => 'A patient seen again within these days is offered the follow up fee. 0 for never.';

  @override
  String get detailsName => 'Clinic name';

  @override
  String get detailsOnReceipt => 'Printed at the top of every receipt.';

  @override
  String get detailsTitle => 'Clinic details';

  @override
  String get discount => 'Discount';

  @override
  String get doctor => 'Doctor';

  @override
  String get doctorGone => 'No longer here';

  @override
  String get doctorGoneText => 'Not offered for new visits. Their visits and share stay.';

  @override
  String doctorLeft(String name) {
    return '$name (left)';
  }

  @override
  String get doctorMissing => 'Enter the doctor\'s name';

  @override
  String get doctorNameHint => 'Dr Ayesha Khan';

  @override
  String get doctorRemoveText => 'They are no longer offered for a visit.';

  @override
  String get doctors => 'Doctors';

  @override
  String doctorsAhead(String amount) {
    return 'Paid ahead by $amount';
  }

  @override
  String get doctorsAndShares => 'Doctors and shares';

  @override
  String get doctorsCharged => 'charged';

  @override
  String get doctorShare => 'Their share';

  @override
  String get doctorShareLater => 'A new share counts for visits from now on. Visits already taken keep the share they were taken with.';

  @override
  String get doctorsNone => 'No doctors yet';

  @override
  String get doctorsNoneText => 'Add each doctor who sees patients, with their share.';

  @override
  String doctorsOwed(String amount) {
    return 'Owed to them now: $amount';
  }

  @override
  String get doctorsOwedNothing => 'Nothing owed to them';

  @override
  String get doctorsPaid => 'paid to them';

  @override
  String doctorsPaidIn(String period) {
    return 'Paid to doctors in $period';
  }

  @override
  String get doctorsPatients => 'patients';

  @override
  String get doctorsShare => 'their share';

  @override
  String dueBack(String name, String doctor) {
    return 'Due back today: $name, to see $doctor';
  }

  @override
  String get duesNone => 'Nobody owes';

  @override
  String get duesNoneText => 'Every visit is paid for.';

  @override
  String duesSince(String date) {
    return 'since $date';
  }

  @override
  String duesTotal(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count patients owe $amount. The longest owing first.',
      one: '1 patient owes $amount. The longest owing first.',
    );
    return '$_temp0';
  }

  @override
  String duesVisits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count visits',
      one: '1 visit',
    );
    return '$_temp0';
  }

  @override
  String editTitle(String name) {
    return 'Edit $name';
  }

  @override
  String get fee => 'Fee';

  @override
  String get fees => 'Fees';

  @override
  String get followUp => 'Follow up';

  @override
  String get formAge => 'Age (optional)';

  @override
  String get formDay => 'Day';

  @override
  String get formDiscount => 'Discount (optional)';

  @override
  String get formDoctorFirst => 'Add a doctor first';

  @override
  String get formDoctorMissing => 'Choose the doctor';

  @override
  String get formDoctorTime => 'Doctor and time';

  @override
  String get formEdit => 'Edit visit';

  @override
  String formFollowUp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Within $count days, so the follow up fee is offered.',
    );
    return '$_temp0';
  }

  @override
  String get formFollowUpFee => 'Follow up fee';

  @override
  String get formFreeText => 'Counts as a patient, charges nothing and gives no share';

  @override
  String get formFreeWhy => 'Why it is free';

  @override
  String get formFullFee => 'Full fee';

  @override
  String formLastSeen(String date, String doctor) {
    return 'Last seen $date by $doctor.';
  }

  @override
  String formLastSeenOwes(String date, String doctor, String amount) {
    return 'Last seen $date by $doctor, still owes $amount.';
  }

  @override
  String get formMoneyOnly => 'A visit keeps money only: no diagnosis, prescription or test result is written here.';

  @override
  String get formNameMissing => 'Enter the patient\'s name';

  @override
  String get formNextMonth => '1 month';

  @override
  String get formNextNone => 'None';

  @override
  String get formNextPick => 'Pick a day';

  @override
  String formNextRemind(String day) {
    return 'You are reminded that morning: $day.';
  }

  @override
  String get formNextThreeDays => '3 days';

  @override
  String get formNextTwoWeeks => '2 weeks';

  @override
  String get formNextWeek => '1 week';

  @override
  String get formPaidAll => 'All of it';

  @override
  String get formPaidBefore => 'Paid before';

  @override
  String get formPaidLater => 'Pays later';

  @override
  String get formPaidNow => 'Paid now';

  @override
  String get formPaidNowHelp => 'Leave it empty if the patient pays later: it is kept as owed.';

  @override
  String get formReason => 'Reason for the discount';

  @override
  String get formReasonHint => 'Staff, family, poor patient';

  @override
  String get formSave => 'Save visit';

  @override
  String get formServiceRemoved => 'removed';

  @override
  String get formServices => 'Services';

  @override
  String get formServicesMissing => 'Choose at least one service';

  @override
  String get formToken => 'The token comes from the order of the day\'s patients for this doctor.';

  @override
  String formTooMuch(String amount) {
    return 'More than the visit charges: at most $amount';
  }

  @override
  String get freeVisit => 'Free visit';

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
  String homeBackDay(int count) {
    return 'Due back this day  $count';
  }

  @override
  String homeBackToday(int count) {
    return 'Due back today  $count';
  }

  @override
  String get homeChargedToday => 'Charged today';

  @override
  String homeCloseDay(String amount) {
    return 'Close the day: $amount in cash';
  }

  @override
  String get homeDayCollected => 'collected';

  @override
  String get homeDayDiscounts => 'discounts';

  @override
  String get homeDayOwed => 'owed';

  @override
  String homeDayPatients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'patients',
      one: 'patient',
    );
    return '$_temp0';
  }

  @override
  String get homeDues => 'All dues';

  @override
  String get homeEmptyText => 'Add your doctors and their share, and your services with their fees. Then take each patient with a token, collect fees, and see what each doctor is owed.';

  @override
  String get homeEmptyTitle => 'Run your clinic';

  @override
  String get homeNone => 'No patient on this day.';

  @override
  String get homeNonePatients => 'No patients';

  @override
  String get homeNoneToday => 'No patient yet today.';

  @override
  String get homePickText => 'Choose a token to see the visit and the patient\'s earlier visits.';

  @override
  String get homePickTitle => 'No visit chosen';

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
  String homeToSee(String name, String doctor) {
    return '$name, to see $doctor';
  }

  @override
  String get homeVisitHelp => 'Take a patient (Ctrl+N)';

  @override
  String get markSeen => 'Mark seen';

  @override
  String get markWaiting => 'Seen. Tap to mark waiting';

  @override
  String get nextVisit => 'Next visit';

  @override
  String get nobodyOwes => 'Nobody owes anything.';

  @override
  String get noService => 'No service';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get owed => 'Owed';

  @override
  String owedAmount(String amount) {
    return '$amount owed';
  }

  @override
  String get paidBy => 'Paid by';

  @override
  String get paidOn => 'Paid on';

  @override
  String paneAge(String age) {
    return 'Age $age';
  }

  @override
  String paneDayTime(String date, String time) {
    return '$date at $time';
  }

  @override
  String get paneDelete => 'Delete visit';

  @override
  String paneDeleteText(String name, String number, String date) {
    return '$name, Token $number on $date. The tokens after it move up by one.';
  }

  @override
  String get paneDeleteTitle => 'Delete this visit?';

  @override
  String paneEarlier(int count) {
    return 'Earlier visits  $count';
  }

  @override
  String get paneFirst => 'First visit';

  @override
  String paneLineNoShare(String service) {
    return '$service (no share)';
  }

  @override
  String paneNext(String day) {
    return 'Next visit $day';
  }

  @override
  String get paneNotHere => 'Not here';

  @override
  String paneOverpaid(String amount) {
    return 'Paid $amount more than charged. It was probably changed after a payment; check it, or take a payment back.';
  }

  @override
  String paneOwesInAll(String amount, String date) {
    return 'Owes $amount in all, since $date.';
  }

  @override
  String get panePayments => 'Payments';

  @override
  String get paneReceipt => 'Receipt';

  @override
  String paneShare(String doctor, String rule) {
    return '$doctor\'s share, $rule';
  }

  @override
  String get paneToWaiting => 'Back to waiting';

  @override
  String paneWithMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'with $count more visits',
    );
    return '$_temp0';
  }

  @override
  String get patient => 'Patient';

  @override
  String get patients => 'Patients';

  @override
  String get patientsWhoOwe => 'Patients who owe';

  @override
  String get payDo => 'Pay';

  @override
  String get payDoctor => 'Pay doctor';

  @override
  String get payFree => 'Free';

  @override
  String get payFromCash => 'Paid from the cash drawer';

  @override
  String get payFromCashText => 'Taken off the cash when the day is closed.';

  @override
  String paymentLineGone(String book) {
    return 'Its Cash In line was deleted in $book.';
  }

  @override
  String paymentLineIn(String book) {
    return 'Also a Cash In line in $book.';
  }

  @override
  String paymentReceived(String amount) {
    return 'Received: $amount';
  }

  @override
  String get paymentTakeBack => 'Take back this payment';

  @override
  String paymentTakeBackText(String amount, String date, String name) {
    return '$amount on $date no longer counts, and $name owes it again.';
  }

  @override
  String paymentTakeLine(String book) {
    return 'Its Cash In line in $book goes too.';
  }

  @override
  String get paymentTaken => 'Payment taken back';

  @override
  String get paymentTakenText => 'This payment no longer counts.';

  @override
  String get payMissing => 'Enter the amount paid';

  @override
  String payMore(String amount) {
    return '$amount more than owed: it counts ahead.';
  }

  @override
  String get payNoteHint => 'For the first half of the month';

  @override
  String get payNothing => 'Nothing charged';

  @override
  String get payNothingOwed => 'Nothing is owed to them now.';

  @override
  String get payPaid => 'Amount paid';

  @override
  String payTakeBackText(String amount, String name, String date) {
    return '$amount paid to $name on $date. What is owed to them goes up again.';
  }

  @override
  String payTakeBackTextNoName(String amount, String date) {
    return '$amount paid to the doctor on $date. What is owed to them goes up again.';
  }

  @override
  String payTitle(String name) {
    return 'Pay $name';
  }

  @override
  String receiptAbout(String doctor, String date, String time) {
    return '$doctor, $date at $time';
  }

  @override
  String get receiptEarlier => 'earlier visits';

  @override
  String receiptLine(String date, String services) {
    return 'Visit of $date, $services';
  }

  @override
  String receiptMethodsNext(String methods, String date) {
    return '$methods. Next visit $date';
  }

  @override
  String receiptNext(String date) {
    return 'Next visit $date';
  }

  @override
  String receiptPatientAge(String name, String age) {
    return '$name, age $age';
  }

  @override
  String get receiptPayment => 'Payment receipt';

  @override
  String get receiptVisit => 'Visit receipt';

  @override
  String receiptVisitOf(String date) {
    return 'Visit of $date';
  }

  @override
  String receiptVisits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count visits',
    );
    return '$_temp0';
  }

  @override
  String get receive => 'Receive payment';

  @override
  String get receiveAfter => 'Still owed after this';

  @override
  String get receiveFrom => 'From';

  @override
  String receiveLinePart(String date, String doctor) {
    return '$date, $doctor (part)';
  }

  @override
  String get receiveMissing => 'Enter the amount received';

  @override
  String get receiveNobody => 'No patient owes anything.';

  @override
  String get receiveNoteHint => 'A reference';

  @override
  String get receiveOldest => 'Oldest visit first';

  @override
  String get receiveOn => 'Received on';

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
  String get receiveSearch => 'Find by name or phone';

  @override
  String receiveTooMuch(String name, String amount) {
    return 'More than $name owes: at most $amount';
  }

  @override
  String get refuseDoctorGone => 'This doctor is no longer here.';

  @override
  String get refuseDoctorName => 'A doctor needs a name.';

  @override
  String get refuseDoctorUsed => 'This doctor has visits or payments, so they stay. Mark them as no longer here instead.';

  @override
  String get refuseMoreThanCharged => 'More than the visit charges.';

  @override
  String get refuseNoPatient => 'A visit needs a patient.';

  @override
  String get refuseNoService => 'A visit needs at least one service.';

  @override
  String refusePaidMore(String paid, String charged) {
    return '$paid is paid on this visit, more than the $charged it would charge. Take a payment back first.';
  }

  @override
  String get refuseReceiveMore => 'More than the patient owes. Check the amount and try again.';

  @override
  String get refuseReceiveNothing => 'Nothing to receive. Check the amount and try again.';

  @override
  String get refuseShare => 'A share is at most 100%.';

  @override
  String get refuseVisitPaid => 'Money was paid on this visit. Take the payment back first.';

  @override
  String get remindNextSubject => 'Your next visit';

  @override
  String get remindNextTitle => 'Remind about the next visit';

  @override
  String removeTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get reportByDay => 'Day';

  @override
  String get reportDiscounts => 'Discounts';

  @override
  String get reportDoctorsNone => 'No doctors yet.';

  @override
  String get reportDoctorsOwed => 'Owed to doctors now';

  @override
  String get reportDoctorsShare => 'Doctors\' share';

  @override
  String get reportGiven => 'Services given';

  @override
  String reportGivenNone(String period) {
    return 'No services given in $period.';
  }

  @override
  String get reportMost => 'Most given';

  @override
  String get reportMostNone => 'None';

  @override
  String get reportOldOwed => 'Owing over 30 days';

  @override
  String get reportOwedNow => 'Owed to them now';

  @override
  String get reportOwing => 'Patients owing';

  @override
  String get reportPaid => 'Paid to them';

  @override
  String get reportShare => 'Share';

  @override
  String get reportShareRule => 'Share rule';

  @override
  String get reportSince => 'Since';

  @override
  String get reportTimes => 'Times';

  @override
  String get reportVisits => 'Visits';

  @override
  String reportVisitsNone(String period) {
    return 'No visits in $period.';
  }

  @override
  String get seen => 'Seen';

  @override
  String get service => 'Service';

  @override
  String get serviceFeeHelp => 'It can be changed on each visit';

  @override
  String get serviceMissing => 'Enter its name';

  @override
  String get serviceNameHint => 'Consultation, dressing, ECG';

  @override
  String get serviceOffered => 'Offered';

  @override
  String get serviceOfferedText => 'The consultation is filled in on every new visit, and the follow up in its place for a patient seen within the follow up days.';

  @override
  String get serviceRemoveText => 'It is no longer offered. Earlier visits keep it with its fee.';

  @override
  String get servicesAndFees => 'Services and fees';

  @override
  String get serviceShareOff => 'no doctor\'s share';

  @override
  String get serviceShareOn => 'doctor\'s share applies';

  @override
  String get serviceShareText => 'Off for a test or supplies the clinic keeps whole';

  @override
  String get servicesNone => 'No services';

  @override
  String get servicesNoneText => 'Add each service you charge for, with its fee.';

  @override
  String get serviceWhenChosen => 'When chosen';

  @override
  String get setupClinic => 'The clinic';

  @override
  String get setupDoctorName => 'Doctor\'s name';

  @override
  String get setupDoctorsText => 'How each doctor\'s share is worked out. The owner usually takes no share.';

  @override
  String get setupMoneyOnly => 'This account keeps money only: patients\' names, phone numbers, ages and visits. It has no place for a diagnosis, a prescription or a test result.';

  @override
  String get setupNoDoctor => 'Add at least one doctor';

  @override
  String get setupServicesText => 'Change the names and fees, or clear a name to leave it out. More can be added later.';

  @override
  String get setupStart => 'Start';

  @override
  String get setupTitle => 'Set up the clinic';

  @override
  String get shareAmount => 'Amount per patient';

  @override
  String get shareAmountHelp => 'For each patient charged anything, never more than was charged.';

  @override
  String get shareApplies => 'The doctor\'s share applies';

  @override
  String get shareMissing => 'Enter the share';

  @override
  String get shareNone => 'No share';

  @override
  String get sharePercent => 'Percent of the fees';

  @override
  String get sharePercentHelp => 'Of what each patient is charged after the discount, on the services the share applies to.';

  @override
  String get sharePercentShort => 'Percent';

  @override
  String get sharePerPatient => 'Per patient';

  @override
  String shareRuleFixed(String amount) {
    return '$amount a patient';
  }

  @override
  String shareRulePercent(String percent) {
    return '$percent% of what is charged';
  }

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
  String get tileFree => 'free';

  @override
  String get tileNothing => 'nothing charged';

  @override
  String get tileOwed => 'owed';

  @override
  String get tilePaid => 'paid';

  @override
  String get tilePartPaid => 'part paid';

  @override
  String token(String number) {
    return 'Token $number';
  }

  @override
  String get tokenMark => 'TOKEN';

  @override
  String get visit => 'Visit';

  @override
  String get visitGone => 'This visit is no longer here.';

  @override
  String get visitNew => 'New visit';

  @override
  String get waiting => 'Waiting';
}
