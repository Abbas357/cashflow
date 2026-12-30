import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/id_card.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../state/bus_controller.dart';
import '../../state/bus_paper.dart';
import '../../state/settings_controller.dart';
import '../debt/debt_widgets.dart' show DebtButton;
import '../people/send_reminder.dart';
import '../widgets/common.dart';
import 'booking_form.dart';
import 'bus_papers.dart';
import 'bus_widgets.dart';

/// Asks for an amount up to [most] and how it is paid.
Future<({double amount, PayMethod method})?> askBusMoney(
  BuildContext context, {
  required String title,
  required String label,
  required String action,
  required double most,
  double? initial,
  bool mayBeNothing = false,
  Color? color,
  String Function(double amount)? under,
}) => showModalBottomSheet<({double amount, PayMethod method})>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  constraints: const BoxConstraints(maxWidth: 520),
  builder: (_) => _MoneySheet(
    title: title,
    label: label,
    action: action,
    most: most,
    initial: initial ?? most,
    mayBeNothing: mayBeNothing,
    color: color,
    under: under,
  ),
);

class _MoneySheet extends StatefulWidget {
  final String title;
  final String label;
  final String action;
  final double most;
  final double initial;
  final bool mayBeNothing;
  final Color? color;
  final String Function(double amount)? under;

  const _MoneySheet({
    required this.title,
    required this.label,
    required this.action,
    required this.most,
    required this.initial,
    required this.mayBeNothing,
    this.color,
    this.under,
  });

  @override
  State<_MoneySheet> createState() => _MoneySheetState();
}

class _MoneySheetState extends State<_MoneySheet> {
  late final _amount = TextEditingController(text: widget.initial < 0.005 ? '' : plainMoney(widget.initial));
  PayMethod _method = PayMethod.cash;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    final v = typedMoney(_amount);
    setState(() {
      _error = v > widget.most + 0.004
          ? 'At most ${Fmt.money(widget.most)}'
          : (v < 0.005 && !widget.mayBeNothing ? 'Enter the amount' : null);
    });
    if (_error == null) Navigator.pop(context, (amount: v, method: _method));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final v = typedMoney(_amount);
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.title, style: t.titleLarge),
            const SizedBox(height: 14),
            BusMoney(
              _amount,
              widget.label,
              autofocus: true,
              error: _error,
              helper: widget.under?.call(v),
              onChanged: (_) => setState(() => _error = null),
              onSubmitted: _save,
            ),
            const SizedBox(height: 14),
            PayMethodChips(method: _method, onMethod: (m) => setState(() => _method = m)),
            const SizedBox(height: 18),
            DebtButton(label: widget.action, icon: Icons.check_rounded, color: widget.color ?? busColors(context).collect, onTap: _save),
          ],
        ),
      ),
    );
  }
}

Future<void> openTicketPage(BuildContext context, String ticketId, {void Function(SeatOf seat)? onChangeSeat}) {
  final c = context.read<BusController>();
  return openAdaptive<void>(
    context,
    ChangeNotifierProvider.value(
      value: c,
      child: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Ticket')),
          body: TicketPane(
            ticketId: ticketId,
            onGone: () => Navigator.of(context).pop(),
            onChangeSeat: onChangeSeat == null
                ? null
                : (s) {
                    Navigator.of(context).pop();
                    onChangeSeat(s);
                  },
          ),
        ),
      ),
    ),
    height: 860,
  );
}

/// One ticket: its seats, its money and what can be done with it.
class TicketPane extends StatefulWidget {
  final String ticketId;
  final VoidCallback onGone;

  /// Null where the bus is not on the screen.
  final void Function(SeatOf seat)? onChangeSeat;

  const TicketPane({super.key, required this.ticketId, required this.onGone, this.onChangeSeat});

  @override
  State<TicketPane> createState() => _TicketPaneState();
}

class _TicketPaneState extends State<TicketPane> {
  late final _c = context.read<BusController>();

  /// For a ticket of a day that is not on the screen.
  TripState? _far;
  bool _loading = true;

