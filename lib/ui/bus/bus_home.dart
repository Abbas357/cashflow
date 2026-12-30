import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../services/ads/ads.dart';
import '../../state/bus_controller.dart';
import '../../state/ledger_controller.dart';
import '../dues/dues_bar.dart';
import '../guide/spot.dart';
import '../home/widgets/account_actions.dart';
import '../home/widgets/account_switcher.dart';
import '../navigation/app_menu.dart';
import '../sharing/invite_widgets.dart';
import '../widgets/common.dart';
import 'bus_form.dart';
import 'bus_widgets.dart';
import 'owing_page.dart';
import 'setup_pages.dart';
import 'trip_board.dart';
import 'trip_form.dart';

// Its reports come in the same download as the type (lib/ui/parts.dart).
export 'bus_guide.dart' show busGuide;
export 'bus_reports.dart' show busReport;

class BusHome extends StatelessWidget {
  const BusHome({super.key});

  @override
  Widget build(BuildContext context) {
    final id = context.select<LedgerController, String?>((l) => l.current?.id);
    return ChangeNotifierProvider(
      key: ValueKey(id),
      create: (_) => BusController(context.read<LedgerController>())..load(),
      child: const _BusView(),
    );
  }
}

class _BusView extends StatefulWidget {
  const _BusView();

  @override
  State<_BusView> createState() => _BusViewState();
}

class _BusViewState extends State<_BusView> {
  static const _beside = 780.0;
  static const _three = 1080.0;

  String? _trip;
  bool _wide = false;

  BusController get _c => context.read<BusController>();

  /// One for each trip: the seats chosen on one bus are never carried to another.
  final _boards = <String, GlobalKey<TripBoardState>>{};
  GlobalKey<TripBoardState> _board(String tripId) => _boards.putIfAbsent(tripId, GlobalKey<TripBoardState>.new);

  bool _writable() {
    if (_c.canEdit) return true;
    toast(context, 'You can only view this account.');
    return false;
  }

  /// The trip chosen, or the next one to leave.
  TripState? _current(BusController c) {
    final all = [...c.stillOpen, ...c.onDay.trips];
    return all.where((t) => t.id == _trip).firstOrNull ?? _next(c) ?? c.onDay.trips.firstOrNull;
  }

  TripState? _next(BusController c) {
    final open = [for (final t in c.onDay.trips) if (t.status == TripStatus.open) t];
    return open.where((t) => t.trip.leavesAt.isAfter(c.now)).firstOrNull ?? open.lastOrNull;
  }

  Future<void> _open(TripState t) async {
    if (_wide) return setState(() => _trip = t.id);
    await openTripPage(context, t.id);
  }

  /// On a wide screen the seats are already there; on a phone this opens the next trip to tap them.
  Future<void> _book({required bool reserve}) async {
    if (!_writable()) return;
    if (!_c.setup.ready) {
      openBusSetup(context);
      return;
    }
    final t = _wide ? _current(_c) : _next(_c);
    if (t != null) {
      _wide ? _board(t.id).currentState?.book(reserve: reserve) : openTripPage(context, t.id);
      return;
    }
    if (!_c.toCome) return toast(context, 'This day is over, so it is final.');
    final id = await _addTrip();
    if (id != null && mounted && !_wide) openTripPage(context, id);
  }

  Future<void> _calendar() async {
    final d = await showBusCalendar(context, _c);
    if (d != null && mounted) await _c.show(d);
  }

  Future<String?> _addTrip() async {
    final id = await openTripForm(context);
    if (id == null || !mounted) return null;
    final t = await _c.repo.trip(id);
    if (t == null || !mounted) return null;
    if (t.trip.day != _c.day) await _c.show(t.trip.day);
    if (mounted) setState(() => _trip = id);
    return id;
  }

