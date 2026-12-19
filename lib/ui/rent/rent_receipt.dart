import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../services/receipt_pdf.dart';
import '../../state/rent_controller.dart';
import '../../state/settings_controller.dart';
import '../people/send_reminder.dart';
import '../reports/report_actions.dart';
import '../widgets/common.dart';
import 'rent_widgets.dart';

/// The receipt for one payment, with what it can be turned into.
MoneyReceipt? receiptOf(BuildContext context, String tenancyId, String paymentId) {
  final rent = context.read<RentController>();
  final settings = context.read<SettingsController>();
  final t = rent.tenancy(tenancyId);
  final p = t?.payment(paymentId);
  if (t == null || p == null) return null;
  return rentReceipt(
    t,
    p,
    unit: rent.book.unitOf(t.id),
    issuer: rent.ledger.current?.name ?? 'Rent receipt',
    issuerLines: [settings.name, settings.address, settings.phone],
  );
}

/// Shows the receipt for a payment: print it, open it as a PDF to save or
/// share, or send it to the tenant. [fresh] is a payment just collected.
Future<void> showRentReceipt(
  BuildContext context, {
  required String tenancyId,
  required String paymentId,
  bool fresh = false,
}) {
  final rent = context.read<RentController>();
  final settings = context.read<SettingsController>();
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: rent),
        ChangeNotifierProvider.value(value: settings),
      ],
      child: _ReceiptSheet(tenancyId: tenancyId, paymentId: paymentId, fresh: fresh),
    ),
  );
}

class _ReceiptSheet extends StatelessWidget {
  final String tenancyId;
  final String paymentId;
  final bool fresh;

  const _ReceiptSheet({required this.tenancyId, required this.paymentId, required this.fresh});

  Future<void> _delete(BuildContext context) async {
    final rent = context.read<RentController>();
    final p = rent.tenancy(tenancyId)?.payment(paymentId);
    if (p == null) return;
    final ok = await confirm(
      context,
      title: 'Delete this payment?',
      message: '${Fmt.money(p.amount)} on ${Fmt.dayShort(p.occurredAt)} no longer counts, and the months it paid are owed again.',
    );
    if (!ok || !context.mounted) return;
    Navigator.pop(context);
    await rent.deletePayment(p);
  }

  @override
  Widget build(BuildContext context) {
    final rent = context.watch<RentController>();
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final r = receiptOf(context, tenancyId, paymentId);
    if (r == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: EmptyState(icon: Icons.receipt_outlined, title: 'Payment deleted', message: 'This payment no longer counts.'),
      );
    }
    final tenant = rent.tenancy(tenancyId)?.person;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (fresh)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_rounded, color: c.inText),
                    const SizedBox(width: 8),
                    Expanded(child: Text('Rent collected: ${Fmt.money(r.amount)}', style: t.titleMedium)),
                  ],
                ),
              ),
            ReceiptCard(receipt: r),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 46)),
                    onPressed: () async {
                      final bytes = await ReceiptPdf.build(r);
                      await Printing.layoutPdf(name: '${r.title} ${r.number}', onLayout: (_) async => bytes);
                    },
                    icon: const Icon(Icons.print_outlined, size: 18),
                    label: const Text('Print'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(minimumSize: const Size(0, 46)),
                    onPressed: () async {
                      final bytes = await ReceiptPdf.build(r);
                      if (context.mounted) await ReportActions.previewPdf(context, bytes, '${r.title} ${r.number}');
                    },
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                    label: const Text('PDF'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 46),
                      backgroundColor: rentColors(context).add,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => showSendReminder(
                      context,
                      person: tenant,
                      message: r.text,
                      subject: '${r.title} ${r.number}',
                      title: 'Send the receipt',
                      country: context.read<SettingsController>().country,
                    ),
                    icon: const Icon(Icons.send_outlined, size: 18),
                    label: const Text('Send'),
                  ),
                ),
              ],
            ),
            if (rent.canEdit && !fresh)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => _delete(context),
                  style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                  label: const Text('Delete payment'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A receipt drawn as a slip of paper, as it prints.
class ReceiptCard extends StatelessWidget {
  final MoneyReceipt receipt;

  const ReceiptCard({super.key, required this.receipt});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final r = receipt;
    Widget line(String a, String b, {TextStyle? style}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(a, style: style ?? t.bodyMedium)),
          const SizedBox(width: 12),
          Text(b, style: moneyStyle(style ?? t.bodyMedium, weight: style?.fontWeight ?? FontWeight.w500)),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        border: Border.all(color: c.hairline),
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(r.issuer, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(r.title.toUpperCase(), style: t.labelMedium?.copyWith(letterSpacing: 1, fontWeight: FontWeight.w700)),
                  Text('${r.number}  ·  ${Fmt.dayShort(r.date)}', style: t.labelSmall?.copyWith(color: c.muted)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: 'Received from ', style: TextStyle(color: c.muted)),
                TextSpan(text: r.payer, style: const TextStyle(fontWeight: FontWeight.w700)),
                if (r.about.isNotEmpty) ...[
                  TextSpan(text: '\nFor ', style: TextStyle(color: c.muted)),
                  TextSpan(text: r.about, style: const TextStyle(fontWeight: FontWeight.w600)),
                ],
              ],
            ),
            style: t.bodyMedium,
          ),
          Divider(height: 20, color: c.hairline),
          for (final (label, value) in r.lines) line(label, Fmt.money(value)),
          Divider(height: 20, color: c.hairline),
          line('Total received', Fmt.money(r.amount), style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: c.inText)),
          line(
            'Still outstanding',
            Fmt.money(r.outstanding),
            style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: r.outstanding >= 0.005 ? c.outText : null),
          ),
          if (r.outstanding >= 0.005 && r.outstandingFor.isNotEmpty)
            Text('For ${r.outstandingFor}', style: t.bodySmall?.copyWith(color: c.muted)),
          if (r.outstanding < 0.005 && r.paidUpTo != null)
            Text('Paid up to ${r.paidUpTo}', style: t.bodySmall?.copyWith(color: c.muted)),
          if (r.note.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text('Note: ${r.note}', style: t.bodySmall),
          ],
        ],
      ),
    );
  }
}