  TicketState? get _here => _c.book.ticket(widget.ticketId);
  TripState? get _trip => _c.book.trip(_here?.trip.id ?? '') ?? _far;

  @override
  void initState() {
    super.initState();
    _c.addListener(_read);
    _read();
  }

  @override
  void dispose() {
    _c.removeListener(_read);
    super.dispose();
  }

  Future<void> _read() async {
    final far = _here != null ? null : await _c.findTripOf(widget.ticketId);
    if (!mounted) return;
    setState(() {
      _far = far;
      _loading = false;
    });
  }

  Future<void> _receive(TicketState t) async {
    final got = await askBusMoney(
      context,
      title: 'Receive payment',
      label: 'Amount received',
      action: 'Receive payment',
      most: t.owed,
      under: (v) => t.owed - v >= 0.005 ? '${Fmt.money(t.owed - v)} stays to pay' : '${t.name} has then paid in full',
    );
    if (got != null && mounted) await busTry(context, () => _c.receive(t.id, got.amount, got.method), done: '${Fmt.money(got.amount)} received');
  }

  Future<void> _confirm(TicketState t) async {
    final got = await askBusMoney(
      context,
      title: 'Confirm and issue the ticket',
      label: 'Paid now',
      action: 'Issue ticket',
      most: t.charged - t.paid,
      mayBeNothing: true,
      under: (v) => t.charged - v >= 0.005 ? '${Fmt.money(t.charged - v)} stays to pay' : 'Paid in full',
    );
    if (got == null || !mounted) return;
    if (await busTry(context, () => _c.confirm(t.id, paidNow: got.amount, method: got.method)) && mounted) await showBusTicket(context, t.id);
  }

  Future<void> _giveBack(TicketState t) async {
    final got = await askBusMoney(
      context,
      title: 'Give money back to ${t.name}',
      label: 'Given back',
      action: 'Give back',
      most: t.toGiveBack,
      color: context.cash.outButton,
    );
    if (got != null && mounted) await busTry(context, () => _c.giveBack(t.id, got.amount, got.method), done: '${Fmt.money(got.amount)} given back');
  }

  Future<void> _cancel(TicketState t) async {
    if (t.paid < 0.005) {
      final yes = await confirm(
        context,
        title: t.booked ? 'Cancel this ticket?' : 'Cancel this reservation?',
        message: '${t.seatsText} can then be booked by someone else.',
        confirmLabel: t.booked ? 'Cancel the ticket' : 'Cancel it',
      );
      if (yes && mounted) await busTry(context, () => _c.cancelTicket(t.id), done: 'Cancelled');
      return;
    }
    final got = await askBusMoney(
      context,
      title: 'Cancel the ticket of ${t.name}',
      label: 'Money given back',
      action: 'Cancel the ticket',
      most: t.paid,
      mayBeNothing: true,
      color: context.cash.outButton,
      under: (v) => t.paid - v >= 0.005 ? '${Fmt.money(t.paid - v)} of ${Fmt.money(t.paid)} is kept, as income' : 'All of what was paid',
    );
    if (got != null && mounted) {
      await busTry(context, () => _c.cancelTicket(t.id, refund: got.amount, method: got.method), done: 'Cancelled. ${t.seatsText} can be booked again.');
    }
  }

  Future<void> _move(TicketState t) async {
    final to = await openMoveTicket(context, t);
    if (to == null || !mounted) return;
    toast(context, 'Moved to ${Fmt.dayShort(to.trip.day)}, ${clock(to.trip.leaves)}');
    // The bus it was opened from no longer has it.
    widget.onGone();
  }

  void _remind(TicketState t) => showSendReminder(
    context,
    person: _c.passenger(t),
    message: busReminder(t, company: _c.company, settings: _c.setup.settings),
    subject: 'Your bus on ${Fmt.dayShort(t.trip.day)}',
    country: context.read<SettingsController>().country,
  );

  Future<void> _unpay(BusPayment p) async {
    final yes = await confirm(
      context,
      title: 'Delete this ${p.refund ? 'money given back' : 'payment'}?',
      message: '${Fmt.money(p.amount)} by ${p.method.label.toLowerCase()} on ${Fmt.dayShort(p.day)}. Only for one written by mistake.',
    );
    if (yes && mounted) await busTry(context, () => _c.deletePayment(p));
  }

