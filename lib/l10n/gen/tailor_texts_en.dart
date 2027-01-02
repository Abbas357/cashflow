// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'tailor_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class TailorTextsEn extends TailorTexts {
  TailorTextsEn([String locale = 'en']) : super(locale);

  @override
  String get advance => 'Advance';

  @override
  String get advanceNow => 'Advance paid now';

  @override
  String get amountReceived => 'Amount received';

  @override
  String get amountReceivedMissing => 'Enter the amount received';

  @override
  String get another => 'One more';

  @override
  String askDues(String from, String name, String amount, String shop, String orders) {
    String _temp0 = intl.Intl.selectLogic(
      from,
      {
        'shop': 'Hello $name, $amount is still to pay at $shop for $orders.',
        'other': 'Hello $name, $amount is still to pay for $orders.',
      },
    );
    return '$_temp0';
  }

  @override
  String askLate(String from, String name, String shop, String number, String date) {
    String _temp0 = intl.Intl.selectLogic(
      from,
      {
        'shop': 'Hello $name, your clothes at $shop (order $number) were promised for $date and need a little longer. Sorry for the delay; you will hear as soon as they are ready.',
        'other': 'Hello $name, your clothes (order $number) were promised for $date and need a little longer. Sorry for the delay; you will hear as soon as they are ready.',
      },
    );
    return '$_temp0';
  }

  @override
  String askOwed(String from, String name, String amount, String number, String shop) {
    String _temp0 = intl.Intl.selectLogic(
      from,
      {
        'shop': 'Hello $name, $amount is still to pay for order $number at $shop. Please pay it at your earliest.',
        'other': 'Hello $name, $amount is still to pay for order $number. Please pay it at your earliest.',
      },
    );
    return '$_temp0';
  }

  @override
  String askOwes(String amount) {
    return '$amount is still to pay.';
  }

  @override
  String askReady(String from, String name, String shop, String number) {
    String _temp0 = intl.Intl.selectLogic(
      from,
      {
        'shop': 'Hello $name, your clothes are ready at $shop (order $number).',
        'other': 'Hello $name, your clothes are ready (order $number).',
      },
    );
    return '$_temp0';
  }

  @override
  String get askThanks => 'Thank you.';

  @override
  String askTrialOn(String from, String name, String shop, String date, String number) {
    String _temp0 = intl.Intl.selectLogic(
      from,
      {
        'shop': 'Hello $name, the trial of your clothes at $shop is on $date (order $number).',
        'other': 'Hello $name, the trial of your clothes is on $date (order $number).',
      },
    );
    return '$_temp0';
  }

  @override
  String askTrialToday(String from, String name, String shop, String number) {
    String _temp0 = intl.Intl.selectLogic(
      from,
      {
        'shop': 'Hello $name, the trial of your clothes at $shop is today (order $number).',
        'other': 'Hello $name, the trial of your clothes is today (order $number).',
      },
    );
    return '$_temp0';
  }

  @override
  String askTrialTomorrow(String from, String name, String shop, String number) {
    String _temp0 = intl.Intl.selectLogic(
      from,
      {
        'shop': 'Hello $name, the trial of your clothes at $shop is tomorrow (order $number).',
        'other': 'Hello $name, the trial of your clothes is tomorrow (order $number).',
      },
    );
    return '$_temp0';
  }

  @override
  String askWillBeReady(String from, String name, String shop, String date, String number) {
    String _temp0 = intl.Intl.selectLogic(
      from,
      {
        'shop': 'Hello $name, your clothes at $shop will be ready on $date (order $number).',
        'other': 'Hello $name, your clothes will be ready on $date (order $number).',
      },
    );
    return '$_temp0';
  }

  @override
  String get balance => 'Balance';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get cashBookNone => 'Add an Expense Tracker or a Shop to keep this money in a cash book too.';

  @override
  String get clash => 'Number used twice';

  @override
  String get clashInside => 'number used twice';

  @override
  String get cloth => 'Cloth';

  @override
  String get clothAmount => 'How much';

  @override
  String get clothAmountHint => '4.5 metres';

  @override
  String get clothColour => 'Colour';

  @override
  String get clothCustomer => 'Customer\'s cloth';

  @override
  String get clothPhoto => 'Photo of the cloth';

  @override
  String get clothPhotoWeb => 'A photo of the cloth can be added from the Android app.';

  @override
  String get clothShop => 'Shop\'s cloth';

  @override
  String get customer => 'Customer';

  @override
  String customerAdd(String name) {
    return 'Add $name';
  }

  @override
  String get customerAddHelp => 'A name is enough';

  @override
  String get customerAddNew => 'As a new customer';

  @override
  String get customerAnother => 'another customer';

  @override
  String get customerCardHelp => 'Kept for you only: it is on no receipt or slip.';

  @override
  String customerClash(String number) {
    return 'Customer number $number was also given on another device. This one was made later.';
  }

  @override
  String get customerDelete => 'Delete customer';

  @override
  String get customerDeleteText => 'Their measurements go too.';

  @override
  String get customerEdit => 'Edit customer';

  @override
  String customerExists(String who) {
    return 'There is already a $who.';
  }

  @override
  String get customerFigure => 'The figure in the pictures';

  @override
  String get customerGone => 'This customer is no longer here.';

  @override
  String get customerNew => 'New customer';

  @override
  String get customerNumber => 'Customer number';

  @override
  String customerNumbered(String number) {
    return 'Customer $number';
  }

  @override
  String customerNumberedInside(String number) {
    return 'customer $number';
  }

  @override
  String get customerNumberHelp => 'Write it on the cloth and in your book.';

  @override
  String customerNumberInside(String number) {
    return 'number $number';
  }

  @override
  String customerNumberNext(String number) {
    return 'Make it $number';
  }

  @override
  String customerNumberNow(String number) {
    return 'Now customer $number. Write it on the cloth too.';
  }

  @override
  String get customerOnlyName => 'Only the name is needed.';

  @override
  String get customerOpen => 'Open the customer';

  @override
  String customerOrders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders',
      one: '1 order',
    );
    return '$_temp0';
  }

  @override
  String customerOwes(String amount) {
    return 'owes $amount';
  }

  @override
  String get customers => 'Customers';

  @override
  String get customerSame => 'It is them';

  @override
  String get customerSave => 'Save customer';

  @override
  String get customersEmpty => 'No customers yet.';

  @override
  String get customersNotFound => 'Nobody by that name, phone or number.';

  @override
  String customerToMake(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders to make',
      one: '1 order to make',
    );
    return '$_temp0';
  }

  @override
  String get customerToPay => 'to pay';

  @override
  String get dayFree => 'free';

  @override
  String get dayOther => 'Other day';

  @override
  String deleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deliver => 'Deliver';

  @override
  String get delivered => 'Delivered';

  @override
  String deliveredOn(String date) {
    return 'Delivered $date';
  }

  @override
  String deliveredOwing(String amount) {
    return 'Delivered. $amount is still to pay.';
  }

  @override
  String get deliverPaid => 'Everything is paid.';

  @override
  String deliverReceive(String amount) {
    return 'Deliver and receive $amount';
  }

  @override
  String deliverStillAt(String stage) {
    String _temp0 = intl.Intl.selectLogic(
      stage,
      {
        'taken': 'Still marked Taken',
        'cutting': 'Still marked Cutting',
        'stitching': 'Still marked Stitching',
        'ready': 'Still marked Ready',
        'other': 'Still marked Delivered',
      },
    );
    return '$_temp0';
  }

  @override
  String deliverTo(String name) {
    return 'Deliver to $name';
  }

  @override
  String get deliverToPay => 'Still to pay';

  @override
  String get delivery => 'Delivery';

  @override
  String get deliveryDay => 'Delivery day';

  @override
  String get discount => 'Discount';

  @override
  String get discountOptional => 'Discount (optional)';

  @override
  String get dragHandle => 'Drag to another place';

  @override
  String dueDeliver(String when, String number, String name, String pieces) {
    return '$when: order $number, $name, $pieces';
  }

  @override
  String dueDeliverReady(String when, String number, String name, String pieces) {
    return '$when: order $number, $name, $pieces, ready';
  }

  @override
  String dueInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deliver in $count days',
    );
    return '$_temp0';
  }

  @override
  String get dueToday => 'Deliver today';

  @override
  String get dueTomorrow => 'Deliver tomorrow';

  @override
  String dueTrialIn(int days, String number, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Trial in $days days: order $number, $name',
    );
    return '$_temp0';
  }

  @override
  String dueTrialToday(String number, String name) {
    return 'Trial today: order $number, $name';
  }

  @override
  String dueTrialTomorrow(String number, String name) {
    return 'Trial tomorrow: order $number, $name';
  }

  @override
  String get fewer => 'One fewer';

  @override
  String get field => 'Measurement';

  @override
  String get fieldAdd => 'Add a measurement';

  @override
  String get fieldChange => 'Change the measurement';

  @override
  String fieldPicture(String picture) {
    return 'Picture: $picture';
  }

  @override
  String get fieldPictureNone => 'Picture: none';

  @override
  String get fieldsAdd => 'Add measurements';

  @override
  String get fieldsText => 'In the order they are taken. One that is switched off keeps what was written before.';

  @override
  String get figure => 'A figure';

  @override
  String figureBack(String picture) {
    return '$picture, seen from the back';
  }

  @override
  String get figureChild => 'Child';

  @override
  String get figureDeliver => 'to deliver today';

  @override
  String figureFront(String picture) {
    return '$picture, seen from the front';
  }

  @override
  String get figureLate => 'late';

  @override
  String get figureMan => 'Man';

  @override
  String get figureReady => 'ready, not collected';

  @override
  String get figureSideBack => 'Back';

  @override
  String get figureSideFront => 'Front';

  @override
  String figureTrials(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'trials today',
      one: 'trial today',
    );
    return '$_temp0';
  }

  @override
  String get figureWoman => 'Woman';

  @override
  String get filterAll => 'All';

  @override
  String get filterWeek => 'This week';

  @override
  String get garment => 'Garment';

  @override
  String get garmentAdd => 'Add a garment';

  @override
  String get garmentChange => 'Change the garment';

  @override
  String get garmentGone => 'This garment is no longer here.';

  @override
  String garmentMeasurements(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count measurements',
    );
    return '$_temp0';
  }

  @override
  String get garmentNoPrice => 'No price yet';

  @override
  String get garmentPrice => 'Usual price (optional)';

  @override
  String get garmentsText => 'Open a garment to change its price, its measurements and its styles. Switch off what you do not make.';

  @override
  String get garmentsTitle => 'Garments and measurements';

  @override
  String garmentUsual(String amount) {
    return 'Usual price $amount';
  }

  @override
  String get guideMeasure => 'Measurements alone start here. A picture shows where the tape goes for each one.';

  @override
  String get guideOrder => 'When a customer brings cloth, press here: who it is for, what to make and the delivery day.';

  @override
  String get guidePrice => 'Tick what you make, and type your usual price for one. The rest can wait.';

  @override
  String get guideSave => 'Press to start.';

  @override
  String get guideSetup => 'Press here to set up your shop.';

  @override
  String get guideShop => 'Type the name of your shop. It is printed on every receipt.';

  @override
  String get guideToday => 'What is due today, what is late, and what is ready and waiting. Press one to see its orders.';

  @override
  String get homeEmpty => 'Run your tailoring shop';

  @override
  String get homeEmptyText => 'Keep every customer\'s measurements, taken with a picture that shows where the tape goes. Take orders with a delivery day, and see what is due, what is ready and who still owes.';

  @override
  String homeLate(int count) {
    return 'Late $count';
  }

  @override
  String get homeNoneHere => 'No orders here.';

  @override
  String get homeNoOrder => 'No order chosen';

  @override
  String get homeNoOrders => 'No orders yet. Press New order when a customer brings cloth.';

  @override
  String get homeNoOrderText => 'Choose an order or a customer to see it here.';

  @override
  String get homeNothingOwed => 'Nothing is owed to you.';

  @override
  String get homeOnDelivered => 'On delivered';

  @override
  String get homeOrderHelp => 'Take an order (Ctrl+N)';

  @override
  String get homeReceiveHelp => 'Record money received (Ctrl+I)';

  @override
  String homeToCollect(String amount) {
    return '$amount still to collect';
  }

  @override
  String get howAbayaHem => 'Straight across the bottom of the abaya or frock, from one side to the other.';

  @override
  String get howAbayaLength => 'From the top of the shoulder beside the neck, down the front to the ankle, standing straight.';

  @override
  String get howAcrossBack => 'Across the shoulder blades, from one arm crease to the other, arms hanging loose.';

  @override
  String get howArmhole => 'Around the shoulder joint, over the top and under the arm, two fingers loose.';

  @override
  String get howBottom => 'Around the bottom of the leg opening, at the ankle.';

  @override
  String get howChest => 'Around the fullest part of the chest, under the arms, one finger loose.';

  @override
  String get howCoatLength => 'From the bone at the base of the neck, straight down the middle of the back to where the coat will end.';

  @override
  String get howCuff => 'Around the wrist, with room for the hand to pass if there is no button.';

  @override
  String get howHem => 'Straight across the bottom of the kameez, from one side seam to the other.';

  @override
  String get howHip => 'Around the fullest part of the hips, feet together, one finger loose.';

  @override
  String get howInsideLeg => 'From the top of the inside of the leg, straight down to the ankle.';

  @override
  String get howKameezLength => 'From the top of the shoulder beside the neck, straight down the front to where the hem will end.';

  @override
  String get howKnee => 'Around the knee, standing straight.';

  @override
  String get howLegLength => 'From where the waistband sits, down the outside of the leg to the ankle.';

  @override
  String get howNeck => 'Around the neck where the collar sits, with one finger inside the tape.';

  @override
  String get howNeckBack => 'From the bone at the base of the neck, down the back to the lowest point of the neckline.';

  @override
  String get howNeckFront => 'From the top of the shoulder beside the neck, down the front to the lowest point of the neckline.';

  @override
  String get howRise => 'From the middle of the waistband at the front, down to the seam between the legs.';

  @override
  String get howShalwarWidth => 'Straight across the shalwar at its widest, from one side to the other.';

  @override
  String get howShirtLength => 'From the top of the shoulder beside the neck, down the front to the bottom of the shirt.';

  @override
  String get howShoulder => 'Across the back, from the bone at the end of one shoulder to the other.';

  @override
  String get howSleeve => 'From the bone at the end of the shoulder, along the outside of the arm to the wrist.';

  @override
  String get howThigh => 'Around the fullest part of the thigh, one finger loose.';

  @override
  String get howTrouserWaist => 'Around the body where the trousers or shalwar will be worn, one finger loose.';

  @override
  String get howWaist => 'Around the narrowest part of the body, one finger loose. Do not hold the breath in.';

  @override
  String get howWaistcoatLength => 'From the top of the shoulder beside the neck, down the front to just below the waist.';

  @override
  String lateBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Late by $count days',
      one: 'Late by 1 day',
    );
    return '$_temp0';
  }

  @override
  String get leave => 'Leave';

  @override
  String get leaveText => 'The new measurements are not kept.';

  @override
  String get leaveTitle => 'Leave without saving?';

  @override
  String get measureCard => 'Measurement card';

  @override
  String measureChangedSince(String date) {
    return 'Changed since $date';
  }

  @override
  String get measureClear => 'Leave it empty';

  @override
  String measuredInside(String date) {
    return 'measured $date';
  }

  @override
  String measuredOn(String date) {
    return 'Measured $date';
  }

  @override
  String measuredOnOf(String date, String name) {
    return 'Measured $date, $name';
  }

  @override
  String get measureEmpty => 'Empty is allowed';

  @override
  String measureFar(String date) {
    return 'That is far from the last time, $date.';
  }

  @override
  String get measureFor => 'Measure for';

  @override
  String get measureGone => 'This customer or garment is no longer here.';

  @override
  String get measureIn => 'Measure in';

  @override
  String get measureInHelp => 'Changing the unit changes no measurement already written: each is shown in both.';

  @override
  String measureIsNew(String field, String now) {
    return '$field $now, new';
  }

  @override
  String get measureKeep => 'Yes, keep it';

  @override
  String measureLast(String value) {
    return 'Last time $value';
  }

  @override
  String measureLeftEmpty(String field, String was) {
    return '$field left empty, was $was';
  }

  @override
  String get measurements => 'Measurements';

  @override
  String get measureNew => 'Take new';

  @override
  String measureNext(String field) {
    return 'Next: $field';
  }

  @override
  String get measureNextStyle => 'Next: style and note';

  @override
  String measureNoFields(String garment) {
    return '$garment has no measurements yet. Add them first.';
  }

  @override
  String get measureNone => 'Not measured yet.';

  @override
  String get measureNoteHint => 'Left shoulder a little lower';

  @override
  String get measureNothing => 'Nothing to measure';

  @override
  String get measureNotYet => 'Not measured yet';

  @override
  String get measureNow => 'Take now';

  @override
  String get measureOldStay => 'The old measurements stay as they were.';

  @override
  String get measureSame => 'Same as last time';

  @override
  String measureSameSince(String date) {
    return 'Nothing changed since $date';
  }

  @override
  String get measureSave => 'Save measurements';

  @override
  String get measureSaved => 'Measurements saved';

  @override
  String get measureSure => 'Is this right?';

  @override
  String get measureTake => 'Take measurements';

  @override
  String get measureTakeNew => 'Take new measurements';

  @override
  String measureUnread(String field) {
    return '$field is not a measurement. Write it as 40.5 or 40½.';
  }

  @override
  String measureWas(String field, String now, String was) {
    return '$field $now, was $was';
  }

  @override
  String measureWasOnly(String value) {
    return 'Was $value';
  }

  @override
  String get measureWho => 'Who is measured?';

  @override
  String get measureYourWay => 'Measure it the way you always do.';

  @override
  String get money => 'Money';

  @override
  String get none => 'None';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String noteOrders(int count, String numbers, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Orders $numbers: $name',
      one: 'Order $numbers: $name',
    );
    return '$_temp0';
  }

  @override
  String noteOrdersWith(int count, String numbers, String name, String note) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Orders $numbers: $name, $note',
      one: 'Order $numbers: $name, $note',
    );
    return '$_temp0';
  }

  @override
  String get notHere => 'Not here';

  @override
  String get numberShort => 'No.';

  @override
  String get order => 'Order';

  @override
  String orderAdvanceOver(String amount) {
    return 'More than the order comes to: at most $amount';
  }

  @override
  String orderAndDay(String number, String date) {
    return 'Order $number, $date';
  }

  @override
  String get orderCancelButton => 'Cancel the order';

  @override
  String orderCancelledPaid(String amount) {
    return '$amount was received on this order, and it was cancelled on another device. If the money was given back, open the payment below and take it back.';
  }

  @override
  String get orderCancelText => 'It stays in the book marked as cancelled, and nothing is owed on it.';

  @override
  String orderCancelTitle(String number) {
    return 'Cancel order $number?';
  }

  @override
  String orderClash(String number) {
    return 'Order number $number was also given on another device. This one was made later.';
  }

  @override
  String get orderDetails => 'Style, cloth and note';

  @override
  String get orderDiscountOver => 'More than the garments come to';

  @override
  String orderEdit(String number) {
    return 'Edit order $number';
  }

  @override
  String get orderGarmentMissing => 'Choose at least one garment';

  @override
  String get orderGarmentNote => 'Note for this garment (optional)';

  @override
  String orderGarments(int count) {
    return 'Garments  $count';
  }

  @override
  String get orderGone => 'This order is no longer here.';

  @override
  String orderInside(String number) {
    return 'order $number';
  }

  @override
  String orderMeasurementsFor(String garment) {
    return 'Measurements for $garment';
  }

  @override
  String get orderNew => 'New order';

  @override
  String orderNewerSet(String date) {
    return 'Newer ones were taken $date. This order keeps the ones it was made with.';
  }

  @override
  String get orderNoteHelp => 'It is on the work slip.';

  @override
  String orderNumbered(String number) {
    return 'Order $number';
  }

  @override
  String get orderNumberNext => 'Next number';

  @override
  String orderNumberNow(String number) {
    return 'Now order $number. Give the customer the new receipt.';
  }

  @override
  String orderOverpaid(String amount) {
    return 'Paid $amount more than the order comes to. It was probably changed after a payment; check it, or take a payment back.';
  }

  @override
  String get orderPaidBefore => 'Paid before';

  @override
  String orderPaidOver(String amount) {
    return '$amount has been paid already';
  }

  @override
  String get orderSave => 'Save order';

  @override
  String orderSaved(String number) {
    return 'Order $number saved';
  }

  @override
  String get ordersNoneYet => 'No orders yet.';

  @override
  String orderToPay(String amount) {
    return '$amount to pay';
  }

  @override
  String get orderTrialLate => 'The trial is after the delivery day';

  @override
  String get orderWho => 'New order: who is it for?';

  @override
  String get orderWhoFor => 'Who is it for?';

  @override
  String get owedNobody => 'Nobody owes anything.';

  @override
  String get paid => 'Paid';

  @override
  String get paidBy => 'Paid by';

  @override
  String paperCardTitle(String name) {
    return 'Measurements, $name';
  }

  @override
  String get paperDeliveryOn => 'Delivery';

  @override
  String get paperNoSet => 'No measurements are written for this garment.';

  @override
  String get paperNothing => 'Nothing';

  @override
  String get paperNothingInside => 'nothing';

  @override
  String paperQuantity(int count, String price) {
    return '$count at $price';
  }

  @override
  String paperReceiptTitle(String number) {
    return 'Receipt, order $number';
  }

  @override
  String paperSetOf(String name) {
    return 'measurements of $name';
  }

  @override
  String get paperSetOfAnother => 'measurements of another customer';

  @override
  String paperSlipTitle(String number) {
    return 'Work slip, order $number';
  }

  @override
  String get paperSubtotal => 'Subtotal';

  @override
  String get partAbayaHemWidth => 'Abaya hem width';

  @override
  String get partAbayaLength => 'Abaya length';

  @override
  String get partAcrossTheBack => 'Across the back';

  @override
  String get partArmhole => 'Armhole';

  @override
  String get partBackNeckDepth => 'Back neck depth';

  @override
  String get partBottom => 'Bottom';

  @override
  String get partBust => 'Bust';

  @override
  String get partChest => 'Chest';

  @override
  String get partChestOrBust => 'Chest or bust';

  @override
  String get partCoatLength => 'Coat length';

  @override
  String get partCuff => 'Cuff';

  @override
  String get partFrontNeckDepth => 'Front neck depth';

  @override
  String get partHemWidth => 'Hem width';

  @override
  String get partHip => 'Hip';

  @override
  String get partInsideLeg => 'Inside leg';

  @override
  String get partKameezLength => 'Kameez length';

  @override
  String get partKnee => 'Knee';

  @override
  String get partLength => 'Length';

  @override
  String get partNeck => 'Neck';

  @override
  String get partRise => 'Rise';

  @override
  String get partShalwarWidth => 'Shalwar width';

  @override
  String get partShirtLength => 'Shirt length';

  @override
  String get partShoulder => 'Shoulder';

  @override
  String get partSleeve => 'Sleeve';

  @override
  String get partThigh => 'Thigh';

  @override
  String get partTrouserLength => 'Trouser length';

  @override
  String get partTrouserWaist => 'Trouser waist';

  @override
  String get partWaist => 'Waist';

  @override
  String get partWaistcoatLength => 'Waistcoat length';

  @override
  String get partWidth => 'Width';

  @override
  String get payAll => 'All of it';

  @override
  String get payLater => 'Pays later';

  @override
  String get payments => 'Payments';

  @override
  String payOver(String amount) {
    return 'More than is owed: at most $amount';
  }

  @override
  String get photoInside => 'photo';

  @override
  String get pictureNone => 'No picture';

  @override
  String get pieces => 'Pieces';

  @override
  String piecesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces',
      one: '1 piece',
    );
    return '$_temp0';
  }

  @override
  String get price => 'Price';

  @override
  String get priceOne => 'Price of one';

  @override
  String promised(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$date: $count pieces are already promised for that day.',
      one: '$date: 1 piece is already promised for that day.',
    );
    return '$_temp0';
  }

  @override
  String promisedNone(String date) {
    return '$date: nothing else is promised for that day.';
  }

  @override
  String promisedWith(int count, String date, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$date: $count pieces are already promised for that day, $total with this order.',
      one: '$date: 1 piece is already promised for that day, $total with this order.',
    );
    return '$_temp0';
  }

  @override
  String get ready => 'Ready';

  @override
  String get receipt => 'Receipt';

  @override
  String get receiptAllOrders => 'all their orders';

  @override
  String receiptLineGone(String book) {
    return 'Its Cash In line was deleted in $book.';
  }

  @override
  String receiptLineIn(String book) {
    return 'Also a Cash In line in $book.';
  }

  @override
  String receiptOrders(int count, String numbers) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Orders $numbers',
      one: 'Order $numbers',
    );
    return '$_temp0';
  }

  @override
  String receiptOrdersInside(String numbers) {
    return 'order $numbers';
  }

  @override
  String receiptPartOf(String amount) {
    return 'part of $amount';
  }

  @override
  String get receiptPayment => 'Payment receipt';

  @override
  String receiptReceived(String amount) {
    return 'Received: $amount';
  }

  @override
  String get receiptTake => 'Take back';

  @override
  String get receiptTakeBack => 'Take back this payment';

  @override
  String receiptTakeLine(String book) {
    return 'Its Cash In line in $book goes too.';
  }

  @override
  String get receiptTaken => 'Payment taken back';

  @override
  String get receiptTakenText => 'This payment no longer counts.';

  @override
  String receiptTakeText(String amount, String date, String name) {
    return '$amount on $date no longer counts, and $name owes it again.';
  }

  @override
  String get receiptTakeTitle => 'Take back this payment?';

  @override
  String get receive => 'Receive payment';

  @override
  String receiveAllOrders(String amount) {
    return 'All orders, oldest first  $amount';
  }

  @override
  String get received => 'Received';

  @override
  String get receivedNow => 'Received now';

  @override
  String get receivedOn => 'Received on';

  @override
  String get receiveFor => 'For';

  @override
  String get receiveFrom => 'From';

  @override
  String get receiveNoteHint => 'A reference';

  @override
  String get receiveOldest => 'Oldest order first';

  @override
  String receiveOrder(String number, String amount) {
    return 'Order $number  $amount';
  }

  @override
  String receiveOwesMany(int count, String amount, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Owes $amount for $count orders, since $date',
    );
    return '$_temp0';
  }

  @override
  String receiveOwesOne(String amount, String number, String date) {
    return 'Owes $amount for order $number, since $date';
  }

  @override
  String receiveOwesOrder(String number, String amount) {
    return 'Order $number still owes $amount';
  }

  @override
  String receivePart(String number, String date) {
    return 'Order $number, $date (part)';
  }

  @override
  String get receiveStill => 'Still owed after this';

  @override
  String get refuseAdvance => 'The advance is more than the order comes to.';

  @override
  String get refuseCancelDelivered => 'Some of this order has been delivered, so it cannot be cancelled.';

  @override
  String refuseCancelled(String number) {
    return 'Order $number is cancelled.';
  }

  @override
  String get refuseCancelPaid => 'Money has been received on this order. Take the payment back before cancelling it.';

  @override
  String get refuseCustomerName => 'A customer needs a name.';

  @override
  String get refuseCustomerOrders => 'This customer has orders, so they stay in the book.';

  @override
  String get refuseCustomerSets => 'An order for someone else was made to these measurements, so they stay in the book.';

  @override
  String refuseDelivered(String garment) {
    return '$garment has been delivered, so it stays on the order.';
  }

  @override
  String get refuseDeliveryEarly => 'The delivery day is before the day it was taken.';

  @override
  String get refuseDiscount => 'The discount is more than the garments come to.';

  @override
  String get refuseFieldName => 'A measurement needs a name.';

  @override
  String get refuseGarmentName => 'A garment needs a name.';

  @override
  String get refuseMoreThanOwed => 'That is more than the customer owes.';

  @override
  String get refuseNoAmount => 'Write how much was received.';

  @override
  String get refuseNoGarment => 'Choose at least one garment you make.';

  @override
  String get refuseNothingChosen => 'Choose what is delivered.';

  @override
  String get refuseNotMade => 'This order is no longer being made.';

  @override
  String get refuseNumberLow => 'A customer number starts from 1.';

  @override
  String refuseNumberOf(String number, String name) {
    return 'Number $number belongs to $name.';
  }

  @override
  String refuseNumberTaken(String number) {
    return 'Number $number belongs to another customer.';
  }

  @override
  String get refuseOrderCancelled => 'A cancelled order cannot be changed.';

  @override
  String get refuseOrderEmpty => 'An order needs at least one garment.';

  @override
  String refuseOverOrder(String number) {
    return 'That is more than order $number still owes.';
  }

  @override
  String get refusePaidMore => 'More than that has been paid on this order. Take a payment back first.';

  @override
  String get refuseSetEmpty => 'Write at least one measurement.';

  @override
  String get refuseSetUsed => 'An order was made to these measurements, so they stay.';

  @override
  String get reportMostMade => 'Most made';

  @override
  String get reportNonePromised => 'Nothing is promised.';

  @override
  String get reportNoneTaken => 'No orders were taken in this period.';

  @override
  String reportNoOrders(String period) {
    return 'No orders in $period.';
  }

  @override
  String get reportOnDelivered => 'On clothes delivered';

  @override
  String get reportOwed => 'Owed';

  @override
  String get reportOwing => 'Customers owing';

  @override
  String get reportPiecesTaken => 'Pieces taken';

  @override
  String get reportSince => 'Since';

  @override
  String get reportStillToCollect => 'Still to collect';

  @override
  String get reportTaken => 'Orders taken';

  @override
  String get reportToCome => 'To come';

  @override
  String get reportToGive => 'Pieces to give';

  @override
  String get reportToMake => 'Still to make';

  @override
  String get reportValue => 'Value';

  @override
  String get reportValueBefore => 'Value before discounts';

  @override
  String get searchClear => 'Clear';

  @override
  String get searchHint => 'Name, phone or number';

  @override
  String get setCard => 'Card of these measurements';

  @override
  String get setDelete => 'Delete these measurements';

  @override
  String setDeleteText(String garment, String date) {
    return '$garment, taken $date.';
  }

  @override
  String get setDeleteTitle => 'Delete these measurements?';

  @override
  String setEarlier(int count) {
    return 'Earlier ones  $count';
  }

  @override
  String get setEarlierHide => 'Hide the earlier ones';

  @override
  String get setEarlierOne => 'Earlier';

  @override
  String get setLatest => 'The latest';

  @override
  String setNobodyFor(String name, String garment) {
    return '$name has not been measured for $garment.';
  }

  @override
  String get setNone => 'No measurements';

  @override
  String setNoneFor(String garment) {
    return 'This customer has not been measured for $garment.';
  }

  @override
  String setOf(String name, String date) {
    return '$name\'s measurements of $date';
  }

  @override
  String setOfAnother(String date) {
    return 'Another customer\'s measurements of $date';
  }

  @override
  String setOfCustomer(String garment) {
    return '$garment, customer';
  }

  @override
  String get setOther => 'Another customer\'s';

  @override
  String get setOtherHelp => 'Such as a brother of the same size';

  @override
  String setTakenIn(String unit, String from) {
    String _temp0 = intl.Intl.selectLogic(
      from,
      {
        'body': 'Inches, taken on the body',
        'other': 'Inches, taken from a garment',
      },
    );
    String _temp1 = intl.Intl.selectLogic(
      from,
      {
        'body': 'Centimetres, taken on the body',
        'other': 'Centimetres, taken from a garment',
      },
    );
    String _temp2 = intl.Intl.selectLogic(
      unit,
      {
        'inch': '$_temp0',
        'other': '$_temp1',
      },
    );
    return '$_temp2';
  }

  @override
  String get setupMake => 'What you make';

  @override
  String get setupMakeText => 'Tick them and write your usual price. Every garment, price and measurement can be changed later.';

  @override
  String get setupShop => 'Your shop';

  @override
  String get setupShopText => 'Printed at the top of every receipt.';

  @override
  String get setupStart => 'Start';

  @override
  String get setupTitle => 'Set up the shop';

  @override
  String get setWhose => 'Whose measurements?';

  @override
  String get shopAddress => 'Address (optional)';

  @override
  String get shopDetails => 'Shop details';

  @override
  String get shopFooter => 'Words at the foot of a receipt (optional)';

  @override
  String get shopFooterHint => 'Bring this receipt when you collect';

  @override
  String get shopName => 'Shop name';

  @override
  String get stageCutting => 'Cutting';

  @override
  String get stageIsReady => 'It is ready';

  @override
  String get stageSet => 'Set how far it is';

  @override
  String get stageStartCutting => 'Start cutting';

  @override
  String get stageStartStitching => 'Start stitching';

  @override
  String get stageStitching => 'Stitching';

  @override
  String get startAbaya => 'Abaya or frock';

  @override
  String get startCoat => 'Coat or sherwani';

  @override
  String get startKameez => 'Kameez or kurta';

  @override
  String get startShalwar => 'Shalwar';

  @override
  String get startShirt => 'Shirt';

  @override
  String get startTrousers => 'Trousers';

  @override
  String get startWaistcoat => 'Waistcoat';

  @override
  String get startWomensSuit => 'Women\'s suit';

  @override
  String staysOwed(String amount) {
    return '$amount stays owed.';
  }

  @override
  String get style => 'Style';

  @override
  String get styleAdd => 'Add a style';

  @override
  String get styleBackPocket => 'Back pocket';

  @override
  String get styleBackStrap => 'Back strap';

  @override
  String get styleBanLapel => 'Ban/Lapel';

  @override
  String get styleBanVNeck => 'Ban/V neck';

  @override
  String get styleChange => 'Change the style';

  @override
  String get styleCollarBan => 'Collar/Ban';

  @override
  String get styleCuffOpenSleeve => 'Cuff/Open sleeve';

  @override
  String get styleElasticDrawstring => 'Elastic/Drawstring';

  @override
  String get styleFrontPocket => 'Front pocket';

  @override
  String get styleFrontPockets => 'Front pockets';

  @override
  String get styleFullSleeveHalfSleeve => 'Full sleeve/Half sleeve';

  @override
  String get styleLabel => 'Style, or a choice such as Collar/Ban';

  @override
  String get styleLining => 'Lining';

  @override
  String get styleList => 'Change the list';

  @override
  String get styleLooseFitted => 'Loose/Fitted';

  @override
  String styleNone(String garment) {
    return 'No styles are written for $garment.';
  }

  @override
  String get styleOpenFrontClosedFront => 'Open front/Closed front';

  @override
  String get stylePleatsFlatFront => 'Pleats/Flat front';

  @override
  String get stylePockets => 'Pockets';

  @override
  String get styleRoundHemStraightHem => 'Round hem/Straight hem';

  @override
  String get styleRoundNeckVNeckBan => 'Round neck/V neck/Ban';

  @override
  String get styles => 'Styles';

  @override
  String get styleSidePocket => 'Side pocket';

  @override
  String get styleSidePockets => 'Side pockets';

  @override
  String get styleSideSlits => 'Side slits';

  @override
  String get styleSideVentsBackVent => 'Side vents/Back vent';

  @override
  String get styleSingleBreastedDoubleBreasted => 'Single breasted/Double breasted';

  @override
  String get stylesText => 'Chosen with the measurements. Collar/Ban is a choice of one.';

  @override
  String get styleTrousersShalwar => 'Trousers/Shalwar';

  @override
  String get styleTurnUp => 'Turn up';

  @override
  String get taken => 'Taken';

  @override
  String get takenBody => 'On the body';

  @override
  String get takenDay => 'Day it was taken';

  @override
  String takenFrom(String from) {
    String _temp0 = intl.Intl.selectLogic(
      from,
      {
        'body': 'taken on the body',
        'other': 'taken from a garment',
      },
    );
    return '$_temp0';
  }

  @override
  String get takenGarment => 'From a garment';

  @override
  String get takenHow => 'Taken';

  @override
  String get takenOn => 'Taken on';

  @override
  String get takenTheirGarment => 'From a garment they brought';

  @override
  String get toCollect => 'To collect';

  @override
  String get trial => 'Trial';

  @override
  String get trialDay => 'Trial day';

  @override
  String get trialNone => 'No trial';

  @override
  String trialOn(String date) {
    return 'Trial $date';
  }

  @override
  String get trialOptional => 'Trial (optional)';

  @override
  String get trialToday => 'Trial today';

  @override
  String get trialTomorrow => 'Trial tomorrow';

  @override
  String get unitCm => 'Centimetres';

  @override
  String get unitCmShort => 'cm';

  @override
  String get unitInch => 'Inches';

  @override
  String get unitInchShort => 'in';

  @override
  String get urgent => 'Urgent';

  @override
  String get urgentHelp => 'Comes first on its day, and is marked on the work slip';

  @override
  String get workSlip => 'Work slip';
}
