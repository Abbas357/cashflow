// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'instalments_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class InstalmentsTextsEn extends InstalmentsTexts {
  InstalmentsTextsEn([String locale = 'en']) : super(locale);

  @override
  String get addressOptional => 'Address (optional)';

  @override
  String get advance => 'Advance';

  @override
  String get agreedBefore => 'Agreed before';

  @override
  String get agreedOn => 'Agreed on';

  @override
  String get agreement => 'Agreement';

  @override
  String agreementOf(String name) {
    return 'Agreement, $name';
  }

  @override
  String askAlsoToday(String amount) {
    return 'Another $amount is due today.';
  }

  @override
  String askDueOn(String amount, String date) {
    return 'A reminder that $amount is due on $date.';
  }

  @override
  String askDueOnFor(String amount, String item, String date) {
    return 'A reminder that $amount for $item is due on $date.';
  }

  @override
  String askDueToday(String amount, String date) {
    return 'A reminder that $amount is due today, $date.';
  }

  @override
  String askDueTodayFor(String amount, String item, String date) {
    return 'A reminder that $amount for $item is due today, $date.';
  }

  @override
  String askDueTomorrow(String amount, String date) {
    return 'A reminder that $amount is due tomorrow, $date.';
  }

  @override
  String askDueTomorrowFor(String amount, String item, String date) {
    return 'A reminder that $amount for $item is due tomorrow, $date.';
  }

  @override
  String askHello(String name, String shop) {
    return 'Hello $name, this is $shop.';
  }

  @override
  String askHelloOnly(String name) {
    return 'Hello $name.';
  }

  @override
  String askLate(int count, String amount, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instalments, $amount, are late since $date.',
      one: '1 instalment, $amount, is late since $date.',
    );
    return '$_temp0';
  }

  @override
  String askLateCharge(String amount, String date) {
    return 'A late charge, $amount, is late since $date.';
  }

  @override
  String askLateChargeFor(String item, String amount, String date) {
    return 'A late charge for $item, $amount, is late since $date.';
  }

  @override
  String askLateFor(int count, String item, String amount, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instalments for $item, $amount, are late since $date.',
      one: '1 instalment for $item, $amount, is late since $date.',
    );
    return '$_temp0';
  }

  @override
  String askLeft(String amount) {
    return '$amount is left in all. Thank you.';
  }

  @override
  String get askPaid => 'Everything is paid. Thank you.';

  @override
  String askPaidFor(String item) {
    return 'Everything for $item is paid. Thank you.';
  }

  @override
  String get askPay => 'Please pay it at your earliest.';

  @override
  String barPaid(String amount, String total) {
    return 'Paid $amount of $total';
  }

  @override
  String barReceived(String amount, String total) {
    return 'Received $amount of $total';
  }

  @override
  String get buyer => 'Buyer';

  @override
  String get cashPrice => 'Cash price';

  @override
  String get chargeAdded => 'The late charge is added to what is left.';

  @override
  String get chargeDueOn => 'Due on';

  @override
  String get chargeEnter => 'Enter the late charge';

  @override
  String get chargeText => 'You decide the amount: Cash Flow never adds a charge by itself. It is added to what is left, due on the day you choose.';

  @override
  String get chargeTitle => 'Add a late charge';

  @override
  String get collectSide => 'I collect';

  @override
  String get daysMoved => 'Days moved';

  @override
  String get deletePlan => 'Delete the plan';

  @override
  String deleteText(String title, String name) {
    return '$title with $name. Only for one written by mistake.';
  }

  @override
  String get deleteTitle => 'Delete this plan?';

  @override
  String get detailsCardHelp => 'Printed only on the agreement.';

  @override
  String get detailsEnterName => 'Enter your name or your shop';

  @override
  String get detailsLastLine => 'Last line of every paper (optional)';

  @override
  String get detailsLastLineHint => 'Thank you for paying on time';

  @override
  String get detailsName => 'My name or shop';

  @override
  String get detailsSaveAndMake => 'Save and make the agreement';

  @override
  String get detailsText => 'The agreement names both of you. Write yours once: the same details go on every paper.';

  @override
  String get discount => 'Discount';

  @override
  String get donePaid => 'Paid';

  @override
  String get doneReceived => 'Received';

  @override
  String get due => 'Due';

  @override
  String get dueDay => 'Due day';

  @override
  String dueItemBoth(String due, String late) {
    return '$due. $late';
  }

  @override
  String dueItemDue(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instalments due today, $amount',
      one: '1 instalment due today, $amount',
    );
    return '$_temp0';
  }

  @override
  String dueItemDueCharges(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count late charges due today, $amount',
      one: '1 late charge due today, $amount',
    );
    return '$_temp0';
  }

  @override
  String dueItemDueOn(int count, String amount, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instalments due $day, $amount',
      one: '1 instalment due $day, $amount',
    );
    return '$_temp0';
  }

  @override
  String dueItemDueOnCharges(int count, String amount, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count late charges due $day, $amount',
      one: '1 late charge due $day, $amount',
    );
    return '$_temp0';
  }

  @override
  String dueItemLate(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instalments late, $amount',
      one: '1 instalment late, $amount',
    );
    return '$_temp0';
  }

  @override
  String dueItemLateCharges(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count late charges late, $amount',
      one: '1 late charge late, $amount',
    );
    return '$_temp0';
  }

  @override
  String dueItemPay(String when, String amount, String name) {
    return '$when: $amount to $name';
  }

  @override
  String dueItemPayFor(String when, String amount, String name, String item) {
    return '$when: $amount to $name for $item';
  }

  @override
  String get editPlan => 'Edit the plan';

  @override
  String get everyMonth => 'Every month';

  @override
  String get everyTwoWeeks => 'Every two weeks';

  @override
  String get everyWeek => 'Every week';

  @override
  String get finishDiscount => 'Discount (optional)';

  @override
  String get finishEarly => 'Finish early';

  @override
  String get finished => 'Finished';

  @override
  String get finishPay => 'To pay now';

  @override
  String get finishReceive => 'To receive now';

  @override
  String get finishText => 'All that is left is paid now, and the plan is finished. Write a discount if you agreed one.';

  @override
  String get formAdvance => 'Advance paid now (optional)';

  @override
  String get formAdvancePaid => 'The advance paid';

  @override
  String get formAdvanceReceived => 'The advance received';

  @override
  String get formCardHelp => 'Printed only on the agreement you both sign.';

  @override
  String get formCashPrice => 'Cash price (optional)';

  @override
  String get formCashPriceHelp => 'What it costs when paid at once';

  @override
  String get formCollectText => 'I sold something and receive the instalments.';

  @override
  String get formEnterPrice => 'Enter the instalment price';

  @override
  String get formGuarantorAdd => 'Add a guarantor';

  @override
  String get formGuarantorAddAnother => 'Add another guarantor';

  @override
  String formGuarantorNumber(int number) {
    return 'Guarantor $number';
  }

  @override
  String get formGuarantorRemove => 'Remove this guarantor';

  @override
  String get formItIsThem => 'It is them';

  @override
  String get formLeftForInstalments => 'Left for the instalments';

  @override
  String get formLookRed => 'Look at what is marked in red.';

  @override
  String get formMore => 'More';

  @override
  String get formMoreAbout => 'Identity card, address, email';

  @override
  String formMoreThanCash(String amount) {
    return '$amount more than the cash price';
  }

  @override
  String get formNameNeeded => 'A name is needed.';

  @override
  String get formNothingLeft => 'Nothing is left to pay by instalments';

  @override
  String formNotThem(String name) {
    return 'This is no longer $name, so their details are cleared.';
  }

  @override
  String get formPayText => 'I bought something and pay the instalments.';

  @override
  String formPriceFixed(String price) {
    return 'Payments have been written, so the price of $price and its days stay as agreed. To change the days, use Move the days on the plan.';
  }

  @override
  String get formPriceHelp => 'The whole price by instalments, with the advance';

  @override
  String formProfit(String amount) {
    return 'Profit of this plan: $amount';
  }

  @override
  String formRemindBefore(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days before',
      one: 'The day before',
    );
    return '$_temp0';
  }

  @override
  String get formRemindMe => 'Remind me';

  @override
  String formSamePerson(String name) {
    return 'There is already a $name.';
  }

  @override
  String formSamePersonPhone(String name, String phone) {
    return 'There is already a $name, $phone.';
  }

  @override
  String get formSerial => 'Serial number (optional)';

  @override
  String get formSerialHint => 'An IMEI, an engine or a chassis number';

  @override
  String get formStillThem => 'Still them';

  @override
  String get formTerms => 'Terms or a note (optional)';

  @override
  String get formTermsHelp => 'Printed on the agreement';

  @override
  String get formThing => 'Thing (optional)';

  @override
  String get formThingHint => 'A phone, a motorbike, a plot';

  @override
  String get formWhatFor => 'What it is for';

  @override
  String get formWhoIPay => 'Who I pay';

  @override
  String get formWhoPaysMe => 'Who pays me';

  @override
  String get givenBack => 'Given back';

  @override
  String get gridCharge => 'Charge';

  @override
  String get guarantor => 'Guarantor';

  @override
  String get guarantorAsk => 'Please ask them to pay.';

  @override
  String guarantorCharge(String name, String amount, String date) {
    return '$name, whose guarantor you are, is late with a late charge: $amount since $date.';
  }

  @override
  String guarantorChargeFor(String name, String item, String amount, String date) {
    return '$name, whose guarantor you are, is late with a late charge for $item: $amount since $date.';
  }

  @override
  String guarantorLate(int count, String name, String amount, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name, whose guarantor you are, is late with $count instalments: $amount since $date.',
      one: '$name, whose guarantor you are, is late with 1 instalment: $amount since $date.',
    );
    return '$_temp0';
  }

  @override
  String guarantorLateFor(int count, String name, String item, String amount, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name, whose guarantor you are, is late with $count instalments for $item: $amount since $date.',
      one: '$name, whose guarantor you are, is late with 1 instalment for $item: $amount since $date.',
    );
    return '$_temp0';
  }

  @override
  String get guarantors => 'Guarantors';

  @override
  String get guideCount => 'Type how many instalments. Every due day and its amount is shown below, and any of them can be changed.';

  @override
  String get guideMonth => 'What is due this month, what has come in and who is late. From here you can remind them one after another.';

  @override
  String get guideName => 'Type the name of the other person. The rest about them can wait.';

  @override
  String get guidePlan => 'Press here to write your first plan: one you collect, or one you pay.';

  @override
  String get guidePrice => 'Type the whole price by instalments.';

  @override
  String get guideReceive => 'When money comes, press here. What is due is already filled in, and a receipt is made.';

  @override
  String get guideSave => 'Press to save the plan.';

  @override
  String historyBefore(int count, String price, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Before: price $price, $count instalments from $date.',
      one: 'Before: price $price, 1 instalment from $date.',
    );
    return '$_temp0';
  }

  @override
  String historyBeforeAdvance(int count, String price, String advance, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Before: price $price, advance $advance, $count instalments from $date.',
      one: 'Before: price $price, advance $advance, 1 instalment from $date.',
    );
    return '$_temp0';
  }

  @override
  String historyGivenBack(String amount) {
    return '$amount given back';
  }

  @override
  String historyMoved(int count, String amount, String from, String to, int before, String beforeFrom, String beforeTo) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount left, now in $count instalments from $from to $to. Before: $before, from $beforeFrom to $beforeTo.',
      one: '$amount left, now in 1 instalment from $from to $to. Before: $before, from $beforeFrom to $beforeTo.',
    );
    return '$_temp0';
  }

  @override
  String historyNow(int count, String price, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Now price $price, $count instalments from $date.',
      one: 'Now price $price, 1 instalment from $date.',
    );
    return '$_temp0';
  }

  @override
  String historyNowAdvance(int count, String price, String advance, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Now price $price, advance $advance, $count instalments from $date.',
      one: 'Now price $price, advance $advance, 1 instalment from $date.',
    );
    return '$_temp0';
  }

  @override
  String get homeEmpty => 'Goods or money on instalments';

  @override
  String get homeEmptyText => 'Write what you sold or bought and how it is paid. Cash Flow works out every due day, shows who is due and who is late, and makes the agreement and the receipts.';

  @override
  String homeLateCount(int count) {
    return 'Late $count';
  }

  @override
  String get homeLater => 'Later';

  @override
  String get homeLeftInAll => 'Left in all';

  @override
  String get homeNewHint => 'Write a new plan (Ctrl+N)';

  @override
  String get homeNextWeek => 'Next 7 days';

  @override
  String get homeNone => 'No plans here.';

  @override
  String get homeNoneChosen => 'No plan chosen';

  @override
  String get homeNoneChosenText => 'Choose a plan to see it here.';

  @override
  String get homeNothingOpen => 'No plan has anything left to pay.';

  @override
  String get homePaidToday => 'Paid today';

  @override
  String get homePayHint => 'Record money paid (Ctrl+I)';

  @override
  String get homeReceiveHint => 'Record money received (Ctrl+I)';

  @override
  String get homeRemindLate => 'Remind late';

  @override
  String get homeRemindToday => 'Remind due today';

  @override
  String get homeSaved => 'The plan is saved.';

  @override
  String get homeToCome => 'Still to come';

  @override
  String get instalment => 'Instalment';

  @override
  String instalmentNumber(int number) {
    return 'Instalment $number';
  }

  @override
  String get instalmentPrice => 'Instalment price';

  @override
  String get instalments => 'Instalments';

  @override
  String instalmentsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instalments',
      one: '1 instalment',
    );
    return '$_temp0';
  }

  @override
  String get lateCharge => 'Late charge';

  @override
  String get lateChargeInside => 'late charge';

  @override
  String get lateCharges => 'Late charges';

  @override
  String get left => 'Left';

  @override
  String get leftAfter => 'Left after this';

  @override
  String get leftInside => 'left';

  @override
  String get leftToPay => 'Left to pay';

  @override
  String get leftToPayInside => 'left to pay';

  @override
  String get leftToReceive => 'left to receive';

  @override
  String get moreThanCash => 'More than the cash price';

  @override
  String get moveDays => 'Move the days';

  @override
  String get moveDone => 'The days are moved. What was agreed before is in the history.';

  @override
  String get moveLeft => 'Left in instalments';

  @override
  String get moveNow => 'Now';

  @override
  String moveNowText(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instalments, $from to $to',
      one: '1 instalment, $from to $to',
    );
    return '$_temp0';
  }

  @override
  String get moveText => 'Payments stay as they were, and the days agreed before stay in the history of the plan.';

  @override
  String get myDetails => 'My details for papers';

  @override
  String get newPlan => 'New plan';

  @override
  String get nextDue => 'Next due';

  @override
  String get noCashBook => 'Add an Expense Tracker or a Shop to keep this money in a cash book too.';

  @override
  String get note => 'Note';

  @override
  String noteAdvance(String name) {
    return 'Advance: $name';
  }

  @override
  String noteGivenBack(String name) {
    return 'Given back: $name';
  }

  @override
  String get noteHint => 'A reference';

  @override
  String noteInstalment(String name) {
    return 'Instalment: $name';
  }

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get notHere => 'Not here';

  @override
  String get openTheirPage => 'Open their page';

  @override
  String get paidBy => 'Paid by';

  @override
  String get paidInside => 'paid';

  @override
  String paidToName(String name) {
    return 'Paid to $name';
  }

  @override
  String paneAhead(String amount, String date) {
    return 'Next $amount on $date';
  }

  @override
  String paneLate(int count, int days, String amount, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Late: $count instalments, $amount, $days days, since $date',
      one: 'Late: $count instalments, $amount, 1 day, since $date',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Late: 1 instalment, $amount, $days days, since $date',
      one: 'Late: 1 instalment, $amount, 1 day, since $date',
    );
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$_temp0',
      one: '$_temp1',
    );
    return '$_temp2';
  }

  @override
  String paneLateCharge(int days, String amount, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Late: a late charge, $amount, $days days, since $date',
      one: 'Late: a late charge, $amount, 1 day, since $date',
    );
    return '$_temp0';
  }

  @override
  String get paneMore => 'More for this plan';

  @override
  String paneNext(String amount, String date, String when) {
    return '$amount on $date. $when';
  }

  @override
  String paneOver(String amount) {
    return '$amount more than the plan was written, probably on two devices. Check the payments, and take one back if it is there twice.';
  }

  @override
  String get paperAgreement => 'Instalment agreement';

  @override
  String get paperAllPaid => 'Nothing, all paid';

  @override
  String get paperAllPaidInside => 'nothing, all paid';

  @override
  String get paperBuyerPays => 'The buyer pays each instalment on or before its due day.';

  @override
  String paperBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'By $count instalments',
      one: 'By 1 instalment',
    );
    return '$_temp0';
  }

  @override
  String get paperCard => 'Identity card';

  @override
  String paperDatePage(String date, int page, int pages) {
    return '$date, page $page of $pages';
  }

  @override
  String get paperDay => 'Day';

  @override
  String get paperGivenBack => 'Money given back';

  @override
  String get paperNo => 'No.';

  @override
  String get paperNoAdvance => 'None';

  @override
  String paperNumber(String number) {
    return 'No. $number';
  }

  @override
  String paperNumberPage(String number, int page, int pages) {
    return 'No. $number, page $page of $pages';
  }

  @override
  String get paperWhat => 'What';

  @override
  String paperWithAdvance(String amount) {
    return 'with an advance of $amount';
  }

  @override
  String get payAllDue => 'All that is due';

  @override
  String get payAmountPaid => 'Amount paid';

  @override
  String get payAmountReceived => 'Amount received';

  @override
  String get payAnother => 'Another plan';

  @override
  String payDueAndLeft(String due, String left) {
    return '$due is due now, $left left in all';
  }

  @override
  String get payEnterPaid => 'Enter the amount paid';

  @override
  String get payEnterReceived => 'Enter the amount received';

  @override
  String get payEverything => 'Everything';

  @override
  String get payInstalment => 'Pay an instalment';

  @override
  String payLeft(String left) {
    return '$left left in all';
  }

  @override
  String get payment => 'Payment';

  @override
  String get payments => 'Payments';

  @override
  String get paymentsMade => 'Payments made';

  @override
  String get paymentsReceived => 'Payments received';

  @override
  String payMore(int count) {
    return '$count more';
  }

  @override
  String get payNext => 'Next instalment';

  @override
  String get payNoneFound => 'No running plan is found.';

  @override
  String get payOldestFirst => 'The oldest first';

  @override
  String get payOne => 'One instalment';

  @override
  String get payPaidOn => 'Paid on';

  @override
  String payPart(String line, String date) {
    return '$line, $date (part)';
  }

  @override
  String get payReceivedOn => 'Received on';

  @override
  String get pays => 'Pays';

  @override
  String get paysAdvance => 'The advance';

  @override
  String get paysBack => 'The plan was stopped';

  @override
  String get paysCharge => 'Added to what is left';

  @override
  String get paySide => 'I pay';

  @override
  String paysList(String numbers) {
    return 'Instalments $numbers';
  }

  @override
  String paysPart(int number) {
    return 'Part of instalment $number';
  }

  @override
  String paysPartInside(int number) {
    return 'part of instalment $number';
  }

  @override
  String paysRun(int first, int last) {
    return 'Instalments $first to $last';
  }

  @override
  String paysTwo(int first, int last) {
    return 'Instalments $first and $last';
  }

  @override
  String payTooMuch(String amount) {
    return 'More than is left: at most $amount';
  }

  @override
  String get personAnotherPlan => 'Another plan';

  @override
  String get personGone => 'This person is on no plan any more.';

  @override
  String get personGuarantees => 'Guarantor of';

  @override
  String personGuarantorOf(int count) {
    return 'guarantor of $count';
  }

  @override
  String personPlans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plans',
      one: '1 plan',
    );
    return '$_temp0';
  }

  @override
  String get personTheirPlans => 'Their plans';

  @override
  String get plan => 'Plan';

  @override
  String get planChanged => 'Plan changed';

  @override
  String get planGone => 'This plan is no longer here.';

  @override
  String get planNoItem => 'Instalment plan';

  @override
  String get price => 'Price';

  @override
  String get profitOfPlan => 'Profit of this plan';

  @override
  String get receipt => 'Receipt';

  @override
  String get receiptAdvancePart => 'The advance is part of the plan. Change it with Edit.';

  @override
  String receiptCharge(String name) {
    return 'Late charge, $name';
  }

  @override
  String receiptLineIn(String book) {
    return 'Also a Cash In line in $book.';
  }

  @override
  String receiptLineInGone(String book) {
    return 'Its Cash In line was deleted in $book.';
  }

  @override
  String receiptLineOut(String book) {
    return 'Also a Cash Out line in $book.';
  }

  @override
  String receiptLineOutGone(String book) {
    return 'Its Cash Out line was deleted in $book.';
  }

  @override
  String get receiptOpen => 'Receipt: send, print or save';

  @override
  String receivedFromName(String name) {
    return 'Received from $name';
  }

  @override
  String get receivedInside => 'received';

  @override
  String get receivePayment => 'Receive payment';

  @override
  String get refuseAdvance => 'The advance is the whole price, so nothing is left to pay by instalments.';

  @override
  String get refuseAdvancePart => 'The advance is part of the plan. Change it with Edit the plan.';

  @override
  String get refuseAmounts => 'Every instalment needs an amount.';

  @override
  String refuseBackPaid(String amount) {
    return 'Only $amount was paid, so no more than that can be given back.';
  }

  @override
  String refuseBackReceived(String amount) {
    return 'Only $amount was received, so no more than that can be given back.';
  }

  @override
  String get refuseDelete => 'Payments have been written on this plan. Take them back first, or stop the plan.';

  @override
  String get refuseDiscount => 'The discount is more than what is left.';

  @override
  String get refuseLeftSum => 'The instalments do not add up to what is left.';

  @override
  String get refuseNames => 'Everyone in a plan needs a name.';

  @override
  String get refuseNoAmount => 'Write how much it was.';

  @override
  String get refuseNoCharge => 'Write how much the late charge is.';

  @override
  String get refuseNothingLeft => 'Nothing is left to pay on this plan.';

  @override
  String get refusePrice => 'Write the instalment price.';

  @override
  String get refusePriceFixed => 'Payments have been written on this plan, so its price stays. To change the days, use Move the days.';

  @override
  String get refusePriceSum => 'The instalments do not add up to the price.';

  @override
  String get refuseStartFirst => 'This plan is stopped. Press Start again first.';

  @override
  String get refuseStopped => 'This plan is stopped.';

  @override
  String get refuseTooMuch => 'That is more than what is left of this plan.';

  @override
  String get remindSubject => 'Instalment reminder';

  @override
  String get reportDueFromMe => 'Due from me';

  @override
  String get reportDueToMe => 'Due to me';

  @override
  String reportFrom(String date) {
    return 'From $date';
  }

  @override
  String get reportFromMe => 'From me';

  @override
  String get reportKnownProfit => 'Known profit';

  @override
  String get reportLateApart => 'Late, not in here';

  @override
  String get reportNobodyLate => 'Nobody is late.';

  @override
  String get reportNoPlans => 'No plans yet.';

  @override
  String reportNothingIn(String period) {
    return 'Nothing in $period.';
  }

  @override
  String get reportNothingToCome => 'Nothing is still to come.';

  @override
  String get reportNotLate => 'You are not late with anything.';

  @override
  String get reportProfit => 'Profit';

  @override
  String get reportSince => 'Since';

  @override
  String get reportStillLate => 'Still late';

  @override
  String get reportToMe => 'To me';

  @override
  String get reportToWhom => 'To whom';

  @override
  String get reportWho => 'Who';

  @override
  String resumeText(String amount) {
    return '$amount is owed again on the days agreed.';
  }

  @override
  String resumeTextBack(String amount, String back) {
    return '$amount is owed again on the days agreed. The $back given back is taken off, with its cash book line.';
  }

  @override
  String get resumeTitle => 'Start this plan again?';

  @override
  String rowDiscount(String amount) {
    return 'discount $amount';
  }

  @override
  String get running => 'Running';

  @override
  String get savePlan => 'Save the plan';

  @override
  String get scheduleCount => 'How many';

  @override
  String get scheduleCountAsk => 'How many?';

  @override
  String get scheduleEach => 'or each one';

  @override
  String get scheduleEnterAmount => 'Enter an amount';

  @override
  String get scheduleFirst => 'First due day';

  @override
  String get scheduleFix => 'Fix the last one';

  @override
  String get scheduleNone => 'Write how many instalments, or how much each one is.';

  @override
  String scheduleOver(String amount) {
    return 'The instalments are $amount too much.';
  }

  @override
  String get schedulePress => 'Press a line to change its day or amount.';

  @override
  String scheduleShort(String amount) {
    return 'The instalments are $amount short.';
  }

  @override
  String scheduleShowMore(int count) {
    return 'Show $count more';
  }

  @override
  String scheduleTooMany(int most) {
    String _temp0 = intl.Intl.pluralLogic(
      most,
      locale: localeName,
      other: 'This amount cannot be split like that. At most $most instalments.',
    );
    return '$_temp0';
  }

  @override
  String get searchHint => 'Name, phone, thing or serial number';

  @override
  String get seller => 'Seller';

  @override
  String get serialNumber => 'Serial number';

  @override
  String get startAgain => 'Start again';

  @override
  String get startedAgain => 'Started again';

  @override
  String get state => 'State';

  @override
  String get statement => 'Statement';

  @override
  String statementOf(String name) {
    return 'Statement, $name';
  }

  @override
  String get statusAllPaid => 'All paid';

  @override
  String statusAllPaidOn(String date) {
    return 'All paid on $date';
  }

  @override
  String statusLate(int count, int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$count instalments, $amount, $days days',
      one: '$count instalments, $amount, 1 day',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '1 instalment, $amount, $days days',
      one: '1 instalment, $amount, 1 day',
    );
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$_temp0',
      one: '$_temp1',
    );
    return '$_temp2';
  }

  @override
  String statusLateCharge(int days, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'a late charge, $amount, $days days',
      one: 'a late charge, $amount, 1 day',
    );
    return '$_temp0';
  }

  @override
  String statusStoppedOn(String date) {
    return 'Stopped on $date';
  }

  @override
  String get stopBack => 'Money given back (optional)';

  @override
  String get stopDone => 'The plan is stopped.';

  @override
  String get stopHavePaid => 'I have paid';

  @override
  String get stopHint => 'The phone was brought back';

  @override
  String get stopKeep => 'I keep';

  @override
  String get stopNotOwed => 'No longer owed';

  @override
  String get stopOn => 'Stopped on';

  @override
  String stopOnlyPaid(String amount) {
    return 'Only $amount was paid';
  }

  @override
  String stopOnlyReceived(String amount) {
    return 'Only $amount was received';
  }

  @override
  String stopPaid(String amount) {
    return '$amount was paid until now';
  }

  @override
  String get stopped => 'Stopped';

  @override
  String stopReceived(String amount) {
    return '$amount was received until now';
  }

  @override
  String get stopText => 'For goods brought back, or a plan both of you ended. The rest is no longer owed, and nothing more is reminded. You can start it again.';

  @override
  String get stopTitle => 'Stop the plan';

  @override
  String get takeBack => 'Take back';

  @override
  String get takeBackPayment => 'Take back this payment';

  @override
  String takeBackText(String amount, String date) {
    return '$amount on $date no longer counts, and it is left to pay again.';
  }

  @override
  String takeBackTextLine(String amount, String date, String book) {
    return '$amount on $date no longer counts, and it is left to pay again. Its line in $book goes too.';
  }

  @override
  String get takeBackTitle => 'Take back this payment?';

  @override
  String get takenBack => 'Taken back';

  @override
  String get takenBackText => 'This payment no longer counts.';

  @override
  String get takeOff => 'Take off';

  @override
  String get takeOffCharge => 'Take off this late charge';

  @override
  String takeOffText(String amount) {
    return '$amount is no longer owed.';
  }

  @override
  String get takeOffTitle => 'Take off this late charge?';

  @override
  String get tellGuarantor => 'Tell the guarantor';

  @override
  String get tellGuarantors => 'Tell the guarantors';

  @override
  String get thePlan => 'The plan';

  @override
  String get thisWeek => 'This week';

  @override
  String tileLate(int days, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$count late, $days days',
      one: '$count late, 1 day',
    );
    return '$_temp0';
  }

  @override
  String tileLateOne(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Late, $days days',
      one: 'Late, 1 day',
    );
    return '$_temp0';
  }

  @override
  String get unitInstalments => 'instalments';

  @override
  String get unitMonths => 'months';

  @override
  String get unitWeeks => 'weeks';

  @override
  String get whyOptional => 'Why (optional)';
}
