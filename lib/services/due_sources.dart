import '../data/models/models.dart';
import '../state/bills.dart' deferred as bills;
import '../state/bookings.dart' deferred as bookings;
import '../state/bus.dart' deferred as bus;
import '../state/clinic.dart' deferred as clinic;
import '../state/committee.dart' deferred as committee;
import '../state/debts.dart' deferred as debts show debtsDue;
import '../state/fees.dart' deferred as fees;
import '../state/instalments.dart' deferred as instalments;
import '../state/invoices.dart' deferred as invoices;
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
  (AccountType.debt, (repo, {forToday = false}) async {
    await debts.loadLibrary();
    return debts.debtsDue(repo, forToday: forToday);
  }),
  (AccountType.shop, (repo, {forToday = false}) async {
    await shop.loadLibrary();
    return shop.shopDue(repo, forToday: forToday);
  }),
  (AccountType.savings, (repo, {forToday = false}) async {
    await savings.loadLibrary();
    return savings.savingsDue(repo, forToday: forToday);
  }),
  (AccountType.committee, (repo, {forToday = false}) async {
    await committee.loadLibrary();
    return committee.committeeDue(repo, forToday: forToday);
  }),
  (AccountType.bills, (repo, {forToday = false}) async {
    await bills.loadLibrary();
    return bills.billsDue(repo, forToday: forToday);
  }),
  (AccountType.bills, (repo, {forToday = false}) async {
    await todo.loadLibrary();
    return todo.todoDue(repo, forToday: forToday);
  }),
  (AccountType.rent, (repo, {forToday = false}) async {
    await rent.loadLibrary();
    return rent.rentDue(repo, forToday: forToday);
  }),
  (AccountType.fees, (repo, {forToday = false}) async {
    await fees.loadLibrary();
    return fees.feesDue(repo, forToday: forToday);
  }),
  (AccountType.staff, (repo, {forToday = false}) async {
    await staff.loadLibrary();
    return staff.staffDue(repo, forToday: forToday);
  }),
  (AccountType.invoices, (repo, {forToday = false}) async {
    await invoices.loadLibrary();
    return invoices.invoicesDue(repo, forToday: forToday);
  }),
  (AccountType.bookings, (repo, {forToday = false}) async {
    await bookings.loadLibrary();
    return bookings.bookingsDue(repo, forToday: forToday);
  }),
  (AccountType.clinic, (repo, {forToday = false}) async {
    await clinic.loadLibrary();
    return clinic.clinicDue(repo, forToday: forToday);
  }),
  (AccountType.bus, (repo, {forToday = false}) async {
    await bus.loadLibrary();
    return bus.busDue(repo, forToday: forToday);
  }),
  (AccountType.tailor, (repo, {forToday = false}) async {
    await tailor.loadLibrary();
    return tailor.tailorDue(repo, forToday: forToday);
  }),
  (AccountType.instalments, (repo, {forToday = false}) async {
    await instalments.loadLibrary();
    return instalments.instalmentsDue(repo, forToday: forToday);
  }),
];
