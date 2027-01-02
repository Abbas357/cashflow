import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../l10n/shared_texts.dart';
import '../../l10n/tailor_texts.dart';
import '../../state/open_thing.dart';
import '../../state/tailor_controller.dart';
import '../../state/tailor_paper.dart' show clothText;
import '../debt/debt_widgets.dart' show DebtButton;
import '../dues/cash_book_choice.dart';
import '../entry/attachments.dart';
import '../people/send_reminder.dart';
import '../widgets/common.dart';
import 'customers.dart';
import 'order_form.dart';
import 'receive_form.dart';
import 'tailor_papers.dart';
import 'tailor_widgets.dart';

void openOrderPage(BuildContext context, String orderId) {
  final c = context.read<TailorController>();
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: thingPageRoute),
      builder: (_) => ChangeNotifierProvider.value(value: c, child: _OrderPage(orderId: orderId)),
    ),
  );
}

class _OrderPage extends StatelessWidget {
  final String orderId;

  const _OrderPage({required this.orderId});

  @override
  Widget build(BuildContext context) {
    final o = context.watch<TailorController>().book.order(orderId);
    return Scaffold(
      appBar: AppBar(title: Text(o == null ? tailorWords.order : tailorWords.orderNumbered(o.number))),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: OrderPane(orderId: orderId),
        ),
      ),
    );
  }
}

class OrderPane extends StatelessWidget {
  final String orderId;

  /// Opens the customer beside the list; a page of them when not given.
  final ValueChanged<String>? onCustomer;

  const OrderPane({super.key, required this.orderId, this.onCustomer});

  Future<void> _cancel(BuildContext context, OrderState o) async {
    final ok = await confirm(
      context,
      title: tailorWords.orderCancelTitle(o.number),
      message: tailorWords.orderCancelText,
      confirmLabel: tailorWords.orderCancelButton,
    );
    if (ok && context.mounted) await tailorTry(context, () => context.read<TailorController>().cancelOrder(o.id));
  }

