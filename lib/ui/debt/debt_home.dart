import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/debt_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../services/ads/ads.dart';
import '../../state/debts.dart';
import '../../state/ledger_controller.dart';
import '../guide/spot.dart';
import '../home/widgets/account_actions.dart';
import '../home/widgets/account_switcher.dart';
import '../navigation/app_menu.dart';
import '../navigation/opens_thing.dart';
import '../pay/pay_menu.dart';
import '../sharing/invite_widgets.dart';
import '../widgets/common.dart';
import 'debt_form.dart';
import 'debt_widgets.dart';
import 'person_pane.dart';

// Its reports and its texts come in the same download as the type (lib/ui/parts.dart).
export '../../l10n/debt_texts.dart' show debtTexts;
export 'debt_guide.dart' show debtGuide;
export 'debt_reports.dart' show debtReport;

enum DebtFilter {
  all,
  overdue,
  dueSoon,
  owing,
  settled;

  bool matches(PersonDebt p, DateTime now) {
    final status = p.status(now);
    return switch (this) {
      DebtFilter.all => true,
      DebtFilter.overdue => status == DebtStatus.overdue,
      DebtFilter.dueSoon => status == DebtStatus.dueToday || status == DebtStatus.dueSoon,
      DebtFilter.owing => !p.isSettled,
      DebtFilter.settled => p.isSettled,
    };
  }

  String get label => switch (this) {
    DebtFilter.all => texts.all,
    DebtFilter.overdue => texts.overdue,
    DebtFilter.dueSoon => debtWords.filterDueSoon,
    DebtFilter.owing => debtWords.filterOwing,
    DebtFilter.settled => texts.settled,
  };
}

class DebtHome extends StatefulWidget {
  const DebtHome({super.key});

  @override
  State<DebtHome> createState() => _DebtHomeState();
}

class _DebtHomeState extends State<DebtHome> with OpensThing {
  static const _beside = 900.0;

  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  bool _searching = false;
  DebtFilter _filter = DebtFilter.all;
  String? _selected;
  bool _wide = false;

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  String? get thingAccount {
    final ledger = context.read<LedgerController>();
    return ledger.loading ? null : ledger.current?.id;
  }

  /// A person.
  @override
  void showThing(String id) {
    if (context.read<LedgerController>().debts.person(id) case final person?) _open(person);
  }

