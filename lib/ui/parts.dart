import 'package:flutter/widgets.dart';

import '../data/models/models.dart';
import '../state/analytics.dart';
import 'bills/bills_home.dart' deferred as bills;
import 'bookings/bookings_home.dart' deferred as bookings;
import 'bus/bus_home.dart' deferred as bus;
import 'clinic/clinic_home.dart' deferred as clinic;
import 'committee/committee_home.dart' deferred as committee;
import 'debt/debt_home.dart' deferred as debt;
import 'fees/fees_home.dart' deferred as fees;
import 'grocery/grocery_home.dart' deferred as grocery;
import 'group/group_home.dart' deferred as group;
import 'guide/guide_controller.dart';
import 'guide/guide_layer.dart' deferred as guide;
import 'guide/spot.dart';
import 'help/help_page.dart' deferred as help;
import 'instalments/instalments_home.dart' deferred as instalments;
import 'invoices/invoices_home.dart' deferred as invoices;
import 'help/how_to_use_page.dart' deferred as how_to;
import 'help/video_page.dart' deferred as video;
import 'legal/privacy_policy_page.dart' deferred as privacy;
import 'pay/how_to_pay_page.dart' deferred as pay;
import 'rent/rent_home.dart' deferred as rent;
import 'reports/charts.dart' deferred as charts;
import 'reports/pdf_door.dart';
import 'reports/report_pages.dart' deferred as reports;
import 'reports/type_report_page.dart' deferred as type_report;
import 'savings/savings_home.dart' deferred as savings;
import 'sharing/invite_qr.dart' deferred as invite_qr;
import 'sharing/invite_scan.dart' deferred as invite_scan;
import 'shop/camera_scanner.dart' deferred as camera;
import 'shop/shop_home.dart' deferred as shop;
import 'staff/staff_home.dart' deferred as staff;
import 'tailor/tailor_home.dart' deferred as tailor;
import 'today/today_page.dart' deferred as today;
import 'widgets/part.dart';

/// Every piece the web fetches when first used. Show one with `PartView`, or wait for it with `loadPart`, before calling its builder here.
final typeParts = <AccountType, Part>{
  AccountType.debt: Part(debt.loadLibrary, () => debt.debtTexts),
  AccountType.savings: Part(savings.loadLibrary, () => savings.savingsTexts),
  AccountType.committee: Part(committee.loadLibrary, () => committee.committeeTexts),
  AccountType.bills: Part(bills.loadLibrary, () => bills.billsTexts),
  AccountType.group: Part(group.loadLibrary, () => group.groupTexts),
  // Its customers are shown with the screens of the Debt Tracker.
  AccountType.shop: Part(shop.loadLibrary, () => shop.shopTexts, () => shop.debtTexts),
  AccountType.rent: Part(rent.loadLibrary, () => rent.rentTexts),
  AccountType.fees: Part(fees.loadLibrary, () => fees.feesTexts),
  AccountType.staff: Part(staff.loadLibrary, () => staff.staffTexts),
  AccountType.invoices: Part(invoices.loadLibrary, () => invoices.invoicesTexts),
  AccountType.grocery: Part(grocery.loadLibrary, () => grocery.groceryTexts),
  AccountType.bookings: Part(bookings.loadLibrary, () => bookings.bookingsTexts),
  AccountType.clinic: Part(clinic.loadLibrary, () => clinic.clinicTexts),
  AccountType.bus: Part(bus.loadLibrary, () => bus.busTexts),
  AccountType.tailor: Part(tailor.loadLibrary, () => tailor.tailorTexts),
  AccountType.instalments: Part(instalments.loadLibrary, () => instalments.instalmentsTexts),
};

/// The Expense Tracker is not here: it opens with the app.
Widget typeHome(AccountType type) => switch (type) {
  AccountType.debt => debt.DebtHome(),
  AccountType.savings => savings.SavingsHome(),
  AccountType.committee => committee.CommitteeHome(),
  AccountType.bills => bills.BillsHome(),
  AccountType.group => group.GroupHome(),
  AccountType.shop => shop.ShopHome(),
  AccountType.rent => rent.RentHome(),
  AccountType.fees => fees.FeesHome(),
  AccountType.staff => staff.StaffHome(),
  AccountType.invoices => invoices.InvoicesHome(),
  AccountType.grocery => grocery.GroceryHome(),
  AccountType.bookings => bookings.BookingsHome(),
  AccountType.clinic => clinic.ClinicHome(),
  AccountType.bus => bus.BusHome(),
  AccountType.tailor => tailor.TailorHome(),
  AccountType.instalments => instalments.InstalmentsHome(),
  AccountType.expense => throw ArgumentError.value(type),
};

