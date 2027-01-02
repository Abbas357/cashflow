// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'help_texts.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class HelpTextsEn extends HelpTexts {
  HelpTextsEn([String locale = 'en']) : super(locale);

  @override
  String get accountsEdit => 'Tap Edit in that list to rename, share or delete an account.';

  @override
  String get accountsOrder => 'Open Accounts from the menu to reorder them by dragging.';

  @override
  String get accountsSwitch => 'Tap the account name at the top of the main screen to switch, search or add accounts.';

  @override
  String get accountsWhat => 'An account is a separate book, such as Home Expenses or Construction.';

  @override
  String get answerAccount => 'While signed in, open Settings and choose Delete account, or tap your name at the bottom of the menu. Your account, books and the Google details Cash Flow holds are removed from the cloud and this device for good.';

  @override
  String get answerBalance => 'Total Cash In minus Total Cash Out for the period you are looking at. Each entry also shows the account balance just after it.';

  @override
  String answerData(String usage) {
    return 'On this device, in a private database. Your entries are not sent anywhere until you sign in with Google. $usage';
  }

  @override
  String get answerDeleted => 'Tap Undo on the bar that shows right after. Later, tap the three dots at the top of the cash book and choose Recently deleted: an entry stays there for 30 days, and Put back returns it just as it was.';

  @override
  String get answerTwo => 'Yes, once cloud sync is on. Share the account by their Gmail address or a QR code and choose whether they can edit or only view. They accept the invitation, then see every entry and change.';

  @override
  String get around => 'Show me around';

  @override
  String get aroundFailed => 'Could not open it. Check the connection and try again.';

  @override
  String aroundText(String account) {
    return 'Leads you through a first entry in $account';
  }

  @override
  String get askAccount => 'How do I delete my account?';

  @override
  String get askBalance => 'What does the balance at the bottom mean?';

  @override
  String get askData => 'Where is my data stored?';

  @override
  String get askDeleted => 'I deleted an entry by mistake.';

  @override
  String get askTwo => 'Can two people use the same account?';

  @override
  String get backupBack => 'An account that was changed since goes back to the backup. A copy of everything is kept first, under Automatic backups, and Undo is there for a few seconds.';

  @override
  String get backupCopy => 'Those copies are lost with the device, so keep one outside it: Send a backup to myself passes everything as one file to another app, and Export backup saves it where you choose.';

  @override
  String get backupDaily => 'The app makes a backup by itself, once a day when something has changed, and keeps the newest 7. Backup and restore in the menu lists them.';

  @override
  String get backupPhone => 'On a new phone, sign in with Google and your books come by themselves. Without that, open Backup and restore there, Restore from file. Anyone who has the file can read your books.';

  @override
  String get backupRestore => 'Restore shows each account in the backup beside the one you have now, and you choose which to put back. The others stay as they are.';

  @override
  String get backupTitle => 'Backup';

  @override
  String get billsAdd => 'Add asks which one. A bill takes a name, the amount (fixed, or Varies for bills like electricity), how often it repeats (weekly, monthly, every few months, yearly or once) and the day it is due. A thing to do takes what it is, its kind and, if you know it, the amount and the day. More has the person, the time, steps, Repeat, Important, the reminder and a note.';

  @override
  String get billsAfford => 'Can I afford it takes what is in a cash book you choose, adds what is to collect, and takes away what is to buy and pay and the bills that fall due up to the day you choose. It only reads the cash book.';

  @override
  String get billsDone => 'Mark done is for the chosen one, on a phone the first that is due. For a bill it records a payment and moves the due day on by one. For a thing to do it asks what it really came to. The circle beside a thing to do does the same.';

  @override
  String get billsEarly => 'A bill can be paid early, or one time skipped without paying. Tap any payment in its history to undo it. Pause a bill to stop it for a while, or End it when it is over. Both keep its history, and Start again picks it up from today.';

  @override
  String get billsLastDay => 'A bill due on the 31st falls on the last day of shorter months. Changing the amount or the day applies from the next due day; past payments keep theirs. A bill that varies counts the average of its last three payments.';

  @override
  String get billsLater => 'Later puts a thing to do off to this evening, tomorrow, next week or another day in one tap. Drop it is for something that will not be done: it leaves the totals and stays under Done and paid. Other is for something that is not money of yours; it is in no total.';

  @override
  String get billsList => 'The list goes by day: Late, Today, This week, Later and Some day, bills and things to do together. The chips show only one kind or one person, Search finds a word, and Done and paid shows what is over, month by month.';

  @override
  String get billsMonth => 'The month view shows the days of both: beside the list on a computer, under the calendar button on a phone. Tap a day to see only what falls on it.';

  @override
  String get billsRecord => 'Tick Also record to write it in a cash book too, as an ordinary line: Cash Out for a bill, Buy and Pay, Cash In for Collect. Undo takes that line away again.';

  @override
  String get billsRemind => 'Send a reminder writes the person of a Collect what is to be collected and when, for WhatsApp, a text or email. Cash Flow sends nothing itself. Share the account to keep one list together: when someone else finishes something, the app tells you the next time it syncs.';

  @override
  String get billsReports => 'Reports in the menu has This month, what is due, paid and done; Cost per year, what each bill costs in a year; Coming up, month by month; and Planned and real, what each finished thing cost against the plan.';

  @override
  String get billsSteps => 'Steps break a thing to do up, such as clothes and shoes for Eid shopping. Each has its own tick, and when steps have amounts, their total is the amount. Part of it is for money that comes or goes in parts; it finishes by itself when nothing is left.';

  @override
  String get billsTotals => 'At the top is what there is to pay (bills due this month and things to pay), to buy and to collect. What is late to be paid is under Overdue and not counted twice. Then what was paid this month, and what your bills cost a month and a year.';

  @override
  String get billsWhat => 'Add account, then Bills, To-do and Subscriptions, keeps two kinds of thing in one list: bills that come again and again, such as electricity, rent, school fees or apps, and things to do, which is what you plan to buy, must collect or have to pay. For something you save for use a Savings Goal, for money lent or borrowed a Debt Tracker, and for the monthly shopping Grocery and Ration.';

  @override
  String get bookingsCancel => 'Cancel booking frees the dates. Give the advance back, or keep all or part of it; what is kept counts as income.';

  @override
  String get bookingsDeposit => 'A security deposit has a tick of its own in Receive payment. It is written as a Cash In line and, when it is given back, as a Cash Out line, so that the cash book agrees with the cash in hand. It is still not counted as income in the reports of the account.';

  @override
  String get bookingsFree => 'You can never book more than is free on those dates: the form says how many are free and offers to book those. If two phones book the last ones while offline, both bookings stay and both are marked Overbooked until one is changed or cancelled.';

  @override
  String get bookingsNew => 'New booking takes the customer, the dates (with times when it is by the hour), the place, the things and how many of each, extra charges such as transport, and a discount. The rate on a booking can be changed for that booking only.';

  @override
  String get bookingsPapers => 'Every booking has a booking slip, and once returned a final bill, to print, open as a PDF or send. Send a reminder writes the customer a message with what is owed.';

  @override
  String get bookingsPay => 'Receive payment takes an advance, more later, or the balance, and a security deposit apart from it. Each gets a receipt to print, open as a PDF or send. Tick Also record as Cash In to write the payment in a cash book too.';

  @override
  String get bookingsRemind => 'You are reminded the day before a booking starts, on the day things are due back and while they are not, and while a balance is unpaid after the return.';

  @override
  String get bookingsReports => 'Reports in the menu has Bookings, month by month, Use, how much each thing was booked, Dues, the customers who owe and since when, and Deposits, held now and given back or kept.';

  @override
  String get bookingsReturn => 'Hand over marks the things as out. Returned asks when they came back: a late return is charged at the booking\'s rate, damage or missing things can be charged, and the deposit is given back less what is still owed. A deposit is never counted as income unless it is kept.';

  @override
  String get bookingsScreen => 'The main screen shows today: what goes out, what comes back and what is still to collect, then the bookings coming up. The calendar shows booked days and red days where something is overbooked. On a wide screen the calendar is on the left and the chosen day and booking on the right.';

  @override
  String get bookingsThings => 'Things you hire out, in the three dot menu, takes each thing: its name, how it is charged (per day, per hour or a fixed price per booking), the rate, how many you have and a security deposit if you take one.';

  @override
  String get bookingsWhat => 'Add account, then Bookings and Rentals, keeps what you hire out by date, such as a hall, tents, chairs, a generator or a car, and who has it when. A tenant who stays and pays every month belongs in Rent and Tenants instead. A bus hired out whole for a day belongs here; to sell its seats one by one, use Bus Fare.';

  @override
  String get busChange => 'Tap a red seat for its ticket: receive a payment, change the seat, move it to another trip, mark the passenger boarded, or cancel it and give the money back in whole or in part. What is kept is income. If two phones sell the same seat while offline, it shows Booked twice until one passenger is moved.';

  @override
  String get busCosts => 'Costs and close keeps the diesel, toll, driver, food and other costs of a trip, and shows what it collected, what is left and the cash that should be in hand. Tick Also record in a cash book when closing to write one Cash In and one Cash Out line. Passenger list is for the driver, with each name and identity card.';

  @override
  String get busDays => 'Today and any day to come can be booked. A day that is over is final: it can be seen and printed, and nobody can change it. A night bus stays open until the end of the day it arrives. A balance still owed can be received later, on the day it comes.';

  @override
  String get busIssue => 'Tap one green seat or several, then Issue ticket. Give the passenger\'s name; the mobile number, identity card and email are optional. Each seat has its own from, to and fare. Take the money in full, in part or not at all.';

  @override
  String get busRemind => 'You are reminded on the day of a trip that has seats reserved and not paid. Send a reminder writes the passenger their seat, the day, the time and what is still to pay.';

  @override
  String get busReports => 'Reports in the menu has Day, Destinations, By month, Routes and buses, Coming days and Dues.';

  @override
  String get busReserve => 'Reserve holds the seats until 30 minutes before the trip leaves; Company and ticket changes the minutes. A reservation takes no money: Confirm issues the ticket. When its time runs out the seat is free again.';

  @override
  String get busRoutes => 'Routes and fares takes where a bus goes, its stops, how long it takes, the usual fare, and a fare for a part of the way. Timetable takes the trips that run by themselves, and each day then offers them with one tap.';

  @override
  String get busScan => 'Scan tickets on a trip reads the code on a ticket with the camera and marks its passengers boarded. A ticket of another trip is refused, and the app says which one it is for.';

  @override
  String get busSeats => 'On the bus a green seat is free, an orange one is chosen or reserved, and a red one is booked. A clock marks a reserved seat, and a tick a passenger who is on the bus. Touch and hold a seat, or point at it, to see who has it.';

  @override
  String get busStart => 'Set up a bus and a route once. Buses and seats, in the three dot menu, takes each bus: its name, number plate, class, what is on board, a photo if you wish, and its number of seats with how they stand. Tap a seat to rename it or take it out, or an empty place to put one in. Trips already made keep the seats they have.';

  @override
  String get busTicket => 'The ticket opens as soon as it is issued. Send it as a picture or a PDF, print it on A5 or an 80 mm roll, save it, or send it as text to the passenger\'s number.';

  @override
  String get busWhat => 'Add account, then Bus Fare, sells the seats of your buses one by one: each day\'s trips, a picture of every bus with its free and booked seats, and a ticket for each passenger. A bus hired out whole for a day belongs in Bookings and Rentals. A driver\'s monthly pay belongs in Staff and Salary; what the driver is given for one trip is a cost of that trip, here.';

  @override
  String get clinicCosts => 'Costs keeps rent, staff and supplies. Close the day adds up what was collected by cash, card, bank and wallet, takes off costs and doctor payments paid from the cash, and gives the cash that should be in the drawer.';

  @override
  String get clinicDoctors => 'Doctors and shares, in the three dot menu, shows each doctor\'s patients, what they were charged after discount, their share, what was paid to them and what is still owed to them. Pay doctor records a payment.';

  @override
  String get clinicPay => 'Receive payment takes money from a patient who owes and pays the oldest visit first. Every visit and every payment has a receipt to print, open as a PDF or send. Tick Also record in a cash book to write the money as Cash In.';

  @override
  String get clinicRecord => 'A cost and a payment to a doctor can be written as Cash Out too: tick Also record as Cash Out. Deleting them takes that line away again.';

  @override
  String get clinicRemind => 'Set a next visit date and you are reminded on that day. Send a reminder writes the patient a message about the visit or what they owe.';

  @override
  String get clinicReports => 'Reports in the menu has Daily summary, each day of a month, By doctor, By service and Patient dues.';

  @override
  String get clinicScreen => 'The main screen shows the day: patients, money collected, discounts and what is owed, then the tokens. On a wide screen the tokens are on the left and the chosen visit and the patient\'s earlier visits on the right. Use the arrows or tap the date to open another day.';

  @override
  String get clinicStart => 'Set up the clinic once: its name, address and phone for receipts, each doctor with their share (a percent of what their patients are charged, a fixed amount per patient, or no share for the owner), and each service with its fee and whether the doctor\'s share applies to it.';

  @override
  String get clinicTokens => 'Each patient gets a token. Tokens start at 1 each day for each doctor, in the order patients came. Tap the tick on a token to mark the patient seen.';

  @override
  String get clinicVisit => 'New visit takes the patient, found by name or phone, the doctor, the services with their fees (which can be changed for that visit), a discount or a free visit with its reason, and what is paid now: all of it, part, or nothing. A patient seen within the follow up days is offered the follow up fee in place of the consultation.';

  @override
  String get clinicWhat => 'Add account, then Clinic, keeps the money side of a clinic: patients by day, the fees collected, what is still owed and each doctor\'s share. It keeps no diagnosis, prescription or test result, only names, phone numbers, an optional age and money.';

  @override
  String get committeeCollect => 'Collect records what each member paid, part payments too, and shows what is still missing. Pay out records the pot going to whoever takes it.';

  @override
  String get committeeFamily => 'Shared with family, everyone sees the rounds and can watch the wheel spin. Only the owner and editors collect, pay out and spin.';

  @override
  String get committeeMembers => 'Add the members from the account, your contacts or by name. A member can hold more than one share: they pay for each share and take the pot once for each.';

  @override
  String get committeeOrder => 'Choose who takes the pot when: set the order by hand, draw it all now, or draw each round on the day. The order of rounds not yet paid out can be changed later.';

  @override
  String get committeeRemind => 'Send a reminder writes a message to a member who has not paid, or tells the member whose turn it is. Cash Flow sends nothing itself.';

  @override
  String get committeeReports => 'Reports in the menu has Rounds, who took the pot each round, and Payments, who paid in each round.';

  @override
  String get committeeRounds => 'Set the amount each share pays a round, how often rounds come (every week, every month or every few days) and the first collection day.';

  @override
  String get committeeScreen => 'The main screen shows the current round, every round on a timeline and each member\'s payments. On a computer the grid shows every member in every round.';

  @override
  String get committeeWhat => 'Add account, then Committee, runs a group savings committee (a BC): everyone pays each round and one share takes the whole pot.';

  @override
  String get committeeWheel => 'Spin the wheel to draw. The pick is made and saved the moment you press Start, so closing the app mid-spin changes nothing. Drawing again asks first and the round keeps a record of it.';

  @override
  String get debtDue => 'Choose when the money is due back: 1 week, 2 weeks, 1 month or any date.';

  @override
  String get debtKinds => 'Give is money you lent, Take is money you borrowed, Settle is money coming back either way.';

  @override
  String get debtList => 'The list puts overdue people first. Tap someone to see their history, edit a line or send a reminder.';

  @override
  String get debtOldest => 'Money that comes back pays off the oldest debt first, so each debt keeps its own due date.';

  @override
  String get debtPerson => 'Pick someone already in the account, from your phone\'s contacts, or type a new name. Their phone and email are optional.';

  @override
  String get debtRemind => 'Send a reminder writes the message for WhatsApp, a text or your email app, or copies it. Cash Flow sends nothing itself.';

  @override
  String get debtReports => 'Reports in the menu has Balances, what each person owes or is owed, and Due dates, the debts grouped by when they fall due.';

  @override
  String get debtTold => 'If their email belongs to a Cash Flow user and you are signed in, they get a notification of the debt and its due date. Turn this off in Settings.';

  @override
  String get debtWhat => 'Add account, then Debt Tracker, keeps money lent and borrowed, person by person.';

  @override
  String get editingEdit => 'Edit or delete it from there. The old value is always kept in the history.';

  @override
  String get editingLog => 'Activity log in the menu lists every change across your accounts.';

  @override
  String get editingOpen => 'Tap any entry to see its details, the balance after it, and its full history.';

  @override
  String get editingRepeat => 'Repeat there starts a new entry with the same amount, note and category, dated now.';

  @override
  String get editingTitle => 'Editing and history';

  @override
  String get entriesAmount => 'Type the amount. You can type sums like 250+120 or open the calculator. 12,5 is 12.5 and 1,500 is 1500: the line under the amount shows how it was read.';

  @override
  String get entriesButtons => 'Tap the green Cash In button for money received, or the red Cash Out button for money spent.';

  @override
  String get entriesCategory => 'Choose a category under the note if you like, such as Food. The next entry with the same note has it already, and the cross takes it off. The same list has New category and Edit the list: an entry whose category is removed stays, with none.';

  @override
  String get entriesDate => 'Use the arrows beside the date to move a day back or forward, or tap it to pick any date.';

  @override
  String get entriesIcon => 'Press and hold the icon of the app for Cash In and Cash Out. It works on Android, also for the web app installed from Chrome.';

  @override
  String get entriesKeys => 'On a computer: Ctrl+I opens Cash In, Ctrl+O opens Cash Out, Ctrl+Enter saves.';

  @override
  String get entriesLine => 'The keyboard button beside Cash Out takes an entry in one line, like 500 petrol, in 2000 salary or 5 hazar kiraya. It shows how the line was read before you save.';

  @override
  String get entriesNote => 'Add a note. Notes you used before are suggested as you type. One you pick changes the form to Cash In or Cash Out when it always was that before; Change back undoes it.';

  @override
  String get entriesOften => 'Entries you make often are in a row above the amount, and the usual amount of a note is there to tap while the amount is empty. A tap only fills the form.';

  @override
  String get entriesSame => 'The app asks first when the same entry is already there on that day, or when the amount is five times what the note usually costs or more.';

  @override
  String get entriesSave => 'Save & continue keeps the form open for the next entry. Save & exit goes back.';

  @override
  String get entriesTitle => 'Adding entries';

  @override
  String get feedback => 'Send feedback';

  @override
  String feedbackFailed(String address) {
    return 'Could not open an email app. Write to $address.';
  }

  @override
  String get feedbackSubject => 'Cash Flow feedback';

  @override
  String get feedbackText => 'Opens your own email app';

  @override
  String get feesChange => 'Change the fee gives one member a discount or a fee of their own from a chosen month. Changing a group\'s fee from a month changes it for everyone on the group\'s fee; the months before keep theirs.';

  @override
  String get feesCharge => 'Add a charge for one-time fees such as admission, an exam fee or a uniform, for one member or a whole group. It stays owed until it is paid.';

  @override
  String get feesCollect => 'Collect fee starts from what is owed. Choose one month or several; the oldest month not paid is paid first. Tick a charge to include it. The screen shows what it pays before you save, and the receipt can be printed, opened as a PDF or sent.';

  @override
  String get feesGroup => 'A group has a monthly fee and a due day: a day of the month, or the day each member joined.';

  @override
  String get feesList => 'The list shows this month for each member: Paid, Part paid, Not paid or Overdue. Narrow it by group and status, or search by name or phone. The bottom shows what is expected this month, collected, outstanding and the arrears from earlier months.';

  @override
  String get feesMember => 'Add member takes the name, a phone (theirs or a parent\'s), the group, the fee and the day they joined. Paste a list adds a whole class at once: one name on each line, with a phone after it if you have one.';

  @override
  String get feesMove => 'Move a member to another group from a month. Member leaving keeps their history, and they owe nothing after that month.';

  @override
  String get feesOwes => 'A member owes every month from the one they joined, the first in full, and nothing before it.';

  @override
  String get feesRecord => 'Tick Also record as Cash In when you collect a fee to write it in a cash book too. Deleting the receipt takes that line away again. The tick stays as you left it the last time.';

  @override
  String get feesRemind => 'Send a reminder to all who owe walks through each one in turn, with their name and amount written in, for WhatsApp, a text or email. Cash Flow sends nothing itself.';

  @override
  String get feesReports => 'Reports in the menu has Collection, month by month what was due, collected and still owed, Unpaid, the members who owe, and By group, each group\'s fees due and paid in a month.';

  @override
  String get feesWhat => 'Add account, then Fee Collection, keeps the monthly fees of an academy, tuition centre or gym: the groups (classes, batches or plans) and the members in each.';

  @override
  String get findingEverywhere => 'To look in every account at once, use Search at the top of the menu. From two letters on it finds entries of every cash book by notes or amount, people by name or phone, and invoices by number or customer. Tap one to open it, or the account it is in.';

  @override
  String get findingJump => 'Tap the period name to jump to a date. The three dot menu has Select date range.';

  @override
  String get findingNarrow => 'It can show only Cash In or only Cash Out, or an amount range. A line under the period names what is on, with a cross to clear it.';

  @override
  String get findingPeriod => 'Use All, Daily, Weekly, Monthly or Yearly under the title, then the arrows to move between periods.';

  @override
  String get findingSearch => 'Search with the magnifier icon. It matches notes and amounts.';

  @override
  String get findingSort => 'The three dot menu also sorts by notes or date, oldest or newest first.';

  @override
  String get findingTitle => 'Finding entries';

  @override
  String get groceryAdd => 'Add item puts something on this month\'s list only, or keeps it on the household list for every month. A line\'s quantity can be changed for this month only.';

  @override
  String get groceryBuy => 'Buy opens the shopping view: still to buy first, by category, with this trip, the month and what is left of the budget at the bottom. Tap a thing to enter how much you bought and the price you paid. Something not on the list is added as extra.';

  @override
  String get groceryFamily => 'Share the account so one person can tick at the shop while another sees it at home. If two of you buy the same thing while offline, both purchases stay and it shows as bought over the plan.';

  @override
  String get groceryMonth => 'Each month starts from the usual quantities and the latest prices, with a budget. Nothing is ticked: last month stays as it was, and can be opened and read.';

  @override
  String get groceryParts => 'A thing can be bought in parts over several trips. It is done once the planned quantity is reached.';

  @override
  String get groceryPrice => 'Every purchase keeps its price. An item\'s page shows its price over time, how it moved since last month and since three months ago, and the shop it was cheapest at.';

  @override
  String get groceryRecord => 'Turn on Also record as Cash Out to write the trip\'s total as one line in an Expense Tracker or Shop. Taking a purchase back writes that line again without it.';

  @override
  String get groceryReports => 'Reports in the menu has This month, planned and bought by category, Price changes, and By month, the budget and spending of each month of a year.';

  @override
  String get grocerySend => 'Send the list in the three dot menu sends what is still to buy through WhatsApp or a text message.';

  @override
  String get groceryStart => 'Set up the list from the common items offered: change any of them, remove what you do not buy, or skip it and add your own. Each item has a unit, a usual quantity for a month and a category.';

  @override
  String get groceryWhat => 'Add account, then Grocery and Ration, keeps the month\'s ration list and what it cost against a budget.';

  @override
  String get groupAdd => 'Add expense takes what it was, the amount, the day and who paid. Several people can pay one bill: give each what they paid.';

  @override
  String get groupCent => 'A split that does not divide evenly gives the extra cent to the first people in the list, so the parts always add up to the amount.';

  @override
  String get groupFamily => 'Shared with the group as editors, everyone adds expenses and sees their own side. Pick which one you are the first time you open it.';

  @override
  String get groupOpen => 'Tap an expense to see who paid and each part, then edit or delete it. Someone with expenses cannot be removed; mark them as left and they keep their balance.';

  @override
  String get groupPeople => 'Set up the group with the people in it, typed in or picked from your contacts. You are always one of them. People can be added later.';

  @override
  String get groupReports => 'Reports in the menu has Balances, who owes whom and how to settle, and Spending, who paid and what the money went on.';

  @override
  String get groupScreen => 'The main screen shows the total spent, what each person paid against their share, and who owes whom in as few payments as possible.';

  @override
  String get groupSend => 'Send a summary writes the balances in a message for WhatsApp, a text or email. Remind writes to one person what they owe. Cash Flow sends nothing itself.';

  @override
  String get groupSettle => 'Settle up records a payment between two people, starting from the suggested amount. Record on a suggestion does the same in one step.';

  @override
  String get groupSplit => 'Split it equally, by exact amounts, by shares (2 shares pays twice as much as 1) or by percent. Each person\'s part shows as you type, and a split that does not add up cannot be saved.';

  @override
  String get groupWhat => 'Add account, then Group Expenses, splits costs with friends on a trip, flatmates or the people at a dinner.';

  @override
  String get guideAll => 'Every topic in the guide';

  @override
  String get guideApp => 'How to use the app';

  @override
  String get howToText => 'Cash Flow is an all in one finance and expense management solution. Everything is saved on this device and works without internet.';

  @override
  String get howToTitle => 'How to use Cash Flow';

  @override
  String howToUse(String name) {
    return 'How to use $name';
  }

  @override
  String get instalmentsAgreement => 'Agreement is a page to sign, with both of you, the guarantors, the price and every due day. It is the only paper with identity card numbers. Each payment has a receipt, for A5 or an 80 mm roll, and Statement lists every due day and payment.';

  @override
  String get instalmentsChange => 'Change, on a plan, has Finish early, with a discount if you agreed one, Add a late charge, which is only ever the amount you type, Move the days, and Stop the plan. What was agreed before stays in the history.';

  @override
  String get instalmentsCount => 'Type how many instalments and the amount of each is worked out, or type the amount and the number is. Amounts are whole, and the last one takes the rest. They can be every month, every week or every two weeks, from the first due day you choose.';

  @override
  String get instalmentsDays => 'Every due day and its amount is shown before you save. Press a line to change it. If they no longer add up, Fix the last one puts the difference on the last one.';

  @override
  String get instalmentsLate => 'A plan is Running, Late, Finished or Stopped. A late one shows how many instalments, how much and for how many days.';

  @override
  String get instalmentsNew => 'New plan needs a name, a price and how many instalments. A phone number, an identity card, an address, a guarantor or two, what it is for and its serial number are there when you want them.';

  @override
  String get instalmentsPay => 'Receive payment starts with what is due and pays the oldest instalment first. A part payment is fine, and it never takes more than what is left. Tick Also record in a cash book to write it there too.';

  @override
  String get instalmentsPerson => 'Press a name to see all the plans of that person together. My details for papers, in the three dot menu, is what is printed about you.';

  @override
  String get instalmentsPrice => 'You type the instalment price yourself. Cash Flow works out no interest and no percent. Write the cash price too and the difference is shown as the profit of the plan.';

  @override
  String get instalmentsRemind => 'Send a reminder writes the customer the amount, the day and what is left. Remind due today and Remind late take everyone one after another. A late one can go to the guarantor too.';

  @override
  String get instalmentsReports => 'Reports in the menu has Collection, month by month, Late, Coming months and Plans.';

  @override
  String get instalmentsWhat => 'Add account, then Instalment Plans, keeps what you sold and collect by instalments, and what you bought and pay by instalments. The two are never added together. For money lent with no fixed days use a Debt Tracker.';

  @override
  String get invoicesChange => 'An invoice can be changed until money is received on it. Cancel keeps its number and takes it out of every total; that number is never given again.';

  @override
  String get invoicesDetails => 'Business details in the three dot menu sets what is printed at the top of every invoice, the prefix and next number, the days until an invoice is due and a tax percent for new ones.';

  @override
  String get invoicesEstimate => 'Save as estimate keeps it without a number, out of every total, free to change. Issue gives it the next number and makes it an invoice.';

  @override
  String get invoicesNew => 'New invoice takes the customer, the date and due date, and the lines: what, quantity and unit price. Saved items and anything billed before are offered as you type.';

  @override
  String get invoicesPay => 'Receive payment on an invoice, or from a customer: money from a customer pays their oldest invoice first, and is never more than they owe. Each payment has a receipt to print or send.';

  @override
  String get invoicesRecord => 'Turn on Also record as Cash In to write the payment in an Expense Tracker or Shop too. Taking the payment back takes that line away again.';

  @override
  String get invoicesRemind => 'Send a reminder writes the message for WhatsApp, a text or your email app. You are reminded when an invoice is due and while it is overdue.';

  @override
  String get invoicesReports => 'Reports in the menu has Sales, month by month, Outstanding, the unpaid invoices by how late they are, By customer, and Tax.';

  @override
  String get invoicesSame => 'If two phones issued an invoice while offline and gave it the same number, the later one is marked; one tap gives it the next number.';

  @override
  String get invoicesSend => 'PDF, Print and Send are on every invoice. A customer\'s page has what they owe, their invoices and payments, and a statement as PDF.';

  @override
  String get invoicesTax => 'A discount is an amount or a percent. Tax is worked out on what is left after the discount.';

  @override
  String get invoicesWhat => 'Add account, then Invoices, bills customers for work or goods and shows who has paid and who is late.';

  @override
  String get lockAway => 'Taking a photo, choosing a file or sending a paper does not lock it, unless you stay away longer than a minute.';

  @override
  String get lockDevice => 'It belongs to this device: it does not sync, and a backup file does not hold it.';

  @override
  String get lockEye => 'Tap the eye at the top of an account, or of the page Today, to put dots in place of its amounts, and once more to show them. A page you open from there, a report and a paper still show them.';

  @override
  String get lockFinger => 'On Android your fingerprint, face or the lock of the phone opens it too.';

  @override
  String get lockForgot => 'Forgot the PIN? Open it with the lock of the phone, or press Forgot PIN and sign in with the same Google account. Nothing is ever erased.';

  @override
  String get lockGoogle => 'Google may not ask for its password again on a device where that account is signed in. Someone who holds such a device unlocked could use Forgot PIN too, so lock the device itself as well.';

  @override
  String get lockNames => 'While it is on, reminders do not name a person or an amount. It closes the screen to others, but it does not encrypt your books.';

  @override
  String get lockPin => 'App lock, in Settings, asks for a PIN of 4 to 8 digits when Cash Flow starts, and when it comes back after the time you choose under Lock after.';

  @override
  String get lockTitle => 'App lock and hidden amounts';

  @override
  String get numbersAccount => 'An account can have a currency of its own: Accounts, the three dots beside it, Currency. Everyone who opens that account sees it, and only its owner can change it. No amount is converted: 500 stays 500.';

  @override
  String get numbersClock => '24 hour clock writes 15:05 in place of 03:05 PM, on the screen, in papers and in files.';

  @override
  String get numbersDevice => 'These belong to this device. They change how amounts and times are shown, not what is saved.';

  @override
  String get numbersPhone => 'Phone numbers are from is the country of the numbers you save without a code. Its code is added when WhatsApp opens. A number saved with + is used as it is.';

  @override
  String get numbersSettings => 'Settings, under Numbers, has the currency, how numbers are grouped, and whether the symbol stands before or after the amount: Rs 1,500 or 1,500 Rs.';

  @override
  String get numbersTitle => 'Currency, clock, week and year';

  @override
  String get numbersTotals => 'Amounts in two currencies are never added together. Account summary and the PDF have a total for each, and Insights and Transactions add up the currency of the open account and say what they leave out.';

  @override
  String get numbersTransfer => 'Transfer money and Also record in a cash book list only accounts in the same currency. To exchange money, write a Cash Out in one account and a Cash In in the other, each with its own amount.';

  @override
  String get numbersYear => 'Year starts in is for a year that does not start in January. With July, Yearly shows Jul 2026 to Jun 2027, and so do the yearly reports.';

  @override
  String get payCheck => 'Scan the drawn code once with your own bank\'s app and see your own name, before you give it to anyone.';

  @override
  String get payCode => 'Scan my code reads the payment code your bank or wallet gives you, from another phone or a printed card. Its text is kept to the letter and drawn again. Without a camera, paste its text.';

  @override
  String get payLines => 'Write up to six lines, such as your bank, the name on the account and its number, or a wallet and its number. Nobody checks them, so read each number twice.';

  @override
  String get payMessage => 'A reminder ends with How to pay and your lines. You can change it before you send it. A code cannot go into a message.';

  @override
  String get payOpen => 'How to pay me, in the three dot menu of the account, keeps how you want to be paid. Each account has its own. In a Shop the menu is on the Sell tab.';

  @override
  String get payOwner => 'Everyone who shares the account sees these details. Only its owner can change them.';

  @override
  String get payWarning => 'Show your code only to be paid. Scanning someone else\'s code pays money out. It never brings money in. Cash Flow prints your details and never moves money.';

  @override
  String get payWhere => 'They are printed on an invoice, a receipt or a statement only while something is left to pay, and never on an estimate, a ticket or a report.';

  @override
  String get questions => 'Questions';

  @override
  String get remindersAndroid => 'On Android they are set on the phone, so they arrive with the app closed and offline.';

  @override
  String get remindersBills => 'A bill reminds you the days before you choose, on its due day and while it is overdue.';

  @override
  String get remindersBus => 'Bus Fare reminds you on the day of a trip that has seats reserved and not paid.';

  @override
  String get remindersChange => 'Settling a debt or changing its date updates its reminders, and so does finishing or putting off a thing to do. Turn them all off in Settings.';

  @override
  String get remindersClinic => 'A clinic reminds you on the day of a patient\'s next visit.';

  @override
  String get remindersCommittee => 'A committee reminds you around each collection day while anyone has not paid.';

  @override
  String get remindersDue => 'With a due date you are reminded the day before, up to three times on the day, and while it is overdue.';

  @override
  String get remindersFees => 'Fee Collection reminds you on each due day how many members have not paid.';

  @override
  String get remindersInstalments => 'Instalment Plans tells you once on each due day how many instalments are due to you and what is late. What you pay reminds you before its day, on the day and while it is late.';

  @override
  String get remindersNight => 'A note at the end of the day, in Settings, tells you what came in and went out today. It is off until you turn it on.';

  @override
  String get remindersRent => 'Rent reminds you three days before each due day, on the day and while it is overdue.';

  @override
  String get remindersSavings => 'A savings goal can remind you to save every week or every month, on the day you choose.';

  @override
  String get remindersStaff => 'Staff and Salary reminds you on pay day who is still to be paid, and what it comes to.';

  @override
  String get remindersTailor => 'A tailor is reminded the day before a delivery or a trial, on the day, and while an order is late.';

  @override
  String get remindersThings => 'A thing to do reminds you at the time you set, or that morning, and the days before if you choose. Tap the reminder to open it. Android can show it a few minutes after its time.';

  @override
  String get remindersTimes => 'Choose the times under Reminder times in Settings. Midday and evening can be turned off. A thing to do keeps its own time.';

  @override
  String get remindersTrack => 'On Android the app reminds you to track your expenses when you have not opened it for three days. You can turn that off in Settings.';

  @override
  String get remindersWeb => 'On the web they show while the app is open, once a day for each.';

  @override
  String get rentAdd => 'Add tenant takes the unit (one you have, or a new one), the tenant\'s name and phone, the monthly rent, the day it is due, the day they moved in and any advance or security held.';

  @override
  String get rentChange => 'Change the rent from a chosen month. The months before it keep the old amount.';

  @override
  String get rentCollect => 'Collect rent starts from what is owed. A part payment leaves the rest outstanding, and a payment always pays the oldest unpaid month first, so the screen shows which months it covers before you save.';

  @override
  String get rentCost => 'Add a cost to a unit, such as repairs or tax. What it earns shows a year\'s rent collected less its costs.';

  @override
  String get rentFirst => 'The first month is owed in full. When the tenant moves in after the due day, that month is due on the day they move in.';

  @override
  String get rentLeave => 'Tenant leaving closes the tenancy on the last day, with the advance returned or kept, or used for rent still owed. They owe nothing after that month, their history stays, and the unit can take a new tenant.';

  @override
  String get rentList => 'The list shows this month for each unit: Paid, Part paid, Not paid or Overdue by 5 days, and an Empty unit. The bottom shows what is expected this month, collected, outstanding and the arrears from earlier months.';

  @override
  String get rentMonths => 'A unit shows its tenant\'s months in a grid, a year to a row: paid in green, late in red, part paid partly filled. Tap a month for what was due and paid.';

  @override
  String get rentReceipt => 'Each payment gets a receipt with the tenant, the unit, the months paid and what is still outstanding. Print it, open it as a PDF, or send it on WhatsApp or by text.';

  @override
  String get rentRecord => 'Tick Also record as Cash In when you collect rent, or Also record as Cash Out on a cost, to write it in a cash book too. Deleting the payment or the cost takes that line away again. The tick stays as you left it the last time.';

  @override
  String get rentRemind => 'Send a reminder writes the tenant a message with what is owed, for WhatsApp, a text or email. Cash Flow sends nothing itself.';

  @override
  String get rentReports => 'Reports in the menu has Collection, month by month what was due, collected and still owed, Arrears, the tenants who owe, and Units, which are let or empty and their rent.';

  @override
  String get rentWhat => 'Add account, then Rent and Tenants, keeps the houses, flats and shops you rent out and the rent from each, month by month. For a hall, tents or a car hired out for a few days, use Bookings and Rentals.';

  @override
  String get reportsAddress => 'Set your name and address in Settings so they appear on printed reports.';

  @override
  String get reportsCategory => 'Entries of one category are one line there, whatever their notes say. The PDF and the CSV have a column for it once an entry has one.';

  @override
  String get reportsInsights => 'Insights starts with the month in a few sentences: what came in and went out, where most of it went, and whether you spent more or less than by this day last month. Under them are monthly charts, your balance, where the money went and the biggest expenses.';

  @override
  String get reportsLimit => 'Set a monthly limit at the top of Insights to see what is left to spend, there and under the period on the main screen. A new month starts from zero. Transfers to your other books are not counted.';

  @override
  String get reportsMonthly => 'Comes back every month in Insights lists what you wrote once in each of the last three months, such as rent. For a reminder, keep it in a Bills, To-do and Subscriptions account.';

  @override
  String get reportsPages => 'Reports in the menu opens these pages. PDF and CSV builds a PDF or CSV for any dates, and Print sends the current view to a printer.';

  @override
  String get reportsSummary => 'Account summary compares all accounts at a glance.';

  @override
  String get savingsAdd => 'Add puts money towards a goal, Withdraw takes it out. Tap any line in its history to change or delete it.';

  @override
  String get savingsCard => 'Each card shows what is saved, what is left and the days left. With a date it says what to save each month; with no date, what you save on average and when you get there at that pace.';

  @override
  String get savingsFamily => 'Shared with family, each goal shows who added what.';

  @override
  String get savingsGoal => 'A goal has a name, a target amount and, if you like, a date, a picture and a colour.';

  @override
  String get savingsNotice => 'You get a notice at 25%, 50%, 75% and when a goal is reached. Mark it finished to keep it as it is.';

  @override
  String get savingsReports => 'Reports in the menu has Progress, how far the goal has come, and Saved by month, what was put in and taken out each month.';

  @override
  String get savingsTrack => 'On track, Behind or Reached says how a goal is doing. The mark on the bar is where you should be by now to make the date.';

  @override
  String get savingsWhat => 'Add account, then Savings Goal, keeps money put aside for things you want, goal by goal.';

  @override
  String get sharingInvite => 'Type their Gmail address, or show them a QR code to scan, and choose Can edit or View only.';

  @override
  String get sharingOpen => 'Open an account in Accounts and choose Share.';

  @override
  String get sharingSend => 'Invites are kept on this device and sent once cloud sync is turned on. The person signs in with that Gmail address, or scans the code, and accepts the invitation; then they see the account and every change.';

  @override
  String get sharingViewers => 'Viewers see every entry, total and change, but cannot change anything.';

  @override
  String get shopCustomers => 'Customers: who owes the shop and whom it owes. Got paid and Paid them record money, and Send a reminder writes the message.';

  @override
  String get shopInstant => 'Instant sale records each scan as a sale at once. Quick sale sells an amount with no product, and loose goods sold by weight can be sold by amount, like Rs 200 of sugar.';

  @override
  String get shopKeys => 'On a computer: / searches, + and - change the last line, F4 holds the ticket, F9 charges.';

  @override
  String get shopLines => 'Every sale, payment and restock also writes a line in the Cash book tab, where rent and other costs go too.';

  @override
  String get shopOverview => 'Overview: sales, profit, best sellers, payment methods, low stock and what is expiring. Open and close the till from the Sell menu to count the cash.';

  @override
  String get shopPay => 'Pay by cash, card, bank transfer or mobile wallet, or choose a customer and sell on credit with a due date.';

  @override
  String get shopProducts => 'Products: prices, cost, wholesale price, stock, minimum stock and expiry dates. Restock adds stock from a supplier, paid now or owed. Count stock corrects it, with a reason.';

  @override
  String get shopReports => 'Reports in the menu has Sales, by day or by month with the profit, Stock, what is low or out and what the stock is worth, and Customer dues, who owes the shop and since when. The cash book reports are there too.';

  @override
  String get shopSales => 'Sales: every receipt, to print, save as PDF or send. Return items, or undo a sale to put its stock back.';

  @override
  String get shopScan => 'Scan with the camera, or plug in a USB or Bluetooth barcode scanner on a computer: it works wherever the cursor is.';

  @override
  String get shopSell => 'Sell: tap products or scan their barcodes to fill the ticket, then press Charge. Type the cash received to see the change.';

  @override
  String get shopUnknown => 'A barcode the shop does not know offers to add it as a new product, with the code filled in.';

  @override
  String get shopWhat => 'Add account, then Shop, is a point of sale with stock, receipts and customers on credit.';

  @override
  String get staffAdd => 'Add employee takes the name, a phone, the role, the salary or the pay for one day, and the day they joined. Someone who has worked for you for a while can have their pay counted from this month, so earlier months are not owed.';

  @override
  String get staffAdvance => 'Give advance records money given now. It comes off one month\'s pay, or a fixed amount each month until it is all taken off.';

  @override
  String get staffDay => 'The pay day icon at the top sets when a month is paid: the last day of the month, or a day early in the next.';

  @override
  String get staffExtra => 'Add bonus, Add deduction and Days absent change the month shown, each with a reason. For a daily wage, add the days worked.';

  @override
  String get staffMonth => 'A month\'s pay is the salary less advances, deductions and days absent, plus bonuses. Joining or leaving in the middle of a month pays for the days worked in it.';

  @override
  String get staffPay => 'Pay salary starts from what is owed. Pay less and the rest is carried to the next month; pay more and it comes off the next month. Pay everyone pays all still owed at once.';

  @override
  String get staffRaise => 'Raise salary changes the pay from a chosen month; earlier months keep the old amount. Employee leaving keeps their history and shows what is owed either way.';

  @override
  String get staffRecord => 'Each payment and advance can also be a Cash Out line in an Expense Tracker or Shop. Taking it back here takes the line away too.';

  @override
  String get staffReports => 'Reports in the menu has Payroll, a month of each employee\'s salary, bonus, deductions, advance, paid and left (tap a name for the salary slip), and Advances, what each employee still owes back.';

  @override
  String get staffSlip => 'The salary slip shows the salary, each addition and deduction, the net payable and what was paid. Print it, open it as a PDF or send it.';

  @override
  String get staffWhat => 'Add account, then Staff and Salary, keeps what you pay the people who work for you: on a monthly salary, or a daily wage for the days worked.';

  @override
  String get tailorCustomer => 'A customer needs only a name. Each gets a number to write on the cloth and in your paper book. Man, woman or child chooses the figure in the pictures. If two phones give the same number while offline, the later one is marked, and one tap gives it the next number.';

  @override
  String get tailorKept => 'An order keeps the measurements it was made with, also when you take new ones later.';

  @override
  String get tailorMeasure => 'Take measurements goes through a garment one measurement at a time. The picture shows where the tape goes, with a line on how to take it. The keys ¼, ½ and ¾ add a part of an inch, and the other unit is shown beside the number. On a wide screen the whole list is on the left, and Enter goes to the next.';

  @override
  String get tailorMove => 'Move each garment on with one tap: Cutting, Stitching, Ready. Deliver shows what is still to pay and can receive it in the same step. Clothes can be given with a balance left; it stays owed.';

  @override
  String get tailorOld => 'New measurements start from the last ones and never replace them. Each set stays with its date, and what changed is shown. Any measurement can be left empty.';

  @override
  String get tailorOrder => 'New order takes the customer, the garments with how many and the price, whose measurements, the style and the cloth, then the delivery day. Each day shows how many pieces are already promised for it. Add a trial day, Urgent, a discount and the advance if there are any.';

  @override
  String get tailorPapers => 'The receipt has the garments, prices, balance and delivery day, and no measurements. The work slip is for the one who cuts and sews: large measurements, style and note, with no price and no phone number. Measurement card is for a customer who asks for their own numbers. Send each as a picture or a PDF, print it on A5 or an 80 mm roll, or save it.';

  @override
  String get tailorPay => 'Receive payment takes money for one order, or from a customer with several: the oldest is paid first. Tick Also record in a cash book to write it as Cash In.';

  @override
  String get tailorRemind => 'Send a reminder writes the customer that their clothes are ready with the balance, that the trial is near, or what they owe.';

  @override
  String get tailorReports => 'Reports in the menu has Orders, month by month, Work, the pieces to make by day, Garments and Dues.';

  @override
  String get tailorScreen => 'The main screen shows what is to deliver today, late, on trial and ready, then the orders by delivery day. Search finds a customer by name, phone or number.';

  @override
  String get tailorStart => 'Set up the shop once: its name for the receipts, inches or centimetres, and which garments you make with your usual price for each. Garments and measurements, in the three dot menu, changes them later: add, rename, switch off or drag to another place.';

  @override
  String get tailorWhat => 'Add account, then Tailor, keeps your customers\' measurements, the orders with their delivery days, and who still owes. Cloth you sell from stock belongs in a Shop account beside it, the pay of helpers in Staff and Salary, and a formal invoice for other work in Invoices.';

  @override
  String get todayAfford => 'Can I afford it opens your Bills, To-do and Subscriptions account, where the answer is.';

  @override
  String get todayCash => 'Cash in hand is the balance of all your cash books, with what came in and went out today. Each currency has its own sum.';

  @override
  String get todayDue => 'Under it is what is due in every account: late, today, in the next 7 days and in the next 30 days. Tap a row to open it.';

  @override
  String get todayShort => 'When you have less cash than there is to pay, late and in the next 7 days, a line says how much you are short. Money to collect is shown apart, because it may not come.';

  @override
  String get todayView => 'It also lists accounts that you can only view. Nothing is written on this page.';

  @override
  String get todayWhere => 'Today is the first row of the menu, in every account. It shows all your accounts on one page.';

  @override
  String get transfersBoth => 'It writes a Cash Out and a matching Cash In. Changing one side changes both.';

  @override
  String get transfersOpen => 'Transfer money, in the More menu of a cash book or in its Options in Accounts, moves money from one cash book to another.';

  @override
  String get transfersTitle => 'Transfers';

  @override
  String using(String type) {
    return 'Using $type';
  }

  @override
  String version(String number) {
    return 'Version $number';
  }

  @override
  String get videoAll => 'All videos';

  @override
  String get videoGeneral => 'General video';

  @override
  String get videoGeneralText => 'The whole app and its account types';

  @override
  String get videoMissing => 'There is no video here yet.';

  @override
  String get videoOffline => 'The video needs internet.';

  @override
  String get videoVoice => 'The voice in this video is made by a computer.';

  @override
  String get videoYouTube => 'Open in YouTube';
}
