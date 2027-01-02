import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../data/models/models.dart';
import '../../l10n/shared_texts.dart';
import '../../services/paper.dart';
import '../../services/receipt.dart';
import '../../services/report.dart';
import '../../services/report_table.dart';
import '../../state/booking_paper.dart';
import '../../state/bus_paper.dart';
import '../../state/invoice_paper.dart';
import '../../state/open_thing.dart';
import '../../state/sheet.dart';
import '../widgets/part.dart';
import 'pdf_room.dart' deferred as room;

typedef PdfMaker = Future<Uint8List> Function();

/// The one way to `pdf`, `printing` and `image`: nothing else imports them, so the web fetches them when a button here is first pressed.
class Pdf {
  Pdf._();

  static final part = Part(room.loadLibrary);

  static Future<void> print(BuildContext context, String name, PdfMaker make) async {
    if (!await loadPart(context, part)) return;
    final bytes = await make();
    await room.printPdf(name, bytes);
  }

  static Future<void> preview(BuildContext context, String title, PdfMaker make) async {
    if (!await loadPart(context, part)) return;
    final bytes = await make();
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: thingPageRoute),
        builder: (_) => room.PdfPreviewPage(bytes: bytes, title: title, fileName: '${slug(title)}.pdf'),
      ),
    );
  }

  /// The name of a file. A title without one Latin letter leaves nothing to name it by.
  static String slug(String s) {
    final name = s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_|_$'), '');
    return name.isEmpty ? 'cash_flow' : name;
  }

  /// The fonts of a PDF have Latin letters only; a paper with any other goes in as it is drawn.
  static bool writes(String words) => words.runes.every((r) => r < 0x100);

  static PdfMaker report({
    required String title,
    required String periodLabel,
    required ReportProfile profile,
    required List<ReportSection> sections,
    bool includeSummary = false,
    SharedTexts? say,
  }) => () => room.PdfReport.build(
    title: title,
    periodLabel: periodLabel,
    profile: profile,
    sections: sections,
    includeSummary: includeSummary,
    say: say,
  );

  static PdfMaker doc(ReportDoc report, ReportProfile profile) => () => room.PdfReport.doc(report, profile);

  static PdfMaker receipt(MoneyReceipt receipt) => () => room.ReceiptPdf.build(receipt);

  static PdfMaker shopReceipt({
    required String shopName,
    required ShopDetails details,
    required ShopSale sale,
    String? customer,
    PayDetails? pay,
  }) => () => room.ShopPdf.receipt(shopName: shopName, details: details, sale: sale, customer: customer, pay: pay);

  static PdfMaker shopLabels(List<({ShopProduct product, int copies})> items) => () => room.ShopPdf.labels(items);

  static PdfMaker invoice(InvoicePaper paper) => () => room.InvoicePdf.invoice(paper);

  static PdfMaker invoiceStatement(CustomerStatement statement) => () => room.InvoicePdf.statement(statement);

  static PdfMaker booking(BookingPaper paper) => () => room.BookingPdf.paper(paper);

  static PdfMaker busTicket(BusTicketPaper paper, {required Uint8List logo, bool roll = false}) =>
      () => room.BusPdf.ticket(paper, logo: logo, roll: roll);

  static PdfMaker busPassengers(PassengerListPaper paper, {required Uint8List logo}) => () => room.BusPdf.passengers(paper, logo: logo);

  /// A page for each; on a roll, a strip for each.
  static PdfMaker sheets(String title, List<Sheet> sheets, {required String by, required Uint8List logo, bool roll = false}) =>
      () => room.SheetPdf.build(title, sheets, by: by, logo: logo, roll: roll);

  static PdfMaker drawn(String title, List<DrawnPage> pages, PaperSize size) => () => room.PicturePdf.build(title, pages, size);
}