/// A type's own report pages come with its part, in [typeParts]; [typeReportPart] only finds the page for an address.
Widget typeReport(AccountType type, String name) => switch (type) {
  AccountType.debt => debt.debtReport(name),
  AccountType.savings => savings.savingsReport(name),
  AccountType.committee => committee.committeeReport(name),
  AccountType.bills => bills.billsReport(name),
  AccountType.group => group.groupReport(name),
  AccountType.shop => shop.shopReport(name),
  AccountType.rent => rent.rentReport(name),
  AccountType.fees => fees.feeReport(name),
  AccountType.staff => staff.staffReport(name),
  AccountType.invoices => invoices.invoiceReport(name),
  AccountType.grocery => grocery.groceryReport(name),
  AccountType.bookings => bookings.bookingReport(name),
  AccountType.clinic => clinic.clinicReport(name),
  AccountType.bus => bus.busReport(name),
  AccountType.tailor => tailor.tailorReport(name),
  AccountType.instalments => instalments.instalmentReport(name),
  AccountType.expense => throw ArgumentError.value(type),
};

final guidePart = Part(guide.loadLibrary);
Widget guideLayer(GuideController controller, GlobalKey app) => guide.GuideLayer(controller, app);

/// The walkthrough of a type comes with its own part; that of the cash book, which has none, with [guidePart].
List<GuideStep> typeGuide(AccountType type) => switch (type) {
  AccountType.expense => guide.expenseGuide,
  AccountType.debt => debt.debtGuide,
  AccountType.shop => shop.shopGuide,
  AccountType.savings => savings.savingsGuide,
  AccountType.committee => committee.committeeGuide,
  AccountType.bills => bills.billsGuide,
  AccountType.group => group.groupGuide,
  AccountType.rent => rent.rentGuide,
  AccountType.fees => fees.feesGuide,
  AccountType.staff => staff.staffGuide,
  AccountType.invoices => invoices.invoicesGuide,
  AccountType.grocery => grocery.groceryGuide,
  AccountType.bookings => bookings.bookingsGuide,
  AccountType.clinic => clinic.clinicGuide,
  AccountType.bus => bus.busGuide,
  AccountType.tailor => tailor.tailorGuide,
  AccountType.instalments => instalments.instalmentsGuide,
};

final typeReportPart = Part(type_report.loadLibrary);
Widget typeReportPage(String name) => type_report.TypeReportPage(name: name);

final todayPart = Part(today.loadLibrary, () => today.todayTexts);
Widget todayPage() => today.TodayPage();

final reportsPart = Part(reports.loadLibrary);
Widget insightsPage() => reports.InsightsPage();
Widget accountSummaryPage() => reports.AccountSummaryPage();
Widget allTransactionsPage() => reports.AllTransactionsPage();
Widget reportsPage() => reports.ReportsPage();

final chartsPart = Part(charts.loadLibrary);
Widget inOutBarChart(List<Bucket> buckets, {required double height, bool numbers = true}) =>
    charts.InOutBarChart(buckets: buckets, height: height, numbers: numbers);

final helpPart = Part(help.loadLibrary, () => help.helpTexts);
Widget helpPage() => help.HelpPage();

final howToPart = Part(how_to.loadLibrary, () => how_to.helpTexts);
Widget howToUsePage() => how_to.HowToUsePage();

final videoPart = Part(video.loadLibrary, () => video.helpTexts);
Widget videoPage(String code) => video.VideoPage(code);

final privacyPart = Part(privacy.loadLibrary);
Widget privacyPolicyPage() => privacy.PrivacyPolicyPage();

final inviteQrPart = Part(invite_qr.loadLibrary);
Widget inviteQrDialog(Account account, AccountRole role) => invite_qr.InviteQrDialog(account: account, role: role);

final inviteScanPart = Part(invite_scan.loadLibrary);
Widget inviteScanPage() => invite_scan.InviteScanPage();

final cameraScanPart = Part(camera.loadLibrary);
Widget cameraScanner(
  Future<String?> Function(String code) onCode, {
  required String title,
  required String hint,
  bool exactQr = false,
  String? noCamera,
}) => camera.CameraScanner(onCode: onCode, title: title, hint: hint, exactQr: exactQr, noCamera: noCamera);

final payPart = Part(pay.loadLibrary, () => pay.payTexts);
Widget howToPayPage(Account account) => pay.HowToPayPage(account: account);

/// Phones and desktops have every part inside the app, so this takes no time there and nothing ever waits on a loader.
Future<void> warmParts() => Future.wait([
  for (final part in [
    ...typeParts.values,
    todayPart,
    reportsPart,
    typeReportPart,
    chartsPart,
    helpPart,
    howToPart,
    videoPart,
    guidePart,
    privacyPart,
    inviteQrPart,
    inviteScanPart,
    cameraScanPart,
    payPart,
    Pdf.part,
  ])
    part.load(),
]);
