import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../state/bus_controller.dart';
import '../debt/debt_widgets.dart' show DebtButton;
import '../dues/cash_book_choice.dart';
import '../widgets/common.dart';
import 'bus_widgets.dart';

Future<void> openTripMoney(BuildContext context, String tripId) {
  final c = context.read<BusController>();
  return openAdaptive<void>(
    context,
    ChangeNotifierProvider.value(
      value: c,
      child: Scaffold(
        appBar: AppBar(title: const Text('Costs and close')),
        body: TripMoney(tripId: tripId),
      ),
    ),
    height: 820,
  );
}

/// What a trip collected, what it cost and what is left, and closing it.
class TripMoney extends StatelessWidget {
  final String tripId;

  const TripMoney({super.key, required this.tripId});

  Future<void> _reopen(BuildContext context, TripState trip) async {
    final c = context.read<BusController>();
    final lines = trip.trip.cashInId != null || trip.trip.cashOutId != null;
    final yes = await confirm(
      context,
      title: 'Reopen this trip?',
      message: lines ? 'Its lines in the cash book are taken away. Closing it again writes them again.' : 'Its seats, money and costs can then be changed again.',
      confirmLabel: 'Reopen',
      destructive: false,
    );
    if (yes && context.mounted) await busTry(context, () => c.reopen(trip.id), done: 'Trip reopened');
  }

  @override
  Widget build(BuildContext context) {
    final bc = context.watch<BusController>();
    final trip = bc.book.trip(tripId);
    if (trip == null) return const Center(child: Text('This trip is no longer here.'));
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final change = bc.canEdit && trip.canChange;
    final early = bc.today.isBefore(trip.trip.day);
    final side = context.isPhone ? 14.0 : 18.0;

    return ListView(
      padding: EdgeInsets.fromLTRB(side, 12, side, 20),
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Money of the trip', style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            ),
            TripStatusPill(trip.status),
          ],
        ),
        const SizedBox(height: 8),
        BusSum('Fares, ${trip.booked} ${trip.booked == 1 ? 'seat' : 'seats'}', Fmt.money(trip.fares)),
        for (final m in PayMethod.values)
          if (trip.receivedBy(m) >= 0.005) BusSum('Received, ${m.label.toLowerCase()}', Fmt.money(trip.receivedBy(m)), color: c.inText),
        if (trip.givenBack >= 0.005) BusSum('Given back', '-${Fmt.money(trip.givenBack)}', color: c.outText),
        BusSum('Collected', Fmt.money(trip.collected), strong: true, color: c.inText),
        if (trip.toCollect >= 0.005) BusSum('Still to collect', Fmt.money(trip.toCollect), color: warnColor(context)),
        BusSection(
          'Costs',
          action: change
              ? TextButton.icon(
                  onPressed: () => openCostForm(context, trip.id),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add a cost'),
                )
              : null,
        ),
        if (trip.costs.isEmpty)
          Text(
            change ? 'Diesel, toll, food and what the driver was given for this trip.' : 'No costs were written.',
            style: t.bodySmall?.copyWith(color: c.muted),
          )
        else
          Card(
            child: Column(
              children: [
                for (final (i, x) in trip.costs.indexed) ...[
                  if (i > 0) const Divider(),
                  InkWell(
                    onTap: change ? () => openCostForm(context, trip.id, cost: x) : null,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(x.kind.label, style: t.bodyMedium),
                                if (x.note.isNotEmpty || !x.fromCash)
                                  Text(
                                    [if (x.note.isNotEmpty) x.note, if (!x.fromCash) 'not from the trip\'s cash'].join('  ·  '),
                                    style: t.bodySmall?.copyWith(color: c.muted),
                                  ),
                              ],
                            ),
                          ),
                          Text(Fmt.money(x.amount), style: moneyStyle(t.bodyMedium, color: c.outText)),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: 10),
        if (trip.costs.isNotEmpty) BusSum('Costs', '-${Fmt.money(trip.cost)}', color: c.outText),
        BusSum('Left', Fmt.money(trip.leftOver), strong: true, color: trip.leftOver < 0 ? c.outText : null),
        BusSum('Cash that should be in hand', Fmt.money(trip.cashInHand)),
        const SizedBox(height: 16),
        if (trip.changedSinceClosed) ...[
          BusNotice(
            'When it was closed: collected ${Fmt.money(trip.trip.closedIn ?? 0)}, costs ${Fmt.money(trip.trip.closedOut ?? 0)}. '
            'Something from another device arrived after.${trip.isFinal ? '' : ' Reopen it and close it again.'}',
            icon: Icons.sync_problem_rounded,
            color: warnColor(context),
          ),
          const SizedBox(height: 12),
        ],
        if (!bc.canEdit || trip.trip.cancelled)
          const SizedBox()
        else if (trip.trip.closed) ...[
          if (trip.isFinal)
            const BusNotice('Closed. Its day is over, so it stays closed.', icon: Icons.lock_outline_rounded)
          else
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
              onPressed: () => _reopen(context, trip),
              icon: const Icon(Icons.lock_open_rounded, size: 20),
              label: const Text('Reopen the trip'),
            ),
        ] else
          DebtButton(
            label: early ? 'Close it from ${Fmt.dayShort(trip.trip.day)}' : 'Close the trip',
            icon: Icons.task_alt_rounded,
            color: busColors(context).add,
            onTap: early ? null : () => showCloseTrip(context, trip.id),
          ),
      ],
    );
  }
}

