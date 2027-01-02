import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/instalments_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../services/ads/ads.dart';
import '../../state/instalment_controller.dart';
import '../../state/ledger_controller.dart';
import '../dues/dues_bar.dart';
import '../guide/spot.dart';
import '../home/widgets/account_actions.dart';
import '../home/widgets/account_switcher.dart';
import '../navigation/app_menu.dart';
import '../navigation/opens_thing.dart';
import '../pay/pay_menu.dart';
import '../sharing/invite_widgets.dart';
import '../widgets/common.dart';
import '../widgets/lazy_rows.dart';
import 'instalment_widgets.dart';
import 'money_form.dart';
import 'person_pane.dart';
import 'plan_form.dart';
import 'plan_pane.dart';
import 'plan_papers.dart';

// Its texts and reports come in the same download as the type (lib/ui/parts.dart).
export '../../l10n/instalments_texts.dart' show instalmentsTexts;
export 'instalments_guide.dart' show instalmentsGuide;
export 'instalments_reports.dart' show instalmentReport;

class InstalmentsHome extends StatelessWidget {
  const InstalmentsHome({super.key});

  @override
  Widget build(BuildContext context) {
    final id = context.select<LedgerController, String?>((l) => l.current?.id);
    return ChangeNotifierProvider(
      key: ValueKey(id),
      create: (_) => InstalmentController(context.read<LedgerController>())..load(),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView();

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> with OpensThing {
  static const _beside = 900.0;

  /// What is beside the list on a wide screen: a plan, or a person.
  String? _plan;
  String? _person;
  bool _wide = false;
  PlanFilter _filter = PlanFilter.all;
  final _search = TextEditingController();

  InstalmentController get _c => context.read<InstalmentController>();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _writable() {
    if (_c.canEdit) return true;
    toast(context, texts.viewOnlyAccount);
    return false;
  }

  void _openPlan(String id) {
    if (!_wide) return openPlanPage(context, id);
    setState(() {
      _plan = id;
      _person = null;
    });
  }

  @override
  String? get thingAccount => _c.loading ? null : _c.accountId;

  @override
  void showThing(String id) {
    if (_c.book.plan(id) != null) return _openPlan(id);
    if (_c.book.person(id) == null) return;
    _wide ? setState(() => _person = id) : openPersonPlans(context, id);
  }

  Future<void> _new() async {
    if (_c.loading || !_writable()) return;
    final id = await openPlanForm(context);
    if (id == null || !mounted) return;
    toast(context, instalmentsWords.homeSaved);
    if (_wide) _openPlan(id);
  }

  void _receive() {
    if (_c.loading || !_writable()) return;
    if (_c.book.open.isEmpty) return toast(context, instalmentsWords.homeNothingOpen);
    final beside = _wide && _person == null && _plan != null ? _c.book.plan(_plan!) : null;
    openPayForm(context, planId: beside?.open ?? false ? beside!.id : null);
  }

  @override
  Widget build(BuildContext context) {
    lookForThing();
    final c = context.watch<InstalmentController>();
    final menuButton = MediaQuery.sizeOf(context).width < Breakpoints.desktop;
    final book = c.book;
    final started = book.plans.isNotEmpty;
    final total = book.side(book.collect.plans.isEmpty && started ? PlanSide.pay : PlanSide.collect);
    final collecting = total.side.collecting;
    final colors = planColors(context);

    final appBar = AppBar(
      automaticallyImplyLeading: false,
      leading: menuButton ? const MenuButton() : null,
      titleSpacing: menuButton ? 0 : 20,
      title: const AccountTitle(),
      actions: [
        AccountActions(
          children: [
            PopupMenuButton<int>(
              tooltip: texts.more,
              onSelected: (_) => openPaperDetails(context),
              itemBuilder: (_) => [
                if (c.canEdit)
                  PopupMenuItem(
                    value: 0,
                    height: menuRowHeight,
                    child: MoreRow(leading: const Icon(Icons.storefront_outlined), title: Text(instalmentsWords.myDetails)),
                  ),
                payMenuItem(context),
              ],
            ),
          ],
        ),
      ],
    );

    final body = c.loading
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              const InvitationBanner(),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final wide = box.maxWidth >= _beside;
                    if (wide != _wide) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) setState(() => _wide = wide);
                      });
                    }
                    if (!started) {
                      return EmptyState(
                        icon: planIcon,
                        title: instalmentsWords.homeEmpty,
                        message: instalmentsWords.homeEmptyText,
                        help: true,
                        action: c.canEdit
                            ? Spot(
                                'plan',
                                child: FilledButton.icon(onPressed: _new, icon: const Icon(newPlanIcon), label: Text(instalmentsWords.newPlan)),
                              )
                            : null,
                      );
                    }
                    final shown = book.shown(_filter, _search.text);
                    final person = _person != null && book.person(_person!) != null ? _person : null;
                    final plan = _plan != null && book.plan(_plan!) != null ? _plan : shown.firstOrNull?.id;
                    final list = _PlanList(
                      book: book,
                      filter: _filter,
                      search: _search,
                      shown: shown,
                      selected: wide && person == null ? plan : null,
                      onFilter: (f) => setState(() => _filter = f),
                      onSearch: () => setState(() {}),
                      onPlan: _openPlan,
                    );
                    if (!wide) return list;
                    return Row(
                      children: [
                        SizedBox(width: box.maxWidth >= 1340 ? 460 : 410, child: list),
                        VerticalDivider(width: 1, color: Theme.of(context).dividerTheme.color),
                        Expanded(
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 780),
                              child: person != null
                                  ? BesideList(
                                      id: person,
                                      picked: true,
                                      child: PersonPane(key: ValueKey(person), personId: person, onPlan: _openPlan),
                                    )
                                  : plan != null
                                  ? BesideList(
                                      id: plan,
                                      picked: _plan == plan,
                                      child: PlanPane(
                                        key: ValueKey(plan),
                                        planId: plan,
                                        onGone: () => setState(() => _plan = null),
                                        onPerson: (id) => setState(() => _person = id),
                                      ),
                                    )
                                  : EmptyState(icon: planIcon, title: instalmentsWords.homeNoneChosen, message: instalmentsWords.homeNoneChosenText),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              if (started)
                DuesBar(
                  canEdit: c.canEdit,
                  collect: (
                    spot: 'receive',
                    label: collecting ? instalmentsWords.receivePayment : instalmentsWords.payInstalment,
                    tip: collecting ? instalmentsWords.homeReceiveHint : instalmentsWords.homePayHint,
                    icon: moneyIcon(total.side),
                    color: collecting ? colors.collect : colors.pay,
                    onTap: _receive,
                  ),
                  add: (spot: 'plan', label: instalmentsWords.newPlan, tip: instalmentsWords.homeNewHint, icon: newPlanIcon, color: colors.add, onTap: _new),
                  labels: (texts.dueToday, instalmentsWords.homePaidToday, instalmentsWords.homeNextWeek, instalmentsWords.homeLeftInAll),
                  expected: total.dueWithin(0),
                  collected: total.movedToday,
                  outstanding: total.dueWithin(7),
                  arrears: total.left,
                  lastColor: Theme.of(context).colorScheme.onSurface,
                  footer: const AdBanner(),
                ),
            ],
          );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyI, control: true): _receive,
        const SingleActivator(LogicalKeyboardKey.keyN, control: true): _new,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(appBar: appBar, drawer: menuButton ? const AppMenu() : null, body: body),
      ),
    );
  }
}

