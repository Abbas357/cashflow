import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/calculator.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/bookings_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/booking_controller.dart';
import '../../state/open_thing.dart';
import '../guide/spot.dart';
import '../widgets/common.dart';
import 'booking_widgets.dart';

void openBookingItems(BuildContext context) {
  final c = context.read<BookingController>();
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: thingPageRoute),
      builder: (_) => ChangeNotifierProvider.value(value: c, child: const BookingItemsPage()),
    ),
  );
}

/// A new thing, or [item] changed. Returns what was saved.
Future<BookingItem?> openBookingItemForm(BuildContext context, {BookingItem? item}) {
  final c = context.read<BookingController>();
  return openAdaptive<BookingItem>(
    context,
    ChangeNotifierProvider.value(value: c, child: _ItemForm(item: item)),
    height: 640,
  );
}

String itemRateText(BookingItem i) => bookingsWords.rate(i.charge.name, Fmt.money(i.rate));

class BookingItemsPage extends StatelessWidget {
  const BookingItemsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<BookingController>();
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final items = c.book.items;
    final today = c.book.today;
    return Scaffold(
      appBar: AppBar(title: Text(bookingsWords.thingsYouHire)),
      floatingActionButton: c.canEdit
          ? FloatingActionButton.extended(
              onPressed: () => openBookingItemForm(context),
              icon: const Icon(Icons.add_rounded),
              label: Text(bookingsWords.thingAdd),
            )
          : null,
      body: items.isEmpty
          ? EmptyState(
              icon: Icons.inventory_2_outlined,
              title: bookingsWords.thingsNone,
              message: bookingsWords.thingsNoneText,
            )
          : PageBody(
              maxWidth: 720,
              children: [
                for (final i in items)
                  Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
                      title: Text(i.name, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                        [
                          itemRateText(i),
                          bookingsWords.thingCount(i.quantity),
                          if (i.deposit >= 0.005) bookingsWords.thingDepositIs(Fmt.money(i.deposit)),
                        ].join('  ·  '),
                        style: t.bodySmall?.copyWith(color: cash.muted),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(bookingsWords.thingFree(c.book.free(i.id, (from: today, to: dayAfter(today, 1)))), style: t.labelLarge),
                          Text(texts.todayInside, style: t.labelSmall?.copyWith(color: cash.muted)),
                        ],
                      ),
                      onTap: c.canEdit ? () => openBookingItemForm(context, item: i) : null,
                    ),
                  ),
                const SizedBox(height: 72),
              ],
            ),
    );
  }
}

class _ItemForm extends StatefulWidget {
  final BookingItem? item;

  const _ItemForm({this.item});

  @override
  State<_ItemForm> createState() => _ItemFormState();
}

class _ItemFormState extends State<_ItemForm> {
  final _name = TextEditingController();
  final _rate = TextEditingController();
  final _quantity = TextEditingController(text: '1');
  final _deposit = TextEditingController();
  ChargeBy _by = ChargeBy.day;
  String? _nameError, _rateError;
  bool _saving = false;

  static String _plain(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

  @override
  void initState() {
    super.initState();
    final i = widget.item;
    if (i != null) {
      _name.text = i.name;
      _rate.text = _plain(i.rate);
      _quantity.text = '${i.quantity}';
      if (i.deposit >= 0.005) _deposit.text = _plain(i.deposit);
      _by = i.charge;
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _rate, _quantity, _deposit]) {
      c.dispose();
    }
    super.dispose();
  }

  double _num(TextEditingController c) => evaluateExpression(c.text) ?? 0;

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _nameError = _name.text.trim().isEmpty ? bookingsWords.thingNameMissing : null;
      _rateError = _num(_rate) <= 0 ? bookingsWords.thingRateMissing : null;
    });
    if (_nameError != null || _rateError != null) return;
    setState(() => _saving = true);
    try {
      final saved = await context.read<BookingController>().saveItem(
        id: widget.item?.id,
        name: _name.text,
        by: _by,
        rate: _num(_rate),
        quantity: int.tryParse(_quantity.text.trim()) ?? 1,
        deposit: _num(_deposit),
      );
      if (mounted) Navigator.pop(context, saved);
    } on BookingLocked catch (e) {
      if (mounted) toast(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final c = context.read<BookingController>();
    final ok = await confirm(
      context,
      title: bookingsWords.thingRemoveTitle(widget.item!.name),
      message: bookingsWords.thingRemoveText,
      confirmLabel: texts.remove,
    );
    if (!ok || !mounted) return;
    try {
      await c.deleteItem(widget.item!);
      if (mounted) Navigator.pop(context);
    } on BookingLocked catch (e) {
      if (mounted) toast(context, e.message);
    }
  }

  Widget _number(TextEditingController c, String label, {String? prefix, String? helper, String? error, bool whole = false}) => TextField(
    controller: c,
    keyboardType: TextInputType.numberWithOptions(decimal: !whole),
    inputFormatters: [FilteringTextInputFormatter.allow(whole ? RegExp(r'[0-9]') : RegExp(r'[0-9.+\-*/×÷−]'))],
    onChanged: (_) => setState(() {
      _rateError = null;
    }),
    decoration: InputDecoration(labelText: label, prefixText: prefix, helperText: helper, errorText: error),
  );

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final side = context.isPhone ? 16.0 : 24.0;
    final money = Fmt.currency.isEmpty ? null : '${Fmt.currency} ';
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item == null ? bookingsWords.thingAdd : bookingsWords.thingEdit(widget.item!.name)),
        actions: [
          if (widget.item != null)
            IconButton(tooltip: texts.remove, icon: const Icon(Icons.delete_outline_rounded), onPressed: _delete),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 12, side, 24),
        children: [
          Spot(
            'name',
            child: TextField(
              controller: _name,
              autofocus: widget.item == null,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() => _nameError = null),
              decoration: InputDecoration(labelText: texts.name, hintText: bookingsWords.thingNameHint, errorText: _nameError),
            ),
          ),
          const SizedBox(height: 18),
          Text(bookingsWords.thingCharged, style: t.labelLarge),
          const SizedBox(height: 8),
          Spot(
            'rate',
            ready: _num(_rate) > 0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SegmentedButton<ChargeBy>(
                  showSelectedIcon: false,
                  segments: [for (final b in ChargeBy.values) ButtonSegment(value: b, label: Text(b.label))],
                  selected: {_by},
                  onSelectionChanged: (s) => setState(() => _by = s.first),
                ),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _number(_rate, bookingsWords.rateLabel(_by.name), prefix: money, error: _rateError)),
                    const SizedBox(width: 12),
                    SizedBox(width: 130, child: _number(_quantity, bookingsWords.thingMany, whole: true, helper: bookingsWords.thingHave)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _number(_deposit, bookingsWords.thingDeposit, prefix: money, helper: bookingsWords.thingDepositHelp),
          const SizedBox(height: 18),
          Text(
            bookingsWords.thingLimit,
            style: t.bodySmall?.copyWith(color: context.cash.muted),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 8, side, 12 + MediaQuery.viewInsetsOf(context).bottom),
          child: Spot(
            'save',
            child: FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 52), backgroundColor: bookingColors(context).add),
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.check_rounded),
              label: Text(widget.item == null ? texts.add : texts.save),
            ),
          ),
        ),
      ),
    );
  }
}
