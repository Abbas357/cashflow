import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../l10n/bookings_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/booking_controller.dart';
import '../../state/ledger_controller.dart';
import '../../state/open_thing.dart';
import '../dues/cash_book_choice.dart';
import '../people/send_reminder.dart';
import '../reports/pdf_door.dart';
import '../widgets/common.dart';
import 'booking_form.dart';
import 'booking_widgets.dart';
import 'close_forms.dart';
import 'receive_form.dart';

void openBookingPage(BuildContext context, String bookingId) {
  final c = context.read<BookingController>();
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: thingPageRoute),
      builder: (_) => ChangeNotifierProvider.value(value: c, child: BookingPage(bookingId: bookingId)),
    ),
  );
}

class BookingPage extends StatelessWidget {
  final String bookingId;

  const BookingPage({super.key, required this.bookingId});

  @override
  Widget build(BuildContext context) {
    final b = context.watch<BookingController>().booking(bookingId);
    return Scaffold(
      appBar: AppBar(title: Text(b == null ? bookingsWords.booking : bookingsWords.bookingNumbered(bookingNumber(b.id)))),
      body: BookingPane(bookingId: bookingId, onGone: () => Navigator.of(context).maybePop()),
    );
  }
}

BookingPaper paperOf(BuildContext context, BookingState b) =>
    bookingPaper(
      b,
      issuer: context.read<BookingController>().name,
      issuerLines: issuerLines(context),
      pay: context.read<LedgerController>().payOf(b.booking.accountId),
    );

class BookingPane extends StatelessWidget {
  final String bookingId;
  final VoidCallback onGone;

  const BookingPane({super.key, required this.bookingId, required this.onGone});

  Future<void> _handOver(BuildContext context, BookingState b) async {
    final count = b.lines.fold(0, (s, l) => s + l.quantity);
    final ok = await confirm(
      context,
      title: bookingsWords.paneHandOverTitle,
      message: b.timed
          ? bookingsWords.paneHandOverTextAt(count, b.things, b.name, Fmt.dayShort(b.ends), Fmt.time(b.ends))
          : bookingsWords.paneHandOverText(count, b.things, b.name, Fmt.dayShort(b.ends)),
      confirmLabel: bookingsWords.paneHandOver,
      destructive: false,
    );
    if (ok && context.mounted) await context.read<BookingController>().handOver(b.booking, DateTime.now());
  }

  Future<void> _returned(BuildContext context, BookingState b) async {
    final done = await openReturnForm(context, b.id);
    if (!done || !context.mounted) return;
    final now = context.read<BookingController>().booking(b.id);
    if (now != null) await Pdf.preview(context, '${bookingsWords.finalBill} ${bookingNumber(now.id)}', Pdf.booking(paperOf(context, now)));
  }

  void _send(BuildContext context, BookingState b) {
    final p = paperOf(context, b);
    showSendReminder(
      context,
      person: b.person,
      title: p.finalBill ? bookingsWords.paneSendBill : bookingsWords.paneSendSlip,
      subject: '${p.title} ${p.number}',
      message: p.text,
    );
  }