/// A heading of the list, or a plan and its place in the card under that heading.
typedef _Row = ({String head, bool late, PlanState? plan, int index, int count});

class _PlanList extends StatelessWidget {
  final InstalmentBook book;
  final PlanFilter filter;
  final TextEditingController search;
  final List<PlanState> shown;
  final String? selected;
  final ValueChanged<PlanFilter> onFilter;
  final VoidCallback onSearch;
  final ValueChanged<String> onPlan;

  const _PlanList({
    required this.book,
    required this.filter,
    required this.search,
    required this.shown,
    required this.selected,
    required this.onFilter,
    required this.onSearch,
    required this.onPlan,
  });

  String _head(PlanState p) => switch (p.status) {
    PlanStatus.late || PlanStatus.finished || PlanStatus.stopped => p.status.label,
    PlanStatus.running => switch (daysBetween(book.today, p.next!.day)) {
      0 => texts.dueToday,
      <= 7 => instalmentsWords.homeNextWeek,
      _ => instalmentsWords.homeLater,
    },
  };

  List<_Row> get _rows {
    final groups = <String, List<PlanState>>{};
    for (final p in shown) {
      (groups[_head(p)] ??= []).add(p);
    }
    return [
      for (final MapEntry(key: head, value: plans) in groups.entries) ...[
        (head: '$head  ${plans.length}', late: plans.first.lateDays > 0, plan: null, index: 0, count: 0),
        for (final (i, p) in plans.indexed) (head: '', late: false, plan: p, index: i, count: plans.length),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final side = context.isPhone ? 12.0 : 16.0;
    final typed = search.text.trim();
    final rows = _rows;
    final late = book.plans.where((p) => p.lateDays > 0).length;
    final both = book.collect.plans.isNotEmpty && book.pay.plans.isNotEmpty;

    return LazyList(
      padding: EdgeInsets.fromLTRB(side, 10, side, 16).clearOfSystemBars(context),
      head: [
        Spot(
          'month',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (book.collect.plans.isNotEmpty) _MonthCard(book.collect, sided: both),
              if (both) const SizedBox(height: 10),
              if (book.pay.plans.isNotEmpty) _MonthCard(book.pay, sided: true),
            ],
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: search,
          onChanged: (_) => onSearch(),
          decoration: InputDecoration(
            hintText: instalmentsWords.searchHint,
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: typed.isEmpty
                ? null
                : IconButton(
                    tooltip: texts.clear,
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      search.clear();
                      onSearch();
                    },
                  ),
            isDense: true,
          ),
        ),
        const SizedBox(height: 10),
        // One line that slides, so the plans start higher on a phone.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final f in PlanFilter.values)
                if (both || (f != PlanFilter.collect && f != PlanFilter.pay))
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(f == PlanFilter.late && late > 0 ? instalmentsWords.homeLateCount(late) : f.label),
                      selected: filter == f,
                      showCheckmark: false,
                      onSelected: (_) => onFilter(f),
                    ),
                  ),
            ],
          ),
        ),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(instalmentsWords.homeNone, style: t.bodyMedium?.copyWith(color: cash.muted), textAlign: TextAlign.center),
          ),
      ],
      count: rows.length,
      row: (context, i) => switch (rows[i]) {
        (plan: null, :final head, :final late, index: _, count: _) => Padding(
          padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
          child: Text(head, style: t.titleSmall?.copyWith(color: late ? cash.outText : cash.muted)),
        ),
        (plan: final p?, head: _, late: _, :final index, :final count) => CardRow(
          index: index,
          count: count,
          divider: Divider(height: 1, indent: 64, color: cash.hairline),
          child: PlanTile(p, sided: both, selected: p.id == selected, onTap: () => onPlan(p.id)),
        ),
      },
    );
  }
}