  /// One tap forward. From Ready the next is giving it to the customer, with what is still to pay.
  Future<void> _on(BuildContext context, OrderState o, TailorItem i) async {
    final next = i.stage.next;
    if (next == null) return;
    if (next == TailorStage.delivered) return openDeliver(context, o.id, itemId: i.id);
    await tailorTry(context, () => context.read<TailorController>().setStage([i.id], next));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TailorController>();
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final o = c.book.order(orderId);
    if (o == null) {
      return EmptyState(icon: Icons.checkroom_rounded, title: tailorWords.notHere, message: tailorWords.orderGone);
    }
    final edit = c.canEdit;
    final colors = tailorColors(context);
    final receipts = [for (final r in c.book.receipts) if (r.rows.any((x) => x.$1.id == o.id)) r];

    Widget action(IconData icon, String label, VoidCallback onTap) =>
        PaneAction(icon, label, onTap);

    Widget day(String label, DateTime d, {Color? color}) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: t.labelSmall?.copyWith(color: cash.muted)),
          Text(nearDay(d, o.today) == Fmt.day(d) ? Fmt.dayShort(d) : nearDay(d, o.today), style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32).clearOfSystemBars(context),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NumberBadge(tailorWords.order, o.number, o.open ? tailorTone(context) : cash.muted, size: 54),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: () => onCustomer == null ? openCustomerPage(context, o.order.personId) : onCustomer!(o.order.personId),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(child: Text(o.name, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700))),
                        Icon(Icons.chevron_right_rounded, color: cash.muted, semanticLabel: tailorWords.customerOpen),
                      ],
                    ),
                  ),
                  if (o.customer != null)
                    Text(
                      [tailorWords.customerNumbered('${o.customer!.number}'), if (o.person?.phone.isNotEmpty ?? false) o.person!.phone].join('  ·  '),
                      style: t.bodySmall?.copyWith(color: cash.muted),
                    ),
                  const SizedBox(height: 6),
                  OrderPills(o),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(Fmt.money(o.total), style: moneyStyle(t.titleLarge, weight: FontWeight.w800)),
                if (o.counts)
                  Text(
                    o.owing ? tailorWords.orderToPay(Fmt.money(o.balance)) : tailorWords.paid,
                    style: t.bodySmall?.copyWith(color: o.owing ? cash.outText : cash.inText, fontWeight: FontWeight.w600),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                day(tailorWords.taken, o.order.takenOn),
                if (o.order.trialOn case final trial?) day(tailorWords.trial, trial),
                if (o.deliveredAt case final given?)
                  day(tailorWords.delivered, dayOf(given), color: cash.inText)
                else
                  day(tailorWords.delivery, o.order.deliveryOn, color: o.lateDays > 0 ? cash.outText : tailorTone(context)),
              ],
            ),
          ),
        ),
        if (o.order.note.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: TailorNotice(o.order.note.trim(), icon: Icons.notes_rounded),
          ),
        if (o.clash) ...[
          const SizedBox(height: 12),
          TailorNotice(
            tailorWords.orderClash(o.number),
            icon: Icons.warning_amber_rounded,
            color: warnColor(context),
            action: edit
                ? TextButton(
                    onPressed: () async {
                      final n = await c.renumberOrder(o.id);
                      if (context.mounted) toast(context, tailorWords.orderNumberNow('$n'));
                    },
                    child: Text(tailorWords.orderNumberNext),
                  )
                : null,
          ),
        ],
        if (!o.counts && o.paid >= 0.005) ...[
          const SizedBox(height: 12),
          TailorNotice(
            tailorWords.orderCancelledPaid(Fmt.money(o.paid)),
            icon: Icons.warning_amber_rounded,
            color: warnColor(context),
          ),
        ] else if (o.overpaid >= 0.005) ...[
          const SizedBox(height: 12),
          TailorNotice(
            tailorWords.orderOverpaid(Fmt.money(o.overpaid)),
            icon: Icons.warning_amber_rounded,
            color: warnColor(context),
          ),
        ],
        const SizedBox(height: 14),
        if (edit && (o.open || o.owing)) ...[
          Row(
            children: [
              if (o.owing)
                Expanded(
                  child: DebtButton(
                    label: tailorWords.receive,
                    icon: collectIcon,
                    color: colors.collect,
                    height: 46,
                    onTap: () => openReceiveForm(context, orderId: o.id),
                  ),
                ),
              if (o.owing && o.open) const SizedBox(width: 8),
              if (o.open)
                Expanded(
                  child: DebtButton(
                    label: tailorWords.deliver,
                    icon: Icons.done_all_rounded,
                    color: colors.add,
                    height: 46,
                    onTap: () => openDeliver(context, o.id),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            action(Icons.receipt_long_outlined, tailorWords.receipt, () => showOrderReceipt(context, o)),
            if (o.counts && o.items.isNotEmpty) action(Icons.content_cut_rounded, tailorWords.workSlip, () => showWorkSlips(context, o)),
            if (o.open || o.owing)
              action(
                Icons.notifications_active_outlined,
                texts.reminderSend,
                () => showSendReminder(
                  context,
                  person: o.person,
                  message: tailorAskText(o, c.shop, pay: c.ledger.payOf(c.accountId)),
                  subject: tailorWords.orderNumbered(o.number),
                ),
              ),
            if (edit && o.counts) action(Icons.edit_outlined, texts.edit, () => openOrderForm(context, orderId: o.id)),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 22, 0, 8),
          child: Text(tailorWords.orderGarments(o.pieces), style: t.titleSmall?.copyWith(color: cash.muted)),
        ),
        for (final i in o.items) _ItemCard(o, i, onNext: edit && o.counts ? () => _on(context, o, i) : null),
        const SizedBox(height: 6),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
                if (o.order.discount >= 0.005) ...[
                  TailorSum(texts.reportGarments, Fmt.money(o.subtotal)),
                  TailorSum(tailorWords.discount, '-${Fmt.money(o.order.discount)}'),
                ],
                TailorSum(texts.total, Fmt.money(o.total), strong: true),
                TailorSum(tailorWords.paid, '-${Fmt.money(o.paid)}', color: cash.inText),
                TailorSum(tailorWords.balance, Fmt.money(o.balance), strong: true, color: o.owing ? cash.outText : null),
              ],
            ),
          ),
        ),
        if (receipts.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 22, 0, 8),
            child: Text(tailorWords.payments, style: t.titleSmall?.copyWith(color: cash.muted)),
          ),
          ReceiptRows(receipts, orderId: o.id),
        ],
        if (edit && o.open)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => _cancel(context, o),
                style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
                icon: const Icon(Icons.block_rounded, size: 18),
                label: Text(tailorWords.orderCancelButton),
              ),
            ),
          ),
      ],
    );
  }
}