  void _remind(BuildContext context, BookingState b) => showSendReminder(
    context,
    person: b.person,
    subject: bookingsWords.bookingNumbered(bookingNumber(b.id)),
    message: bookingAskText(
      b,
      context.read<BookingController>().name,
      pay: context.read<LedgerController>().payOf(b.booking.accountId),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final c = context.watch<BookingController>();
    final b = c.booking(bookingId);
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    if (b == null) {
      return EmptyState(icon: Icons.event_busy_outlined, title: bookingsWords.notHere, message: bookingsWords.bookingGone);
    }
    final bk = b.booking;
    final edit = c.canEdit;
    final receipts = c.book.receipts.where((r) => r.booking.id == b.id).toList();
    final backs = b.payments.where((p) => p.kind == BookingPayKind.depositBack || p.kind == BookingPayKind.refund).toList();
    final colors = bookingColors(context);

    Widget action(IconData icon, String label, VoidCallback onTap, {bool filled = false, Color? color}) => filled
        ? FilledButton.icon(
            onPressed: onTap,
            style: FilledButton.styleFrom(backgroundColor: color),
            icon: Icon(icon, size: 18),
            label: Text(label),
          )
        : OutlinedButton.icon(onPressed: onTap, icon: Icon(icon, size: 18), label: Text(label));

    Widget fact(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: cash.muted),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: t.bodyMedium)),
        ],
      ),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BookingBadge(b, size: 50),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(b.name, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                  Text(bookingNumber(b.id), style: t.bodySmall?.copyWith(color: cash.muted)),
                  const SizedBox(height: 6),
                  BookingStatusPill(b),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(Fmt.money(b.value), style: moneyStyle(t.titleLarge, weight: FontWeight.w800)),
                if (b.live)
                  Text(
                    b.owing ? bookingsWords.paneToCollect(Fmt.money(b.balance)) : bookingsWords.paidInFull,
                    style: t.bodySmall?.copyWith(color: b.owing ? cash.outText : cash.inText, fontWeight: FontWeight.w600),
                  )
                else
                  Text(bookingsWords.paneKeptOf(Fmt.money(b.total)), style: t.bodySmall?.copyWith(color: cash.muted)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        fact(Icons.event_outlined, '${b.when}${texts.comma}${lengthText(b.length, timed: b.timed)}'),
        if (bk.place.trim().isNotEmpty) fact(Icons.place_outlined, bk.place.trim()),
        if (b.person?.phone.isNotEmpty ?? false) fact(Icons.phone_outlined, b.person!.phone),
        if (bk.outAt != null) fact(Icons.local_shipping_outlined, bookingsWords.paneHandedOver(Fmt.dayShort(bk.outAt!))),
        if (bk.returnedAt != null) fact(Icons.assignment_turned_in_outlined, bookingsWords.paneReturnedOn(Fmt.dayShort(bk.returnedAt!))),
        if (bk.cancelledAt != null) fact(Icons.event_busy_outlined, bookingsWords.paneCancelled(Fmt.dayShort(bk.cancelledAt!))),
        if (b.overbooked) ...[
          const SizedBox(height: 12),
          BookingNotice(
            bookingsWords.paneOverbooked(b.overBy, b.overWhat),
            color: cash.outText,
            action: edit ? TextButton(onPressed: () => openBookingForm(context, bookingId: b.id), child: Text(texts.change)) : null,
          ),
        ],
        if (b.late) ...[
          const SizedBox(height: 12),
          BookingNotice(
            b.timed
                ? bookingsWords.paneLateAt(Fmt.dayShort(b.ends), Fmt.time(b.ends), Fmt.money(b.lateChargeAt(DateTime.now())))
                : bookingsWords.paneLate(Fmt.dayShort(b.ends), Fmt.money(b.lateChargeAt(DateTime.now()))),
            icon: Icons.alarm_rounded,
          ),
        ],
        if (b.overpaid >= 0.005) ...[
          const SizedBox(height: 12),
          BookingNotice(bookingsWords.paneOverpaid(Fmt.money(b.overpaid))),
        ],
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (edit && b.live && (b.owing || b.depositDue >= 0.005))
              action(collectIcon, bookingsWords.receive, () => openReceiveForm(context, bookingId: b.id), filled: true, color: colors.collect),
            if (edit && b.status == BookingStatus.booked)
              action(Icons.local_shipping_outlined, bookingsWords.paneHandOver, () => _handOver(context, b), filled: true, color: colors.add),
            if (edit && b.status == BookingStatus.out)
              action(Icons.assignment_turned_in_outlined, bookingsWords.paneReturned, () => _returned(context, b), filled: true, color: colors.add),
            if (edit && b.live && !bk.returned) action(Icons.edit_outlined, texts.edit, () => openBookingForm(context, bookingId: b.id)),
            action(Icons.picture_as_pdf_outlined, bk.returned ? bookingsWords.finalBill : bookingsWords.paneSlip, () {
              final p = paperOf(context, b);
              Pdf.preview(context, '${p.title} ${p.number}', Pdf.booking(p));
            }),
            action(Icons.print_outlined, texts.print, () {
              final p = paperOf(context, b);
              Pdf.print(context, '${p.title} ${p.number}', Pdf.booking(p));
            }),
            action(Icons.share_outlined, texts.send, () => _send(context, b)),
            if (b.owing) action(Icons.notifications_active_outlined, texts.reminderSend, () => _remind(context, b)),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final d in b.drafts)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(d.name, style: t.bodyLarge),
                              Text(lineHow(d, b.length), style: t.bodySmall?.copyWith(color: cash.muted)),
                            ],
                          ),
                        ),
                        Text(Fmt.money(lineCents(d, b.length) / 100), style: moneyStyle(t.bodyLarge, weight: FontWeight.w600)),
                      ],
                    ),
                  ),
                if (b.charges.isNotEmpty || b.sums.discount > 0) Divider(height: 18, color: cash.hairline),
                for (final x in b.charges) BookingSum(x.label, Fmt.money(x.amount)),
                if (b.sums.discount > 0) BookingSum(bookingsWords.discount, '-${Fmt.money(b.sums.discountAmount)}'),
                Divider(height: 18, color: cash.hairline),
                BookingSum(texts.total, Fmt.money(b.total), strong: true),
                if (b.paid >= 0.005 || b.live) ...[
                  BookingSum(bookingsWords.paid, '-${Fmt.money(b.paid)}', color: cash.inText),
                  if (b.live) BookingSum(bookingsWords.balance, Fmt.money(b.balance), strong: true, color: b.owing ? cash.outText : null),
                ],
              ],
            ),
          ),
        ),
        if (bk.deposit >= 0.005 || b.depositTaken >= 0.005) ...[
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lock_outline_rounded, size: 18, color: cash.muted),
                      const SizedBox(width: 8),
                      Text(bookingsWords.deposit, style: t.titleSmall),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (bk.deposit >= 0.005) BookingSum(bookingsWords.paneAskedFor, Fmt.money(bk.deposit)),
                  BookingSum(bookingsWords.paneTaken, Fmt.money(b.depositTaken)),
                  if (b.depositHeld >= 0.005) BookingSum(bookingsWords.paneHeldNow, Fmt.money(b.depositHeld), strong: true),
                  if (b.depositDue >= 0.005) BookingSum(bookingsWords.paneStillToTake, Fmt.money(b.depositDue), color: warnColor(context)),
                  if (b.closed && b.depositTaken >= 0.005) ...[
                    BookingSum(bookingsWords.givenBack, Fmt.money(b.depositBack)),
                    if (b.depositKept >= 0.005) BookingSum(bookingsWords.keptTowardsBill, Fmt.money(b.depositKept), color: cash.inText),
                  ],
                ],
              ),
            ),
          ),
        ],
        if (bk.note.trim().isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(bk.note.trim(), style: t.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
        ],
        if (receipts.isNotEmpty || backs.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(bookingsWords.paneMoney, style: t.titleSmall?.copyWith(color: cash.muted)),
          const SizedBox(height: 6),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (final r in receipts)
                  ListTile(
                    leading: Icon(collectIcon, color: cash.inText),
                    title: Text(Fmt.dayShort(r.at)),
                    subtitle: Text(
                      [
                        r.method.label,
                        if (r.deposit >= 0.005) bookingsWords.paneWithDeposit(Fmt.money(r.deposit)),
                        if (r.note.isNotEmpty) r.note,
                      ].join(texts.comma),
                    ),
                    trailing: Text(Fmt.money(r.amount), style: moneyStyle(t.titleSmall, color: cash.inText)),
                    onTap: () => showBookingReceipt(context, r.id),
                  ),
                for (final p in backs)
                  ListTile(
                    leading: Icon(Icons.north_east_rounded, color: cash.outText),
                    title: Text(Fmt.dayShort(p.occurredAt)),
                    subtitle: Text(
                      [
                        p.kind.label,
                        p.method.label,
                        if (c.lines[p.entryId] case final line?) cashBookRowText(line),
                      ].join(texts.comma),
                    ),
                    trailing: Text('-${Fmt.money(p.amount)}', style: moneyStyle(t.titleSmall, color: cash.outText)),
                  ),
              ],
            ),
          ),
        ],
        if (edit && b.status == BookingStatus.booked) ...[
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
              onPressed: () => openCancelForm(context, b.id),
              icon: const Icon(Icons.event_busy_outlined, size: 18),
              label: Text(bookingsWords.bookingCancel),
            ),
          ),
        ],
      ],
    );
  }
}
