import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../state/bills_and_todo.dart';
import '../../state/bills_controller.dart';
import '../../state/settings_controller.dart';
import '../../state/todo_controller.dart';
import '../dues/cash_book_choice.dart' show noCashBook;
import '../widgets/common.dart';
import 'todo_widgets.dart';

/// The cash book chosen here before, or the only one there is, with what is in it.
(Account, double)? _chosenBook(TodoController c, SettingsController settings) {
  final id = settings.affordBook(c.accountId);
  return c.balances.where((b) => b.$1.id == id).firstOrNull ?? (c.balances.length == 1 ? c.balances.single : null);
}

BillsAndTodo _all(BuildContext context) => BillsAndTodo(context.watch<BillsController>().book, context.watch<TodoController>().book);

String _untilText(DateTime d, DateTime today) => d == today ? 'today' : Fmt.dayShort(d).replaceFirst(' ${today.year}', '');

/// "Can I afford it", in one line. A tap opens the sum behind it.
class AffordRow extends StatelessWidget {
  final DateTime until;
  final ValueChanged<DateTime> onUntil;

  const AffordRow({super.key, required this.until, required this.onUntil});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TodoController>();
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final book = _chosenBook(c, context.read<SettingsController>());
    final sum = book == null ? null : _all(context).afford(book.$2, until);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: c.balances.isEmpty ? null : () => openAfford(context, until, onUntil),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
          child: Row(
            children: [
              Icon(Icons.account_balance_wallet_outlined, size: 20, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Can I afford it?', style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    Text(
                      sum != null
                          ? '${book!.$1.name}, left by ${_untilText(until, c.book.today)}'
                          : c.balances.isEmpty
                          ? noCashBook(context, 'Add an Expense Tracker or a Shop to see this.')
                          : 'Choose a cash book to see what is left.',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodySmall?.copyWith(color: cash.muted),
                    ),
                  ],
                ),
              ),
              if (sum != null) ...[
                const SizedBox(width: 8),
                Text(veiled(context, Fmt.money(sum.left)), style: moneyStyle(t.titleMedium, weight: FontWeight.w800, color: sum.left < 0 ? cash.outText : cash.inText)),
              ],
              if (c.balances.isNotEmpty) Icon(Icons.chevron_right_rounded, color: cash.muted),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> openAfford(BuildContext context, DateTime until, ValueChanged<DateTime> onUntil) {
  final c = context.read<TodoController>();
  final bills = context.read<BillsController>();
  final settings = context.read<SettingsController>();
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 520),
    builder: (_) => MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: c),
        ChangeNotifierProvider.value(value: bills),
        ChangeNotifierProvider.value(value: settings),
      ],
      child: _AffordSheet(until: until, onUntil: onUntil),
    ),
  );
}

class _AffordSheet extends StatefulWidget {
  final DateTime until;
  final ValueChanged<DateTime> onUntil;

  const _AffordSheet({required this.until, required this.onUntil});

  @override
  State<_AffordSheet> createState() => _AffordSheetState();
}

class _AffordSheetState extends State<_AffordSheet> {
  late DateTime _until = widget.until;

  void _set(DateTime d) {
    setState(() => _until = d);
    widget.onUntil(d);
  }

  Future<void> _pick(DateTime today) async {
    final d = await showDatePicker(
      context: context,
      helpText: 'Up to',
      initialDate: _until.isBefore(today) ? today : _until,
      firstDate: today,
      lastDate: DateTime(today.year + 5),
    );
    if (d != null) _set(dayOf(d));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TodoController>();
    final settings = context.read<SettingsController>();
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final today = c.book.today;
    final book = _chosenBook(c, settings);
    final all = _all(context);
    final sum = book == null ? null : all.afford(book.$2, _until);
    final repeats =
        all.bills.payable.any((b) => b.bill.every != BillEvery.once) ||
        c.book.open.any((s) => s.item.repeats != TodoRepeat.never && s.planned != null);
    final varies = sum != null && all.bills.payable.any((b) => b.bill.varies && b.expected >= 0.005 && b.unpaid(until: _until).isNotEmpty);
    DateTime end(int months) => DateTime(today.year, today.month + 1 + months, 0);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Can I afford it?', style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('This only reads the cash book. Nothing is written in it.', style: t.bodySmall?.copyWith(color: cash.muted)),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: book?.$1.id,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'With the money in', prefixIcon: Icon(Icons.menu_book_outlined)),
              items: [
                for (final (a, _) in c.balances) DropdownMenuItem(value: a.id, child: Text(a.name, overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (id) async {
                if (id == null) return;
                await settings.setAffordBook(c.accountId, id);
                c.redraw();
                if (mounted) setState(() {});
              },
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (label, day) in [('End of this month', end(0)), ('End of next month', end(1))])
                  ChoiceChip(label: Text(label), selected: _until == day, showCheckmark: false, onSelected: (_) => _set(day)),
                InputChip(
                  avatar: const Icon(Icons.event_rounded, size: 18),
                  label: Text(_until == end(0) || _until == end(1) ? 'Another day' : Fmt.dayShort(_until)),
                  selected: _until != end(0) && _until != end(1),
                  showCheckmark: false,
                  onPressed: () => _pick(today),
                ),
              ],
            ),
            if (sum != null) ...[
              const SizedBox(height: 16),
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Column(
                    children: [
                      TodoSum('In ${book!.$1.name} today', Fmt.money(sum.balance)),
                      TodoSum('To collect', '+${Fmt.money(sum.collect)}', color: cash.inText),
                      TodoSum('To buy and pay', '-${Fmt.money(sum.spend)}', color: cash.outText),
                      TodoSum('Bills due', '-${Fmt.money(sum.bills)}', color: cash.outText),
                      const Divider(),
                      TodoSum(
                        sum.left < 0 ? 'Short by ${_untilText(_until, today)}' : 'Left by ${_untilText(_until, today)}',
                        Fmt.money(sum.left.abs()),
                        strong: true,
                        color: sum.left < 0 ? cash.outText : cash.inText,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                [
                  if (repeats) 'What repeats is counted on each of its days.',
                  if (varies) 'A bill that varies counts what it usually comes to.',
                  if (sum.noAmount > 0) '${sum.noAmount} ${sum.noAmount == 1 ? 'bill has' : 'bills have'} no amount yet.',
                  if (sum.noDay > 0) '${sum.noDay} with no day ${sum.noDay == 1 ? 'is' : 'are'} not counted.',
                ].join(' '),
                style: t.bodySmall?.copyWith(color: cash.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
