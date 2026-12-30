import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../state/bus_controller.dart';
import '../debt/debt_widgets.dart' show DebtButton;
import '../guide/spot.dart';
import '../shop/scanner.dart';
import '../widgets/common.dart';
import 'booking_form.dart';
import 'bus_papers.dart';
import 'bus_widgets.dart';
import 'ticket_pane.dart';
import 'trip_form.dart';
import 'trip_money.dart';

/// A trip on a phone: the bus at full width, with the buttons under it.
Future<void> openTripPage(BuildContext context, String tripId) {
  final c = context.read<BusController>();
  return Navigator.of(context).push<void>(
    MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: c, child: _TripPage(tripId: tripId))),
  );
}

class _TripPage extends StatefulWidget {
  final String tripId;

  const _TripPage({required this.tripId});

  @override
  State<_TripPage> createState() => _TripPageState();
}

class _TripPageState extends State<_TripPage> {
  final _board = GlobalKey<TripBoardState>();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<BusController>();
    final trip = c.book.trip(widget.tripId);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyI, control: true): () => _board.currentState?.book(reserve: false),
        const SingleActivator(LogicalKeyboardKey.keyO, control: true): () => _board.currentState?.book(reserve: true),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          appBar: AppBar(
            title: trip == null
                ? const Text('Trip')
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(trip.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(
                        '${clock(trip.trip.leaves)}, ${busDayTitle(trip.trip.day, c.today)}, ${trip.trip.bus.title}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
            actions: [if (trip != null) TripActions(trip: trip, onScan: () => _board.currentState?.scan())],
          ),
          body: TripBoard(key: _board, tripId: widget.tripId, onGone: () => Navigator.of(context).maybePop()),
        ),
      ),
    );
  }
}

/// What can be done with a whole trip, beside selling its seats.
class TripActions extends StatelessWidget {
  final TripState trip;
  final VoidCallback onScan;

  const TripActions({super.key, required this.trip, required this.onScan});

  Future<void> _pick(BuildContext context, String v) async {
    final c = context.read<BusController>();
    switch (v) {
      case 'list':
        await showPassengerList(context, trip);
      case 'money':
        await openTripMoney(context, trip.id);
      case 'change':
        await openTripForm(context, trip: trip);
      case 'left':
        await busTry(context, () => c.setLeft(trip.id, left: !trip.trip.left));
      case 'back':
        await busTry(context, () => c.setCancelled(trip.id, cancelled: false), done: 'The trip runs again');
      case 'delete':
        final yes = await confirm(context, title: 'Delete this trip?', message: 'Nothing was written on it, so nothing else is lost.');
        if (yes && context.mounted) await busTry(context, () => c.deleteTrip(trip.id), done: 'Trip deleted');
      case 'cancel':
        final n = trip.tickets.where((t) => t.holds).length;
        final yes = await confirm(
          context,
          title: 'Cancel this trip?',
          message: n == 0
              ? 'No seat on it can be booked then.'
              : 'Its ${n == 1 ? 'ticket is' : '$n tickets are'} listed then, each to be moved to another trip or given the money back.',
          confirmLabel: 'Cancel the trip',
        );
        if (yes && context.mounted) await busTry(context, () => c.setCancelled(trip.id, cancelled: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final edit = context.select<BusController, bool>((c) => c.canEdit);
    final empty = trip.tickets.isEmpty && trip.costs.isEmpty;
    PopupMenuItem<String> item(String value, IconData icon, String text) =>
        PopupMenuItem(value: value, height: menuRowHeight, child: MoreRow(leading: Icon(icon), title: Text(text)));

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (edit && trip.canBook) IconButton(tooltip: 'Scan tickets', onPressed: onScan, icon: const Icon(Icons.qr_code_scanner_rounded)),
        PopupMenuButton<String>(
          tooltip: 'This trip',
          onSelected: (v) => _pick(context, v),
          itemBuilder: (_) => [
            item('list', Icons.format_list_numbered_rounded, 'Passenger list'),
            item('money', Icons.payments_outlined, trip.trip.closed ? 'Money of the trip' : 'Costs and close'),
            if (edit && trip.canBook) ...[
              item('change', Icons.edit_outlined, 'Change the trip'),
              item('left', Icons.near_me_outlined, trip.trip.left ? 'Mark as not left' : 'Mark as left'),
              if (empty) item('delete', Icons.delete_outline_rounded, 'Delete the trip') else item('cancel', Icons.block_rounded, 'Cancel the trip'),
            ],
            if (edit && trip.trip.cancelled && trip.canChange) item('back', Icons.undo_rounded, 'Run it after all'),
          ],
        ),
      ],
    );
  }
}

/// The bus of a trip. With [panel] the form, the ticket or the money stands beside it; without, they open over it.
class TripBoard extends StatefulWidget {
  final String tripId;
  final bool panel;
  final VoidCallback? onGone;

