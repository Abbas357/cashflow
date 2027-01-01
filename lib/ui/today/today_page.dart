import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/days.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/shared_texts.dart';
import '../../l10n/today_texts.dart';
import '../../services/due_sources.dart';
import '../../services/notifier.dart';
import '../../state/ledger_controller.dart';
import '../../state/open_thing.dart';
import '../../state/today.dart';
import '../accounts/new_account_page.dart';
import '../accounts/type_icon.dart';
import '../sharing/invite_widgets.dart';
import '../shop/shop_widgets.dart' show moneyStyle;
import '../widgets/common.dart';
import '../widgets/lazy_rows.dart';

export '../../l10n/today_texts.dart' show todayTexts;

/// What is due from every account, and the cash in hand. Nothing here writes.
class TodayPage extends StatefulWidget {
  const TodayPage({super.key});

  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  TodayBook? _book;
  int? _seen;
  Timer? _midnight;
  late final AppLifecycleListener _states;

  @override
  void initState() {
    super.initState();
    _states = AppLifecycleListener(
      onResume: () {
        if (_book case final book? when book.today != dayOf(DateTime.now())) _load();
      },
    );
  }

  @override
  void dispose() {
    _midnight?.cancel();
    _states.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final ledger = context.read<LedgerController>();
    final asked = ledger.revision;
    final book = await TodayBook.read(ledger, dueSources);
    // The books changed meanwhile, and a newer reading is on its way.
    if (!mounted || asked != _seen) return;
    setState(() => _book = book);
    _midnight?.cancel();
    _midnight = Timer(dayAfter(book.today, 1).difference(DateTime.now()) + const Duration(seconds: 1), _load);
  }

  Future<void> _open(DueRow row) async {
    final thing = readThingAddress(row.item.address);
    await openAccount(context, row.account.id);
    if (thing != null) openThing.value = thing;
  }

  Future<void> _afford(List<Account> bills) async {
    if (bills.isEmpty) {
      final added = await addAccount(context, type: AccountType.bills);
      if (added != null && mounted) context.go(Routes.home);
      return;
    }
    final account = bills.length == 1 ? bills.single : await _choose(bills);
    if (account != null && mounted) await openAccount(context, account.id);
  }

  Future<Account?> _choose(List<Account> bills) => showDialog<Account>(
    context: context,
    builder: (ctx) => SimpleDialog(
      title: Text(todayWords.affordChoose),
      children: [
        for (final a in bills)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, a),
            child: MoreRow(leading: TypeIcon(a.type, size: 32), title: Text(a.name)),
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final ledger = context.watch<LedgerController>();
    if (!ledger.loading && _seen != ledger.revision) {
      _seen = ledger.revision;
      _load();
    }
    final book = _book;
    return Scaffold(
      appBar: AppBar(title: Text(texts.today)),
      body: book == null ? const Center(child: CircularProgressIndicator()) : _body(context, book, ledger),
    );
  }

  Widget _body(BuildContext context, TodayBook book, LedgerController ledger) {
    final cash = [
      for (final c in book.cash) _CashCard(c, several: book.cash.length > 1, onOpen: (a) => openAccount(context, a.id)),
      if (book.shortfalls.isNotEmpty) _ShortCard(book),
      _AffordLink([for (final a in ledger.accounts) if (a.type == AccountType.bills) a], onTap: _afford),
    ];
    Widget spaced(List<Widget> cards) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final c in cards) Padding(padding: const EdgeInsets.only(bottom: 12), child: c)],
    );
    final side = context.isPhone ? 16.0 : 24.0;
    final padding = EdgeInsets.fromLTRB(side, 12, side, 16);

    if (!context.isDesktop) {
      return MaxWidth(
        maxWidth: 820,
        child: _DueList(book, onOpen: _open, padding: padding.clearOfSystemBars(context), head: [spaced(cash)]),
      );
    }
    return MaxWidth(
      maxWidth: 1180,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _DueList(book, onOpen: _open, padding: padding.copyWith(right: 12).clearOfSystemBars(context))),
          SizedBox(
            width: 384,
            child: SingleChildScrollView(padding: padding.copyWith(left: 12).clearOfSystemBars(context), child: spaced(cash)),
          ),
        ],
      ),
    );
  }
}

/// What a text says in the currency of its account, its amounts as dots while they are hidden.
String _said(BuildContext context, String symbol, String Function() say) {
  final hide = amountsHidden(context, always: true);
  return Fmt.inBook(symbol, () => hide ? Fmt.covered(say) : say());
}

class _DueList extends StatelessWidget {
  final TodayBook book;
  final ValueChanged<DueRow> onOpen;
  final EdgeInsets padding;
  final List<Widget> head;

  const _DueList(this.book, {required this.onOpen, required this.padding, this.head = const []});

  static String _label(DueGroup g) => switch (g) {
    DueGroup.late => todayWords.groupLate,
    DueGroup.today => texts.today,
    DueGroup.week => todayWords.groupWeek,
    DueGroup.month => todayWords.groupMonth,
  };

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final lines = <Widget Function()>[
      for (final MapEntry(key: group, value: rows) in book.groups.entries)
        if (rows.isNotEmpty) ...[
          () => _Heading(_label(group), late: group == DueGroup.late, sums: book.sums([group])),
          for (final (i, row) in rows.indexed)
            () => CardRow(
              index: i,
              count: rows.length,
              divider: Divider(height: 1, indent: 64, color: c.hairline),
              child: _Row(row, onTap: () => onOpen(row)),
            ),
        ],
    ];
    return LazyList(
      padding: padding,
      head: [
        ...head,
        if (book.nothingDue)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
            child: Column(
              children: [
                Icon(Icons.event_available_outlined, size: 40, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 12),
                Text(todayWords.none, style: t.titleMedium, textAlign: TextAlign.center),
                const SizedBox(height: 4),
                Text(todayWords.noneText, style: t.bodyMedium?.copyWith(color: c.muted), textAlign: TextAlign.center),
              ],
            ),
          ),
      ],
      count: lines.length,
      row: (_, i) => lines[i](),
      tail: [
        if (book.unread.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 0),
            child: Text(
              todayWords.unread([for (final type in book.unread) type.label].join(texts.comma)),
              style: t.bodySmall?.copyWith(color: c.muted),
            ),
          ),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  final String text;
  final bool late;
  final List<DueSums> sums;

