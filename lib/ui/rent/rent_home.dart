import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../l10n/rent_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../services/ads/ads.dart';
import '../../state/ledger_controller.dart';
import '../../state/rent_controller.dart';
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
import 'collect_form.dart';
import 'rent_dialogs.dart';
import 'rent_widgets.dart';
import 'tenant_form.dart';
import 'unit_pane.dart';

// Its reports and its texts come in the same download as the type (lib/ui/parts.dart).
export '../../l10n/rent_texts.dart' show rentTexts;
export 'rent_guide.dart' show rentGuide;
export 'rent_reports.dart' show rentReport;

class RentHome extends StatelessWidget {
  const RentHome({super.key});

  @override
  Widget build(BuildContext context) {
    final id = context.select<LedgerController, String?>((l) => l.current?.id);
    return ChangeNotifierProvider(
      key: ValueKey(id),
      create: (_) => RentController(context.read<LedgerController>())..load(),
      child: const _RentView(),
    );
  }
}

enum _Show { all, late, unpaid, paid, empty }

class _RentView extends StatefulWidget {
  const _RentView();

  @override
  State<_RentView> createState() => _RentViewState();
}

class _RentViewState extends State<_RentView> with OpensThing {
  static const _beside = 900.0;

  String? _selected;
  bool _wide = false;
  _Show _show = _Show.all;

  RentController get _rent => context.read<RentController>();

