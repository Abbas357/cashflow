import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../services/ads/ads.dart';
import '../../services/cloud_sync.dart';
import '../../state/ledger_controller.dart';
import '../../state/rent_controller.dart';
import '../../state/settings_controller.dart';
import '../debt/debt_widgets.dart' show DebtButton;
import '../home/widgets/account_switcher.dart';
import '../navigation/app_menu.dart';
import '../sharing/invite_widgets.dart';
import '../sharing/notifications_page.dart';
import '../widgets/common.dart';
import 'collect_form.dart';
import 'rent_dialogs.dart';
import 'rent_widgets.dart';
import 'tenant_form.dart';
import 'unit_pane.dart';

/// A Rent and Tenants screen: every unit with how this month's rent
/// stands, Collect rent and Add tenant at the bottom with what is
/// expected, collected, outstanding and in arrears.
///
/// Phone: the list, and a unit opens on a page of its own. Wider: the
/// units on the left and the chosen one's tenant, grid and history beside
/// them.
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

/// Which units the list shows.
enum _Show { all, late, unpaid, paid, empty }

class _RentView extends StatefulWidget {
  const _RentView();

  @override
  State<_RentView> createState() => _RentViewState();
}

class _RentViewState extends State<_RentView> {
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
        builder: (_) => ChangeNotifierProvider.value(value: rent, child: UnitPage(unitId: u.unit.id)),
      ),
    );
  }

  bool _writable() {
    if (_rent.canEdit) return true;
    toast(context, 'You can only view this account.');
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
    final rent = context.watch<RentController>();
    final settings = context.watch<SettingsController>();
    final dark = settings.isDark(context);
    final menuButton = MediaQuery.sizeOf(context).width < Breakpoints.desktop;
    final book = rent.book;

    final appBar = AppBar(
      automaticallyImplyLeading: false,
      leading: menuButton
          ? Builder(
              builder: (ctx) => IconButton(
                tooltip: 'Menu',
                icon: const Icon(Icons.menu_rounded),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              ),
            )
          : null,
      titleSpacing: menuButton ? 0 : 20,
      title: const AccountTitle(),
      actions: [
        if (context.watch<CloudSync?>()?.signedIn ?? false) const NotificationBell(),
        IconButton(
          tooltip: dark ? 'Light mode' : 'Dark mode',
          icon: Icon(dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
          onPressed: () => settings.toggleDark(context),
        ),
        if (rent.canEdit)
          IconButton(
            tooltip: 'New unit',
            icon: const Icon(Icons.add_home_outlined),
            onPressed: () => openUnitForm(context),
          ),
        const SizedBox(width: 4),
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
                        title: 'Every rent, month by month',
                        message:
                            'Add your houses, flats and shops with the tenant in each. See at a glance whose rent '
                            'is in and whose is late, collect part or all of it, and give a receipt on the spot.',
                        action: rent.canEdit
                            ? FilledButton.icon(
                                onPressed: _addTenant,
                                icon: const Icon(addTenantIcon),
                                label: const Text('Add a tenant'),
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
                        SizedBox(width: left, child: list),
                        VerticalDivider(width: 1, color: Theme.of(context).dividerTheme.color),
                        Expanded(
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 760),
                              child: UnitPane(
                                key: ValueKey(chosen.unit.id),
                                unitId: chosen.unit.id,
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
              _RentBar(book: book, canEdit: rent.canEdit, onCollect: _collect, onAdd: _addTenant, footer: const AdBanner()),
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

/// This month at a glance, the filters, and the units.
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
      (_Show.all, 'All ${book.units.length}'),
      if (late > 0) (_Show.late, 'Overdue $late'),
      if (unpaid > 0) (_Show.unpaid, 'Not paid $unpaid'),
      if ((counts[DueStatus.paid] ?? 0) > 0) (_Show.paid, 'Paid ${counts[DueStatus.paid]}'),
      if (empty > 0) (_Show.empty, 'Empty $empty'),
    ];

    return ListView(
      padding: EdgeInsets.fromLTRB(side, 14, side, 16).clearOfSystemBars(context),
      children: [
        _MonthCard(book: book),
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
            child: Text('No units here.', style: t.bodyMedium?.copyWith(color: c.muted), textAlign: TextAlign.center),
          )
        else
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (i, u) in shown.indexed) ...[
                  if (i > 0) Divider(height: 1, indent: 68, color: c.hairline),
                  _UnitTile(unit: u, selected: u.unit.id == selected, onTap: () => onOpen(u)),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// How much of this month's rent is in: a bar of collected against
/// expected, and how many units are paid.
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
                Text(Fmt.money(settled), style: moneyStyle(t.headlineSmall, weight: FontWeight.w800, color: c.inText)),
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text('of ${Fmt.money(expected)} in', style: t.bodyMedium?.copyWith(color: c.muted)),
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
              tenants == 0 ? 'No tenant pays this month yet.' : '$paid of $tenants ${tenants == 1 ? 'tenant has' : 'tenants have'} paid this month.',
              style: t.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

/// One unit: its picture, name and tenant, where this month stands, and
/// what is owed or the rent.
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
        ? (u.owedByOthers >= 0.005 ? 'Earlier tenant owes ${Fmt.money(u.owedByOthers)}' : 'No tenant')
        : s.name;
    final (amount, under) = switch (s?.dues.status) {
      null => ('', ''),
      DueStatus.overdue => (Fmt.money(owed), 'owed'),
      DueStatus.partPaid => (Fmt.money(owed), 'left'),
      DueStatus.notPaid => (Fmt.money(owed), current == null ? 'owed' : 'due ${dayMonth(current.dueOn)}'),
      DueStatus.paid || DueStatus.settled || DueStatus.notStarted => (Fmt.money(s!.rentNow), 'a month'),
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

/// The bottom of a Rent and Tenants account: Collect rent and Add tenant,
/// then this month's expected, collected and outstanding, and the arrears.
class _RentBar extends StatelessWidget {
  final RentBook book;
  final bool canEdit;
  final VoidCallback onCollect;
  final VoidCallback onAdd;
  final Widget? footer;

  const _RentBar({required this.book, required this.canEdit, required this.onCollect, required this.onAdd, this.footer});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final c = context.cash;
    final colors = rentColors(context);
    final side = context.isPhone ? 12.0 : 20.0;
    final arrears = book.arrears;
    final outstanding = book.outstanding;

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
                                message: 'Record rent received (Ctrl+I)',
                                waitDuration: const Duration(milliseconds: 600),
                                child: DebtButton(label: 'Collect rent', icon: collectIcon, color: colors.collect, onTap: onCollect),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Tooltip(
                                message: 'Put a tenant in a unit (Ctrl+T)',
                                waitDuration: const Duration(milliseconds: 600),
                                child: DebtButton(label: 'Add tenant', icon: addTenantIcon, color: colors.add, onTap: onAdd),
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
                              Text('View only: shared with you', style: TextStyle(color: c.muted)),
                            ],
                          ),
                        ),
                      const SizedBox(height: 10),
                      IntrinsicHeight(
                        child: Row(
                          children: [
                            _Total('Expected', Fmt.money(book.expected), scheme.onSurface),
                            VerticalDivider(width: 1, color: c.hairline),
                            _Total('Collected', Fmt.money(book.collected), c.inText),
                            VerticalDivider(width: 1, color: c.hairline),
                            _Total('Outstanding', Fmt.money(outstanding), outstanding >= 0.005 ? warnColor(context) : scheme.onSurface),
                            VerticalDivider(width: 1, color: c.hairline),
                            _Total('Arrears', Fmt.money(arrears), arrears >= 0.005 ? c.outText : scheme.onSurface),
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
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Column(
          children: [
            Text(label, style: t.labelSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: moneyStyle(t.titleMedium, color: color)),
            ),
          ],
        ),
      ),
    );
  }
}