  const _Heading(this.text, {required this.late, required this.sums});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    Widget sum(String Function(String) say, double amount, String symbol, Color color) => Text(
      _said(context, symbol, () => say(Fmt.money(amount))),
      style: moneyStyle(t.labelLarge, color: color),
      textAlign: TextAlign.end,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 14, 4, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: late ? c.outText : null)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final s in sums)
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 12,
                    children: [
                      if (s.pay > 0) sum(todayWords.toPay, s.pay, s.currency.symbol, c.outText),
                      if (s.collect > 0) sum(todayWords.toCollect, s.collect, s.currency.symbol, c.inText),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final DueRow row;
  final VoidCallback onTap;

  const _Row(this.row, {required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final item = row.item;
    final symbol = row.currency.symbol;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(
          children: [
            TypeIcon(row.account.type, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _said(context, symbol, () => item.say(row.days)),
                    style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [row.account.name, if (row.dayless) Fmt.dayNoYear(item.due)].join('  ·  '),
                    style: t.bodySmall?.copyWith(color: context.cash.muted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (item.amount case final amount?) ...[
              const SizedBox(width: 10),
              AmountText(amount, isIn: item.collect, veil: true, symbol: symbol, style: moneyStyle(t.titleSmall)),
            ],
          ],
        ),
      ),
    );
  }
}

class _CashCard extends StatelessWidget {
  final CashInHand cash;

  /// Another card has another currency.
  final bool several;
  final ValueChanged<Account> onOpen;

  const _CashCard(this.cash, {required this.several, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final symbol = cash.currency.symbol;
    Widget today(String label, double amount, {required bool isIn}) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(color: isIn ? c.inSoft : c.outSoft, borderRadius: BorderRadius.circular(10)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: t.labelMedium?.copyWith(color: isIn ? c.inText : c.outText)),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: AmountText(amount, isIn: isIn, veil: true, symbol: symbol, style: moneyStyle(t.titleMedium, weight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  [todayWords.cash, if (several) cash.currency.code].join('  ·  '),
                  style: t.labelLarge?.copyWith(color: c.muted),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: BalanceText(cash.total, veil: true, symbol: symbol, style: moneyStyle(t.headlineMedium, weight: FontWeight.w800)),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    today(todayWords.inToday, cash.cashIn, isIn: true),
                    const SizedBox(width: 10),
                    today(todayWords.outToday, cash.cashOut, isIn: false),
                  ],
                ),
              ],
            ),
          ),
          for (final (account, balance) in cash.books) ...[
            Divider(height: 1, color: c.hairline),
            InkWell(
              onTap: () => onOpen(account),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 9, 16, 9),
                child: Row(
                  children: [
                    TypeIcon(account.type, size: 28),
                    const SizedBox(width: 10),
                    Expanded(child: Text(account.name, style: t.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis)),
                    const SizedBox(width: 10),
                    BalanceText(balance, veil: true, symbol: symbol, style: moneyStyle(t.titleSmall)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ShortCard extends StatelessWidget {
  final TodayBook book;

  const _ShortCard(this.book);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final short = book.shortfalls;
    String sayShort(Shortfall s) =>
        _said(context, s.currency.symbol, () => todayWords.short(Fmt.money(s.pay), Fmt.money(s.cash), Fmt.money(s.short)));
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
      decoration: BoxDecoration(color: c.outSoft, borderRadius: BorderRadius.circular(14)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.warning_amber_rounded, size: 22, color: c.outText),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, s) in short.indexed) ...[
                  if (i > 0) const SizedBox(height: 10),
                  Text(sayShort(s), style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                  if (s.collect > 0) ...[
                    const SizedBox(height: 4),
                    Text(
                      _said(context, s.currency.symbol, () => todayWords.collectByThen(Fmt.money(s.collect))),
                      style: t.bodyMedium?.copyWith(color: c.inText, fontWeight: FontWeight.w600),
                    ),
                  ],
                ],
                if (book.leftOut.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    todayWords.leftOut([
                      for (final s in book.leftOut) _said(context, s.currency.symbol, () => Fmt.money(s.pay)),
                    ].join(texts.comma)),
                    style: t.bodySmall?.copyWith(color: c.muted),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AffordLink extends StatelessWidget {
  final List<Account> bills;
  final ValueChanged<List<Account>> onTap;

  const _AffordLink(this.bills, {required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => onTap(bills),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
          child: Row(
            children: [
              Icon(Icons.account_balance_wallet_outlined, size: 22, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(todayWords.afford, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    Text(
                      switch (bills) {
                        [] => todayWords.affordAdd(AccountType.bills.label),
                        [final one] => todayWords.affordOpen(one.name),
                        _ => todayWords.affordChoose,
                      },
                      style: t.bodySmall?.copyWith(color: c.muted),
                    ),
                  ],
                ),
              ),
              Icon(bills.isEmpty ? Icons.add_rounded : Icons.chevron_right_rounded, color: c.muted),
            ],
          ),
        ),
      ),
    );
  }
}