/// A garment of an order: how far it is, what it is made to, and the one tap that moves it on.
class _ItemCard extends StatelessWidget {
  final OrderState order;
  final TailorItem item;
  final VoidCallback? onNext;

  const _ItemCard(this.order, this.item, {required this.onNext});

  static String _nextWord(TailorStage s) => switch (s) {
    TailorStage.cutting => tailorWords.stageStartCutting,
    TailorStage.stitching => tailorWords.stageStartStitching,
    TailorStage.ready => tailorWords.stageIsReady,
    _ => tailorWords.deliver,
  };

  void _measurements(BuildContext context, TailorSet s) {
    final c = context.read<TailorController>();
    final t = Theme.of(context).textTheme;
    final g = c.book.garment(s.garmentId);
    final now = c.book.customer(s.personId)?.latest(s.garmentId);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                switch (c.book.customer(s.personId)?.name) {
                  final name? => '${item.name}${texts.comma}$name',
                  null => tailorWords.setOfCustomer(item.name),
                },
                style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(tailorWords.measuredOn(Fmt.day(s.day)), style: t.bodySmall?.copyWith(color: ctx.cash.muted)),
              const SizedBox(height: 12),
              SetValues(s, g),
              if (now != null && now.id != s.id) ...[
                const SizedBox(height: 12),
                TailorNotice(tailorWords.orderNewerSet(Fmt.day(now.day))),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TailorController>();
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final i = item;
    final tone = stageColor(context, i.stage);
    final set = i.setId == null ? null : c.book.sets[i.setId];
    final other = set != null && set.personId != order.order.personId;
    final next = i.stage.next;
    Widget line(IconData icon, String text, {VoidCallback? onTap, Color? color}) => InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 17, color: color ?? cash.muted),
            const SizedBox(width: 8),
            Expanded(child: Text(text, style: t.bodyMedium?.copyWith(color: color))),
            if (onTap != null) Icon(Icons.chevron_right_rounded, size: 18, color: cash.muted),
          ],
        ),
      ),
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 10, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(i.quantity == 1 ? i.name : '${i.quantity} ${i.name}', style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 8),
                Text(Fmt.money(i.total), style: moneyStyle(t.titleSmall)),
                if (onNext != null)
                  PopupMenuButton<TailorStage>(
                    tooltip: tailorWords.stageSet,
                    onSelected: (s) => s == TailorStage.delivered
                        ? openDeliver(context, order.id, itemId: i.id)
                        : tailorTry(context, () => c.setStage([i.id], s)),
                    itemBuilder: (_) => [
                      for (final s in TailorStage.values)
                        if (s != i.stage)
                          PopupMenuItem(
                            value: s,
                            height: menuRowHeight,
                            child: MoreRow(leading: Icon(stageIcon(s)), title: Text(s.label)),
                          ),
                    ],
                  )
                else
                  const SizedBox(width: 6),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                for (final s in TailorStage.values)
                  Expanded(
                    child: Container(
                      height: 5,
                      margin: const EdgeInsets.only(right: 3),
                      decoration: BoxDecoration(color: s.index <= i.stage.index ? tone : cash.hairline, borderRadius: BorderRadius.circular(3)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(stageIcon(i.stage), size: 18, color: tone),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    i.deliveredAt != null ? tailorWords.deliveredOn(Fmt.dayShort(i.deliveredAt!)) : i.stage.label,
                    style: t.titleSmall?.copyWith(color: tone, fontWeight: FontWeight.w700),
                  ),
                ),
                if (onNext != null && next != null)
                  FilledButton.tonalIcon(
                    onPressed: onNext,
                    icon: Icon(stageIcon(next), size: 18),
                    label: Text(_nextWord(next)),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            if (set == null)
              line(measureIcon, tailorWords.setNone, color: warnColor(context))
            else
              line(
                measureIcon,
                switch ((other, c.book.customer(set.personId)?.name)) {
                  (false, _) => tailorWords.measuredOn(Fmt.dayShort(set.day)),
                  (true, final name?) => tailorWords.setOf(name, Fmt.dayShort(set.day)),
                  (true, null) => tailorWords.setOfAnother(Fmt.dayShort(set.day)),
                },
                onTap: () => _measurements(context, set),
              ),
            line(Icons.texture_rounded, clothText(i)),
            if (i.style.isNotEmpty) line(Icons.checkroom_rounded, i.style.join(', ')),
            if (i.note.trim().isNotEmpty) line(Icons.notes_rounded, i.note.trim()),
            if (i.photo != null && Attachments.supported) ...[const SizedBox(height: 6), ClothPhoto(i.photo!)],
          ],
        ),
      ),
    );
  }
}