/// This month of one side. What I collect and what I pay each have their own.
class _MonthCard extends StatelessWidget {
  final SideTotals totals;
  final bool sided;

  const _MonthCard(this.totals, {required this.sided});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final s = totals;
    final collecting = s.side.collecting;
    final today = s.dueToday, late = s.latePlans;

    Widget figure(String label, double v, [Color? color]) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.labelSmall?.copyWith(color: cash.muted)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(veiled(context, Fmt.money(v)), style: moneyStyle(t.titleSmall, weight: FontWeight.w800, color: v < 0.005 ? cash.muted : color)),
          ),
        ],
      ),
    );

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(Fmt.month(monthOf(s.today)), style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700))),
                if (sided) PlanPill(s.side.label, collecting ? cash.inText : cash.outText, icon: moneyIcon(s.side)),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                figure(instalmentsWords.due, s.due),
                const SizedBox(width: 10),
                figure(s.side.done, s.moved, collecting ? cash.inText : null),
                const SizedBox(width: 10),
                figure(texts.late, s.late, cash.outText),
                const SizedBox(width: 10),
                figure(instalmentsWords.homeToCome, s.toCome),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(value: s.progress, minHeight: 6, color: cash.inText, backgroundColor: cash.hairline),
            ),
            if (collecting && (today.isNotEmpty || late.isNotEmpty)) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (today.isNotEmpty) _remind(context, instalmentsWords.homeRemindToday, today),
                  if (late.isNotEmpty) _remind(context, instalmentsWords.homeRemindLate, late),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _remind(BuildContext context, String label, List<PlanState> plans) =>
      PaneAction(Icons.notifications_active_outlined, '$label  ${plans.length}', () => remindAll(context, plans));
}
