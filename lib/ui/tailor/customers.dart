import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/shared_texts.dart';
import '../../l10n/tailor_texts.dart';
import '../../state/open_thing.dart';
import '../../state/tailor_controller.dart';
import '../people/send_reminder.dart';
import '../debt/debt_widgets.dart' show DebtButton;
import '../widgets/common.dart';
import '../widgets/lazy_rows.dart';
import 'customer_form.dart';
import 'measure_page.dart';
import 'order_form.dart';
import 'order_pane.dart';
import 'receive_form.dart';
import 'tailor_papers.dart';
import 'tailor_widgets.dart';

/// The book of customers. Choosing one opens their page.
Future<void> openCustomers(BuildContext context, {ValueChanged<String>? onOpen}) async {
  final c = context.read<TailorController>();
  final id = await openAdaptive<String>(
    context,
    ChangeNotifierProvider.value(value: c, child: CustomersPage(title: tailorWords.customers, choose: onOpen != null)),
    width: 560,
    height: 860,
  );
  if (id != null) onOpen?.call(id);
}

/// A saved customer, or a new one made on the way. Null when nobody was chosen.
Future<String?> chooseCustomer(BuildContext context, {required String title}) {
  final c = context.read<TailorController>();
  return openAdaptive<String>(
    context,
    ChangeNotifierProvider.value(value: c, child: CustomersPage(title: title, choose: true)),
    width: 560,
    height: 800,
  );
}

class CustomersPage extends StatefulWidget {
  final String title;

  /// Gives back the one tapped, in place of opening their page.
  final bool choose;

  const CustomersPage({super.key, required this.title, this.choose = false});

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(String id) => widget.choose ? Navigator.pop(context, id) : openCustomerPage(context, id);

  Future<void> _new() async {
    final id = await openCustomerForm(context, name: _search.text);
    if (id != null && mounted) _open(id);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TailorController>();
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final side = context.isPhone ? 12.0 : 20.0;
    final typed = _search.text.trim();
    final found = c.book.find(typed);
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(side, 8, side, 8),
            child: TextField(
              controller: _search,
              autofocus: widget.choose && c.book.customers.isNotEmpty,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) {
                if (found.length == 1) {
                  _open(found.first.id);
                } else if (found.isEmpty && typed.isNotEmpty && c.canEdit) {
                  _new();
                }
              },
              decoration: InputDecoration(
                hintText: tailorWords.searchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: typed.isEmpty
                    ? null
                    : IconButton(tooltip: tailorWords.searchClear, icon: const Icon(Icons.close_rounded), onPressed: () => setState(_search.clear)),
              ),
            ),
          ),
          Expanded(
            child: LazyList(
              padding: EdgeInsets.fromLTRB(side, 4, side, 16).clearOfSystemBars(context),
              head: [
                if (c.canEdit)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      margin: EdgeInsets.zero,
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.13),
                          child: Icon(Icons.person_add_alt_1_rounded, color: Theme.of(context).colorScheme.primary),
                        ),
                        title: Text(typed.isEmpty ? tailorWords.customerNew : tailorWords.customerAdd(typed)),
                        subtitle: Text(typed.isEmpty ? tailorWords.customerAddHelp : tailorWords.customerAddNew),
                        onTap: _new,
                      ),
                    ),
                  ),
                if (found.isEmpty && typed.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(tailorWords.customersNotFound, textAlign: TextAlign.center, style: t.bodyMedium?.copyWith(color: cash.muted)),
                  )
                else if (found.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Text(tailorWords.customersEmpty, textAlign: TextAlign.center, style: t.bodyMedium?.copyWith(color: cash.muted)),
                  ),
              ],
              count: found.length,
              row: (context, i) => CardRow(
                index: i,
                count: found.length,
                divider: Divider(height: 1, indent: 68, color: cash.hairline),
                child: ClientTile(found[i], onTap: () => _open(found[i].id)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ClientTile extends StatelessWidget {
  final ClientState client;
  final VoidCallback onTap;

  const ClientTile(this.client, {super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final open = client.orders.where((o) => o.open).length;
    return ListTile(
      leading: NumberBadge(tailorWords.numberShort, client.number.isEmpty ? '-' : client.number, client.clash ? warnColor(context) : tailorTone(context)),
      title: Text(client.name, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
      subtitle: Text(
        [
          if (client.person.phone.isNotEmpty) client.person.phone,
          if (client.clash) tailorWords.clashInside,
          if (open > 0) tailorWords.customerToMake(open) else if (client.sets.isNotEmpty) tailorWords.measuredInside(Fmt.dayShort(client.sets.first.day)),
        ].join('  ·  '),
        style: t.bodySmall?.copyWith(color: cash.muted),
      ),
      trailing: client.owing ? Text(veiled(context, Fmt.money(client.owed)), style: moneyStyle(t.titleSmall, color: cash.outText)) : null,
      onTap: onTap,
    );
  }
}

void openCustomerPage(BuildContext context, String personId) {
  final c = context.read<TailorController>();
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: thingPageRoute),
      builder: (_) => ChangeNotifierProvider.value(value: c, child: _CustomerPage(personId: personId)),
    ),
  );
}

class _CustomerPage extends StatelessWidget {
  final String personId;

  const _CustomerPage({required this.personId});

  @override
  Widget build(BuildContext context) {
    final client = context.watch<TailorController>().book.customer(personId);
    return Scaffold(
      appBar: AppBar(title: Text(client == null || client.number.isEmpty ? tailorWords.customer : tailorWords.customerNumbered(client.number))),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: CustomerPane(personId: personId, onGone: () => Navigator.of(context).maybePop()),
        ),
      ),
    );
  }
}

