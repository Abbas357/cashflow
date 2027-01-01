import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/calculator.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../data/repositories/ledger_repository.dart';
import '../../l10n/shared_texts.dart';
import '../../state/ledger_controller.dart';
import '../../state/open_thing.dart';
import '../../state/period.dart';
import '../../state/settings_controller.dart';
import '../sharing/invite_widgets.dart';
import '../widgets/common.dart';
import 'menu_items.dart';

class _Result {
  final IconData icon;
  final String title;
  final String kind;
  final void Function(BuildContext context) run;
  final String keywords;

  /// A second line, for what was found in an account: which account, and what tells it from the others.
  final String? detail;

  /// Stands in place of the kind.
  final Widget? amount;

  const _Result(this.icon, this.title, this.kind, this.run, {this.keywords = '', this.detail, this.amount});

  double get height => detail == null ? 44 : 56;
}

/// Their main screens show the person that [openThing] names. Of any other type only the account opens.
const _showPeople = {
  AccountType.debt,
  AccountType.bills,
  AccountType.rent,
  AccountType.invoices,
  AccountType.bookings,
  AccountType.tailor,
  AccountType.instalments,
};

Future<void> showMenuSearch(BuildContext context) {
  // Opened from the drawer: close it first so the result lands on the page.
  final scaffold = Scaffold.maybeOf(context);
  if (scaffold?.isDrawerOpen ?? false) scaffold!.closeDrawer();
  if (context.isPhone) {
    return showDialog(
      context: context,
      useSafeArea: false,
      builder: (_) => const Dialog.fullscreen(child: _MenuSearch()),
    );
  }
  return showDialog(
    context: context,
    barrierColor: Colors.black38,
    builder: (_) => Align(
      alignment: const Alignment(0, -0.55),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 480),
        child: const Material(
          clipBehavior: Clip.antiAlias,
          borderRadius: BorderRadius.all(Radius.circular(16)),
          elevation: 8,
          child: _MenuSearch(),
        ),
      ),
    ),
  );
}

class _MenuSearch extends StatefulWidget {
  const _MenuSearch();

  @override
  State<_MenuSearch> createState() => _MenuSearchState();
}

class _MenuSearchState extends State<_MenuSearch> {
  final _query = TextEditingController();
  final _scroll = ScrollController();
  int _selected = 0;

  /// In the accounts on this device, for what was typed when the typing last stopped.
  List<_Result> _found = const [];
  bool _waiting = false;
  Timer? _pause;