  void _menu(String v) => switch (v) {
    'buses' => openBusesPage(context),
    'routes' => openRoutesPage(context),
    'timetable' => openTimetablePage(context),
    'company' => openCompanyForm(context),
    'owing' => openOwingPage(context),
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.watch<BusController>();
    final menuButton = MediaQuery.sizeOf(context).width < Breakpoints.desktop;
    final ready = c.setup.ready || c.book.trips.isNotEmpty;

    PopupMenuItem<String> item(String value, IconData icon, String text) =>
        PopupMenuItem(value: value, height: menuRowHeight, child: MoreRow(leading: Icon(icon), title: Text(text)));

    final appBar = AppBar(
      automaticallyImplyLeading: false,
      leading: menuButton ? const MenuButton() : null,
      titleSpacing: menuButton ? 0 : 20,
      title: const AccountTitle(),
      actions: [
        AccountActions(
          children: [
            if (ready)
              PopupMenuButton<String>(
                tooltip: 'More',
                onSelected: _menu,
                itemBuilder: (_) => [
                  item('buses', Icons.directions_bus_outlined, 'Buses and seats'),
                  item('routes', Icons.route_outlined, 'Routes and fares'),
                  item('timetable', Icons.schedule_rounded, 'Timetable'),
                  item('company', Icons.storefront_outlined, 'Company and ticket'),
                  item('owing', Icons.pending_actions_outlined, 'Passengers who owe'),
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
                    if (!ready) {
                      return EmptyState(
                        icon: Icons.directions_bus_outlined,
                        title: 'Sell the seats of your buses',
                        message:
                            'Add a bus with its seats and a route with its fare. '
                            'Then tap a seat on the bus, give the passenger a ticket, and see what each trip earned.',
                        help: true,
                        action: c.canEdit
                            ? Spot(
                                'setup',
                                child: FilledButton.icon(
                                  onPressed: () => openBusSetup(context),
                                  icon: const Icon(Icons.add_rounded),
                                  label: const Text('Set up the buses'),
                                ),
                              )
                            : null,
                      );
                    }
                    final trip = wide ? _current(c) : null;
                    final side = context.isPhone ? 12.0 : 16.0;
                    final list = ListView(
                      padding: EdgeInsets.fromLTRB(side, 8, side, 16).clearOfSystemBars(context),
                      children: [
                        _DayPane(
                          c: c,
                          selected: trip?.id,
                          onOpen: _open,
                          onCalendar: _calendar,
                          onAddTrip: () {
                            if (_writable()) _addTrip();
                          },
                        ),
                      ],
                    );
                    if (!wide) return list;
                    return Row(
                      children: [
                        SizedBox(width: box.maxWidth >= 1320 ? 360 : 316, child: list),
                        VerticalDivider(width: 1, color: Theme.of(context).dividerTheme.color),
                        Expanded(
                          child: trip == null
                              ? EmptyState(
                                  icon: Icons.event_seat_outlined,
                                  title: c.toCome ? 'No trip on this day yet' : 'No trip on this day',
                                  message: c.toCome ? 'Add one, and its bus stands here with its seats.' : 'Choose another day to see its buses.',
                                  action: c.toCome && c.canEdit
                                      ? Spot(
                                          'sell',
                                          child: FilledButton.icon(
                                            onPressed: () => _book(reserve: false),
                                            icon: const Icon(Icons.add_rounded),
                                            label: const Text('Add a trip'),
                                          ),
                                        )
                                      : null,
                                )
                              : TripBoard(key: _board(trip.id), tripId: trip.id, panel: box.maxWidth >= _three),
                        ),
                      ],
                    );
                  },
                ),
              ),
              if (ready && !_wide)
                DuesBar(
                  canEdit: c.canEdit,
                  collect: (
                    spot: 'sell',
                    label: 'Issue ticket',
                    tip: 'Choose seats and issue a ticket (Ctrl+I)',
                    icon: issueIcon,
                    color: busColors(context).collect,
                    onTap: () => _book(reserve: false),
                  ),
                  add: (
                    spot: 'hold',
                    label: 'Reserve',
                    tip: 'Choose seats and hold them (Ctrl+O)',
                    icon: reserveIcon,
                    color: busColors(context).add,
                    onTap: () => _book(reserve: true),
                  ),
                  instead: c.onDay.isFinal
                      ? const BusNotice('This day is over. Nothing in it can be changed.', icon: Icons.lock_outline_rounded)
                      : null,
                  labels: ('Fares', 'Collected', 'To collect', 'Left'),
                  expected: c.onDay.sums.fares,
                  collected: c.onDay.sums.collected,
                  outstanding: c.onDay.sums.toCollect,
                  arrears: c.onDay.sums.left,
                  lastColor: c.onDay.sums.left < 0 ? context.cash.outText : context.cash.inText,
                  footer: const AdBanner(),
                )
              else if (ready)
                const AdBanner(),
            ],
          );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyI, control: true): () => _book(reserve: false),
        const SingleActivator(LogicalKeyboardKey.keyO, control: true): () => _book(reserve: true),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(appBar: appBar, drawer: menuButton ? const AppMenu() : null, body: body),
      ),
    );
  }
}

