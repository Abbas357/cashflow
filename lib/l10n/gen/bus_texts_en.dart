// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'bus_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class BusTextsEn extends BusTexts {
  BusTextsEn([String locale = 'en']) : super(locale);

  @override
  String get allPaid => 'Every ticket is paid in full.';

  @override
  String get amountMissing => 'Enter the amount';

  @override
  String get available => 'Available';

  @override
  String get backDeleteTitle => 'Delete this money given back?';

  @override
  String get balance => 'Balance';

  @override
  String get boarded => 'Boarded';

  @override
  String get boardedMark => 'Mark boarded';

  @override
  String get boardedUndo => 'Boarded. Tap to undo';

  @override
  String bookAllLike(String seat) {
    return 'All like seat $seat';
  }

  @override
  String bookBeside(String seats, String names) {
    return 'Seat $seats beside it is a woman\'s: $names. Sell it as you see fit.';
  }

  @override
  String get bookCardHelp => 'From any country. Kept on this ticket only.';

  @override
  String bookChosen(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seats, $amount',
      one: '1 seat, $amount',
    );
    return '$_temp0';
  }

  @override
  String get bookDiscount => 'Discount on the ticket (optional)';

  @override
  String get booked => 'Booked';

  @override
  String get bookedTwice => 'Booked twice';

  @override
  String get bookEmailNote => 'Email and note';

  @override
  String bookHeld(int count, String seats, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Seats $seats held until $time',
      one: 'Seat $seats held until $time',
    );
    return '$_temp0';
  }

  @override
  String get bookIssueHelp => 'Book the chosen seats (Ctrl+I)';

  @override
  String bookLetGo(String seat) {
    return 'Let seat $seat go';
  }

  @override
  String get bookNoSeat => 'Tap a green seat first.';

  @override
  String get bookNoteOptional => 'Note on the ticket (optional)';

  @override
  String get bookOwnName => 'Own name';

  @override
  String get bookPaidBy => 'Paid by';

  @override
  String bookPassengerIn(String seat) {
    return 'Passenger in seat $seat';
  }

  @override
  String get bookPayAll => 'All of it';

  @override
  String get bookPayLater => 'Pays later';

  @override
  String get bookReserveHelp => 'Hold the chosen seats (Ctrl+O)';

  @override
  String get bookSameName => 'Under the ticket\'s name';

  @override
  String get bookTapSeat => 'Tap a green seat to book it';

  @override
  String bookTooLate(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'It is too late to reserve: seats are held until $minutes minutes before the trip leaves.',
    );
    return '$_temp0';
  }

  @override
  String bookTooMuch(String amount) {
    return 'More than the ticket: at most $amount';
  }

  @override
  String get bus => 'Bus';

  @override
  String get busAdd => 'Add a bus';

  @override
  String get busChange => 'Change the bus';

  @override
  String get busClass => 'Class, such as AC';

  @override
  String get busDeleteText => 'Its times are taken out of the timetable. Trips already made keep their bus and seats.';

  @override
  String get buses => 'Buses';

  @override
  String get busesEmpty => 'No bus yet. Add one with its seats.';

  @override
  String get busName => 'Name or number of the bus';

  @override
  String get busNameMissing => 'Enter a name or number';

  @override
  String get busOnBoard => 'On board';

  @override
  String get busOnBoardHelp => 'All but the name can be left out. What is typed prints on the ticket.';

  @override
  String get busOnBoardHint => 'Wi-Fi, charging, meals';

  @override
  String get busPhotoChange => 'Change the photo';

  @override
  String get busPhotoChoose => 'Choose a photo';

  @override
  String get busPhotoRemove => 'Take it away';

  @override
  String get busPhotoTake => 'Take one';

  @override
  String get busPhotoText => 'Optional. A small copy is kept in the account and shown on the tickets.';

  @override
  String get busPlate => 'Number plate';

  @override
  String busSave(int count) {
    return 'Save the bus, $count seats';
  }

  @override
  String busSaveWith(int count) {
    return 'Save with $count';
  }

  @override
  String busSaveWithText(String typed, int count) {
    return 'You typed $typed, and the drawing has $count.';
  }

  @override
  String busSaveWithTitle(int count) {
    return 'Save with $count seats?';
  }

  @override
  String busSeats(String stand, int count) {
    String _temp0 = intl.Intl.selectLogic(
      stand,
      {
        'twoTwo': '$count seats, 2 and 2',
        'twoOne': '$count seats, 2 and 1',
        'oneOne': '$count seats, 1 and 1',
        'other': '$count seats, van',
      },
    );
    return '$_temp0';
  }

  @override
  String get busSeatsText => 'Trips already made keep the seats they have.';

  @override
  String get calendar => 'Calendar';

  @override
  String calendarDay(String date, int trips, String full) {
    return '$date, $trips trips, $full booked';
  }

  @override
  String get calendarHelp => 'The bar shows how full each day is: booked, reserved, available.';

  @override
  String get cancelledSettled => 'This trip is cancelled. Nothing is left to settle.';

  @override
  String cancelledToGiveBack(String amount) {
    return '$amount to give back';
  }

  @override
  String get cancelledToSettle => 'Cancelled. Move each passenger, or cancel the ticket and give the money back.';

  @override
  String get cancelledUnpaid => 'nothing paid';

  @override
  String cardEnds(String digits) {
    return 'ends in $digits';
  }

  @override
  String get cashInHand => 'Cash that should be in hand';

  @override
  String get closeBook => 'Also record in a cash book';

  @override
  String get closedFinal => 'Closed. Its day is over, so it stays closed.';

  @override
  String closedThen(String collected, String costs) {
    return 'When it was closed: collected $collected, costs $costs. Something from another device arrived after.';
  }

  @override
  String get closedThenReopen => 'Reopen it and close it again.';

  @override
  String get closeFinal => 'Its day is over, so it cannot be reopened.';

  @override
  String get closeNoBook => 'Add an Expense Tracker or a Shop to keep this money in a cash book too.';

  @override
  String get closeNothing => 'There is no money on this trip, so nothing is written.';

  @override
  String closeReserved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seats are still reserved and not confirmed.',
      one: '1 seat is still reserved and not confirmed.',
    );
    return '$_temp0';
  }

  @override
  String closeUntil(String date) {
    return 'A closed trip cannot be changed. It can be reopened until $date is over.';
  }

  @override
  String get collected => 'Collected';

  @override
  String get company => 'Company';

  @override
  String get companyAddress => 'Address of the office or stand';

  @override
  String get companyAndTicket => 'Company and ticket';

  @override
  String get companyName => 'Name of the company';

  @override
  String get companyNameHelp => 'Without one, the name of this account is used.';

  @override
  String get companyOptional => 'Name of the company (optional)';

  @override
  String get companyText => 'It stands at the top of every ticket.';

  @override
  String get conductor => 'Conductor';

  @override
  String get cost => 'Cost of the trip';

  @override
  String get costAdd => 'Add a cost';

  @override
  String get costChange => 'Change the cost';

  @override
  String get costCommission => 'Stand\'s commission';

  @override
  String get costDiesel => 'Diesel';

  @override
  String get costFood => 'Food';

  @override
  String get costFromCash => 'Paid from the trip\'s cash';

  @override
  String get costFromCashHelp => 'Comes off the cash that should be in hand';

  @override
  String get costNotCash => 'not from the trip\'s cash';

  @override
  String get costOther => 'Other';

  @override
  String get costRepairs => 'Repairs';

  @override
  String get costs => 'Costs';

  @override
  String get costsAndClose => 'Costs and close';

  @override
  String get costSave => 'Save the cost';

  @override
  String get costsEmpty => 'Diesel, toll, food and what the driver was given for this trip.';

  @override
  String get costsNone => 'No costs were written.';

  @override
  String get costToll => 'Toll';

  @override
  String get crew => 'Driver and conductor';

  @override
  String crewBoth(String driver, String conductor) {
    return 'Driver $driver, conductor $conductor';
  }

  @override
  String crewConductor(String name) {
    return 'conductor $name';
  }

  @override
  String crewDriver(String name) {
    return 'Driver $name';
  }

  @override
  String get crewText => 'Optional. They print on the passenger list.';

  @override
  String get dayAfterTip => 'Day after';

  @override
  String get dayBefore => 'Day before';

  @override
  String get dayFinal => 'This day is over, so it is final.';

  @override
  String get dayFinalOver => 'This day is over, so it is final.';

  @override
  String get dayFinalText => 'This day is over. Nothing in it can be changed.';

  @override
  String dayLaterBack(String amount, String name, String date) {
    return '$amount given back to $name for $date';
  }

  @override
  String dayLaterIn(String amount, String name, String date) {
    return '$amount received from $name for $date';
  }

  @override
  String get dayNone => 'No bus ran on this day.';

  @override
  String get dayNoneOffered => 'The timetable has no trip on this day. One can be added by hand.';

  @override
  String get dayNoneTimetable => 'Add a trip by hand, or keep a timetable from the menu and each day offers its trips.';

  @override
  String get dayNoTrips => 'No trips yet';

  @override
  String get dayStillOut => 'Still on the road';

  @override
  String dayTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trips',
      one: '1 trip',
    );
    return '$_temp0';
  }

  @override
  String deleteTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get discount => 'Discount';

  @override
  String get driver => 'Driver';

  @override
  String dueOnDay(String trip, String day, String time, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$trip, $day at $time: $count seats are reserved and not paid',
      one: '$trip, $day at $time: 1 seat is reserved and not paid',
    );
    return '$_temp0';
  }

  @override
  String dueToday(String trip, String time, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$trip, today at $time: $count seats are reserved and not paid',
      one: '$trip, today at $time: 1 seat is reserved and not paid',
    );
    return '$_temp0';
  }

  @override
  String dueTomorrow(String trip, String time, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$trip, tomorrow at $time: $count seats are reserved and not paid',
      one: '$trip, tomorrow at $time: 1 seat is reserved and not paid',
    );
    return '$_temp0';
  }

  @override
  String get everyDay => 'Every day';

  @override
  String get fare => 'Fare';

  @override
  String get fares => 'Fares';

  @override
  String get figureBooked => 'seats booked';

  @override
  String get figureCollected => 'collected';

  @override
  String get figureCosts => 'costs';

  @override
  String get figureLeft => 'left';

  @override
  String get figureToCollect => 'to collect';

  @override
  String figureTrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'trips',
      one: 'trip',
    );
    return '$_temp0';
  }

  @override
  String get finalMark => 'Final';

  @override
  String get fromMissing => 'Where from?';

  @override
  String fromTo(String from, String to) {
    return '$from to $to';
  }

  @override
  String fullSaid(int booked, int reserved, int free) {
    return '$booked booked, $reserved reserved, $free available';
  }

  @override
  String get givenBack => 'Given back';

  @override
  String get guideBus => 'Type a name or number for the bus.';

  @override
  String get guideDay => 'The day at a glance: seats booked, money collected and what is left after costs.';

  @override
  String get guideRoute => 'Type where the bus goes from and to, and the usual fare for one seat.';

  @override
  String get guideSave => 'Press to save the bus and its route.';

  @override
  String get guideSeats => 'Type how many seats it has. They are drawn below by themselves.';

  @override
  String get guideSell => 'Press here to sell seats: add a trip, tap its green seats, and give the passenger a ticket.';

  @override
  String get guideSetup => 'Press here to set up your buses.';

  @override
  String get holdUntil => 'Hold a reserved seat until';

  @override
  String get holdUntilAfter => 'minutes before the trip leaves';

  @override
  String get holdUntilHelp => 'Then it is free again. Seats already reserved keep the time they were given.';

  @override
  String get homeEmpty => 'Sell the seats of your buses';

  @override
  String get homeEmptyText => 'Add a bus with its seats and a route with its fare. Then tap a seat on the bus, give the passenger a ticket, and see what each trip earned.';

  @override
  String get homeIssueHelp => 'Choose seats and issue a ticket (Ctrl+I)';

  @override
  String get homeNoTrip => 'No trip on this day';

  @override
  String get homeNoTripText => 'Choose another day to see its buses.';

  @override
  String get homeNoTripYet => 'No trip on this day yet';

  @override
  String get homeNoTripYetText => 'Add one, and its bus stands here with its seats.';

  @override
  String get homeReserveHelp => 'Choose seats and hold them (Ctrl+O)';

  @override
  String get identityCard => 'Identity card';

  @override
  String get leavesAt => 'Leaves at';

  @override
  String get left => 'Left';

  @override
  String get levelLower => 'Lower level';

  @override
  String get levelUpper => 'Upper level';

  @override
  String look(String look) {
    String _temp0 = intl.Intl.selectLogic(
      look,
      {
        'free': 'available',
        'reserved': 'reserved',
        'other': 'booked',
      },
    );
    return '$_temp0';
  }

  @override
  String get lookBoarded => 'boarded';

  @override
  String get lookChosen => 'chosen';

  @override
  String get lookTwice => 'booked twice';

  @override
  String get menuBuses => 'Buses and seats';

  @override
  String get mobile => 'Mobile';

  @override
  String get mobileOptional => 'Mobile (optional)';

  @override
  String moneyAtMost(String amount) {
    return 'At most $amount';
  }

  @override
  String get moneyBack => 'Give back';

  @override
  String moneyBackDone(String amount) {
    return '$amount given back';
  }

  @override
  String moneyBackTo(String name) {
    return 'Give money back to $name';
  }

  @override
  String moneyFares(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fares, $count seats',
      one: 'Fares, 1 seat',
    );
    return '$_temp0';
  }

  @override
  String get moneyGiveBack => 'Give money back';

  @override
  String get moneyInFull => 'Paid in full';

  @override
  String get moneyReceive => 'Receive payment';

  @override
  String get moneyReceived => 'Amount received';

  @override
  String moneyReceivedBy(String method) {
    String _temp0 = intl.Intl.selectLogic(
      method,
      {
        'cash': 'Received, cash',
        'card': 'Received, card',
        'bank': 'Received, bank transfer',
        'other': 'Received, mobile wallet',
      },
    );
    return '$_temp0';
  }

  @override
  String moneyReceivedDone(String amount) {
    return '$amount received';
  }

  @override
  String moneyThenPaid(String name) {
    return '$name has then paid in full';
  }

  @override
  String get monthAfter => 'Month after';

  @override
  String get monthBefore => 'Month before';

  @override
  String moveFree(int count) {
    return '$count free';
  }

  @override
  String moveNone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No other trip on this day has $count free seats.',
      one: 'No other trip on this day has a free seat.',
    );
    return '$_temp0';
  }

  @override
  String get moveSave => 'Move the ticket';

  @override
  String get moveSeatsText => 'The same seats are kept where they are free. Tap a seat to change it.';

  @override
  String moveSeatTo(String seat, String newSeat) {
    return '$seat to $newSeat';
  }

  @override
  String moveSeatWhich(String seat) {
    return '$seat to which seat?';
  }

  @override
  String get nameOrNumberMissing => 'Enter a number or a name';

  @override
  String get namingLetters => '1A, 1B';

  @override
  String get namingNumbers => '1, 2, 3';

  @override
  String get note => 'Note';

  @override
  String noteCollected(String trip) {
    return 'Bus Fare: $trip';
  }

  @override
  String noteCosts(String trip) {
    return 'Bus Fare costs: $trip';
  }

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String offeredAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add these $count trips',
      one: 'Add this trip',
    );
    return '$_temp0';
  }

  @override
  String get offeredTitle => 'On the timetable';

  @override
  String get owing => 'Passengers who owe';

  @override
  String get owingNobody => 'Nobody owes';

  @override
  String owingUnder(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tickets, $amount',
      one: '1 ticket, $amount',
    );
    return '$_temp0';
  }

  @override
  String get paid => 'Paid';

  @override
  String get paidNow => 'Paid now';

  @override
  String paperAbout(String time) {
    return 'about $time';
  }

  @override
  String paperArrives(String time) {
    return 'Arrives about $time';
  }

  @override
  String paperCount(int count, int all) {
    return '$count of $all seats booked';
  }

  @override
  String paperHeld(String time) {
    return 'Held until $time. Pay before then to confirm it.';
  }

  @override
  String paperKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'ticket': 'Ticket',
        'reservation': 'Reservation, not confirmed',
        'other': 'Cancelled ticket',
      },
    );
    return '$_temp0';
  }

  @override
  String get paperLeaves => 'Leaves';

  @override
  String paperList(String from, String to) {
    return 'Passenger list, $from to $to';
  }

  @override
  String paperListFile(String from, String to, String date) {
    return 'Passenger list $from to $to $date';
  }

  @override
  String paperListPage(String from, String to, String time) {
    return 'Passenger list, $from to $to, $time';
  }

  @override
  String get paperName => 'Name';

  @override
  String paperSeat(String seat, String from, String to, String fare) {
    return 'Seat $seat: $from to $to, $fare';
  }

  @override
  String paperSeatNamed(String seat, String from, String to, String fare, String name) {
    return 'Seat $seat: $from to $to, $fare ($name)';
  }

  @override
  String paperTitle(String kind, String number) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'ticket': 'Ticket $number',
        'reservation': 'Reservation, not confirmed $number',
        'other': 'Cancelled ticket $number',
      },
    );
    return '$_temp0';
  }

  @override
  String get passenger => 'Passenger';

  @override
  String get passengerList => 'Passenger list';

  @override
  String get passengerMissing => 'Enter the name of the passenger';

  @override
  String paymentDeleteText(String method, String amount, String date) {
    String _temp0 = intl.Intl.selectLogic(
      method,
      {
        'cash': '$amount by cash on $date. Only for one written by mistake.',
        'card': '$amount by card on $date. Only for one written by mistake.',
        'bank': '$amount by bank transfer on $date. Only for one written by mistake.',
        'other': '$amount by mobile wallet on $date. Only for one written by mistake.',
      },
    );
    return '$_temp0';
  }

  @override
  String get paymentDeleteTitle => 'Delete this payment?';

  @override
  String payWord(String pay) {
    String _temp0 = intl.Intl.selectLogic(
      pay,
      {
        'cancelled': 'Cancelled',
        'reserved': 'Reserved',
        'ranOut': 'Reservation ran out',
        'paid': 'Paid',
        'other': 'Not paid',
      },
    );
    return '$_temp0';
  }

  @override
  String payWordInside(String pay) {
    String _temp0 = intl.Intl.selectLogic(
      pay,
      {
        'cancelled': 'cancelled',
        'reserved': 'reserved',
        'ranOut': 'reservation ran out',
        'paid': 'paid',
        'other': 'not paid',
      },
    );
    return '$_temp0';
  }

  @override
  String get photo => 'Photo';

  @override
  String photoFailed(String why) {
    return 'The photo could not be opened. $why';
  }

  @override
  String get photoUnreadable => 'This picture cannot be read. Try a JPG or a PNG.';

  @override
  String get placeAisle => 'aisle';

  @override
  String get placeChoose => 'Choose a seat';

  @override
  String get placeFrom => 'From';

  @override
  String get placeMiddle => 'middle';

  @override
  String placeMove(String name) {
    return 'Move $name';
  }

  @override
  String placeNoSeat(String name, String seat) {
    return '$name had seat $seat, which this bus does not have.';
  }

  @override
  String get placeStop => 'Stop';

  @override
  String placeTapSeat(String name, String seat) {
    return 'Tap the new seat for $name, now in seat $seat.';
  }

  @override
  String get placeTo => 'To';

  @override
  String get placeWindow => 'window';

  @override
  String get planCount => 'Number of seats';

  @override
  String planCountHelp(int count) {
    return 'At most $count. Typing a number lays the seats out afresh.';
  }

  @override
  String get planCountMissing => 'Enter the number of seats';

  @override
  String get planDoorSide => 'Door\'s side';

  @override
  String get planDriverSide => 'Driver\'s side';

  @override
  String get planLater => 'Seats can be renamed, taken out or put in later.';

  @override
  String get planNaming => 'Numbered';

  @override
  String get planNone => 'No seats yet';

  @override
  String planSeats(int count, String rows) {
    return '$count seats: $rows';
  }

  @override
  String get planStand => 'How they stand';

  @override
  String get planStyle => 'Style';

  @override
  String get planTapSeat => 'Tap a seat to rename it or take it out, or an empty place to put one in.';

  @override
  String planTooMany(int count) {
    return 'A bus has at most $count seats here.';
  }

  @override
  String get received => 'Received';

  @override
  String refuseBack(String amount) {
    return 'Only $amount is due back on this ticket.';
  }

  @override
  String get refuseBoard => 'Only a passenger with a ticket can be marked as boarded.';

  @override
  String refuseBooked(String seat, String name) {
    return 'Seat $seat is already booked for $name.';
  }

  @override
  String get refuseBusName => 'A bus needs a name or a number.';

  @override
  String get refuseBusSeats => 'A bus needs seats.';

  @override
  String get refuseClosed => 'This trip is already closed.';

  @override
  String get refuseCloseEarly => 'A trip can be closed from the day it leaves.';

  @override
  String get refuseCostGone => 'This cost is no longer here.';

  @override
  String get refuseDayOver => 'A trip can only be added for today or a day to come.';

  @override
  String get refuseDays => 'Choose at least one day.';

  @override
  String refuseFinal(String date) {
    return '$date is over, so it is final. Nothing in it can be changed.';
  }

  @override
  String refuseHoldLate(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Seats are held until $minutes minutes before the trip leaves, and that time has come. Issue the ticket instead.',
    );
    return '$_temp0';
  }

  @override
  String get refuseHoldMoney => 'A reservation takes no money. Issue the ticket instead.';

  @override
  String get refuseMoveLate => 'That trip leaves too soon to hold a seat on it. Confirm the reservation first.';

  @override
  String get refuseNoAmount => 'Enter the amount.';

  @override
  String get refuseNoBus => 'Choose a bus.';

  @override
  String get refuseNoName => 'Type the name of the passenger.';

  @override
  String get refuseNoSeat => 'Choose a seat first.';

  @override
  String refuseNoSuchSeat(String name) {
    return 'This bus has no seat $name.';
  }

  @override
  String get refuseNotYours => 'Its lines are in a cash book you cannot change. The person who closed the trip can reopen it.';

  @override
  String refuseOwed(String amount) {
    return 'Only $amount is still to pay on this ticket.';
  }

  @override
  String refusePaid(String amount) {
    return 'Only $amount was paid on this ticket.';
  }

  @override
  String get refusePaymentUsed => 'Money was given back from this payment. Delete the money given back first.';

  @override
  String get refuseReservationOff => 'This reservation is cancelled.';

  @override
  String refuseReserved(String seat, String name) {
    return 'Seat $seat is already reserved for $name.';
  }

  @override
  String get refuseRoutePlaces => 'A route needs a from and a to.';

  @override
  String get refuseSameTrip => 'The ticket is on this trip already.';

  @override
  String get refuseSeatEach => 'Choose a seat for each passenger.';

  @override
  String refuseSeatHere(String seat) {
    return 'Seat $seat is on this ticket already.';
  }

  @override
  String get refuseSeatTwice => 'The same seat is chosen twice.';

  @override
  String refuseStaysClosed(String date) {
    return '$date is over, so it is final. The trip stays closed.';
  }

  @override
  String get refuseTicketCancelled => 'This ticket is cancelled.';

  @override
  String get refuseTicketOff => 'This ticket is already cancelled.';

  @override
  String get refuseTimeOver => 'With this time the trip would already be over.';

  @override
  String get refuseTooMuch => 'That is more than the ticket costs.';

  @override
  String get refuseTripLong => 'A trip takes at most two days.';

  @override
  String get refuseTripUsed => 'This trip has tickets or costs. Cancel it instead.';

  @override
  String refuseWay(String from, String to) {
    return 'The bus does not go from $from to $to.';
  }

  @override
  String remindBooked(int count, String name, String company, String seats, String from, String to, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hello $name, a reminder from $company: your seats $seats are booked on the bus from $from to $to, $date.',
      one: 'Hello $name, a reminder from $company: your seat $seats is booked on the bus from $from to $to, $date.',
    );
    return '$_temp0';
  }

  @override
  String remindLeaves(String place, String time) {
    return 'It leaves $place at $time.';
  }

  @override
  String remindPay(String amount) {
    return 'Still to pay: $amount.';
  }

  @override
  String remindPayBefore(int count, String amount, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Still to pay: $amount, before $time to keep the seats.',
      one: 'Still to pay: $amount, before $time to keep the seat.',
    );
    return '$_temp0';
  }

  @override
  String remindReserved(int count, String name, String company, String seats, String from, String to, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hello $name, a reminder from $company: your seats $seats are reserved on the bus from $from to $to, $date.',
      one: 'Hello $name, a reminder from $company: your seat $seats is reserved on the bus from $from to $to, $date.',
    );
    return '$_temp0';
  }

  @override
  String remindSubject(String date) {
    return 'Your bus on $date';
  }

  @override
  String get reopen => 'Reopen';

  @override
  String get reopened => 'Trip reopened';

  @override
  String get reopenText => 'Its seats, money and costs can then be changed again.';

  @override
  String get reopenTextBook => 'Its lines in the cash book are taken away. Closing it again writes them again.';

  @override
  String get reopenTitle => 'Reopen this trip?';

  @override
  String get reportAfterDiscount => 'Fares after any discount';

  @override
  String get reportAhead => 'Collected ahead';

  @override
  String get reportByBus => 'By bus';

  @override
  String get reportByRoute => 'By route';

  @override
  String reportCancelled(String trip) {
    return '$trip (cancelled)';
  }

  @override
  String get reportDays => 'Days with trips';

  @override
  String reportFrom(String date) {
    return 'From $date';
  }

  @override
  String get reportFromAndTo => 'From and to';

  @override
  String get reportFull => 'Full';

  @override
  String get reportLater => 'Money on this day for a trip of another day, counted above';

  @override
  String get reportMostFares => 'Most fares';

  @override
  String get reportNonePlanned => 'No trips are planned after today.';

  @override
  String get reportNoSeat => 'No seat is booked on this trip.';

  @override
  String reportNoSeatsIn(String period) {
    return 'No seats booked in $period.';
  }

  @override
  String reportNoTripsIn(String period) {
    return 'No trips in $period.';
  }

  @override
  String reportNoTripsOn(String date) {
    return 'No trips on $date.';
  }

  @override
  String get reportOver => 'Of days that are over';

  @override
  String get reportPlaces => 'Places';

  @override
  String get reportShare => 'Share';

  @override
  String get reportTickets => 'Tickets';

  @override
  String get reportToPay => 'To pay';

  @override
  String get reportTripSeats => 'Seats of a trip';

  @override
  String reportUntil(String date) {
    return 'Until $date';
  }

  @override
  String get reservationCancel => 'Cancel it';

  @override
  String get reservationCancelTitle => 'Cancel this reservation?';

  @override
  String get reservations => 'Reservations';

  @override
  String get reservationShow => 'Show, send or print it';

  @override
  String get reserve => 'Reserve';

  @override
  String get reserved => 'Reserved';

  @override
  String get route => 'Route';

  @override
  String get routeAdd => 'Add a route';

  @override
  String routeBy(String places) {
    return 'by $places';
  }

  @override
  String get routeChange => 'Change the route';

  @override
  String get routeDeleteText => 'Its times are taken out of the timetable. Trips already made keep their route and fares.';

  @override
  String get routeFare => 'Usual fare for one seat, the whole way';

  @override
  String get routeHours => 'Takes, hours';

  @override
  String get routeMinutes => 'Minutes';

  @override
  String get routeParts => 'Fares for a part of the way';

  @override
  String get routePartsText => 'Leave one empty and it is typed when the seat is booked.';

  @override
  String get routePlaceTwice => 'The same place is on this route twice.';

  @override
  String get routesAndFares => 'Routes and fares';

  @override
  String get routeSave => 'Save the route';

  @override
  String get routesEmpty => 'No route yet. Add where a bus goes and its fare.';

  @override
  String routeStop(int number) {
    return 'Stop $number';
  }

  @override
  String get routeStopAdd => 'Add a stop';

  @override
  String get routeStopEarlier => 'Earlier';

  @override
  String get routeStopRemove => 'Take the stop out';

  @override
  String get routeStops => 'Stops on the way';

  @override
  String get routeStopsOrder => 'In the order the bus reaches them.';

  @override
  String get routeStopsText => 'Optional. In the order the bus reaches them.';

  @override
  String get routeTakesHelp => 'With the time it takes, a night bus stays open until the end of the day it arrives.';

  @override
  String rowsBack(int count) {
    return 'a back row of $count';
  }

  @override
  String rowsLevels(String lower, String upper) {
    return 'Lower: $lower. Upper: $upper';
  }

  @override
  String rowsMany(int rows, int count) {
    return '$rows rows of $count';
  }

  @override
  String get rowsNone => 'no seats';

  @override
  String rowsOne(int count) {
    return 'a row of $count';
  }

  @override
  String scanAlready(int count, String name, String seats) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name is already on the bus: seats $seats.',
      one: '$name is already on the bus: seat $seats.',
    );
    return '$_temp0';
  }

  @override
  String scanBoarded(int count, String name, String seats) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Boarded: $name, seats $seats.',
      one: 'Boarded: $name, seat $seats.',
    );
    return '$_temp0';
  }

  @override
  String scanBoardedOwing(int count, String name, String seats, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Boarded: $name, seats $seats. $amount is still to pay.',
      one: 'Boarded: $name, seat $seats. $amount is still to pay.',
    );
    return '$_temp0';
  }

  @override
  String scanCancelled(String number, String name) {
    return '$number of $name is cancelled.';
  }

  @override
  String get scanHint => 'Point the camera at the QR code of a ticket.';

  @override
  String scanOther(String number, String name, String route, String date, String time) {
    return 'Not for this trip. $number of $name is for $route, $date at $time.';
  }

  @override
  String scanReserved(String name) {
    return '$name only has a reservation. Confirm it first.';
  }

  @override
  String get scanTickets => 'Scan tickets';

  @override
  String scanUnknown(String code) {
    return 'No ticket of this account has the code $code.';
  }

  @override
  String get seat => 'Seat';

  @override
  String seatAndPlace(String seat, String place) {
    return 'Seat $seat, $place';
  }

  @override
  String get seatChange => 'Change seat';

  @override
  String seatNamed(String seat) {
    return 'Seat $seat';
  }

  @override
  String get seatNameLabel => 'Number or name of the seat';

  @override
  String seatNameTaken(String name) {
    return 'Another seat is called $name';
  }

  @override
  String get seatNoneBooked => 'No seat is booked yet.';

  @override
  String seatNowWith(String name, String seat) {
    return '$name now has seat $seat';
  }

  @override
  String get seatPutIn => 'Empty place, put a seat in';

  @override
  String get seats => 'Seats';

  @override
  String seatSaid(String seat, String place, String look) {
    return 'Seat $seat, $place, $look';
  }

  @override
  String seatSaidRanOut(String name) {
    return 'available, the reservation of $name ran out';
  }

  @override
  String get seatsBooked => 'Seats booked';

  @override
  String seatsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seats',
      one: '1 seat',
    );
    return '$_temp0';
  }

  @override
  String seatsJustTaken(int count, String seats) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Seats $seats was just taken.',
      one: 'Seat $seats was just taken.',
    );
    return '$_temp0';
  }

  @override
  String seatsNamed(int count, String seats) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Seats $seats',
      one: 'Seat $seats',
    );
    return '$_temp0';
  }

  @override
  String seatsNamedInside(int count, String name, String seats) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name, seats $seats',
      one: '$name, seat $seats',
    );
    return '$_temp0';
  }

  @override
  String seatsOf(int count, int all) {
    return '$count of $all';
  }

  @override
  String seatTaken(String seat) {
    return 'Seat $seat is taken.';
  }

  @override
  String get seatTakeOut => 'Take it out';

  @override
  String seatTip(String seat, String name) {
    return 'Seat $seat, $name';
  }

  @override
  String seatTipBoarded(String seat, String name) {
    return 'Seat $seat, $name, boarded';
  }

  @override
  String seatTipRanOut(String seat, String name) {
    return 'Seat $seat, available\nReservation ran out: $name';
  }

  @override
  String seatTipWay(String from, String to, String fare) {
    return '$from to $to, $fare';
  }

  @override
  String seatTwiceText(String seat, String names) {
    return 'Seat $seat is booked twice: $names. Give one of them another seat, or cancel one.';
  }

  @override
  String seatTwiceTitle(String seat) {
    return 'Seat $seat is booked twice';
  }

  @override
  String get setupBus => 'First bus';

  @override
  String get setupFare => 'Usual fare for one seat';

  @override
  String get setupFareHelp => 'Stops on the way and their fares can be added later.';

  @override
  String get setupIncomplete => 'Fill in what is marked in red.';

  @override
  String get setupLeaves => 'It leaves at';

  @override
  String get setupLeavesText => 'Optional. With a time, its trips are offered on each of these days.';

  @override
  String get setupNoTime => 'No fixed time';

  @override
  String get setupRoute => 'First route';

  @override
  String get setupSave => 'Save and start';

  @override
  String get setupTime => 'Choose the time';

  @override
  String get setupTitle => 'Set up the buses';

  @override
  String sexInside(String sex) {
    String _temp0 = intl.Intl.selectLogic(
      sex,
      {
        'man': 'man',
        'other': 'woman',
      },
    );
    return '$_temp0';
  }

  @override
  String get sexMan => 'Man';

  @override
  String get sexWoman => 'Woman';

  @override
  String get sideLeft => 'Left';

  @override
  String get sideRight => 'Right';

  @override
  String get standOneOne => '1 and 1';

  @override
  String get standTwoOne => '2 and 1';

  @override
  String get standTwoTwo => '2 and 2';

  @override
  String get standVan => 'Van';

  @override
  String statusKept(String amount) {
    return '$amount kept';
  }

  @override
  String statusLeft(String amount) {
    return '$amount left';
  }

  @override
  String get statusRanOut => 'Reservation ran out';

  @override
  String statusReservedUntil(String time) {
    return 'Reserved until $time';
  }

  @override
  String staysToPay(String amount) {
    return '$amount stays to pay';
  }

  @override
  String get stillToCollect => 'Still to collect';

  @override
  String get stillToPay => 'Still to pay';

  @override
  String get styleExecutive => 'Executive';

  @override
  String get styleSleeper => 'Sleeper';

  @override
  String get styleStandard => 'Standard';

  @override
  String takesBoth(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String takesHours(int count) {
    return '$count h';
  }

  @override
  String takesMinutes(int count) {
    return '$count min';
  }

  @override
  String get ticket => 'Ticket';

  @override
  String ticketBackOn(String method, String date) {
    String _temp0 = intl.Intl.selectLogic(
      method,
      {
        'cash': 'Given back $date, cash',
        'card': 'Given back $date, card',
        'bank': 'Given back $date, bank transfer',
        'other': 'Given back $date, mobile wallet',
      },
    );
    return '$_temp0';
  }

  @override
  String get ticketCancel => 'Cancel the ticket';

  @override
  String get ticketCancelAll => 'All of what was paid';

  @override
  String get ticketCancelBack => 'Money given back';

  @override
  String ticketCancelDone(int count, String seats) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cancelled. Seats $seats can be booked again.',
      one: 'Cancelled. Seat $seats can be booked again.',
    );
    return '$_temp0';
  }

  @override
  String ticketCancelKept(String kept, String paid) {
    return '$kept of $paid is kept, as income';
  }

  @override
  String get ticketCancelled => 'Cancelled';

  @override
  String ticketCancelOf(String name) {
    return 'Cancel the ticket of $name';
  }

  @override
  String ticketCancelText(int count, String seats) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Seats $seats can then be booked by someone else.',
      one: 'Seat $seats can then be booked by someone else.',
    );
    return '$_temp0';
  }

  @override
  String get ticketCancelTitle => 'Cancel this ticket?';

  @override
  String ticketCard(String digits) {
    return 'card ends in $digits';
  }

  @override
  String get ticketChange => 'Change the ticket';

  @override
  String get ticketConfirm => 'Confirm and issue';

  @override
  String get ticketConfirmTitle => 'Confirm and issue the ticket';

  @override
  String get ticketFoot => 'At the foot of a ticket';

  @override
  String get ticketFootHint => 'Be at the stand 30 minutes before';

  @override
  String get ticketFootLine => 'A line for every passenger';

  @override
  String get ticketGone => 'This ticket is no longer here.';

  @override
  String get ticketIssue => 'Issue ticket';

  @override
  String get ticketKept => 'Kept, as income';

  @override
  String get ticketMove => 'Move to another trip';

  @override
  String ticketMoved(String date, String time) {
    return 'Moved to $date, $time';
  }

  @override
  String ticketPaidOn(String method, String date) {
    String _temp0 = intl.Intl.selectLogic(
      method,
      {
        'cash': 'Paid $date, cash',
        'card': 'Paid $date, card',
        'bank': 'Paid $date, bank transfer',
        'other': 'Paid $date, mobile wallet',
      },
    );
    return '$_temp0';
  }

  @override
  String get ticketRemind => 'Remind';

  @override
  String get ticketSave => 'Save the ticket';

  @override
  String get ticketShow => 'Show, send or print the ticket';

  @override
  String get ticketTop => 'At the top of a ticket';

  @override
  String get timeAdd => 'Add a time';

  @override
  String get timeChange => 'Change the time';

  @override
  String get timeDays => 'On these days';

  @override
  String get timeKept => 'Trips already added keep the time and the bus they have.';

  @override
  String get timeSave => 'Save the time';

  @override
  String get timesEmpty => 'No times yet. Add the trips that run by themselves, and each day offers them with one tap.';

  @override
  String get timetable => 'Timetable';

  @override
  String get toCollect => 'To collect';

  @override
  String get toGiveBack => 'To give back';

  @override
  String get toMissing => 'Where to?';

  @override
  String get trip => 'Trip';

  @override
  String get tripAdd => 'Add a trip';

  @override
  String get tripAddSave => 'Add the trip';

  @override
  String get tripBusChanged => 'Passengers keep the seats that this bus has too. The others are listed on the trip, to be placed by hand.';

  @override
  String tripBusSeats(String bus, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$bus, $count seats',
    );
    return '$_temp0';
  }

  @override
  String get tripCancel => 'Cancel the trip';

  @override
  String get tripCancelled => 'Cancelled';

  @override
  String get tripCancelledNotice => 'This trip is cancelled.';

  @override
  String get tripCancelNobody => 'No seat on it can be booked then.';

  @override
  String tripCancelText(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Its $count tickets are listed then, each to be moved to another trip or given the money back.',
      one: 'Its ticket is listed then, each to be moved to another trip or given the money back.',
    );
    return '$_temp0';
  }

  @override
  String get tripCancelTitle => 'Cancel this trip?';

  @override
  String get tripChange => 'Change the trip';

  @override
  String get tripClose => 'Close the trip';

  @override
  String get tripClosed => 'Closed';

  @override
  String get tripClosedDone => 'Trip closed';

  @override
  String get tripClosedNotice => 'This trip is closed. Reopen it first.';

  @override
  String tripCloseFrom(String date) {
    return 'Close it from $date';
  }

  @override
  String get tripDelete => 'Delete the trip';

  @override
  String get tripDeleted => 'Trip deleted';

  @override
  String get tripDeleteText => 'Nothing was written on it, so nothing else is lost.';

  @override
  String get tripDeleteTitle => 'Delete this trip?';

  @override
  String get tripFares => 'Fares of this trip';

  @override
  String get tripFaresText => 'A new fare never changes a seat already booked.';

  @override
  String get tripGone => 'This trip is no longer here.';

  @override
  String get tripGoneText => 'It was deleted.';

  @override
  String get tripGoneTitle => 'This trip is no longer here';

  @override
  String get tripLeft => 'Left';

  @override
  String get tripMarkLeft => 'Mark as left';

  @override
  String get tripMarkNotLeft => 'Mark as not left';

  @override
  String get tripMenu => 'This trip';

  @override
  String get tripMoney => 'Money of the trip';

  @override
  String get tripOpen => 'Open';

  @override
  String get tripReopen => 'Reopen the trip';

  @override
  String tripReserved(int count) {
    return '$count reserved';
  }

  @override
  String get tripRunAgain => 'Run it after all';

  @override
  String get tripRunsAgain => 'The trip runs again';

  @override
  String get trips => 'Trips';

  @override
  String get tripSave => 'Save the trip';

  @override
  String tripSums(String collected, String left) {
    return '$collected collected, $left left';
  }

  @override
  String tripTakes(String time, String clock) {
    return 'Takes $time, arrives about $clock.';
  }

  @override
  String tripToPlace(int count) {
    return '$count to be placed';
  }

  @override
  String tripToSettle(int count) {
    return '$count to settle';
  }

  @override
  String get tripWhen => 'When';

  @override
  String get usualFare => 'Usual fare';

  @override
  String writesBoth(String collected, String costs) {
    return 'Writes a Cash In line of $collected and a Cash Out line of $costs.';
  }

  @override
  String writesIn(String amount) {
    return 'Writes a Cash In line of $amount.';
  }

  @override
  String writesOut(String amount) {
    return 'Writes a Cash Out line of $amount.';
  }

  @override
  String get writesUndoBoth => 'Reopening the trip takes them away.';

  @override
  String get writesUndoOne => 'Reopening the trip takes it away.';
}
