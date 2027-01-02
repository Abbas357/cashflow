import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/days.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/shared_texts.dart';
import '../../l10n/today_texts.dart';
import '../../services/notifier.dart';
import '../../state/ledger_controller.dart';
import '../../state/settings_controller.dart';
import '../../state/today.dart';
import '../accounts/new_account_page.dart';
import '../accounts/type_icon.dart';
import '../navigation/open_account.dart';
import '../widgets/common.dart';
import '../widgets/lazy_rows.dart';

// Its texts come in the same download as the page (lib/ui/parts.dart).
export '../../l10n/today_texts.dart' show todayTexts;

/// The cash in hand and what is due, from every account. Nothing is written here.
class TodayPage extends StatefulWidget {
  const TodayPage({super.key});

  @override
  State<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends State<TodayPage> {
  TodayBook? _book;
  bool _failed = false;
  int _seen = -1, _asked = 0;
  late final AppLifecycleListener _life;
  late final LedgerController _ledger = context.read<LedgerController>();

  @override
  void initState() {
    super.initState();
    _ledger.addListener(_changed);
    _life = AppLifecycleListener(
      onResume: () {
        if (_book != null && _book!.today != dayOf(DateTime.now())) _read();
      },
    );
    _changed();
  }

  @override
  void dispose() {
    _ledger.removeListener(_changed);
    _life.dispose();
    super.dispose();
  }

  void _changed() {
    if (_ledger.loading && _book == null || _seen == _ledger.revision) return;
    _read();
  }

  Future<void> _read() async {
    _seen = _ledger.revision;
    final asked = ++_asked;
    TodayBook? book;
    try {
      book = await readToday(_ledger);
    } catch (e) {
      debugPrint('Cash Flow: could not read the page Today: $e');
    }
    // The books changed meanwhile, and a later reading is on its way.
    if (!mounted || asked != _asked) return;
    setState(() {
      _book = book;
      _failed = book == null;
    });
    // The next change reads again.
    if (_failed) _seen = -1;
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final book = _book;
    return Scaffold(
      appBar: AppBar(
        title: Text(texts.today),
        actions: [
          IconButton(
            tooltip: settings.hideAmounts ? texts.amountsShow : texts.amountsHide,
            icon: Icon(settings.hideAmounts ? Icons.visibility_off_outlined : Icons.visibility_outlined),
            onPressed: () => settings.setHideAmounts(!settings.hideAmounts),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: AmountVeil(
        child: book == null
            ? Center(
                child: _failed
                    ? OutlinedButton.icon(onPressed: _read, icon: const Icon(Icons.refresh_rounded), label: Text(texts.tryAgain))
                    : const CircularProgressIndicator(),
              )
            : _Body(book),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final TodayBook book;

  const _Body(this.book);

  @override
  Widget build(BuildContext context) {
    final side = [if (book.cash.isNotEmpty) _CashCard(book.cash), const _AffordLink()];
    final groups = [
      for (final when in TodayWhen.values)
        if (book.rows(when).isNotEmpty) (when, book.rows(when)),
    ];
    final head = [
      for (final s in book.shorts) _ShortCard(s, others: s == book.shorts.last ? book.notCounted : const []),
      if (book.failed.isNotEmpty) _Note(todayWords.failed([for (final t in book.failed) t.label].join(texts.comma))),
    ];
    final none = EmptyState(icon: Icons.event_available_outlined, title: todayWords.empty, message: todayWords.emptyText);

    // Each group is its head, then its rows, so that a long list is built only as it is scrolled.
    final rows = <Widget Function(BuildContext)>[
      for (final (group, list) in groups) ...[
        (_) => _GroupHead(group, TodaySums.of(list)),
        for (final (i, r) in list.indexed)
          (context) => CardRow(index: i, count: list.length, divider: Divider(height: 1, color: context.cash.hairline), child: _Row(r)),
      ],
    ];
    Widget list(List<Widget> head, {required double side}) => LazyList(
      padding: EdgeInsets.fromLTRB(side, 16, side, 24).clearOfSystemBars(context),
      head: head,
      count: rows.length,
      row: (context, i) => MaxWidth(maxWidth: 820, child: rows[i](context)),
      tail: [if (groups.isEmpty) none],
    );

    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth < 820) {
          return list([
            for (final w in [...head, ...side]) MaxWidth(maxWidth: 820, child: w),
          ], side: 16);
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: box.maxWidth >= 1100 ? 380 : 320,
              child: ListView(padding: const EdgeInsets.fromLTRB(24, 16, 0, 24).clearOfSystemBars(context), children: side),
            ),
            Expanded(child: list([for (final w in head) MaxWidth(maxWidth: 820, child: w)], side: 24)),
          ],
        );
      },
    );
  }
}

const _gap = EdgeInsets.only(bottom: 12);

TextStyle _money(TextStyle? style, Color? color) =>
    (style ?? const TextStyle()).copyWith(color: color, fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()]);

/// A line must not break between the symbol and the number.
String _unbroken(String text, String symbol) =>
    Fmt.symbolAfter ? text.replaceAll(' $symbol', '\u00A0$symbol') : text.replaceAll('$symbol ', '$symbol\u00A0');

/// An amount of [currency], or the dots.
String _amount(BuildContext context, BookCurrency currency, double value) => veiled(context, Fmt.money(value, symbol: currency.symbol));

class _ShortCard extends StatelessWidget {
  final TodayShort short;
  final List<String> others;