/// One customer: what they owe, their latest measurements, their orders and payments.
class CustomerPane extends StatelessWidget {
  final String personId;
  final VoidCallback onGone;

  /// Opens an order beside the list; a page of it when not given.
  final ValueChanged<String>? onOrder;

  const CustomerPane({super.key, required this.personId, required this.onGone, this.onOrder});

  Future<void> _measure(BuildContext context, [String? garmentId]) async {
    final garment = garmentId ?? await chooseGarment(context, personId: personId);
    if (garment == null || !context.mounted) return;
    final saved = await openMeasure(context, personId: personId, garmentId: garment);
    if (saved != null && context.mounted) toast(context, tailorWords.measureSaved);
  }

  Future<void> _delete(BuildContext context, ClientState client) async {
    final ok = await confirm(
      context,
      title: tailorWords.deleteTitle(client.name),
      message: tailorWords.customerDeleteText,
    );
    if (!ok || !context.mounted) return;
    if (await tailorTry(context, () => context.read<TailorController>().deleteCustomer(client.id))) onGone();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TailorController>();
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final client = c.book.customer(personId);
    if (client == null) {
      return EmptyState(icon: Icons.person_off_outlined, title: tailorWords.notHere, message: tailorWords.customerGone);
    }
    final edit = c.canEdit;
    final colors = tailorColors(context);
    final measured = [for (final g in c.book.garments) if (client.latest(g.id) != null) g];
    final receipts = [for (final r in c.book.receipts) if (r.personId == personId) r];

    Widget section(String title, [Widget? trailing]) => Padding(
      padding: const EdgeInsets.fromLTRB(2, 22, 0, 8),
      child: Row(
        children: [
          Expanded(child: Text(title, style: t.titleSmall?.copyWith(color: cash.muted))),
          ?trailing,
        ],
      ),
    );

    Widget fact(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Icon(icon, size: 18, color: cash.muted), const SizedBox(width: 8), Expanded(child: Text(text, style: t.bodyMedium))],
      ),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32).clearOfSystemBars(context),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NumberBadge(tailorWords.numberShort, client.number.isEmpty ? '-' : client.number, tailorTone(context), size: 54),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(client.name, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                  Text(
                    [client.figure.label, tailorWords.customerOrders(client.orders.length)].join('  ·  '),
                    style: t.bodySmall?.copyWith(color: cash.muted),
                  ),
                ],
              ),
            ),
            if (client.owing)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(Fmt.money(client.owed), style: moneyStyle(t.titleLarge, weight: FontWeight.w800, color: cash.outText)),
                  Text(tailorWords.customerToPay, style: t.bodySmall?.copyWith(color: cash.muted)),
                ],
              ),
          ],
        ),
        if (client.person.phone.isNotEmpty) fact(Icons.phone_outlined, client.person.phone),
        if (client.person.email.isNotEmpty) fact(Icons.mail_outline_rounded, client.person.email),
        if (client.customer?.card.isNotEmpty ?? false) fact(Icons.badge_outlined, client.customer!.card),
        if (client.customer?.note.isNotEmpty ?? false) fact(Icons.notes_rounded, client.customer!.note),
        if (client.clash) ...[
          const SizedBox(height: 12),
          TailorNotice(
            tailorWords.customerClash(client.number),
            icon: Icons.warning_amber_rounded,
            color: warnColor(context),
            action: edit
                ? TextButton(
                    onPressed: () async {
                      final n = await c.renumberCustomer(client.id);
                      if (context.mounted) toast(context, tailorWords.customerNumberNow('$n'));
                    },
                    child: Text(tailorWords.customerNumberNext('${c.book.nextCustomerNumber}')),
                  )
                : null,
          ),
        ],
        const SizedBox(height: 14),
        if (edit) ...[
          Row(
            children: [
              Expanded(
                child: DebtButton(
                  label: tailorWords.orderNew,
                  icon: newOrderIcon,
                  color: colors.add,
                  height: 46,
                  onTap: () => openNewOrder(context, personId: client.id, onSaved: onOrder),
                ),
              ),
              if (client.owing) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: DebtButton(
                    label: tailorWords.receive,
                    icon: collectIcon,
                    color: colors.collect,
                    height: 46,
                    onTap: () => openReceiveForm(context, personId: client.id),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (edit) PaneAction(measureIcon, tailorWords.measureTake, () => _measure(context)),
            if (measured.isNotEmpty) PaneAction(Icons.receipt_long_outlined, tailorWords.measureCard, () => showMeasurementCard(context, client)),
            if (client.owing)
              PaneAction(
                Icons.notifications_active_outlined,
                texts.reminderSend,
                () => showSendReminder(context, person: client.person, message: tailorDuesText(client, c.shop, pay: c.ledger.payOf(c.accountId))),
              ),
            if (edit) PaneAction(Icons.edit_outlined, texts.edit, () => openCustomerForm(context, personId: client.id)),
          ],
        ),
        section(tailorWords.measurements),
        if (measured.isEmpty)
          Text(tailorWords.measureNone, style: t.bodyMedium?.copyWith(color: cash.muted))
        else
          for (final g in measured) ...[
            _Measured(client: client, garment: g, onNew: edit && !g.hidden ? () => _measure(context, g.id) : null),
            const SizedBox(height: 10),
          ],
        section(texts.reportOrders),
        if (client.orders.isEmpty)
          Text(tailorWords.ordersNoneYet, style: t.bodyMedium?.copyWith(color: cash.muted))
        else
          for (final (i, o) in client.orders.indexed)
            CardRow(
              index: i,
              count: client.orders.length,
              divider: Divider(height: 1, indent: 68, color: cash.hairline),
              child: OrderTile(o, named: false, onTap: () => onOrder == null ? openOrderPage(context, o.id) : onOrder!(o.id)),
            ),
        if (receipts.isNotEmpty) ...[
          section(tailorWords.payments),
          ReceiptRows(receipts),
        ],
        if (edit && client.orders.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => _delete(context, client),
                style: TextButton.styleFrom(foregroundColor: AppTheme.errorColor),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: Text(tailorWords.customerDelete),
              ),
            ),
          ),
      ],
    );
  }
}