  const TripBoard({super.key, required this.tripId, this.panel = false, this.onGone});

  @override
  State<TripBoard> createState() => TripBoardState();
}

class TripBoardState extends State<TripBoard> {
  final _form = GlobalKey<BookingFormState>();
  final _chosen = <String>[];
  String? _ticket;

  /// A passenger waiting for a new seat to be tapped.
  SeatOf? _placing;
  int _level = 0;
  bool _busy = false;

  BusController get _c => context.read<BusController>();
  TripState? get _trip => _c.book.trip(widget.tripId);

  /// Issues the ticket of the chosen seats, or holds them.
  Future<void> book({required bool reserve}) async {
    final trip = _trip;
    if (trip == null || _busy) return;
    if (!_c.canEdit) return toast(context, 'You can only view this account.');
    if (!trip.canBook) return toast(context, _why(trip));
    if (_chosen.isEmpty) return toast(context, 'Tap a green seat first.');
    if (reserve && !trip.canReserve(_c.setup.settings.holdMinutes)) {
      return toast(context, 'It is too late to reserve: seats are held until ${_c.setup.settings.holdMinutes} minutes before the trip leaves.');
    }
    setState(() => _busy = true);
    final id = widget.panel
        ? await _form.currentState?.submit(reserve: reserve)
        : await openBookingForm(context, tripId: trip.id, seats: [..._chosen], reserve: reserve);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (id != null) {
        _chosen.clear();
        _ticket = id;
      }
    });
    if (id == null) return;
    if (!reserve) return showBusTicket(context, id);
    if (_c.book.ticket(id) case final t?) toast(context, '${t.seatsText} held until ${Fmt.stamp(t.heldUntil)}');
  }

  static String _why(TripState trip) => trip.isFinal
      ? 'This day is over, so it is final.'
      : (trip.trip.cancelled ? 'This trip is cancelled.' : 'This trip is closed. Reopen it first.');

  Future<void> _tap(TripState trip, BusSeat seat) async {
    final s = trip.seat(seat.name)!;
    if (_placing case final who?) {
      if (!s.free) return toast(context, 'Seat ${seat.name} is taken.');
      final done = await busTry(context, () => _c.changeSeat(trip.id, who.id, seat.name), done: '${who.name} now has seat ${seat.name}');
      if (done && mounted) setState(() => _placing = null);
      return;
    }
    if (!s.free) {
      final holder = s.twice ? await _which(s) : s.holder;
      if (holder == null || !mounted) return;
      if (widget.panel) {
        setState(() => _ticket = holder.ticket.id);
      } else {
        await openTicketPage(context, holder.ticket.id, onChangeSeat: _place);
      }
      return;
    }
    if (!_c.canEdit) return toast(context, 'You can only view this account.');
    if (!trip.canBook) return toast(context, _why(trip));
    setState(() {
      _ticket = null;
      if (!_chosen.remove(seat.name)) _chosen.add(seat.name);
    });
  }

  void _place(SeatOf s) => setState(() {
    _placing = s;
    _chosen.clear();
    if (_trip?.plan.seat(s.seat.seat) case final seat?) _level = seat.level;
  });

  Future<SeatOf?> _which(SeatState s) => showDialog<SeatOf>(
    context: context,
    builder: (ctx) => SimpleDialog(
      title: Text('Seat ${s.name} is booked twice'),
      children: [
        for (final h in s.holders)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, h),
            child: Text('${h.name}, ${h.ticket.number}, ${h.ticket.payText.toLowerCase()}'),
          ),
      ],
    ),
  );

  Future<void> scan() => openCameraScanner(
    context,
    title: 'Scan tickets',
    hint: 'Point the camera at the QR code of a ticket.',
    onCode: (code) async => (await _board(code)) ?? 'This trip is no longer here.',
  );

  /// Marks the passengers of a scanned ticket boarded and says so, or says why not.
  Future<String?> _board(String code) async {
    final t = await _c.repo.byNumber(_c.accountId, code);
    final trip = _trip;
    if (trip == null) return null;
    if (t == null) return 'No ticket of this account has the code $code.';
    if (t.trip.id != trip.id) {
      return 'Not for this trip. ${t.number} of ${t.name} is for ${t.trip.road.title}, ${Fmt.dayShort(t.trip.day)} at ${clock(t.trip.leaves)}.';
    }
    if (t.cancelled) return '${t.number} of ${t.name} is cancelled.';
    if (!t.booked) return '${t.name} only has a reservation. Confirm it first.';
    if (t.allBoarded) return '${t.name} is already on the bus: ${t.seatsText.toLowerCase()}.';
    try {
      await _c.setBoarded(trip.id, [for (final s in t.seats) s.id], boarded: true);
    } on BusLocked catch (e) {
      return e.message;
    }
    return 'Boarded: ${t.name}, ${t.seatsText.toLowerCase()}${t.owing ? '. ${Fmt.money(t.owed)} is still to pay' : ''}.';
  }

  Future<void> _typed(String code) async {
    final said = await _board(code);
    if (said != null && mounted) toast(context, said);
  }

  /// A seat that was chosen here and taken on another device in the meantime.
  void _letGoTaken(TripState trip) {
    final gone = [for (final s in _chosen) if (!(trip.seat(s)?.free ?? false)) s];
    if (gone.isEmpty || _busy) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _chosen.removeWhere(gone.contains));
      toast(context, '${gone.length == 1 ? 'Seat' : 'Seats'} ${gone.join(', ')} was just taken.');
    });
  }

  Widget _buttons(TripState trip) {
    final colors = busColors(context);
    return Row(
      children: [
        Expanded(
          child: Tooltip(
            message: 'Book the chosen seats (Ctrl+I)',
            waitDuration: const Duration(milliseconds: 600),
            child: Spot('issue', child: DebtButton(label: 'Issue ticket', icon: issueIcon, color: colors.collect, onTap: _busy ? null : () => book(reserve: false))),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Tooltip(
            message: 'Hold the chosen seats (Ctrl+O)',
            waitDuration: const Duration(milliseconds: 600),
            child: Spot('reserve', child: DebtButton(label: 'Reserve', icon: reserveIcon, color: colors.add, onTap: _busy ? null : () => book(reserve: true))),
          ),
        ),
      ],
    );
  }

  Widget _notices(TripState trip) {
    final c = context.cash;
    final edit = _c.canEdit;
    final list = <Widget>[
      if (_placing case final who?)
        BusNotice(
          'Tap the new seat for ${who.name}, now in seat ${who.seat.seat}.',
          icon: Icons.touch_app_outlined,
          color: warnColor(context),
          action: TextButton(onPressed: () => setState(() => _placing = null), child: const Text('Stop')),
        ),
      for (final s in trip.twice)
        BusNotice(
          'Seat ${s.name} is booked twice: ${s.holders.map((h) => h.name).join(' and ')}. Give one of them another seat, or cancel one.',
          icon: Icons.warning_amber_rounded,
          color: c.outText,
          action: edit && trip.canBook ? TextButton(onPressed: () => _place(s.holders.last), child: Text('Move ${s.holders.last.name.split(' ').first}')) : null,
        ),
      for (final s in trip.toPlace)
        BusNotice(
          '${s.name} had seat ${s.seat.seat}, which this bus does not have.',
          icon: Icons.event_seat_outlined,
          color: warnColor(context),
          action: edit && trip.canBook ? TextButton(onPressed: () => _place(s), child: const Text('Choose a seat')) : null,
        ),
      if (trip.trip.cancelled)
        if (trip.toSettle.isEmpty)
          const BusNotice('This trip is cancelled. Nothing is left to settle.', icon: Icons.block_rounded)
        else
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
                  child: Text('Cancelled. Move each passenger, or cancel the ticket and give the money back.', style: Theme.of(context).textTheme.titleSmall),
                ),
                for (final t in trip.toSettle)
                  ListTile(
                    dense: true,
                    title: Text(t.name),
                    subtitle: Text(t.seatsText),
                    trailing: Text(
                      t.toGiveBack >= 0.005 ? '${veiled(context, Fmt.money(t.toGiveBack))} to give back' : 'nothing paid',
                      style: TextStyle(color: t.toGiveBack >= 0.005 ? c.outText : c.muted, fontWeight: FontWeight.w600),
                    ),
                    onTap: () => widget.panel ? setState(() => _ticket = t.id) : openTicketPage(context, t.id),
                  ),
              ],
            ),
          ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final w in list) Padding(padding: const EdgeInsets.only(bottom: 10), child: w)],
    );
  }

  Widget _bus(TripState trip) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final side = context.isPhone ? 10.0 : 16.0;
    final crew = [
      if (trip.trip.crew.driver.isNotEmpty) 'Driver ${trip.trip.crew.driver}',
      if (trip.trip.crew.conductor.isNotEmpty) 'conductor ${trip.trip.crew.conductor}',
    ].join(', ');

    return ListView(
      padding: EdgeInsets.fromLTRB(side, 8, side, 20),
      children: [
        if (widget.panel) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(trip.title, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                    Text(
                      [clock(trip.trip.leaves), trip.trip.bus.title, if (trip.trip.bus.className.isNotEmpty) trip.trip.bus.className].join('  ·  '),
                      style: t.bodySmall?.copyWith(color: c.muted),
                    ),
                    if (crew.isNotEmpty) Text(crew, style: t.bodySmall?.copyWith(color: c.muted)),
                  ],
                ),
              ),
              TripActions(trip: trip, onScan: scan),
            ],
          ),
          const SizedBox(height: 8),
        ] else if (crew.isNotEmpty) ...[
          Text(crew, textAlign: TextAlign.center, style: t.bodySmall?.copyWith(color: c.muted)),
          const SizedBox(height: 6),
        ],
        if (trip.isFinal || trip.status != TripStatus.open) ...[
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [if (trip.isFinal) const FinalMark(), if (trip.status != TripStatus.open) TripStatusPill(trip.status)],
          ),
          const SizedBox(height: 10),
        ],
        _notices(trip),
        SeatLegend(free: trip.total - trip.booked - trip.reserved - _chosen.length, held: trip.reserved + _chosen.length, booked: trip.booked),
        const SizedBox(height: 12),
        if (trip.plan.levels > 1) ...[
          Center(child: LevelSwitch(level: _level, onLevel: (v) => setState(() => _level = v))),
          const SizedBox(height: 12),
        ],
        Spot(
          'seats',
          child: SeatMap(
            plan: trip.plan,
            level: _level < trip.plan.levels ? _level : 0,
            face: (s) => faceOf(context, trip, s, chosen: _chosen.contains(s.name)),
            onSeat: (s) => _tap(trip, s),
          ),
        ),
      ],
    );
  }

  double _fares(TripState trip) => _chosen.length * trip.trip.road.fare;

  /// Under the bus on a phone.
  Widget _bar(TripState trip) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final n = _chosen.length;
    final Widget body;
    if (_c.canEdit && trip.canBook) {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            n == 0 ? 'Tap a green seat to book it' : '${n == 1 ? '1 seat' : '$n seats'}, ${veiled(context, Fmt.money(_fares(trip)))}',
            style: n == 0 ? t.bodyMedium?.copyWith(color: c.muted) : t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          _buttons(trip),
        ],
      );
    } else {
      body = Row(
        children: [
          Expanded(
            child: Text(
              '${veiled(context, Fmt.money(trip.collected))} collected, ${veiled(context, Fmt.money(trip.leftOver))} left',
              style: t.bodyMedium?.copyWith(color: c.muted),
            ),
          ),
          TextButton(onPressed: () => openTripMoney(context, trip.id), child: const Text('Money of the trip')),
        ],
      );
    }
    return Material(
      color: Theme.of(context).colorScheme.surface,
      child: Container(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: c.hairline))),
        child: SafeArea(top: false, child: Padding(padding: const EdgeInsets.fromLTRB(12, 10, 12, 10), child: body)),
      ),
    );
  }

  Widget _panel(TripState trip) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final open = _ticket != null && trip.ticket(_ticket!) != null;
    if (open) {
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 6, 6, 0),
            child: Row(
              children: [
                Expanded(child: Text('Ticket', style: t.titleSmall?.copyWith(color: c.muted))),
                IconButton(tooltip: 'Close', onPressed: () => setState(() => _ticket = null), icon: const Icon(Icons.close_rounded)),
              ],
            ),
          ),
          Expanded(
            child: TicketPane(key: ValueKey(_ticket), ticketId: _ticket!, onGone: () => setState(() => _ticket = null), onChangeSeat: _place),
          ),
        ],
      );
    }
    final canBook = _c.canEdit && trip.canBook;
    return Column(
      children: [
        Expanded(
          child: _chosen.isEmpty
              ? BesideList(id: trip.id, picked: false, child: TripMoney(tripId: trip.id))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
                  children: [
                    BookingForm(
                      key: _form,
                      trip: trip,
                      seats: [..._chosen],
                      onLetGo: (s) => setState(() => _chosen.remove(s)),
                    ),
                  ],
                ),
        ),
        if (canBook)
          Container(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              border: Border(top: BorderSide(color: c.hairline)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_chosen.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text('Tap a green seat to book it', style: t.bodyMedium?.copyWith(color: c.muted)),
                  ),
                _buttons(trip),
              ],
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bc = context.watch<BusController>();
    final trip = bc.book.trip(widget.tripId);
    if (trip == null) {
      return EmptyState(
        icon: Icons.directions_bus_outlined,
        title: 'This trip is no longer here',
        message: 'It was deleted.',
        action: widget.onGone == null ? null : OutlinedButton(onPressed: widget.onGone, child: const Text('Back')),
      );
    }
    _letGoTaken(trip);
    final Widget body;
    if (widget.panel) {
      body = Row(
        children: [
          Expanded(child: _bus(trip)),
          VerticalDivider(width: 1, color: Theme.of(context).dividerTheme.color),
          SizedBox(width: 400, child: _panel(trip)),
        ],
      );
    } else {
      body = Column(children: [Expanded(child: _bus(trip)), _bar(trip)]);
    }
    return ScanCatcher(onScan: _typed, enabled: bc.canEdit && trip.canBook, child: body);
  }
}
