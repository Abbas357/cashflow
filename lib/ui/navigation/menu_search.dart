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
import '../widgets/common.dart';
import 'menu_items.dart';
import 'open_account.dart';

class _Result {
  final IconData icon;
  final String title;
  final String kind;
  final void Function(BuildContext context) run;
  final String keywords;

  /// Of what was found in the books: the account it is in, the heading above the first of its kind, and the colour of money in or out.
  final String? under;
  final String? heading;
  final Color? color;
  const _Result(this.icon, this.title, this.kind, this.run, {this.keywords = '', this.under, this.heading, this.color});

  double get height => (under == null ? 44 : 56) + (heading == null ? 0 : 32);
}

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

/// The types whose main screen shows a person or an invoice that is asked for ([OpensThing]).
const _opensThings = {
  AccountType.debt,
  AccountType.bills,
  AccountType.rent,
  AccountType.invoices,
  AccountType.bookings,
  AccountType.tailor,
  AccountType.instalments,
};

class _MenuSearch extends StatefulWidget {
  const _MenuSearch();

  @override
  State<_MenuSearch> createState() => _MenuSearchState();
}

class _MenuSearchState extends State<_MenuSearch> {
  final _query = TextEditingController();
  final _scroll = ScrollController();
  int _selected = 0;

  /// What was found in the books, for the text [_searched].
  Found _found = noneFound;
  String _searched = '';
  Timer? _pause;