/// It stays on the device that took it.
class ClothPhoto extends StatelessWidget {
  final String path;
  final VoidCallback? onRemove;

  const ClothPhoto(this.path, {super.key, this.onRemove});

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      InkWell(
        onTap: () => showDialog<void>(
          context: context,
          builder: (ctx) => Dialog(
            clipBehavior: Clip.antiAlias,
            child: GestureDetector(
              onTap: () => Navigator.pop(ctx),
              child: InteractiveViewer(child: Attachments.image(path, fit: BoxFit.contain)),
            ),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radius),
          child: SizedBox(height: 130, width: double.infinity, child: Attachments.image(path)),
        ),
      ),
      if (onRemove != null)
        Positioned(
          top: 6,
          right: 6,
          child: IconButton.filledTonal(tooltip: texts.photoRemove, icon: const Icon(Icons.close_rounded), onPressed: onRemove),
        ),
    ],
  );
}

/// Gives the clothes to the customer: all that is left, or [itemId] alone. What is still to pay can be received in the same step.
Future<void> openDeliver(BuildContext context, String orderId, {String? itemId}) async {
  final c = context.read<TailorController>();
  final done = await showModalBottomSheet<(String?,)>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => ChangeNotifierProvider.value(value: c, child: _DeliverSheet(orderId: orderId, itemId: itemId)),
  );
  if (done == null || !context.mounted) return;
  if (done.$1 case final receipt?) {
    await showTailorReceipt(context, receipt, fresh: true);
  } else {
    final left = c.book.order(orderId)?.balance ?? 0;
    toast(context, left >= 0.005 ? tailorWords.deliveredOwing(Fmt.money(left)) : tailorWords.delivered);
  }
}

class _DeliverSheet extends StatefulWidget {
  final String orderId;
  final String? itemId;

  const _DeliverSheet({required this.orderId, this.itemId});

  @override
  State<_DeliverSheet> createState() => _DeliverSheetState();
}

class _DeliverSheetState extends State<_DeliverSheet> {
  final _amount = TextEditingController();
  final _given = <String>{};
  PayMethod _method = PayMethod.cash;
  bool _record = false;
  Account? _book;
  String? _error;
  bool _saving = false;

  TailorController get _c => context.read<TailorController>();

