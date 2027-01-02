import '../data/models/models.dart';
import '../state/bills.dart' deferred as bills;
import '../state/bookings.dart' deferred as bookings;
import '../state/bus.dart' deferred as bus;
import '../state/clinic.dart' deferred as clinic;
import '../state/committee.dart' deferred as committee;
import '../state/day_note.dart' deferred as note;
import '../state/debts.dart' deferred as debts show debtsDue;
import '../state/fees.dart' deferred as fees;
import '../state/instalments.dart' deferred as instalments;
import '../state/invoices.dart' deferred as invoices;
import '../state/ledger_controller.dart';
import '../state/rent.dart' deferred as rent;
import '../state/savings.dart' deferred as savings;
import '../state/shop.dart' deferred as shop;
import '../state/staff.dart' deferred as staff;
import '../state/tailor.dart' deferred as tailor;
import '../state/todo.dart' deferred as todo;
import 'reminders.dart';

/// What can be due, by account type. On the web a type's code is fetched only when it is asked for a reminder.
/// A type can have two, so that one that cannot be read does not silence the other.
final dueSources = <(AccountType, DueSource)>[
  (AccountType.debt, (repo, {ask = const DueAsk()}) async {
    await debts.loadLibrary();
    return debts.debtsDue(repo, ask: ask);
  }),
  (AccountType.shop, (repo, {ask = const DueAsk()}) async {
    await shop.loadLibrary();
    return shop.shopDue(repo, ask: ask);
  }),
  (AccountType.savings, (repo, {ask = const DueAsk()}) async {
    await savings.loadLibrary();
    return savings.savingsDue(repo, ask: ask);
  }),
  (AccountType.committee, (repo, {ask = const DueAsk()}) async {
    await committee.loadLibrary();
    return committee.committeeDue(repo, ask: ask);
  }),
  (AccountType.bills, (repo, {ask = const DueAsk()}) async {
    await bills.loadLibrary();
    return bills.billsDue(repo, ask: ask);
  }),
  (AccountType.bills, (repo, {ask = const DueAsk()}) async {
    await todo.loadLibrary();
    return todo.todoDue(repo, ask: ask);
  }),
  (AccountType.rent, (repo, {ask = const DueAsk()}) async {
    await rent.loadLibrary();
    return rent.rentDue(repo, ask: ask);
  }),
  (AccountType.fees, (repo, {ask = const DueAsk()}) async {
    await fees.loadLibrary();
    return fees.feesDue(repo, ask: ask);
  }),
  (AccountType.staff, (repo, {ask = const DueAsk()}) async {
    await staff.loadLibrary();
    return staff.staffDue(repo, ask: ask);
  }),
  (AccountType.invoices, (repo, {ask = const DueAsk()}) async {
    await invoices.loadLibrary();
    return invoices.invoicesDue(repo, ask: ask);
  }),
  (AccountType.bookings, (repo, {ask = const DueAsk()}) async {
    await bookings.loadLibrary();
    return bookings.bookingsDue(repo, ask: ask);
  }),
  (AccountType.clinic, (repo, {ask = const DueAsk()}) async {
    await clinic.loadLibrary();
    return clinic.clinicDue(repo, ask: ask);
  }),
  (AccountType.bus, (repo, {ask = const DueAsk()}) async {
    await bus.loadLibrary();
    return bus.busDue(repo, ask: ask);
  }),
  (AccountType.tailor, (repo, {ask = const DueAsk()}) async {
    await tailor.loadLibrary();
    return tailor.tailorDue(repo, ask: ask);
  }),
  (AccountType.instalments, (repo, {ask = const DueAsk()}) async {
    await instalments.loadLibrary();
    return instalments.instalmentsDue(repo, ask: ask);
  }),
];

/// Fetched only once the note at the end of the day is on.
Future<List<(DateTime, String?)>> dayNotes(LedgerController ledger, DateTime from) async {
  await note.loadLibrary();
  return note.dayNotesOf(ledger, from);
}