  @override
  Widget build(BuildContext context) {
    final trip = _trip;
    final k = trip?.ticket(widget.ticketId);
    if (trip == null || k == null) {
      return Center(child: _loading ? const CircularProgressIndicator() : const Text('This ticket is no longer here.'));
    }
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final colors = busColors(context);
    final edit = _c.canEdit;
    final change = edit && trip.canBook && !k.cancelled;
    final settle = edit && trip.trip.cancelled && !k.cancelled;
    final side = context.isPhone ? 14.0 : 18.0;
    final card = idCardEnd(k.ticket.card);

    Widget small(IconData icon, String label, VoidCallback onTap, {Color? color}) => TextButton.icon(
      style: color == null ? null : TextButton.styleFrom(foregroundColor: color),
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
    );

    return ListView(
      padding: EdgeInsets.fromLTRB(side, 12, side, 20),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(k.name, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(
                    [
                      k.number,
                      if (k.ticket.phone.isNotEmpty) k.ticket.phone,
                      if (k.ticket.email.isNotEmpty) k.ticket.email,
                      if (card.isNotEmpty) 'card ends in $card',
                    ].join('  ·  '),
                    style: t.bodySmall?.copyWith(color: c.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Flexible(flex: 0, child: TicketStatusPill(k)),
          ],
        ),
        const SizedBox(height: 4),
        Text('${trip.title}, ${Fmt.day(trip.trip.day)}, ${clock(trip.trip.leaves)}', style: t.bodySmall?.copyWith(color: c.muted)),
        if (k.ticket.note.isNotEmpty) ...[const SizedBox(height: 8), Text(k.ticket.note, style: t.bodyMedium)],
        const SizedBox(height: 14),
        Card(
          child: Column(
            children: [
              for (final (i, s) in k.seats.indexed) ...[
                if (i > 0) const Divider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 9, 4, 9),
                  child: Row(
                    children: [
                      SeatBadge(s.seat.seat, k.cancelled || !k.holds ? SeatLook.free : (k.booked ? SeatLook.booked : SeatLook.reserved)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${s.seat.from} to ${s.seat.to}', style: t.bodyMedium),
                            Text(
                              [
                                Fmt.money(s.seat.fare),
                                if (s.seat.name.isNotEmpty) s.seat.name,
                                if (s.seat.sex != null) s.seat.sex!.label.toLowerCase(),
                              ].join('  ·  '),
                              style: t.bodySmall?.copyWith(color: c.muted),
                            ),
                          ],
                        ),
                      ),
                      if (change && widget.onChangeSeat != null && k.holds)
                        IconButton(tooltip: 'Change seat', onPressed: () => widget.onChangeSeat!(s), icon: const Icon(Icons.swap_horiz_rounded)),
                      if (k.booked)
                        IconButton(
                          tooltip: s.seat.boarded ? 'Boarded${change ? '. Tap to undo' : ''}' : 'Mark boarded',
                          onPressed: change ? () => busTry(context, () => _c.setBoarded(trip.id, [s.id], boarded: !s.seat.boarded)) : null,
                          icon: Icon(
                            s.seat.boarded ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                            color: s.seat.boarded ? c.inText : null,
                          ),
                        )
                      else
                        const SizedBox(width: 8),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (k.discount >= 0.005) ...[
          BusSum(k.seats.length == 1 ? 'Fare' : 'Fares', Fmt.money(k.fares)),
          BusSum('Discount', '-${Fmt.money(k.discount)}'),
        ],
        BusSum('Total', Fmt.money(k.charged), strong: true),
        for (final p in k.payments)
          Row(
            children: [
              Icon(p.refund ? Icons.north_east_rounded : Icons.south_west_rounded, size: 16, color: p.refund ? c.outText : c.inText),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${p.refund ? 'Given back' : 'Paid'} ${Fmt.dayShort(p.day)}, ${p.method.label.toLowerCase()}',
                  style: t.bodySmall?.copyWith(color: c.muted),
                ),
              ),
              Text('${p.refund ? '-' : ''}${Fmt.money(p.amount)}', style: moneyStyle(t.bodyMedium)),
              if (edit && !_c.today.isAfter(k.inTime(p) ? trip.trip.lastDay : p.day) && !(trip.trip.closed && k.inTime(p)))
                IconButton(
                  tooltip: 'Delete',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _unpay(p),
                  icon: Icon(Icons.close_rounded, size: 18, color: c.muted),
                )
              else
                const SizedBox(height: 34),
            ],
          ),
        if (k.owing) BusSum('Still to pay', Fmt.money(k.owed), strong: true, color: c.outText),
        if (k.toGiveBack >= 0.005) BusSum('To give back', Fmt.money(k.toGiveBack), strong: true, color: c.outText),
        if (k.cancelled && k.kept >= 0.005) BusSum('Kept, as income', Fmt.money(k.kept)),
        const SizedBox(height: 16),
        if (change && !k.booked) ...[
          DebtButton(label: 'Confirm and issue', icon: issueIcon, color: colors.collect, onTap: () => _confirm(k)),
          const SizedBox(height: 8),
        ],
        if (edit && k.owing) ...[
          DebtButton(label: 'Receive payment', icon: collectIcon, color: colors.collect, onTap: () => _receive(k)),
          const SizedBox(height: 8),
        ],
        if (edit && k.toGiveBack >= 0.005) ...[
          DebtButton(label: 'Give money back', icon: Icons.north_east_rounded, color: c.outButton, onTap: () => _giveBack(k)),
          const SizedBox(height: 8),
        ],
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
          onPressed: () => showBusTicket(context, k.id),
          icon: const Icon(issueIcon, size: 20),
          label: Text(k.booked || k.cancelled ? 'Show, send or print the ticket' : 'Show, send or print it'),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 4,
          children: [
            if (edit && !k.cancelled && !trip.trip.cancelled && (k.owing || (k.status == TicketStatus.reserved && trip.canBook)))
              small(Icons.notifications_active_outlined, 'Remind', () => _remind(k)),
            if (change)
              small(
                Icons.edit_outlined,
                'Change',
                () => openBookingForm(context, tripId: trip.id, ticketId: k.id),
              ),
            if ((change && k.holds) || (settle && !trip.isFinal && k.holds)) small(Icons.directions_bus_outlined, 'Move to another trip', () => _move(k)),
            if (change || (settle && trip.canChange)) small(Icons.block_rounded, k.booked ? 'Cancel the ticket' : 'Cancel it', () => _cancel(k), color: c.outText),
          ],
        ),
      ],
    );
  }
}