/// The day: its numbers, its trips by time, and those of the timetable not added yet.
class _DayPane extends StatelessWidget {
  final BusController c;
  final String? selected;
  final ValueChanged<TripState> onOpen;
  final VoidCallback onCalendar;
  final VoidCallback onAddTrip;

  const _DayPane({required this.c, required this.selected, required this.onOpen, required this.onCalendar, required this.onAddTrip});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final day = c.onDay;
    final offered = c.canEdit ? c.offered : const <BusTiming>[];
    final late = c.stillOpen;

    Widget heading(String text, {Widget? action}) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 14, 0, 6),
      child: Row(
        children: [
          Expanded(child: Text(text, style: t.titleSmall?.copyWith(color: cash.muted))),
          action ?? const SizedBox(height: 40),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BusDayBar(day: c.day, today: c.today, isFinal: day.isFinal, onDay: c.show, onCalendar: onCalendar),
        const SizedBox(height: 6),
        Spot('day', child: _DayCard(day: day)),
        if (late.isNotEmpty) ...[
          heading('Still on the road'),
          for (final x in late) TripRow(trip: x, selected: x.id == selected, onTap: () => onOpen(x)),
        ],
        heading(
          day.trips.isEmpty ? 'No trips yet' : '${day.trips.length} ${day.trips.length == 1 ? 'trip' : 'trips'}',
          action: c.canEdit && c.toCome && c.setup.ready
              ? TextButton.icon(onPressed: onAddTrip, icon: const Icon(Icons.add_rounded, size: 18), label: const Text('Add a trip'))
              : null,
        ),
        for (final (i, x) in day.trips.indexed)
          if (i == 0)
            Spot('trip', child: TripRow(trip: x, selected: x.id == selected, onTap: () => onOpen(x)))
          else
            TripRow(trip: x, selected: x.id == selected, onTap: () => onOpen(x)),
        if (offered.isNotEmpty) ...[
          if (day.trips.isNotEmpty) const SizedBox(height: 6),
          Spot('timetable', child: _Offered(c: c, timings: offered)),
        ],
        if (day.trips.isEmpty && offered.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 12),
            child: Text(
              !c.toCome
                  ? 'No bus ran on this day.'
                  : (c.setup.timings.isEmpty
                        ? 'Add a trip by hand, or keep a timetable from the menu and each day offers its trips.'
                        : 'The timetable has no trip on this day. One can be added by hand.'),
              textAlign: TextAlign.center,
              style: t.bodyMedium?.copyWith(color: cash.muted),
            ),
          ),
        for (final l in day.later)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text(
              '${veiled(context, Fmt.money(l.payment.amount))} ${l.payment.refund ? 'given back to' : 'received from'} ${l.ticket.name} for ${Fmt.dayShort(l.ticket.trip.day)}',
              style: t.bodySmall?.copyWith(color: cash.muted),
            ),
          ),
      ],
    );
  }
}

class _DayCard extends StatelessWidget {
  final BusDay day;

  const _DayCard({required this.day});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final s = day.sums;

