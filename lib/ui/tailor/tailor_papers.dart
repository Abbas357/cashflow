import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/models.dart';
import '../../l10n/tailor_texts.dart';
import '../../state/settings_controller.dart';
import '../../state/tailor_controller.dart';
import '../../state/tailor_paper.dart';
import '../reports/drawn_sheet.dart';
import '../reports/paper_page.dart';

String _country(BuildContext context) => context.read<SettingsController>().country ?? '';

Future<void> _show(BuildContext context, String title, List<Sheet> sheets, {String? message, Person? to}) async {
  final paper = await sheetPaper(title, sheets, by: context.read<TailorController>().shop, message: message, to: to);
  if (context.mounted) await openPaper(context, paper);
}

/// For the customer: never a measurement or an identity card number.
Future<void> showOrderReceipt(BuildContext context, OrderState o) {
  final c = context.read<TailorController>();
  final pay = c.ledger.payOf(c.accountId);
  return _show(
    context,
    tailorWords.paperReceiptTitle(o.number),
    [orderReceipt(o, c.book, shop: c.shop, pay: pay)],
    message: orderText(o, c.shop, footer: c.book.settings.footer, pay: pay),
    to: o.person,
  );
}

/// For the one who cuts and sews: never a price, a phone number or an identity card number.
Future<void> showWorkSlips(BuildContext context, OrderState o, {String? itemId}) =>
    _show(context, tailorWords.paperSlipTitle(o.number), workSlips(o, context.read<TailorController>().book, country: _country(context), itemId: itemId));

Future<void> showMeasurementCard(BuildContext context, ClientState client, {String? garmentId}) {
  final c = context.read<TailorController>();
  return _show(
    context,
    tailorWords.paperCardTitle(client.name),
    measurementCards(client, c.book, shop: c.shop, country: _country(context), garmentId: garmentId),
    to: client.person,
  );
}