  void _open(PersonDebt p) {
    if (_wide) {
      setState(() => _selected = p.person.id);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: thingPageRoute),
          builder: (_) => PersonPage(personId: p.person.id),
        ),
      );
    }
  }

  void _add(DebtKind kind) {
    final ledger = context.read<LedgerController>();
    if (!ledger.canEditDebts) {
      toast(context, texts.viewOnlyAccount);
      return;
    }
    if (kind == DebtKind.settle && ledger.debts.people.every((p) => p.isSettled)) {
      toast(context, debtWords.nothingOwed);
      return;
    }
    openDebtForm(context, kind: kind);
  }

  // Asked for by hand: the page around it already has the focus, and autofocus never takes it from another.
  void _openSearch() {
    setState(() => _searching = true);
    _searchFocus.requestFocus();
  }

  void _closeSearch() => setState(() {
    _search.clear();
    _searching = false;
  });

  @override
  Widget build(BuildContext context) {
    lookForThing();
    final (book, loading, canEdit) = context.select<LedgerController, (DebtBook, bool, bool)>(
      (l) => (l.debts, l.loading, l.canEditDebts),
    );
    final menuButton = MediaQuery.sizeOf(context).width < Breakpoints.desktop;
    final now = DateTime.now();
    final q = _search.text.trim().toLowerCase();
    final people = [
      for (final p in book.people)
        if (_filter.matches(p, now) &&
            (q.isEmpty ||
                p.person.name.toLowerCase().contains(q) ||
                p.person.phone.contains(q) ||
                p.person.email.contains(q)))
          p,
    ];

    final appBar = AppBar(
      automaticallyImplyLeading: false,
      leading: menuButton ? const MenuButton() : null,
      titleSpacing: menuButton ? 0 : 20,
      title: _searching
          ? TextField(
              controller: _search,
              focusNode: _searchFocus,
              decoration: InputDecoration(
                hintText: debtWords.homeSearchHint,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (_) => setState(() {}),
            )
          : const AccountTitle(),
      actions: [
        if (_searching)
          IconButton(tooltip: texts.searchClose, icon: const Icon(Icons.close_rounded), onPressed: _closeSearch)
        else
          AccountActions(
            children: [
              IconButton(tooltip: texts.search, icon: const Icon(Icons.search_rounded), onPressed: _openSearch),
              const PayMenu(),
            ],
          ),
      ],
    );

    final body = loading
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              const InvitationBanner(),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final beside = _wide = box.maxWidth >= _beside;
                    final chosen = beside
                        ? (_selected == null ? null : book.person(_selected!)) ?? people.firstOrNull
                        : null;
                    final list = _PeopleList(
                      people: people,
                      book: book,
                      filter: _filter,
                      onFilter: (f) => setState(() => _filter = f),
                      selected: chosen?.person.id,
                      onOpen: _open,
                      searching: q.isNotEmpty,
                      canEdit: canEdit,
                      onGive: () => _add(DebtKind.give),
                      onTake: () => _add(DebtKind.take),
                    );
                    if (!beside) return list;
                    return Row(
                      children: [
                        SizedBox(width: box.maxWidth >= 1200 ? 440 : 380, child: list),
                        VerticalDivider(width: 1, color: Theme.of(context).dividerTheme.color),
                        Expanded(
                          child: chosen == null
                              ? EmptyState(
                                  icon: Icons.handshake_outlined,
                                  title: debtWords.homePick,
                                  message: debtWords.homePickText,
                                )
                              : MaxWidth(
                                  maxWidth: 720,
                                  child: BesideList(
                                    id: chosen.person.id,
                                    picked: _selected == chosen.person.id,
                                    child: PersonPane(
                                      key: ValueKey(chosen.person.id),
                                      personId: chosen.person.id,
                                      onGone: () => setState(() => _selected = null),
                                    ),
                                  ),
                                ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              _DebtBar(
                book: book,
                canEdit: canEdit,
                onGive: () => _add(DebtKind.give),
                onTake: () => _add(DebtKind.take),
                onSettle: () => _add(DebtKind.settle),
                footer: _searching ? null : const AdBanner(),
              ),
            ],
          );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyG, control: true): () => _add(DebtKind.give),
        const SingleActivator(LogicalKeyboardKey.keyT, control: true): () => _add(DebtKind.take),
        const SingleActivator(LogicalKeyboardKey.keyF, control: true): _openSearch,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(appBar: appBar, drawer: menuButton ? const AppMenu() : null, body: body),
      ),
    );
  }
}

class _PeopleList extends StatelessWidget {
  final List<PersonDebt> people;
  final DebtBook book;
  final DebtFilter filter;
  final ValueChanged<DebtFilter> onFilter;
  final String? selected;
  final ValueChanged<PersonDebt> onOpen;
  final bool searching;
  final bool canEdit;
  final VoidCallback onGive;
  final VoidCallback onTake;

  const _PeopleList({
    required this.people,
    required this.book,
    required this.filter,
    required this.onFilter,
    required this.selected,
    required this.onOpen,
    required this.searching,
    required this.canEdit,
    required this.onGive,
    required this.onTake,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final c = context.cash;

    if (book.people.isEmpty) {
      return EmptyState(
        icon: Icons.handshake_outlined,
        title: debtWords.homeEmpty,
        message:
            debtWords.homeEmptyText,
        help: true,
        action: canEdit
            ? Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  Spot(
                    'give',
                    child: FilledButton.icon(onPressed: onGive, icon: const Icon(giveIcon), label: Text(debtWords.homeIGave)),
                  ),
                  OutlinedButton.icon(onPressed: onTake, icon: const Icon(takeIcon), label: Text(debtWords.homeITook)),
                ],
              )
            : null,
      );
    }

