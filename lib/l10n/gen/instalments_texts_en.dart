// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'instalments_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class InstalmentsTextsEn extends InstalmentsTexts {
  InstalmentsTextsEn([String locale = 'en']) : super(locale);

  @override
  String get addGuarantor => 'Add a guarantor';

  @override
  String get addGuarantorMore => 'Add another guarantor';

  @override
  String get addressOptional => 'Address (optional)';

  @override
  String get advance => 'Advance';

  @override
  String get advanceNone => 'None';

  @override
  String get agreedBefore => 'Agreed before';

  @override
  String get agreedOn => 'Agreed on';

  @override
  String get agreement => 'Agreement';

  @override
  String agreementNumber(String number) {
    return 'No. $number';
  }

  @override
  String get agreementTitle => 'Instalment agreement';

  @override
  String get allPaid => 'All paid';

  @override
  String allPaidOn(String day) {
    return 'All paid on $day';
  }

  @override
  String askAnother(String amount) {
    return 'Another $amount is due today.';
  }

  @override
  String askDue(String when, String amount, String day) {
    String _temp0 = intl.Intl.selectLogic(
      when,
      {
        'today': 'A reminder that $amount is due today, $day.',
        'tomorrow': 'A reminder that $amount is due tomorrow, $day.',
        'other': 'A reminder that $amount is due on $day.',
      },
    );
    return '$_temp0';
  }

  @override
  String askDueFor(String when, String amount, String item, String day) {
    String _temp0 = intl.Intl.selectLogic(
      when,
      {
        'today': 'A reminder that $amount for $item is due today, $day.',
        'tomorrow': 'A reminder that $amount for $item is due tomorrow, $day.',
        'other': 'A reminder that $amount for $item is due on $day.',
      },
    );
    return '$_temp0';
  }

  @override
  String get askGuarantor => 'Please ask them to pay.';

  @override
  String askHello(String name) {
    return 'Hello $name.';
  }

  @override
  String askHelloFrom(String name, String shop) {
    return 'Hello $name, this is $shop.';
  }

  @override
  String askLate(int count, String amount, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instalments, $amount, are late since $day.',
      one: '1 instalment, $amount, is late since $day.',
      zero: 'A late charge, $amount, is late since $day.',
    );
    return '$_temp0';
  }

  @override
  String askLateFor(int count, String item, String amount, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instalments for $item, $amount, are late since $day.',
      one: '1 instalment for $item, $amount, is late since $day.',
      zero: 'A late charge for $item, $amount, is late since $day.',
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
  String get askSubject => 'Instalment reminder';

  @override
  String get barAdd => 'Write a new plan (Ctrl+N)';

  @override
  String get barPaidToday => 'Paid today';

  @override
  String get barPay => 'Record money paid (Ctrl+I)';

  @override
  String get barReceive => 'Record money received (Ctrl+I)';

  @override
  String get buyer => 'Buyer';

  @override
  String byInstalments(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'By $count instalments',
      one: 'By 1 instalment',
    );
    return '$_temp0';
  }

  @override
  String get cashBookNone => 'Add an Expense Tracker or a Shop to keep this money in a cash book too.';

  @override
  String cashNote(String kind, String name) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'advance': 'Advance: $name',
        'back': 'Given back: $name',
        'other': 'Instalment: $name',
      },
    );
    return '$_temp0';
  }

  @override
  String get cashPrice => 'Cash price';

  @override
  String get cashPriceHelp => 'What it costs when paid at once';

  @override
  String cashPriceMore(String amount) {
    return '$amount more than the cash price';
  }

  @override
  String get cashPriceOptional => 'Cash price (optional)';

  @override
  String cashPriceProfit(String amount) {
    return 'Profit of this plan: $amount';
  }

  @override
  String get changeEdited => 'Plan changed';

  @override
  String get changeMoved => 'Days moved';

  @override
  String get changeResumed => 'Started again';

  @override
  String get changeStopped => 'Stopped';

  @override
  String changeTerms(String now, String before) {
    return 'Now $now. Before: $before.';
  }

  @override
  String get chargeAdd => 'Add a late charge';

  @override
  String get chargeAdded => 'The late charge is added to what is left.';

  @override
  String get chargeMissing => 'Enter the late charge';

  @override
  String get chargeText => 'You decide the amount: Cash Flow never adds a charge by itself. It is added to what is left, due on the day you choose.';

  @override
  String get chargeZero => 'Write how much the late charge is.';

  @override
  String get chooseText => 'Choose a plan to see it here.';

  @override
  String get chooseTitle => 'No plan chosen';

  @override
  String get columnDay => 'Day';

  @override
  String get columnNumber => 'No.';

  @override
  String daysCount(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get deleteHasPayments => 'Payments have been written on this plan. Take them back first, or stop the plan.';

  @override
  String get deletePlan => 'Delete the plan';

  @override
  String deleteText(String item, String name) {
    return '$item with $name. Only for one written by mistake.';
  }

  @override
  String get deleteTitle => 'Delete this plan?';

  @override
  String get detailsFirst => 'The agreement names both of you. Write yours once: the same details go on every paper.';

  @override
  String get detailsFooter => 'Last line of every paper (optional)';

  @override
  String get detailsFooterHint => 'Thank you for paying on time';

  @override
  String get detailsIdCard => 'Printed only on the agreement.';

  @override
  String get detailsName => 'My name or shop';

  @override
  String get detailsNameMissing => 'Enter your name or your shop';

  @override
  String get detailsSaveFirst => 'Save and make the agreement';

  @override
  String get detailsTitle => 'My details for papers';

  @override
  String get discount => 'Discount';

  @override
  String get discountOptional => 'Discount (optional)';

  @override
  String get dueDay => 'Due day';

  @override
  String get editPlan => 'Edit the plan';

  @override
  String get emptyText => 'Write what you sold or bought and how it is paid. Cash Flow works out every due day, shows who is due and who is late, and makes the agreement and the receipts.';

  @override
  String get emptyTitle => 'Goods or money on instalments';

  @override
  String get everyFortnight => 'Every two weeks';

  @override
  String get everyMonth => 'Every month';

  @override
  String get everyWeek => 'Every week';

  @override
  String filterLate(int count) {
    return 'Late $count';
  }

  @override
  String get finish => 'Finish early';

  @override
  String get finished => 'Finished';

  @override
  String get finishNothing => 'Nothing is left to pay on this plan.';

  @override
  String get finishText => 'All that is left is paid now, and the plan is finished. Write a discount if you agreed one.';

  @override
  String get finishTooMuch => 'The discount is more than what is left.';

  @override
  String fixedText(String amount) {
    return 'Payments have been written, so the price of $amount and its days stay as agreed. To change the days, use Move the days on the plan.';
  }

  @override
  String get givenBack => 'Given back';

  @override
  String get gridCharge => 'Charge';

  @override
  String get guarantor => 'Guarantor';

  @override
  String guarantorLate(int count, String name, String amount, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name, whose guarantor you are, is late with $count instalments: $amount since $day.',
      one: '$name, whose guarantor you are, is late with 1 instalment: $amount since $day.',
      zero: '$name, whose guarantor you are, is late with a late charge: $amount since $day.',
    );
    return '$_temp0';
  }

  @override
  String guarantorLateFor(int count, String name, String item, String amount, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name, whose guarantor you are, is late with $count instalments for $item: $amount since $day.',
      one: '$name, whose guarantor you are, is late with 1 instalment for $item: $amount since $day.',
      zero: '$name, whose guarantor you are, is late with a late charge for $item: $amount since $day.',
    );
    return '$_temp0';
  }

  @override
  String guarantorNumbered(String number) {
    return 'Guarantor $number';
  }

  @override
  String get guarantorRemove => 'Remove this guarantor';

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
  String get headLater => 'Later';

  @override
  String get homeNone => 'No plans here.';

  @override
  String get homeSaved => 'The plan is saved.';

  @override
  String get homeStillToCome => 'Still to come';

  @override
  String get idCard => 'Identity card';

  @override
  String get instalment => 'Instalment';

  @override
  String instalmentNumbered(String number) {
    return 'Instalment $number';
  }

  @override
  String get instalmentPrice => 'Instalment price';

  @override
  String get instalmentPriceHelp => 'The whole price by instalments, with the advance';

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
  String instalmentsFromDay(int count, String day) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instalments from $day',
      one: '1 instalment from $day',
    );
    return '$_temp0';
  }

  @override
  String instalmentsListed(String numbers) {
    return 'Instalments $numbers';
  }

  @override
  String instalmentsRange(String first, String last) {
    return 'Instalments $first to $last';
  }

  @override
  String instalmentsSpan(int count, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instalments, $from to $to',
      one: '1 instalment, $from to $to',
    );
    return '$_temp0';
  }

  @override
  String get kindBack => 'Money given back';

  @override
  String get kindPayment => 'Payment';

  @override
  String get kindReceipt => 'Receipt';

  @override
  String get lateCharge => 'Late charge';

  @override
  String get lateChargeInside => 'late charge';

  @override
  String get lateChargeOne => 'a late charge';

  @override
  String get lateCharges => 'Late charges';

  @override
  String get left => 'Left';

  @override
  String get leftAfter => 'Left after this';

  @override
  String get leftForInstalments => 'Left for the instalments';

  @override
  String get leftInAll => 'Left in all';

  @override
  String get leftInInstalments => 'Left in instalments';

  @override
  String get leftInside => 'left';

  @override
  String get leftToPay => 'Left to pay';

  @override
  String get methodTitle => 'Paid by';

  @override
  String get missingPlan => 'This plan is no longer here.';

  @override
  String get more => 'More';

  @override
  String moveBefore(int count, String from, String to) {
    return 'Before: $count, from $from to $to.';
  }

  @override
  String get moveDays => 'Move the days';

  @override
  String movedInside(String side) {
    String _temp0 = intl.Intl.selectLogic(
      side,
      {
        'collect': 'received',
        'other': 'paid',
      },
    );
    return '$_temp0';
  }

  @override
  String movedOf(String side, String moved, String total) {
    String _temp0 = intl.Intl.selectLogic(
      side,
      {
        'collect': 'Received $moved of $total',
        'other': 'Paid $moved of $total',
      },
    );
    return '$_temp0';
  }

  @override
  String get moveDone => 'The days are moved. What was agreed before is in the history.';

  @override
  String get moveNow => 'Now';

  @override
  String moveSaved(int count, String amount, String from, String to) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$amount left, now in $count instalments from $from to $to.',
      one: '$amount left, now in 1 instalment from $from to $to.',
    );
    return '$_temp0';
  }

  @override
  String get moveText => 'Payments stay as they were, and the days agreed before stay in the history of the plan.';

  @override
  String get namesMissing => 'Everyone in a plan needs a name.';

  @override
  String get newPlan => 'New plan';

  @override
  String get newPlanAnother => 'Another plan';

  @override
  String nextAmount(String amount, String day) {
    return 'Next $amount on $day';
  }

  @override
  String get nextDays => 'Next 7 days';

  @override
  String get nextDue => 'Next due';

  @override
  String get nobodyHere => 'This person is on no plan any more.';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get noteTitle => 'Note';

  @override
  String get notHere => 'Not here';

  @override
  String get nothing => 'Nothing';

  @override
  String get nothingAllPaid => 'Nothing, all paid';

  @override
  String get nothingAllPaidInside => 'nothing, all paid';

  @override
  String onlyGiveBack(String side, String amount) {
    String _temp0 = intl.Intl.selectLogic(
      side,
      {
        'collect': 'Only $amount was received, so no more than that can be given back.',
        'other': 'Only $amount was paid, so no more than that can be given back.',
      },
    );
    return '$_temp0';
  }

  @override
  String onlyMoved(String side, String amount) {
    String _temp0 = intl.Intl.selectLogic(
      side,
      {
        'collect': 'Only $amount was received',
        'other': 'Only $amount was paid',
      },
    );
    return '$_temp0';
  }

  @override
  String get openTheirPage => 'Open their page';

  @override
  String overText(String amount) {
    return '$amount more than the plan was written, probably on two devices. Check the payments, and take one back if it is there twice.';
  }

  @override
  String pageOf(String what, int page, int pages) {
    return '$what, page $page of $pages';
  }

  @override
  String paneLate(String what, String day) {
    return 'Late: $what, since $day';
  }

  @override
  String get paneMore => 'More for this plan';

  @override
  String paneNext(String amount, String day, String when) {
    return '$amount on $day. $when';
  }

  @override
  String partInside(String number) {
    return 'part of instalment $number';
  }

  @override
  String partStart(String number) {
    return 'Part of instalment $number';
  }

  @override
  String partyExists(String name) {
    return 'There is already a $name.';
  }

  @override
  String partyExistsPhone(String name, String phone) {
    return 'There is already a $name, $phone.';
  }

  @override
  String get partyIdCard => 'Printed only on the agreement you both sign.';

  @override
  String get partyIsThem => 'It is them';

  @override
  String get partyMore => 'Identity card, address, email';

  @override
  String partyNotThem(String name) {
    return 'This is no longer $name, so their details are cleared.';
  }

  @override
  String get partyStillThem => 'Still them';

  @override
  String get payAmountPaid => 'Amount paid';

  @override
  String get payAmountReceived => 'Amount received';

  @override
  String payDueNow(String amount) {
    return '$amount is due now';
  }

  @override
  String get payEnough => 'That is more than what is left of this plan.';

  @override
  String get payEverything => 'Everything';

  @override
  String get payKeep => 'I keep';

  @override
  String payLeftInAll(String amount) {
    return '$amount left in all';
  }

  @override
  String get payments => 'Payments';

  @override
  String get paymentsMade => 'Payments made';

  @override
  String get paymentsReceived => 'Payments received';

  @override
  String get payMissingPaid => 'Enter the amount paid';

  @override
  String get payMissingReceived => 'Enter the amount received';

  @override
  String payMore(int count) {
    return '$count more';
  }

  @override
  String get payNextInstalment => 'Next instalment';

  @override
  String get payNoLongerOwed => 'No longer owed';

  @override
  String get payNone => 'No plan has anything left to pay.';

  @override
  String get payNoteHint => 'A reference';

  @override
  String get payNotFound => 'No running plan is found.';

  @override
  String get payOldest => 'The oldest first';

  @override
  String get payOn => 'Paid on';

  @override
  String get payOne => 'Pay an instalment';

  @override
  String get payOneInstalment => 'One instalment';

  @override
  String get payPaidUntilNow => 'I have paid';

  @override
  String payPart(String instalment, String day) {
    return '$instalment, $day (part)';
  }

  @override
  String get payReceive => 'Receive payment';

  @override
  String get payReceivedOn => 'Received on';

  @override
  String get pays => 'Pays';

  @override
  String payTooMuch(String amount) {
    return 'More than is left: at most $amount';
  }

  @override
  String get payToPay => 'To pay now';

  @override
  String get payToReceive => 'To receive now';

  @override
  String payUntilNow(String side, String amount) {
    String _temp0 = intl.Intl.selectLogic(
      side,
      {
        'collect': '$amount was received until now',
        'other': '$amount was paid until now',
      },
    );
    return '$_temp0';
  }

  @override
  String get payWhatIsDue => 'All that is due';

  @override
  String get payZero => 'Write how much it was.';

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
  String get personStandsFor => 'Guarantor of';

  @override
  String get personTheirs => 'Their plans';

  @override
  String get personToPay => 'left to pay';

  @override
  String get personToReceive => 'left to receive';

  @override
  String get plan => 'Plan';

  @override
  String get planFor => 'What it is for';

  @override
  String get planItem => 'Thing (optional)';

  @override
  String get planItemHint => 'A phone, a motorbike, a plot';

  @override
  String get planNamesNeeded => 'A name is needed.';

  @override
  String get planNote => 'Terms or a note (optional)';

  @override
  String get planNoteHelp => 'Printed on the agreement';

  @override
  String get planRed => 'Look at what is marked in red.';

  @override
  String get plans => 'Plans';

  @override
  String get planSave => 'Save the plan';

  @override
  String get planSerial => 'Serial number (optional)';

  @override
  String get planSerialHint => 'An IMEI, an engine or a chassis number';

  @override
  String get planTitle => 'Instalment plan';

  @override
  String get planWhole => 'The plan';

  @override
  String get price => 'Price';

  @override
  String get priceAdvanceOptional => 'Advance paid now (optional)';

  @override
  String get priceAdvancePaid => 'The advance paid';

  @override
  String get priceAdvanceReceived => 'The advance received';

  @override
  String get priceMissing => 'Enter the instalment price';

  @override
  String get priceMoreThanCash => 'More than the cash price';

  @override
  String get priceNothingLeft => 'Nothing is left to pay by instalments';

  @override
  String get priceProfit => 'Profit of this plan';

  @override
  String get priceStays => 'Payments have been written on this plan, so its price stays. To change the days, use Move the days.';

  @override
  String get priceWholeAdvance => 'The advance is the whole price, so nothing is left to pay by instalments.';

  @override
  String get priceZero => 'Write the instalment price.';

  @override
  String get receiptAdvanceFixed => 'The advance is part of the plan. Change it with Edit.';

  @override
  String receiptCharge(String name) {
    return 'Late charge, $name';
  }

  @override
  String receiptDiscount(String amount) {
    return 'discount $amount';
  }

  @override
  String get receiptGone => 'This payment no longer counts.';

  @override
  String get receiptGoneTitle => 'Taken back';

  @override
  String receiptLine(String way, String book) {
    String _temp0 = intl.Intl.selectLogic(
      way,
      {
        'cashIn': 'Also a Cash In line in $book.',
        'other': 'Also a Cash Out line in $book.',
      },
    );
    return '$_temp0';
  }

  @override
  String receiptLineGone(String way, String book) {
    String _temp0 = intl.Intl.selectLogic(
      way,
      {
        'cashIn': 'Its Cash In line was deleted in $book.',
        'other': 'Its Cash Out line was deleted in $book.',
      },
    );
    return '$_temp0';
  }

  @override
  String get receiptSend => 'Receipt: send, print or save';

  @override
  String get received => 'Received';

  @override
  String get refusedAdvance => 'The advance is part of the plan. Change it with Edit the plan.';

  @override
  String get refusedStopped => 'This plan is stopped.';

  @override
  String get refusedStoppedFirst => 'This plan is stopped. Press Start again first.';

  @override
  String remindBoth(String today, String late) {
    return '$today. $late';
  }

  @override
  String remindDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days before',
      one: 'The day before',
    );
    return '$_temp0';
  }

  @override
  String get remindDueToday => 'Remind due today';

  @override
  String get remindLate => 'Remind late';

  @override
  String remindLateCharges(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count late charges late, $amount',
      one: '1 late charge late, $amount',
    );
    return '$_temp0';
  }

  @override
  String remindLateInstalments(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instalments late, $amount',
      one: '1 instalment late, $amount',
    );
    return '$_temp0';
  }

  @override
  String get remindMe => 'Remind me';

  @override
  String remindPay(String when, String amount, String name) {
    return '$when: $amount to $name';
  }

  @override
  String remindPayFor(String when, String amount, String name, String item) {
    return '$when: $amount to $name for $item';
  }

  @override
  String remindTodayCharges(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count late charges due today, $amount',
      one: '1 late charge due today, $amount',
    );
    return '$_temp0';
  }

  @override
  String remindTodayInstalments(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count instalments due today, $amount',
      one: '1 instalment due today, $amount',
    );
    return '$_temp0';
  }

  @override
  String get reportComingNone => 'Nothing is still to come.';

  @override
  String get reportDueFromMe => 'Due from me';

  @override
  String get reportDueToMe => 'Due to me';

  @override
  String reportFrom(String day) {
    return 'From $day';
  }

  @override
  String get reportFromMe => 'From me';

  @override
  String get reportKnownProfit => 'Known profit';

  @override
  String get reportLateNone => 'Nobody is late.';

  @override
  String get reportLateNoneMine => 'You are not late with anything.';

  @override
  String get reportLateNotHere => 'Late, not in here';

  @override
  String reportNothingIn(String period) {
    return 'Nothing in $period.';
  }

  @override
  String get reportPlansNone => 'No plans yet.';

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
  String get resume => 'Start again';

  @override
  String resumeBack(String amount) {
    return 'The $amount given back is taken off, with its cash book line.';
  }

  @override
  String resumeText(String amount) {
    return '$amount is owed again on the days agreed.';
  }

  @override
  String get resumeTitle => 'Start this plan again?';

  @override
  String get running => 'Running';

  @override
  String get scheduleAmountMissing => 'Enter an amount';

  @override
  String get scheduleCount => 'How many';

  @override
  String get scheduleCountMissing => 'How many?';

  @override
  String get scheduleEach => 'or each one';

  @override
  String get scheduleEmpty => 'Write how many instalments, or how much each one is.';

  @override
  String get scheduleFirst => 'First due day';

  @override
  String get scheduleFix => 'Fix the last one';

  @override
  String get scheduleHelp => 'Press a line to change its day or amount.';

  @override
  String scheduleImpossible(int count) {
    return 'This amount cannot be split like that. At most $count instalments.';
  }

  @override
  String get scheduleInstalments => 'instalments';

  @override
  String get scheduleMonths => 'months';

  @override
  String get scheduleNoAmount => 'Every instalment needs an amount.';

  @override
  String scheduleShort(String amount) {
    return 'The instalments are $amount short.';
  }

  @override
  String scheduleShowMore(int count) {
    return 'Show $count more';
  }

  @override
  String scheduleTooMuch(String amount) {
    return 'The instalments are $amount too much.';
  }

  @override
  String get scheduleWeeks => 'weeks';

  @override
  String get scheduleWrongLeft => 'The instalments do not add up to what is left.';

  @override
  String get scheduleWrongPrice => 'The instalments do not add up to the price.';

  @override
  String get searchHint => 'Name, phone, thing or serial number';

  @override
  String get seller => 'Seller';

  @override
  String get serialNumber => 'Serial number';

  @override
  String get sideCollect => 'I collect';

  @override
  String get sideCollectText => 'I sold something and receive the instalments.';

  @override
  String get sidePay => 'I pay';

  @override
  String get sidePayText => 'I bought something and pay the instalments.';

  @override
  String get sideWhoCollect => 'Who pays me';

  @override
  String get sideWhoPay => 'Who I pay';

  @override
  String get signText => 'The buyer pays each instalment on or before its due day.';

  @override
  String get state => 'State';

  @override
  String get statement => 'Statement';

  @override
  String get stop => 'Stop the plan';

  @override
  String get stopBack => 'Money given back (optional)';

  @override
  String stopBackSaved(String amount) {
    return '$amount given back';
  }

  @override
  String get stopDone => 'The plan is stopped.';

  @override
  String get stopDueOn => 'Due on';

  @override
  String get stopNoteHint => 'The phone was brought back';

  @override
  String get stopOn => 'Stopped on';

  @override
  String get stopped => 'Stopped';

  @override
  String stoppedOn(String day) {
    return 'Stopped on $day';
  }

  @override
  String get stopText => 'For goods brought back, or a plan both of you ended. The rest is no longer owed, and nothing more is reminded. You can start it again.';

  @override
  String get takeBack => 'Take back';

  @override
  String takeBackLine(String book) {
    return 'Its line in $book goes too.';
  }

  @override
  String takeBackText(String amount, String day) {
    return '$amount on $day no longer counts, and it is left to pay again.';
  }

  @override
  String get takeBackThis => 'Take back this payment';

  @override
  String get takeBackTitle => 'Take back this payment?';

  @override
  String get takeOff => 'Take off';

  @override
  String takeOffText(String amount) {
    return '$amount is no longer owed.';
  }

  @override
  String get takeOffThis => 'Take off this late charge';

  @override
  String get takeOffTitle => 'Take off this late charge?';

  @override
  String tellGuarantors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tell the guarantors',
      one: 'Tell the guarantor',
    );
    return '$_temp0';
  }

  @override
  String termsAdvance(String amount) {
    return 'advance $amount';
  }

  @override
  String termsPrice(String amount) {
    return 'price $amount';
  }

  @override
  String get theAdvance => 'The advance';

  @override
  String get theCharge => 'Added to what is left';

  @override
  String get theStop => 'The plan was stopped';

  @override
  String get thisWeek => 'This week';

  @override
  String tileLate(int count) {
    return '$count late';
  }

  @override
  String get whatTitle => 'What';

  @override
  String whoPaid(String name) {
    return 'Paid to $name';
  }

  @override
  String whoReceived(String name) {
    return 'Received from $name';
  }

  @override
  String get whyOptional => 'Why (optional)';

  @override
  String withAdvance(String amount) {
    return 'with an advance of $amount';
  }
}