  void _open(UnitState u) {
    if (_wide) {
      setState(() => _selected = u.unit.id);
      return;
    }
    final rent = _rent;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: thingPageRoute),
        builder: (_) => ChangeNotifierProvider.value(value: rent, child: UnitPage(unitId: u.unit.id)),
      ),
    );
  }

  @override
  String? get thingAccount => _rent.loading ? null : _rent.accountId;

  /// A tenancy, or a tenant: the unit, with who lives there.
  @override
  void showThing(String id) {
    final book = _rent.book;
    final theirs = [for (final t in book.tenancies) if (t.tenancy.personId == id) t]..sort((a, b) => b.tenancy.startOn.compareTo(a.tenancy.startOn));
    if (book.unitOf(theirs.firstOrNull?.id ?? id) case final unit?) _open(unit);
  }

  bool _writable() {
    if (_rent.canEdit) return true;
    toast(context, texts.viewOnlyAccount);
    return false;
  }

  Future<void> _addTenant() async {
    if (!_writable()) return;
    final chosen = _wide && _selected != null ? _rent.unit(_selected!) : null;
    final t = await openTenantForm(context, unitId: chosen != null && chosen.empty ? chosen.unit.id : null);
    if (t != null && mounted) setState(() => _selected = t.unitId);
  }

  void _collect() {
    if (!_writable()) return;
    final rent = _rent;
    if (rent.book.payers.isEmpty) {
      _addTenant();
      return;
    }
    final chosen = _wide && _selected != null ? rent.unit(_selected!)?.tenant : null;
    openCollectForm(context, tenancyId: chosen?.id);
  }

  bool _shows(UnitState u) {
    final s = u.tenant?.dues.status;
    return switch (_show) {
      _Show.all => true,
      _Show.late => s == DueStatus.overdue || u.owedByOthers >= 0.005,
      _Show.unpaid => s == DueStatus.notPaid || s == DueStatus.partPaid,
      _Show.paid => s == DueStatus.paid,
      _Show.empty => u.empty,
    };
  }

  @override
  Widget build(BuildContext context) {
    lookForThing();
    final rent = context.watch<RentController>();
    final menuButton = MediaQuery.sizeOf(context).width < Breakpoints.desktop;
    final book = rent.book;

    final appBar = AppBar(
      automaticallyImplyLeading: false,
      leading: menuButton ? const MenuButton() : null,
      titleSpacing: menuButton ? 0 : 20,
      title: const AccountTitle(),
      actions: [
        AccountActions(
          children: [
            if (rent.canEdit)
              IconButton(
                tooltip: rentWords.unitNew,
                icon: const Icon(Icons.add_home_outlined),
                onPressed: () => openUnitForm(context),
              ),
            const PayMenu(),
          ],
        ),
      ],
    );

    final body = rent.loading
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
                    if (book.units.isEmpty) {
                      return EmptyState(
                        icon: Icons.home_work_outlined,
                        title: rentWords.homeEmpty,
                        message:
                            rentWords.homeEmptyText,
                        help: true,
                        action: rent.canEdit
                            ? Spot(
                                'add',
                                child: FilledButton.icon(
                                  onPressed: _addTenant,
                                  icon: const Icon(addTenantIcon),
                                  label: Text(rentWords.homeAddFirst),
                                ),
                              )
                            : null,
                      );
                    }
                    final list = _UnitList(
                      book: book,
                      show: _show,
                      onShow: (s) => setState(() => _show = s),
                      shown: book.units.where(_shows).toList(),
                      onOpen: _open,
                      selected: wide ? (_selected ?? book.units.first.unit.id) : null,
                    );
                    if (!wide) return list;
                    final chosen = (_selected == null ? null : book.unit(_selected!)) ?? book.units.first;
                    final left = box.maxWidth >= 1340 ? 440.0 : 400.0;
                    return Row(
                      children: [
                        SizedBox(width: left, child: ClipRect(child: list)),
                        VerticalDivider(width: 1, color: Theme.of(context).dividerTheme.color),
                        Expanded(
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 760),
                              child: BesideList(
                                id: chosen.unit.id,
                                picked: _selected == chosen.unit.id,
                                child: UnitPane(
                                  key: ValueKey(chosen.unit.id),
                                  unitId: chosen.unit.id,
                                  onGone: () => setState(() => _selected = null),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              DuesBar(
                canEdit: rent.canEdit,
                collect: (
                  spot: 'collect',
                  label: rentWords.collect,
                  tip: rentWords.homeCollectHint,
                  icon: collectIcon,
                  color: rentColors(context).collect,
                  onTap: _collect,
                ),
                add: (
                  spot: 'add',
                  label: rentWords.tenantAdd,
                  tip: rentWords.homeAddHint,
                  icon: addTenantIcon,
                  color: rentColors(context).add,
                  onTap: _addTenant,
                ),
                expected: book.expected,
                collected: book.collected,
                outstanding: book.outstanding,
                arrears: book.arrears,
                footer: const AdBanner(),
              ),
            ],
          );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyI, control: true): _collect,
        const SingleActivator(LogicalKeyboardKey.keyT, control: true): _addTenant,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(appBar: appBar, drawer: menuButton ? const AppMenu() : null, body: body),
      ),
    );
  }
}

class _UnitList extends StatelessWidget {
  final RentBook book;
  final _Show show;
  final ValueChanged<_Show> onShow;
  final List<UnitState> shown;
  final ValueChanged<UnitState> onOpen;
  final String? selected;