Future<void> openCostForm(BuildContext context, String tripId, {BusCost? cost}) {
  final c = context.read<BusController>();
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 520),
    builder: (_) => _CostSheet(c: c, tripId: tripId, cost: cost),
  );
}

class _CostSheet extends StatefulWidget {
  final BusController c;
  final String tripId;
  final BusCost? cost;

  const _CostSheet({required this.c, required this.tripId, this.cost});

  @override
  State<_CostSheet> createState() => _CostSheetState();
}

class _CostSheetState extends State<_CostSheet> {
  late final _amount = TextEditingController(text: widget.cost == null ? '' : plainMoney(widget.cost!.amount));
  late final _note = TextEditingController(text: widget.cost?.note);
  late BusCostKind _kind = widget.cost?.kind ?? BusCostKind.diesel;
  late bool _fromCash = widget.cost?.fromCash ?? true;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() work) async {
    if (_busy) return;
    _busy = true;
    final done = await busTry(context, work);
    _busy = false;
    if (done && mounted) Navigator.pop(context);
  }

  void _save() {
    final v = typedMoney(_amount);
    setState(() => _error = v < 0.005 ? 'Enter the amount' : null);
    if (_error != null) return;
    _run(() => widget.c.saveCost(tripId: widget.tripId, id: widget.cost?.id, kind: _kind, amount: v, note: _note.text, fromCash: _fromCash));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(widget.cost == null ? 'Cost of the trip' : 'Change the cost', style: t.titleLarge)),
                if (widget.cost != null)
                  IconButton(
                    tooltip: 'Delete',
                    onPressed: () => _run(() => widget.c.deleteCost(widget.cost!)),
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final k in BusCostKind.values)
                  ChoiceChip(label: Text(k.label), selected: _kind == k, showCheckmark: false, onSelected: (_) => setState(() => _kind = k)),
              ],
            ),
            const SizedBox(height: 14),
            BusMoney(_amount, 'Amount', autofocus: true, error: _error, onSubmitted: _save, onChanged: (_) => setState(() => _error = null)),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Note (optional)'),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _fromCash,
              onChanged: (v) => setState(() => _fromCash = v),
              title: const Text('Paid from the trip\'s cash'),
              subtitle: const Text('Comes off the cash that should be in hand'),
            ),
            const SizedBox(height: 10),
            DebtButton(label: 'Save the cost', icon: Icons.check_rounded, color: context.cash.outButton, onTap: _save),
          ],
        ),
      ),
    );
  }
}