  @override
  void initState() {
    super.initState();
    final o = _c.book.order(widget.orderId);
    final left = o?.left ?? const <TailorItem>[];
    final ready = [for (final i in left) if (i.stage == TailorStage.ready) i];
    _given.addAll([for (final i in widget.itemId == null && ready.isNotEmpty ? ready : left) if (widget.itemId == null || i.id == widget.itemId) i.id]);
    if (o != null && o.owing) _amount.text = plainMoney(o.balance);
    _c.lastCashBook().then((last) {
      if (!mounted) return;
      setState(() {
        _book = last ?? _c.cashBooks.firstOrNull;
        _record = last != null;
      });
    });
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save(OrderState o) async {
    if (_saving) return;
    final amount = typedMoney(_amount);
    setState(() => _error = (amount * 100).round() > (o.balance * 100).round() ? tailorWords.payOver(Fmt.money(o.balance)) : null);
    if (_error != null) return;
    setState(() => _saving = true);
    String? receipt;
    final ok = await tailorTry(
      context,
      () async => receipt = await _c.deliver(
        o.id,
        _given.toList(),
        amount: amount,
        money: (at: DateTime.now(), method: _method, note: '', cashBook: _record ? (_book ?? _c.cashBooks.firstOrNull)?.id : null),
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.pop(context, (receipt,));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TailorController>();
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final o = c.book.order(widget.orderId);
    if (o == null) return const SizedBox(height: 120);
    final left = o.left.toList();
    final amount = typedMoney(_amount);
    final stays = o.balance - amount;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 14 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(tailorWords.deliverTo(o.name), style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            Text(tailorWords.orderNumbered(o.number), style: t.bodySmall?.copyWith(color: cash.muted)),
            const SizedBox(height: 8),
            for (final i in left)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                dense: true,
                value: _given.contains(i.id),
                onChanged: (on) => setState(() => on! ? _given.add(i.id) : _given.remove(i.id)),
                title: Text(i.quantity == 1 ? i.name : '${i.quantity} ${i.name}', style: t.bodyLarge),
                subtitle: i.stage == TailorStage.ready ? null : Text(tailorWords.deliverStillAt(i.stage.name), style: t.bodySmall?.copyWith(color: warnColor(context))),
              ),
            const SizedBox(height: 10),
            if (!o.owing)
              TailorNotice(tailorWords.deliverPaid, icon: Icons.check_circle_outline_rounded, color: cash.inText)
            else ...[
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                decoration: BoxDecoration(color: cash.outSoft, borderRadius: BorderRadius.circular(AppTheme.radius)),
                child: Row(
                  children: [
                    Expanded(child: Text(tailorWords.deliverToPay, style: t.titleSmall)),
                    Text(Fmt.money(o.balance), style: moneyStyle(t.titleLarge, weight: FontWeight.w800, color: cash.outText)),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              TailorMoneyField(_amount, tailorWords.receivedNow, error: _error, onChanged: (_) => setState(() => _error = null)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ActionChip(label: Text(tailorWords.payAll), onPressed: () => setState(() => _amount.text = plainMoney(o.balance))),
                  ActionChip(label: Text(tailorWords.payLater), onPressed: () => setState(_amount.clear)),
                ],
              ),
              if (amount >= 0.005) ...[
                const SizedBox(height: 12),
                MethodChips(_method, (m) => setState(() => _method = m)),
                const SizedBox(height: 12),
                CashBookChoice(
                  record: _record,
                  book: _book,
                  books: c.cashBooks,
                  cashIn: true,
                  none: tailorWords.cashBookNone,
                  onRecord: (v) => setState(() => _record = v),
                  onBook: (a) => setState(() => _book = a),
                ),
              ],
              if (stays >= 0.005)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(tailorWords.staysOwed(Fmt.money(stays)), style: t.bodyMedium?.copyWith(color: cash.outText, fontWeight: FontWeight.w600)),
                ),
            ],
            const SizedBox(height: 16),
            DebtButton(
              label: amount >= 0.005 && o.owing ? tailorWords.deliverReceive(Fmt.money(amount)) : tailorWords.deliver,
              icon: Icons.done_all_rounded,
              color: tailorColors(context).add,
              onTap: _saving || _given.isEmpty || !c.canEdit ? null : () => _save(o),
            ),
          ],
        ),
      ),
    );
  }
}