  @override
  void dispose() {
    _pause?.cancel();
    _query.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _typed() {
    setState(() => _selected = 0);
    _pause?.cancel();
    _pause = Timer(const Duration(milliseconds: 250), _find);
  }

  Future<void> _find() async {
    _pause?.cancel();
    final q = _query.text.trim();
    if (q == _searched) return;
    final found = await context.read<LedgerController>().repo.find(q);
    // More was typed meanwhile, and its own search follows.
    if (!mounted || q != _query.text.trim()) return;
    setState(() {
      _found = found;
      _searched = q;
    });
  }

  /// An entry in its cash book, a person or an invoice, each in its account. Only what this person may see is on the device.
  List<_Result> _inBooks({required bool hidden}) {
    final ledger = context.read<LedgerController>();
    final names = {for (final a in ledger.accounts) a.id: a.name};
    const most = LedgerRepository.foundMost;
    final c = context.cash;
    Future<void> open(BuildContext ctx, String account, String thing) async {
      final router = GoRouter.of(ctx);
      if (!_uncover(router)) return;
      final type = ledger.accounts.where((a) => a.id == account).firstOrNull?.type;
      await openAccount(ledger, router, account, thing: _opensThings.contains(type) ? thing : null);
    }

    List<_Result> rows<T>(List<T> list, String Function() heading, String Function(int count) some, String Function(T) account, _Result Function(T, String? heading) row) {
      final title = list.length > most ? some(most) : heading();
      final shown = [for (final x in list.take(most)) if (names.containsKey(account(x))) x];
      return [for (final (i, x) in shown.indexed) row(x, i == 0 ? title : null)];
    }

    return [
      ...rows(
        _found.people,
        () => texts.menuFoundPeople,
        texts.menuFoundPeopleMost,
        (p) => p.accountId,
        (p, heading) => _Result(
          Icons.person_outline_rounded,
          p.name,
          '',
          (ctx) => open(ctx, p.accountId, p.id),
          under: [names[p.accountId]!, if (p.phone.isNotEmpty) p.phone].join(texts.comma),
          heading: heading,
        ),
      ),
      ...rows(
        _found.invoices,
        () => texts.menuFoundInvoices,
        texts.menuFoundInvoicesMost,
        (i) => i.accountId,
        (i, heading) => _Result(
          Icons.receipt_long_outlined,
          i.number.isEmpty ? texts.menuFoundEstimate(i.customer) : texts.menuFoundInvoice(i.number, i.customer),
          '',
          (ctx) => open(ctx, i.accountId, i.id),
          under: names[i.accountId],
          heading: heading,
        ),
      ),
      ...rows(
        _found.entries,
        () => texts.menuFoundEntries,
        texts.menuFoundEntriesMost,
        // An account of a kind that is gone keeps its lines, and has no list to show one in.
        (e) => ledger.accounts.any((a) => a.id == e.accountId && a.isCashBook) ? e.accountId : '',
        (e, heading) => _Result(
          e.type.isIn ? Icons.add_rounded : Icons.remove_rounded,
          e.note.trim().isEmpty ? e.type.label : e.note.trim().replaceAll(RegExp(r'\s+'), ' '),
          hidden ? hiddenAmount : Fmt.money(e.amount, symbol: ledger.symbolOf(e.accountId)),
          (ctx) {
            final router = GoRouter.of(ctx);
            if (!_uncover(router)) return;
            final said = e.note.trim();
            router.go(Routes.withQuery(Routes.account(e.accountId), {'period': PeriodKind.all.name, 'q': said.isEmpty ? amountText(e.amount) : said}));
            if (ledger.accounts.any((a) => a.id == e.accountId && a.type == AccountType.shop)) openThing.value = (e.accountId, e.id);
          },
          under: [names[e.accountId]!, Fmt.dayShort(e.occurredAt)].join(texts.comma),
          heading: heading,
          color: e.type.isIn ? c.inText : c.outText,
        ),
      ),
    ];
  }

  /// A page that was opened over the main screen would hide what is asked for. False when it asks first, because something in it is not saved.
  static bool _uncover(GoRouter router) {
    var free = true;
    for (final m in router.routerDelegate.currentConfiguration.matches.whereType<ShellRouteMatch>()) {
      final shown = m.navigatorKey.currentState;
      shown?.popUntil((r) {
        if (r.settings is Page) return true;
        if (r.popDisposition == RoutePopDisposition.doNotPop) free = false;
        return !free;
      });
      if (!free) unawaited(shown!.maybePop());
    }
    return free;
  }

  List<_Result> _results({bool hidden = false}) {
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
    return [...found, if (q.length > 1) ..._inBooks(hidden: hidden)];
  }

  bool _done = false;

  void _run(_Result r) {
    if (_done) return;
    _done = true;
    // The search box is a route on the root navigator; capture the page context beneath it before closing.
    final nav = Navigator.of(context);
    final target = nav.context;
    nav.pop();
    r.run(target);
  }

  /// Enter does not wait for the pause, and never opens what was found for less than is typed now.
  Future<void> _enter() async {
    await _find();
    if (!mounted || _query.text.trim() != _searched) return;
    final results = _results();
    if (_selected < results.length) _run(results[_selected]);
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent e, List<_Result> results) {
    if (e is! KeyDownEvent && e is! KeyRepeatEvent) return KeyEventResult.ignored;
    if (e.logicalKey == LogicalKeyboardKey.arrowDown) {
      setState(() => _selected = (_selected + 1).clamp(0, results.length - 1));
    } else if (e.logicalKey == LogicalKeyboardKey.arrowUp) {
      setState(() => _selected = (_selected - 1).clamp(0, results.length - 1));
    } else if (e.logicalKey == LogicalKeyboardKey.enter && (results.isNotEmpty || _query.text.trim() != _searched)) {
      unawaited(_enter());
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
    final results = _results(hidden: amountsHidden(context, always: true));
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
            child: results.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      _query.text.trim().length > 1 && _query.text.trim() != _searched ? '' : texts.menuNoMatch,
                      style: t.bodyMedium?.copyWith(color: c.muted),
                    ),
                  )
                : ListView.builder(
                    controller: _scroll,
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(6),
                    itemCount: results.length,
                    itemBuilder: (_, i) {
                      final r = results[i];
                      final on = i == _selected;
                      final row = Material(
                        color: on ? scheme.primary.withValues(alpha: 0.10) : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => _run(r),
                          onHover: (h) => h ? setState(() => _selected = i) : null,
                          child: SizedBox(
                            height: r.under == null ? 44 : 56,
                            child: Row(
                              children: [
                                const SizedBox(width: 12),
                                Icon(r.icon, size: 20, color: r.color ?? (on ? scheme.primary : c.muted)),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(r.title, style: t.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                                      if (r.under != null)
                                        Text(r.under!, style: t.labelSmall?.copyWith(color: c.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(r.kind, style: r.color == null ? t.labelSmall : t.bodyMedium?.copyWith(color: r.color, fontFeatures: const [FontFeature.tabularFigures()])),
                                const SizedBox(width: 12),
                              ],
                            ),
                          ),
                        ),
                      );
                      if (r.heading == null) return row;
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            height: 32,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                              child: Text(r.heading!, style: t.labelMedium?.copyWith(color: c.muted), maxLines: 1, overflow: TextOverflow.ellipsis),
                            ),
                          ),
                          row,
                        ],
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