    int count(DebtFilter f) => book.people.where((p) => f.matches(p, now)).length;

    return Column(
      children: [
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              for (final f in DebtFilter.values)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(f == DebtFilter.all ? f.label : '${f.label}  ${count(f)}'),
                    selected: f == filter,
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    onSelected: (_) => onFilter(f),
                  ),
                ),
            ],
          ),
        ),
        Divider(height: 1, color: c.hairline),
        Expanded(
          child: people.isEmpty
              ? EmptyState(
                  icon: Icons.search_off_rounded,
                  title: debtWords.homeNoOne,
                  message: searching ? debtWords.homeNoOneText : debtWords.homeNoOneIn(filter.label),
                )
              : ListView.separated(
                  padding: const EdgeInsets.only(bottom: 12).clearOfSystemBars(context),
                  itemCount: people.length,
                  separatorBuilder: (_, _) => Divider(height: 1, indent: 72, color: c.hairline),
                  itemBuilder: (context, i) {
                    final p = people[i];
                    return Spot(
                      'person',
                      of: p.person.id,
                      child: Material(
                        color: p.person.id == selected ? scheme.primary.withValues(alpha: 0.08) : Colors.transparent,
                        child: InkWell(
                          onTap: () => onOpen(p),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            child: Row(
                              children: [
                                DebtAvatar(p),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        p.person.name,
                                        style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Align(alignment: Alignment.centerLeft, child: DueChip(p)),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                OwedAmount(p),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _DebtBar extends StatelessWidget {
  final DebtBook book;
  final bool canEdit;
  final VoidCallback onGive;
  final VoidCallback onTake;
  final VoidCallback onSettle;
  final Widget? footer;

  const _DebtBar({
    required this.book,
    required this.canEdit,
    required this.onGive,
    required this.onTake,
    required this.onSettle,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final c = context.cash;
    final colors = debtColors(context);
    final side = context.isPhone ? 12.0 : 20.0;

    return Material(
      color: scheme.surface,
      child: Container(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: c.hairline))),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MaxWidth(
                maxWidth: 940,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(side, 12, side, 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (canEdit)
                        Row(
                          children: [
                            Expanded(
                              child: Tooltip(
                                message: debtWords.homeGiveHint,
                                waitDuration: const Duration(milliseconds: 600),
                                child: Spot(
                                  'give',
                                  child: DebtButton(label: debtWords.give, icon: giveIcon, color: colors.give, onTap: onGive),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Tooltip(
                                message: debtWords.homeTakeHint,
                                waitDuration: const Duration(milliseconds: 600),
                                child: DebtButton(label: debtWords.take, icon: takeIcon, color: colors.take, onTap: onTake),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Tooltip(
                                message: debtWords.homeSettleHint,
                                waitDuration: const Duration(milliseconds: 600),
                                child: Spot(
                                  'settle',
                                  child: DebtButton(
                                    label: debtWords.settle,
                                    icon: settleIcon,
                                    color: colors.settle,
                                    onTap: onSettle,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      else
                        Container(
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.visibility_outlined, size: 18, color: c.muted),
                              const SizedBox(width: 8),
                              Text(texts.viewOnlyShared, style: TextStyle(color: c.muted)),
                            ],
                          ),
                        ),
                      const SizedBox(height: 10),
                      IntrinsicHeight(
                        child: Row(
                          children: [
                            _Total(debtWords.willGet, veiled(context, Fmt.money(book.toGet)), c.inText),
                            VerticalDivider(width: 1, color: c.hairline),
                            _Total(debtWords.willGive, veiled(context, Fmt.money(book.toGive)), c.outText),
                            VerticalDivider(width: 1, color: c.hairline),
                            _Total(texts.net, veiled(context, Fmt.money(book.net)), book.net < 0 ? c.outText : scheme.onSurface),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ?footer,
            ],
          ),
        ),
      ),
    );
  }
}

class _Total extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _Total(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Column(
          children: [
            Text(label, style: t.labelSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: t.titleMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
