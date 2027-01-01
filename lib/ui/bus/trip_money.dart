import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/bus_texts.dart';
import '../../l10n/shared_texts.dart';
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
        appBar: AppBar(title: Text(busWords.costsAndClose)),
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
      title: busWords.reopenTitle,
      message: lines ? busWords.reopenTextBook : busWords.reopenText,
      confirmLabel: busWords.reopen,
      destructive: false,
    );
    if (yes && context.mounted) await busTry(context, () => c.reopen(trip.id), done: busWords.reopened);
  }

  @override
  Widget build(BuildContext context) {
    final bc = context.watch<BusController>();
    final trip = bc.book.trip(tripId);
    if (trip == null) return Center(child: Text(busWords.tripGone));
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
              child: Text(busWords.tripMoney, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            ),
            TripStatusPill(trip.status),
          ],
        ),
        const SizedBox(height: 8),
        BusSum(busWords.moneyFares(trip.booked), Fmt.money(trip.fares)),
        for (final m in PayMethod.values)
          if (trip.receivedBy(m) >= 0.005) BusSum(busWords.moneyReceivedBy(m.name), Fmt.money(trip.receivedBy(m)), color: c.inText),
        if (trip.givenBack >= 0.005) BusSum(busWords.givenBack, '-${Fmt.money(trip.givenBack)}', color: c.outText),
        BusSum(busWords.collected, Fmt.money(trip.collected), strong: true, color: c.inText),
        if (trip.toCollect >= 0.005) BusSum(busWords.stillToCollect, Fmt.money(trip.toCollect), color: warnColor(context)),
        BusSection(
          busWords.costs,
          action: change
              ? TextButton.icon(
                  onPressed: () => openCostForm(context, trip.id),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(busWords.costAdd),
                )
              : null,
        ),
        if (trip.costs.isEmpty)
          Text(
            change ? busWords.costsEmpty : busWords.costsNone,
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
                                    [if (x.note.isNotEmpty) x.note, if (!x.fromCash) busWords.costNotCash].join('  ·  '),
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
        if (trip.costs.isNotEmpty) BusSum(busWords.costs, '-${Fmt.money(trip.cost)}', color: c.outText),
        BusSum(busWords.left, Fmt.money(trip.leftOver), strong: true, color: trip.leftOver < 0 ? c.outText : null),
        BusSum(busWords.cashInHand, Fmt.money(trip.cashInHand)),
        const SizedBox(height: 16),
        if (trip.changedSinceClosed) ...[
          BusNotice(
            [
              busWords.closedThen(Fmt.money(trip.trip.closedIn ?? 0), Fmt.money(trip.trip.closedOut ?? 0)),
              if (!trip.isFinal) busWords.closedThenReopen,
            ].join(' '),
            icon: Icons.sync_problem_rounded,
            color: warnColor(context),
          ),
          const SizedBox(height: 12),
        ],
        if (!bc.canEdit || trip.trip.cancelled)
          const SizedBox()
        else if (trip.trip.closed) ...[
          if (trip.isFinal)
            BusNotice(busWords.closedFinal, icon: Icons.lock_outline_rounded)
          else
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
              onPressed: () => _reopen(context, trip),
              icon: const Icon(Icons.lock_open_rounded, size: 20),
              label: Text(busWords.tripReopen),
            ),
        ] else
          DebtButton(
            label: early ? busWords.tripCloseFrom(Fmt.dayShort(trip.trip.day)) : busWords.tripClose,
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
    setState(() => _error = v < 0.005 ? busWords.amountMissing : null);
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
                Expanded(child: Text(widget.cost == null ? busWords.cost : busWords.costChange, style: t.titleLarge)),
                if (widget.cost != null)
                  IconButton(
                    tooltip: texts.delete,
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
            BusMoney(_amount, texts.amount, autofocus: true, error: _error, onSubmitted: _save, onChanged: (_) => setState(() => _error = null)),
            const SizedBox(height: 12),
            TextField(
              controller: _note,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: busWords.noteOptional),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _fromCash,
              onChanged: (v) => setState(() => _fromCash = v),
              title: Text(busWords.costFromCash),
              subtitle: Text(busWords.costFromCashHelp),
            ),
            const SizedBox(height: 10),
            DebtButton(label: busWords.costSave, icon: Icons.check_rounded, color: context.cash.outButton, onTap: _save),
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
    final done = await busTry(context, () => widget.c.close(widget.tripId, cashBook: _record ? _book : null), done: busWords.tripClosedDone);
    _busy = false;
    if (done && mounted) Navigator.pop(context);
  }

  static String _written(TripState trip) {
    final collected = Fmt.money(trip.collected), costs = Fmt.money(trip.cost);
    final (lines, undo) = switch ((trip.collected >= 0.005, trip.cost >= 0.005)) {
      (false, false) => (busWords.closeNothing, null),
      (true, false) => (busWords.writesIn(collected), busWords.writesUndoOne),
      (false, true) => (busWords.writesOut(costs), busWords.writesUndoOne),
      (true, true) => (busWords.writesBoth(collected, costs), busWords.writesUndoBoth),
    };
    return undo == null || trip.isFinal ? lines : '$lines $undo';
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
            Text(busWords.tripClose, style: t.titleLarge),
            Text('${trip.title}, ${Fmt.day(trip.trip.day)}, ${clock(trip.trip.leaves)}', style: t.bodySmall?.copyWith(color: c.muted)),
            const SizedBox(height: 14),
            for (final m in PayMethod.values)
              if (trip.receivedBy(m) >= 0.005) BusSum(busWords.moneyReceivedBy(m.name), Fmt.money(trip.receivedBy(m))),
            if (trip.givenBack >= 0.005) BusSum(busWords.givenBack, '-${Fmt.money(trip.givenBack)}'),
            BusSum(busWords.collected, Fmt.money(trip.collected), color: c.inText),
            if (trip.cost >= 0.005) BusSum(busWords.costs, '-${Fmt.money(trip.cost)}', color: c.outText),
            BusSum(busWords.left, Fmt.money(trip.leftOver), strong: true),
            BusSum(busWords.cashInHand, Fmt.money(trip.cashInHand)),
            if (trip.reserved > 0) ...[
              const SizedBox(height: 8),
              BusNotice(busWords.closeReserved(trip.reserved), color: warnColor(context)),
            ],
            const SizedBox(height: 14),
            CashBookChoice(
              record: _record,
              book: _book,
              books: widget.c.cashBooks,
              onRecord: (v) => setState(() => _record = v),
              onBook: (a) => setState(() => _book = a),
              words: (
                busWords.closeBook,
                _written(trip),
              ),
              none: busWords.closeNoBook,
            ),
            const SizedBox(height: 8),
            Text(
              trip.isFinal
                  ? busWords.closeFinal
                  : busWords.closeUntil(Fmt.dayShort(trip.trip.lastDay)),
              style: t.bodySmall?.copyWith(color: c.muted),
            ),
            const SizedBox(height: 14),
            DebtButton(label: busWords.tripClose, icon: Icons.task_alt_rounded, color: busColors(context).add, onTap: _close),
          ],
        ),
      ),
    );
  }
}