  const _ShortCard(this.short, {required this.others});

  @override
  Widget build(BuildContext context) {
    final c = context.cash;
    final t = Theme.of(context).textTheme;
    String money(double v) => _unbroken(_amount(context, short.currency, v), short.currency.symbol);
    return Padding(
      padding: _gap,
      child: Card(
        margin: EdgeInsets.zero,
        color: c.outSoft,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.trending_down_rounded, color: c.outText),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      todayWords.short(money(short.toPay), money(short.cash), money(short.short)),
                      style: t.titleSmall?.copyWith(color: c.outText, fontWeight: FontWeight.w700),
                    ),
                    if (short.toCollect >= 0.005) ...[
                      const SizedBox(height: 4),
                      Text(todayWords.shortCollect(money(short.toCollect)), style: t.bodyMedium),
                    ],
                    if (others.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(todayWords.shortOthers(others.join(texts.comma)), style: t.bodySmall),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  final String text;

  const _Note(this.text);

  @override
  Widget build(BuildContext context) => Padding(
    padding: _gap,
    child: Row(
      children: [
        Icon(Icons.info_outline_rounded, size: 18, color: context.cash.muted),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall)),
      ],
    ),
  );
}

class _CashCard extends StatelessWidget {
  final List<CashInHand> cash;

  const _CashCard(this.cash);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    Widget today(CashInHand h, String label, double value, {required bool isIn}) => Expanded(
      child: StatTile(label: label, value: AmountText(value, isIn: isIn, symbol: h.currency.symbol)),
    );
    return Padding(
      padding: _gap,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, h) in cash.indexed) ...[
              if (i > 0) Divider(height: 1, color: c.hairline),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(cash.length > 1 ? texts.labelled(todayWords.cashInHand, h.currency.code) : todayWords.cashInHand, style: t.labelMedium),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: BalanceText(h.total, symbol: h.currency.symbol, style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        today(h, todayWords.inToday, h.inToday, isIn: true),
                        today(h, todayWords.outToday, h.outToday, isIn: false),
                      ],
                    ),
                  ],
                ),
              ),
              for (final (account, balance) in h.books)
                InkWell(
                  onTap: () => openAccount(context.read<LedgerController>(), GoRouter.of(context), account.id, over: Navigator.of(context)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Row(
                      children: [
                        TypeIcon(account.type, size: 24),
                        const SizedBox(width: 10),
                        Expanded(child: Text(account.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.bodyMedium)),
                        const SizedBox(width: 10),
                        Text(_amount(context, h.currency, balance), style: _money(t.bodyMedium, balance < 0 ? c.outText : null)),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 4),
            ],
          ],
        ),
      ),
    );
  }
}

/// The answer is in the account with the bills and the things to do, so this only leads there.
class _AffordLink extends StatelessWidget {
  const _AffordLink();