    Widget figure(String value, String label, [Color? color]) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: moneyStyle(t.titleLarge, weight: FontWeight.w800, color: color)),
          ),
          Text(label, style: t.labelSmall?.copyWith(color: c.muted)),
        ],
      ),
    );

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                figure('${s.trips}', s.trips == 1 ? 'trip' : 'trips'),
                figure('${s.booked}/${s.seats}', 'seats booked'),
                figure(veiled(context, Fmt.compact(s.collected)), 'collected', s.collected >= 0.005 ? c.inText : null),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                figure(veiled(context, Fmt.compact(s.toCollect)), 'to collect', s.toCollect >= 0.005 ? warnColor(context) : null),
                figure(veiled(context, Fmt.compact(s.costs)), 'costs', s.costs >= 0.005 ? c.outText : null),
                figure(veiled(context, Fmt.compact(s.left)), 'left', s.left < 0 ? c.outText : null),
              ],
            ),
            if (s.seats > 0) ...[const SizedBox(height: 12), FullBar.of(s, height: 8)],
          ],
        ),
      ),
    );
  }
}

/// A trip in the list: when, where, which bus, how full and what it collected.
class TripRow extends StatelessWidget {
  final TripState trip;
  final bool selected;
  final VoidCallback onTap;

  const TripRow({super.key, required this.trip, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final scheme = Theme.of(context).colorScheme;
    final off = trip.trip.cancelled;
    final warn = trip.twice.isNotEmpty
        ? 'Booked twice'
        : (trip.toPlace.isNotEmpty ? '${trip.toPlace.length} to be placed' : (off && trip.toSettle.isNotEmpty ? '${trip.toSettle.length} to settle' : null));

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      color: selected ? scheme.primary.withValues(alpha: 0.1) : null,
      shape: selected
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.radius),
              side: BorderSide(color: scheme.primary, width: 1.5),
            )
          : null,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(clock(trip.trip.leaves), style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: off ? c.muted : null)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      trip.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleSmall?.copyWith(fontWeight: FontWeight.w600, decoration: off ? TextDecoration.lineThrough : null),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      trip.trip.bus.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodySmall?.copyWith(color: c.muted),
                    ),
                  ),
                  if (trip.status != TripStatus.open) ...[const SizedBox(width: 8), TripStatusPill(trip.status)],
                ],
              ),
              const SizedBox(height: 8),
              FullBar(booked: trip.booked, reserved: trip.reserved, total: trip.total),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      [
                        '${trip.booked} of ${trip.total}',
                        if (trip.reserved > 0 && warn == null) '${trip.reserved} reserved',
                      ].join(', '),
                      style: t.bodySmall?.copyWith(color: c.muted),
                    ),
                  ),
                  if (warn != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Text(warn, style: t.bodySmall?.copyWith(color: c.outText, fontWeight: FontWeight.w700)),
                    ),
                  Text(veiled(context, Fmt.money(trip.collected)), style: moneyStyle(t.bodyMedium, color: trip.collected >= 0.005 ? c.inText : c.muted)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Offered extends StatefulWidget {
  final BusController c;
  final List<BusTiming> timings;

  const _Offered({required this.c, required this.timings});

  @override
  State<_Offered> createState() => _OfferedState();
}

class _OfferedState extends State<_Offered> {
  bool _busy = false;

  Future<void> _add() async {
    if (_busy) return;
    setState(() => _busy = true);
    await busTry(context, () => widget.c.addTimetable(widget.timings));
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final n = widget.timings.length;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('On the timetable', style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            for (final x in widget.timings)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    SizedBox(width: 78, child: Text(clock(x.leaves), style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700))),
                    Expanded(
                      child: Text(
                        '${widget.c.setup.route(x.routeId)?.title}, ${widget.c.setup.vehicle(x.vehicleId)?.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodyMedium?.copyWith(color: c.muted),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 46), backgroundColor: busColors(context).add, foregroundColor: Colors.white),
              onPressed: _busy ? null : _add,
              icon: const Icon(Icons.playlist_add_rounded),
              label: Text(n == 1 ? 'Add this trip' : 'Add these $n trips'),
            ),
          ],
        ),
      ),
    );
  }
}