Future<void> showCloseTrip(BuildContext context, String tripId) async {
  final c = context.read<BusController>();
  final last = await c.lastCashBook();
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 520),
    builder: (_) => _CloseSheet(c: c, tripId: tripId, last: last),
  );
}

class _CloseSheet extends StatefulWidget {
  final BusController c;
  final String tripId;
  final Account? last;

  const _CloseSheet({required this.c, required this.tripId, this.last});

  @override
  State<_CloseSheet> createState() => _CloseSheetState();
}

class _CloseSheetState extends State<_CloseSheet> {
  bool _record = false;
  late Account? _book = widget.last ?? widget.c.cashBooks.firstOrNull;
  bool _busy = false;

  Future<void> _close() async {
    if (_busy) return;
    _busy = true;
    final done = await busTry(context, () => widget.c.close(widget.tripId, cashBook: _record ? _book : null), done: 'Trip closed');
    _busy = false;
    if (done && mounted) Navigator.pop(context);
  }

  static String _written(TripState trip) {
    final lines = [
      if (trip.collected >= 0.005) 'a Cash In line of ${Fmt.money(trip.collected)}',
      if (trip.cost >= 0.005) 'a Cash Out line of ${Fmt.money(trip.cost)}',
    ];
    if (lines.isEmpty) return 'There is no money on this trip, so nothing is written.';
    final back = lines.length == 1 ? 'it' : 'them';
    return 'Writes ${lines.join(' and ')}.${trip.isFinal ? '' : ' Reopening the trip takes $back away.'}';
  }

  @override
  Widget build(BuildContext context) {
    final trip = widget.c.book.trip(widget.tripId);
    if (trip == null) return const SizedBox(height: 80);
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Close the trip', style: t.titleLarge),
            Text('${trip.title}, ${Fmt.day(trip.trip.day)}, ${clock(trip.trip.leaves)}', style: t.bodySmall?.copyWith(color: c.muted)),
            const SizedBox(height: 14),
            for (final m in PayMethod.values)
              if (trip.receivedBy(m) >= 0.005) BusSum('Received, ${m.label.toLowerCase()}', Fmt.money(trip.receivedBy(m))),
            if (trip.givenBack >= 0.005) BusSum('Given back', '-${Fmt.money(trip.givenBack)}'),
            BusSum('Collected', Fmt.money(trip.collected), color: c.inText),
            if (trip.cost >= 0.005) BusSum('Costs', '-${Fmt.money(trip.cost)}', color: c.outText),
            BusSum('Left', Fmt.money(trip.leftOver), strong: true),
            BusSum('Cash that should be in hand', Fmt.money(trip.cashInHand)),
            if (trip.reserved > 0) ...[
              const SizedBox(height: 8),
              BusNotice('${trip.reserved} ${trip.reserved == 1 ? 'seat is' : 'seats are'} still reserved and not confirmed.', color: warnColor(context)),
            ],
            const SizedBox(height: 14),
            CashBookChoice(
              record: _record,
              book: _book,
              books: widget.c.cashBooks,
              onRecord: (v) => setState(() => _record = v),
              onBook: (a) => setState(() => _book = a),
              words: (
                'Also record in a cash book',
                _written(trip),
              ),
              none: 'Add an Expense Tracker or a Shop to keep this money in a cash book too.',
            ),
            const SizedBox(height: 8),
            Text(
              trip.isFinal
                  ? 'Its day is over, so it cannot be reopened.'
                  : 'A closed trip cannot be changed. It can be reopened until ${Fmt.dayShort(trip.trip.lastDay)} is over.',
              style: t.bodySmall?.copyWith(color: c.muted),
            ),
            const SizedBox(height: 14),
            DebtButton(label: 'Close the trip', icon: Icons.task_alt_rounded, color: busColors(context).add, onTap: _close),
          ],
        ),
      ),
    );
  }
}