  Future<void> _open(BuildContext context, List<Account> accounts) async {
    final ledger = context.read<LedgerController>();
    final router = GoRouter.of(context), pages = Navigator.of(context);
    if (accounts.isEmpty) {
      final add = await confirm(
        context,
        title: todayWords.afford,
        message: todayWords.affordNone,
        confirmLabel: todayWords.affordAdd,
        destructive: false,
      );
      if (!add || !context.mounted) return;
      final account = await addAccount(context, type: AccountType.bills);
      if (account != null) await openAccount(ledger, router, account.id, over: pages);
      return;
    }
    final account = accounts.length == 1
        ? accounts.single
        : await showDialog<Account>(
            context: context,
            builder: (ctx) => SimpleDialog(
              title: Text(todayWords.affordWhich),
              children: [
                for (final a in accounts)
                  SimpleDialogOption(
                    onPressed: () => Navigator.pop(ctx, a),
                    child: Row(
                      children: [
                        TypeIcon(a.type, size: 28),
                        const SizedBox(width: 12),
                        Expanded(child: Text(a.name)),
                      ],
                    ),
                  ),
              ],
            ),
          );
    if (account != null) await openAccount(ledger, router, account.id, over: pages);
  }

  @override
  Widget build(BuildContext context) {
    final accounts = [
      for (final a in context.select<LedgerController, List<Account>>((l) => l.accounts))
        if (a.type == AccountType.bills) a,
    ];
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    return Padding(
      padding: _gap,
      child: Card(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _open(context, accounts),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 10, 12),
            child: Row(
              children: [
                Icon(Icons.account_balance_wallet_outlined, size: 20, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(todayWords.afford, style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      Text(
                        switch (accounts.length) {
                          0 => todayWords.affordNoneShort,
                          1 => todayWords.affordIn(accounts.single.name),
                          _ => todayWords.affordWhich,
                        },
                        style: t.bodySmall?.copyWith(color: c.muted),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GroupHead extends StatelessWidget {
  final TodayWhen when;
  final List<TodaySums> sums;

  const _GroupHead(this.when, this.sums);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    Widget sum(String label, TodaySums s, double value, Color color) => Text.rich(
      TextSpan(
        text: '$label ',
        children: [TextSpan(text: _amount(context, s.currency, value), style: _money(t.bodySmall, color))],
      ),
      style: t.bodySmall,
    );
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 16,
        runSpacing: 2,
        children: [
          Text(
            switch (when) {
              TodayWhen.late => todayWords.late,
              TodayWhen.today => texts.today,
              TodayWhen.week => todayWords.week,
              TodayWhen.month => todayWords.month,
            },
            style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: when == TodayWhen.late ? c.outText : null),
          ),
          Wrap(
            spacing: 14,
            children: [
              for (final s in sums) ...[
                if (s.toPay >= 0.005) sum(todayWords.toPay, s, s.toPay, c.outText),
                if (s.toCollect >= 0.005) sum(todayWords.toCollect, s, s.toCollect, c.inText),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final TodayRow row;

  const _Row(this.row);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final TodayRow(:item, :account, :currency) = row;
    final words = Fmt.inBook(currency.symbol, () => item.say(row.days), dots: amountsHidden(context) ? hiddenAmount : null);
    return InkWell(
      onTap: () => openAccount(
        context.read<LedgerController>(),
        GoRouter.of(context),
        account.id,
        thing: readThingAddress(item.address)?.$2,
        over: Navigator.of(context),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            TypeIcon(account.type, size: 34),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_unbroken(words, currency.symbol), style: t.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 2),
                  Text(todayWords.row(account.name, Fmt.dayNoYear(item.due)), style: t.bodySmall?.copyWith(color: c.muted)),
                ],
              ),
            ),
            if (item.amount case final amount?) ...[
              const SizedBox(width: 12),
              Text(
                _amount(context, currency, amount),
                style: _money(t.titleSmall, switch (item.side) {
                  EntryType.cashIn => c.inText,
                  EntryType.cashOut => c.outText,
                  null => null,
                }),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