/// The numbers of one set, each in a small box.
class SetValues extends StatelessWidget {
  final TailorSet set;
  final TailorGarment? garment;

  const SetValues(this.set, this.garment, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final other = set.unit.other;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final f in garment?.fields ?? const <TailorField>[])
              if (set.values[f.id] case final v?)
                Tooltip(
                  message: other.textWithUnit(other.from(v, set.unit)),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(10, 5, 10, 6),
                    decoration: BoxDecoration(border: Border.all(color: cash.hairline), borderRadius: BorderRadius.circular(9)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(f.name, style: t.labelSmall?.copyWith(color: cash.muted)),
                        Text(set.unit.text(v), style: moneyStyle(t.titleMedium, weight: FontWeight.w800)),
                      ],
                    ),
                  ),
                ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          [tailorWords.setTakenIn(set.unit.name, set.from.name), if (set.style.isNotEmpty) set.style.join(texts.comma)].join('  ·  '),
          style: t.bodySmall?.copyWith(color: cash.muted),
        ),
        if (set.note.trim().isNotEmpty) Text(set.note.trim(), style: t.bodySmall),
      ],
    );
  }
}

/// The latest measurements of a garment, what changed, and the ones before.
class _Measured extends StatefulWidget {
  final ClientState client;
  final TailorGarment garment;
  final VoidCallback? onNew;