  @override
  void dispose() {
    _pause?.cancel();
    _query.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _typed() {
    _pause?.cancel();
    final q = _query.text.trim();
    setState(() {
      _selected = 0;
      _waiting = q.length > 1;
      if (!_waiting) _found = const [];
    });
    if (_waiting) _pause = Timer(const Duration(milliseconds: 250), () => _find(q));
  }

  Future<void> _find(String q) async {
    final found = await _findIn(context.read<LedgerController>(), q, hidden: context.read<SettingsController>().hideAmounts);
    if (!mounted || _query.text.trim() != q) return;
    setState(() {
      _found = found;
      _waiting = false;
    });
  }

  static Future<List<_Result>> _findIn(LedgerController ledger, String q, {required bool hidden}) async {
    final accounts = {for (final a in ledger.accounts) a.id: a};
    final books = accounts.values.where((a) => a.isCashBook).map((a) => a.id);
    final amount = searchedAmount(q);
    final (entries, people, invoices) = await (
      ledger.repo.findEntries(books, q),
      ledger.repo.findPeople(accounts.keys, q),
      ledger.repo.findInvoices(accounts.keys, q),
    ).wait;

    Future<void> open(BuildContext context, String account, String? thing) async {
      await openAccount(context, account);
      if (thing != null) openThing.value = (account, thing);
    }

    String detail(String account, [String more = '']) => [accounts[account]!.name, if (more.isNotEmpty) more].join('  ·  ');

    final ofEntries = [
      for (final e in entries)
        _Result(
          e.isIn ? Icons.add_rounded : Icons.remove_rounded,
          e.title,
          e.type.label,
          (ctx) {
            // An entry without a note was found by its amount, which the search of its account finds too.
            final note = e.note.trim().isNotEmpty ? e.note.trim() : (hidden ? amount : null) ?? amountText(e.amount);
            ctx.go(Routes.withQuery(Routes.account(e.accountId), {'period': PeriodKind.all.name, 'q': note}));
            if (accounts[e.accountId]!.type == AccountType.shop) openThing.value = (e.accountId, e.id);
          },
          detail: detail(e.accountId, Fmt.dayShort(e.occurredAt)),
          amount: AmountText(e.amount, isIn: e.isIn, veil: true, symbol: ledger.symbolOf(e.accountId)),
        ),
    ];
    final ofPeople = [
      for (final p in people)
        _Result(
          Icons.person_outline_rounded,
          p.name,
          texts.person,
          (ctx) => open(ctx, p.accountId, _showPeople.contains(accounts[p.accountId]!.type) ? p.id : null),
          detail: detail(p.accountId, p.phone),
        ),
    ];
    final ofInvoices = [
      for (final i in invoices)
        _Result(
          Icons.receipt_long_outlined,
          [i.number, i.customer].where((s) => s.isNotEmpty).join('  ·  '),
          i.number.isEmpty ? texts.menuKindEstimate : texts.menuKindInvoice,
          (ctx) => open(ctx, i.accountId, i.id),
          detail: detail(i.accountId, Fmt.dayShort(i.on)),
        ),
    ];
    // Digits are an amount more often than part of a phone number.
    return amount != null ? [...ofEntries, ...ofInvoices, ...ofPeople] : [...ofPeople, ...ofInvoices, ...ofEntries];
  }

  List<_Result> _results() {
    final ledger = context.read<LedgerController>();
    final settings = context.read<SettingsController>();
    final dark = settings.isDark(context);

    void go(BuildContext ctx, String path) => GoRouter.of(ctx).go(path);

    final all = <_Result>[
      for (final item in menuItems(ledger.current == null ? AccountType.expense : ledger.current!.type))
        _Result(item.icon, item.label, texts.menuKindPage, (ctx) => go(ctx, item.path), keywords: item.keywords),
      if (ledger.canEdit) ...[
        for (final type in EntryType.values)
          _Result(
            type.isIn ? Icons.add_rounded : Icons.remove_rounded,
            type.label,
            texts.menuKindAction,
            (ctx) => go(ctx, Routes.withQuery(Routes.newEntry(type, ledger.current!.id), ledger.viewQuery)),
          ),
      ],
      _Result(
        dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
        dark ? texts.menuToLight : texts.menuToDark,
        texts.menuKindAction,
        (ctx) => settings.setThemeMode(dark ? ThemeMode.light : ThemeMode.dark),
      ),
      for (final a in ledger.accounts)
        _Result(Icons.folder_open_rounded, a.name, texts.menuKindAccount, (ctx) async {
          await ledger.selectAccount(a);
          if (ctx.mounted) go(ctx, Routes.home);
        }),
    ];

    final q = _query.text.trim().toLowerCase();
    if (q.isEmpty) return all;
    bool hit(_Result r) =>
        r.title.toLowerCase().contains(q) ||
        r.keywords.contains(q) ||
        r.kind.toLowerCase() == q;
    final found = all.where(hit).toList()
      ..sort((a, b) {
        final sa = a.title.toLowerCase().startsWith(q) ? 0 : 1;
        final sb = b.title.toLowerCase().startsWith(q) ? 0 : 1;
        return sa - sb;
      });
    return [...found, ..._found];
  }

  void _run(_Result r) {
    // The search box is a route on the root navigator; capture the page context beneath it before closing.
    final nav = Navigator.of(context);
    final target = nav.context;
    nav.pop();
    r.run(target);
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent e, List<_Result> results) {
    if (e is! KeyDownEvent && e is! KeyRepeatEvent) return KeyEventResult.ignored;
    if (e.logicalKey == LogicalKeyboardKey.arrowDown) {
      setState(() => _selected = (_selected + 1).clamp(0, results.length - 1));
    } else if (e.logicalKey == LogicalKeyboardKey.arrowUp) {
      setState(() => _selected = (_selected - 1).clamp(0, results.length - 1));
    } else if (e.logicalKey == LogicalKeyboardKey.enter && results.isNotEmpty) {
      // What was found for fewer letters is not what was asked for.
      if (!_waiting || results[_selected].detail == null) _run(results[_selected]);
    } else {
      return KeyEventResult.ignored;
    }
    if (_scroll.hasClients) {
      _scroll.animateTo(
        (results.take(_selected).fold(0.0, (sum, r) => sum + r.height) - 120).clamp(0, _scroll.position.maxScrollExtent),
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
      );
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final c = context.cash;
    final results = _results();
    if (_selected >= results.length) _selected = results.isEmpty ? 0 : results.length - 1;

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Focus(
              onKeyEvent: (n, e) => _onKey(n, e, results),
              child: TextField(
                controller: _query,
                autofocus: true,
                onChanged: (_) => _typed(),
                decoration: InputDecoration(
                  hintText: texts.menuSearchHint,
                  prefixIcon: context.isPhone
                      ? IconButton(
                          tooltip: texts.close,
                          icon: const Icon(Icons.arrow_back_rounded),
                          onPressed: () => Navigator.pop(context),
                        )
                      : const Icon(Icons.search_rounded),
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
              ),
            ),
          ),
          Divider(height: 1, color: c.hairline),
          Flexible(
            child: results.isEmpty && _waiting
                ? const SizedBox(height: 56)
                : results.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(texts.menuNoMatch, style: t.bodyMedium?.copyWith(color: c.muted)),
                  )
                : ListView.builder(
                    controller: _scroll,
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(6),
                    itemCount: results.length,
                    itemBuilder: (_, i) {
                      final r = results[i];
                      final on = i == _selected;
                      return Material(
                        color: on ? scheme.primary.withValues(alpha: 0.10) : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => _run(r),
                          onHover: (h) => h ? setState(() => _selected = i) : null,
                          child: SizedBox(
                            height: r.height,
                            child: Row(
                              children: [
                                const SizedBox(width: 12),
                                Icon(r.icon, size: 20, color: on ? scheme.primary : c.muted),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(r.title, style: t.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                                      if (r.detail case final detail?)
                                        Text(detail, style: t.labelSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                r.amount ?? Text(r.kind, style: t.labelSmall),
                                const SizedBox(width: 12),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (!context.isPhone)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: c.hairline))),
              child: Text(
                texts.menuSearchKeysHint,
                style: t.labelSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
      ),
    );
  }
}