/// Another trip for a ticket, then a seat for each of its passengers. Returns the trip it went to.
Future<TripState?> openMoveTicket(BuildContext context, TicketState ticket) {
  final c = context.read<BusController>();
  return openAdaptive<TripState>(
    context,
    ChangeNotifierProvider.value(value: c, child: _MovePage(ticket: ticket)),
    width: 600,
    height: 900,
  );
}

class _MovePage extends StatefulWidget {
  final TicketState ticket;

  const _MovePage({required this.ticket});

  @override
  State<_MovePage> createState() => _MovePageState();
}

class _MovePageState extends State<_MovePage> {
  late final _c = context.read<BusController>();
  late DateTime _day = widget.ticket.trip.day.isBefore(_c.today) ? _c.today : widget.ticket.trip.day;
  List<TripState>? _trips;
  TripState? _to;

  /// The new seat of each seat of the ticket.
  final _seats = <String, String>{};
  String? _placing;
  int _level = 0;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final of = _day;
    final book = await _c.repo.book(_c.accountId, of, of);
    if (!mounted || of != _day) return;
    setState(() {
      _trips = [
        for (final t in book.between(of, of))
          if (t.canBook && t.id != widget.ticket.trip.id && t.available >= widget.ticket.seats.length) t,
      ];
    });
  }

  void _show(DateTime d) {
    if (d.isBefore(_c.today)) return;
    setState(() {
      _day = d;
      _trips = null;
      _to = null;
    });
    _load();
  }

  void _choose(TripState t) => setState(() {
    _to = t;
    _level = 0;
    _seats.clear();
    // The same seats where they are free.
    for (final s in widget.ticket.seats) {
      if (t.seat(s.seat.seat)?.free ?? false) _seats[s.id] = s.seat.seat;
    }
    _next();
  });

  void _next() => _placing = widget.ticket.seats.where((s) => !_seats.containsKey(s.id)).firstOrNull?.id;

  void _tap(BusSeat seat) {
    final free = _to!.seat(seat.name)!.free;
    final taken = _seats.entries.where((e) => e.value == seat.name).firstOrNull?.key;
    if (!free) {
      toast(context, 'Seat ${seat.name} is taken.');
      return;
    }
    setState(() {
      if (taken != null) {
        _seats.remove(taken);
        _placing = taken;
      } else if (_placing case final id?) {
        _seats[id] = seat.name;
        _next();
      }
    });
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    final done = await busTry(context, () => _c.moveTicket(widget.ticket.id, _to!.id, _seats));
    if (!mounted) return;
    setState(() => _busy = false);
    if (done) Navigator.pop(context, _to);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final to = _to;
    final trips = _trips;
    final side = context.isPhone ? 14.0 : 20.0;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [const Text('Move to another trip'), Text('${widget.ticket.name}, ${widget.ticket.seatsText.toLowerCase()}', style: t.labelSmall)],
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 4, side, 24),
        children: [
          Row(
            children: [
              IconButton(
                tooltip: 'Day before',
                onPressed: _day.isAfter(_c.today) ? () => _show(dayAfter(_day, -1)) : null,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  busDayTitle(_day, _c.today),
                  textAlign: TextAlign.center,
                  style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(tooltip: 'Day after', onPressed: () => _show(dayAfter(_day, 1)), icon: const Icon(Icons.chevron_right_rounded)),
            ],
          ),
          const SizedBox(height: 6),
          if (trips == null)
            const Padding(padding: EdgeInsets.all(30), child: Center(child: CircularProgressIndicator()))
          else if (trips.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'No other trip on this day has ${widget.ticket.seats.length == 1 ? 'a free seat' : '${widget.ticket.seats.length} free seats'}.',
                textAlign: TextAlign.center,
                style: t.bodyMedium?.copyWith(color: c.muted),
              ),
            )
          else
            for (final x in trips)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                color: x.id == to?.id ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.1) : null,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _choose(x),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text('${clock(x.trip.leaves)}  ${x.title}', style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700))),
                            Text('${x.available} free', style: t.bodySmall),
                          ],
                        ),
                        Text(x.trip.bus.title, style: t.bodySmall?.copyWith(color: c.muted)),
                        const SizedBox(height: 8),
                        FullBar(booked: x.booked, reserved: x.reserved, total: x.total),
                      ],
                    ),
                  ),
                ),
              ),
          if (to != null) ...[
            const BusSection('Seats', under: 'The same seats are kept where they are free. Tap a seat to change it.'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in widget.ticket.seats)
                  ChoiceChip(
                    showCheckmark: false,
                    selected: _placing == s.id,
                    label: Text(
                      '${s.seat.name.isEmpty ? '' : '${s.seat.name}: '}${s.seat.seat} to ${_seats[s.id] ?? 'which seat?'}',
                    ),
                    onSelected: (_) => setState(() {
                      _seats.remove(s.id);
                      _placing = s.id;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (to.plan.levels > 1) ...[LevelSwitch(level: _level, onLevel: (v) => setState(() => _level = v)), const SizedBox(height: 12)],
            SeatMap(plan: to.plan, level: _level, face: (s) => faceOf(context, to, s, chosen: _seats.containsValue(s.name)), onSeat: _tap),
          ],
        ],
      ),
      bottomNavigationBar: busSaveBar(
        context,
        label: 'Move the ticket',
        icon: Icons.directions_bus_outlined,
        onTap: to == null || _busy || _seats.length != widget.ticket.seats.length ? null : _save,
      ),
    );
  }
}