  const _Measured({required this.client, required this.garment, required this.onNew});

  @override
  State<_Measured> createState() => _MeasuredState();
}

class _MeasuredState extends State<_Measured> {
  bool _older = false;

  Future<void> _delete(TailorSet s) async {
    final ok = await confirm(
      context,
      title: tailorWords.setDeleteTitle,
      message: tailorWords.setDeleteText(widget.garment.name, Fmt.day(s.day)),
    );
    if (ok && mounted) await tailorTry(context, () => context.read<TailorController>().deleteSet(s.id));
  }

  Widget _changes(TailorSet? before, TailorSet now) {
    final list = changesFrom(before, now, widget.garment);
    if (list.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(
        spacing: 14,
        children: [
          for (final c in list)
            Text(changeText(c, now.unit), style: Theme.of(context).textTheme.bodySmall?.copyWith(color: tailorTone(context), fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final edit = context.read<TailorController>().canEdit;
    final g = widget.garment;
    final sets = widget.client.setsFor(g.id).toList();
    final now = sets.first;
    Widget remove(TailorSet s) => IconButton(
      tooltip: tailorWords.setDelete,
      visualDensity: VisualDensity.compact,
      onPressed: () => _delete(s),
      icon: Icon(Icons.delete_outline_rounded, size: 19, color: cash.muted),
    );
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 6, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(g.name, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      Text(Fmt.day(now.day), style: t.bodySmall?.copyWith(color: cash.muted)),
                    ],
                  ),
                ),
                if (edit) remove(now),
                IconButton(
                  tooltip: tailorWords.setCard,
                  visualDensity: VisualDensity.compact,
                  onPressed: () => showMeasurementCard(context, widget.client, garmentId: g.id),
                  icon: Icon(Icons.receipt_long_outlined, size: 19, color: cash.muted),
                ),
                if (widget.onNew != null) TextButton(onPressed: widget.onNew, child: Text(tailorWords.measureNew)) else const SizedBox(height: 40),
              ],
            ),
            const SizedBox(height: 4),
            SetValues(now, g),
            _changes(sets.elementAtOrNull(1), now),
            if (sets.length > 1)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 36)),
                  onPressed: () => setState(() => _older = !_older),
                  child: Text(_older ? tailorWords.setEarlierHide : tailorWords.setEarlier(sets.length - 1)),
                ),
              ),
            if (_older)
              for (final (i, s) in sets.indexed.skip(1)) ...[
                Divider(height: 14, color: cash.hairline),
                Row(
                  children: [
                    Expanded(child: Text(Fmt.day(s.day), style: t.labelLarge)),
                    if (edit) remove(s),
                  ],
                ),
                SetValues(s, g),
                _changes(sets.elementAtOrNull(i + 1), s),
              ],
          ],
        ),
      ),
    );
  }
}