  const _UnitList({
    required this.book,
    required this.show,
    required this.onShow,
    required this.shown,
    required this.onOpen,
    this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final side = context.isPhone ? 12.0 : 16.0;
    final counts = book.counts;
    final late = book.units.where((u) => u.tenant?.dues.status == DueStatus.overdue || u.owedByOthers >= 0.005).length;
    final unpaid = (counts[DueStatus.notPaid] ?? 0) + (counts[DueStatus.partPaid] ?? 0);
    final empty = book.units.where((u) => u.empty).length;
    final filters = [
      (_Show.all, rentWords.homeAll(book.units.length)),
      if (late > 0) (_Show.late, rentWords.homeOverdue(late)),
      if (unpaid > 0) (_Show.unpaid, rentWords.homeNotPaid(unpaid)),
      if ((counts[DueStatus.paid] ?? 0) > 0) (_Show.paid, rentWords.homePaid(counts[DueStatus.paid]!)),
      if (empty > 0) (_Show.empty, rentWords.homeEmptyUnits(empty)),
    ];

    return LazyList(
      padding: EdgeInsets.fromLTRB(side, 14, side, 16).clearOfSystemBars(context),
      head: [
        Spot('month', child: _MonthCard(book: book)),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              for (final (i, (s, label)) in filters.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                ChoiceChip(
                  label: Text(label),
                  selected: show == s,
                  showCheckmark: false,
                  onSelected: (_) => onShow(s),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(rentWords.homeNoUnits, style: t.bodyMedium?.copyWith(color: c.muted), textAlign: TextAlign.center),
          ),
      ],
      count: shown.length,
      row: (context, i) {
        final u = shown[i];
        return CardRow(
          index: i,
          count: shown.length,
          divider: Divider(height: 1, indent: 68, color: c.hairline),
          child: _UnitTile(unit: u, selected: u.unit.id == selected, onTap: () => onOpen(u)),
        );
      },
    );
  }
}

class _MonthCard extends StatelessWidget {
  final RentBook book;

  const _MonthCard({required this.book});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final expected = book.expected;
    final settled = expected - book.outstanding;
    final share = expected < 0.005 ? 0.0 : (settled / expected).clamp(0.0, 1.0);
    final tenants = book.current.where((x) => x.started).length;
    final paid = book.counts[DueStatus.paid] ?? 0;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(Fmt.month(book.today), style: t.labelLarge?.copyWith(color: c.muted)),
            const SizedBox(height: 6),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.end,
              spacing: 6,
              children: [
                Text(veiled(context, Fmt.money(settled)), style: moneyStyle(t.headlineSmall, weight: FontWeight.w800, color: c.inText)),
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text(rentWords.homeOfIn(veiled(context, Fmt.money(expected))), style: t.bodyMedium?.copyWith(color: c.muted)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: share,
                minHeight: 10,
                color: c.inText,
                backgroundColor: c.hairline,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              tenants == 0 ? rentWords.homeNoTenantPays : rentWords.homeTenantsPaid(tenants, paid),
              style: t.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _UnitTile extends StatelessWidget {
  final UnitState unit;
  final bool selected;
  final VoidCallback onTap;

  const _UnitTile({required this.unit, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final scheme = Theme.of(context).colorScheme;
    final u = unit;
    final s = u.tenant;
    final owed = s?.dues.owed ?? 0;
    final current = s?.dues.current;
    final detail = s == null
        ? (u.owedByOthers >= 0.005 ? rentWords.homeEarlierOwes(veiled(context, Fmt.money(u.owedByOthers))) : rentWords.noTenant)
        : s.name;
    final (amount, under) = switch (s?.dues.status) {
      null => ('', ''),
      DueStatus.overdue => (veiled(context, Fmt.money(owed)), rentWords.tileOwed),
      DueStatus.partPaid => (veiled(context, Fmt.money(owed)), rentWords.tileLeft),
      DueStatus.notPaid => (veiled(context, Fmt.money(owed)), current == null ? rentWords.tileOwed : rentWords.tileDue(dayMonth(current.dueOn))),
      DueStatus.paid || DueStatus.settled || DueStatus.notStarted => (veiled(context, Fmt.money(s!.rentNow)), rentWords.tileAMonth),
    };
    final amountColor = switch (s?.dues.status) {
      DueStatus.overdue => c.outText,
      DueStatus.partPaid => warnColor(context),
      DueStatus.paid => c.inText,
      _ => null,
    };
    return Material(
      color: selected ? scheme.primary.withValues(alpha: 0.08) : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              UnitBadge(u.unit, s),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      u.unit.name,
                      style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      detail,
                      style: t.bodySmall?.copyWith(color: s == null && u.owedByOthers >= 0.005 ? c.outText : c.muted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    ConstrainedBox(constraints: const BoxConstraints(maxWidth: 200), child: RentStatusPill(s)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              if (amount.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(amount, style: moneyStyle(t.titleMedium, color: amountColor)),
                    Text(under, style: t.labelSmall?.copyWith(color: c.muted)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
