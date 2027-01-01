import 'package:flutter/material.dart';
import 'package:flutter/services.dart';


import '../../core/theme/app_theme.dart';
import '../../core/utils/calculator.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/bus_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/bus_controller.dart';
import '../dues/due_widgets.dart';
import '../guide/spot.dart';
import '../widgets/common.dart';
import 'seat_map.dart';

export '../dues/due_widgets.dart';
export 'seat_map.dart';

const issueIcon = Icons.confirmation_number_outlined;
const reserveIcon = Icons.schedule_rounded;

({Color collect, Color add}) busColors(BuildContext context) => dueColors(context);

String plainMoney(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

double typedMoney(TextEditingController c) {
  final v = evaluateExpression(c.text) ?? 0;
  return v < 0 ? 0 : double.parse(v.toStringAsFixed(2));
}

/// An amount, with its sums worked out as everywhere in the app.
class BusMoney extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String? error;
  final String? helper;
  final ValueChanged<String>? onChanged;
  final bool dense;
  final bool autofocus;
  final VoidCallback? onSubmitted;

  const BusMoney(
    this.controller,
    this.label, {
    super.key,
    this.error,
    this.helper,
    this.onChanged,
    this.dense = false,
    this.autofocus = false,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    autofocus: autofocus,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.+\-*/×÷−]'))],
    onChanged: onChanged,
    onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
    decoration: InputDecoration(
      labelText: label,
      prefixText: Fmt.currency.isEmpty ? null : '${Fmt.currency} ',
      errorText: error,
      errorMaxLines: 2,
      helperText: helper,
      helperMaxLines: 2,
      isDense: dense,
    ),
  );
}

Widget busSaveBar(BuildContext context, {required String label, required VoidCallback? onTap, IconData icon = Icons.check_rounded, Color? color}) {
  final side = context.isPhone ? 16.0 : 24.0;
  return SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(side, 8, side, 12 + MediaQuery.viewInsetsOf(context).bottom),
      child: Spot(
        'save',
        child: FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 52), backgroundColor: color ?? busColors(context).add, foregroundColor: Colors.white),
          onPressed: onTap,
          icon: Icon(icon),
          label: Text(label),
        ),
      ),
    ),
  );
}

/// Runs a write and says in words why it was refused. True when it was done.
Future<bool> busTry(BuildContext context, Future<void> Function() work, {String? done}) async {
  try {
    await work();
    if (done != null && context.mounted) toast(context, done);
    return true;
  } on BusLocked catch (e) {
    if (context.mounted) toast(context, e.message);
  } on ArgumentError catch (e) {
    if (context.mounted) toast(context, '${e.message}');
  } on ViewOnly {
    // The app has said it.
  }
  return false;
}

class BusSection extends StatelessWidget {
  final String title;
  final String? under;
  final Widget? action;

  const BusSection(this.title, {super.key, this.under, this.action});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: t.titleSmall?.copyWith(color: c.muted)),
                if (under != null) Text(under!, style: t.bodySmall?.copyWith(color: c.muted)),
              ],
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}

class BusSum extends StatelessWidget {
  final String label;
  final String value;
  final bool strong;
  final Color? color;

  const BusSum(this.label, this.value, {super.key, this.strong = false, this.color});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final style = strong ? t.titleMedium : t.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style?.copyWith(fontWeight: strong ? FontWeight.w700 : null))),
          const SizedBox(width: 10),
          Text(value, style: moneyStyle(style, weight: strong ? FontWeight.w800 : FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}

class BusNotice extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color? color;
  final Widget? action;

  const BusNotice(this.text, {super.key, this.icon = Icons.info_outline_rounded, this.color, this.action});

  @override
  Widget build(BuildContext context) {
    final tone = color ?? Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
      decoration: BoxDecoration(color: tone.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(AppTheme.radius)),
      child: Row(
        children: [
          Icon(icon, color: tone, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall)),
          ?action,
        ],
      ),
    );
  }
}

/// A day that is over: its numbers stay as they are.
class FinalMark extends StatelessWidget {
  const FinalMark({super.key});

  @override
  Widget build(BuildContext context) => Tooltip(
    message: busWords.dayFinalText,
    child: _Pill(busWords.finalMark, Icons.lock_outline_rounded, context.cash.muted),
  );
}

class _Pill extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const _Pill(this.label, this.icon, this.color);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
          ),
        ),
      ],
    ),
  );
}

class TripStatusPill extends StatelessWidget {
  final TripStatus status;

  const TripStatusPill(this.status, {super.key});

  @override
  Widget build(BuildContext context) => switch (status) {
    TripStatus.open => _Pill(status.label, Icons.event_available_outlined, context.cash.inText),
    TripStatus.left => _Pill(status.label, Icons.near_me_outlined, Theme.of(context).colorScheme.primary),
    TripStatus.closed => _Pill(status.label, Icons.task_alt_rounded, context.cash.muted),
    TripStatus.cancelled => _Pill(status.label, Icons.block_rounded, context.cash.outText),
  };
}

class TicketStatusPill extends StatelessWidget {
  final TicketState ticket;

  const TicketStatusPill(this.ticket, {super.key});

  @override
  Widget build(BuildContext context) => switch (ticket.status) {
    TicketStatus.booked => _Pill(busWords.booked, issueIcon, context.cash.outText),
    TicketStatus.reserved => _Pill(busWords.statusReservedUntil(Fmt.time(ticket.heldUntil)), reserveIcon, warnColor(context)),
    TicketStatus.ranOut => _Pill(busWords.statusRanOut, Icons.timer_off_outlined, context.cash.muted),
    TicketStatus.cancelled => _Pill(busWords.ticketCancelled, Icons.block_rounded, context.cash.muted),
  };
}

/// Booked, then orange, then available: the seat colours, so a bar reads as the bus does.
class FullBar extends StatelessWidget {
  final int booked;
  final int reserved;
  final int total;
  final double height;

  const FullBar({super.key, required this.booked, required this.reserved, required this.total, this.height = 9});

  FullBar.of(TripSums s, {super.key, this.height = 9}) : booked = s.booked, reserved = s.reserved, total = s.seats;

  @override
  Widget build(BuildContext context) {
    final free = total - booked - reserved;
    return Semantics(
      label: busWords.fullSaid(booked, reserved, free),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height / 2),
        child: SizedBox(
          height: height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (total <= 0) Expanded(child: ColoredBox(color: context.cash.hairline)),
              for (final (n, look) in [(booked, SeatLook.booked), (reserved, SeatLook.reserved), (free, SeatLook.free)])
                if (n > 0 && total > 0) Expanded(flex: n, child: ColoredBox(color: seatShades(context, look).top)),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the three colours mean, with the seats of each.
class SeatLegend extends StatelessWidget {
  final int free;
  final int held;
  final int booked;
  final bool upright;

  const SeatLegend({super.key, required this.free, required this.held, required this.booked, this.upright = false});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    Widget one(SeatLook look, String label, int n, IconData? mark) {
      final s = seatShades(context, look);
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: s.top,
              borderRadius: BorderRadius.circular(6),
              border: Border(bottom: BorderSide(color: s.edge, width: 3)),
            ),
            child: mark == null ? null : Icon(mark, size: 12, color: s.ink),
          ),
          const SizedBox(width: 6),
          Text('$n', style: t.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(width: 4),
          Text(label, style: t.bodySmall?.copyWith(color: context.cash.muted)),
        ],
      );
    }

    final items = [
      one(SeatLook.free, busWords.available, free, null),
      one(SeatLook.reserved, busWords.reserved, held, reserveIcon),
      one(SeatLook.booked, busWords.booked, booked, Icons.check_rounded),
    ];
    return upright
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final i in items) Padding(padding: const EdgeInsets.only(bottom: 10), child: i)],
          )
        : FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(children: [for (final (i, w) in items.indexed) ...[if (i > 0) const SizedBox(width: 16), w]]),
          );
  }
}

/// The number of a seat in the colour it has on the bus.
class SeatBadge extends StatelessWidget {
  final String name;
  final SeatLook look;
  final double size;

  const SeatBadge(this.name, this.look, {super.key, this.size = 38});

  @override
  Widget build(BuildContext context) {
    final s = seatShades(context, look);
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.fromLTRB(3, 2, 3, 0),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: s.top,
        borderRadius: BorderRadius.circular(size * 0.26),
        border: Border(bottom: BorderSide(color: s.edge, width: 4)),
      ),
      child: FittedBox(
        child: Text(name, style: TextStyle(color: s.ink, fontSize: size * 0.42, fontWeight: FontWeight.w800, height: 1.1)),
      ),
    );
  }
}

/// How a seat of [t] looks. [chosen] seats are the ones being booked now.
SeatFace faceOf(BuildContext context, TripState t, BusSeat seat, {bool chosen = false}) {
  if (chosen) return SeatFace(look: SeatLook.reserved, chosen: true, said: busWords.lookChosen);
  final s = t.seat(seat.name)!;
  if (s.free) {
    final late = s.ranOut;
    return late == null
        ? const SeatFace()
        : SeatFace(
            mark: Icons.timer_off_outlined,
            tip: busWords.seatTipRanOut(seat.name, late.name),
            said: busWords.seatSaidRanOut(late.name),
          );
  }
  final all = s.holders;
  final h = all.first;
  final boarded = all.any((x) => x.seat.boarded);
  final booked = s.look == SeatLook.booked;
  return SeatFace(
    look: s.look,
    initials: s.twice ? 'x${all.length}' : h.initials,
    mark: s.twice ? Icons.warning_amber_rounded : (boarded ? Icons.check_rounded : (booked ? null : reserveIcon)),
    twice: s.twice,
    tip: [
      if (s.twice) busWords.bookedTwice,
      for (final x in all) ...[
        x.seat.boarded ? busWords.seatTipBoarded(seat.name, x.name) : busWords.seatTip(seat.name, x.name),
        busWords.seatTipWay(x.seat.from, x.seat.to, veiled(context, Fmt.money(x.seat.fare))),
        if (!amountsHidden(context)) x.ticket.payText,
      ],
    ].join('\n'),
    said: [
      if (s.twice) busWords.lookTwice else busWords.look(s.look.name),
      for (final x in all) x.name,
      if (boarded) busWords.lookBoarded,
    ].join(texts.comma),
  );
}

/// Lower or upper level of a sleeper.
class LevelSwitch extends StatelessWidget {
  final int level;
  final ValueChanged<int> onLevel;

  const LevelSwitch({super.key, required this.level, required this.onLevel});

  @override
  Widget build(BuildContext context) => SegmentedButton<int>(
    showSelectedIcon: false,
    segments: [ButtonSegment(value: 0, label: Text(busWords.levelLower)), ButtonSegment(value: 1, label: Text(busWords.levelUpper))],
    selected: {level},
    onSelectionChanged: (v) => onLevel(v.first),
  );
}

String busDayTitle(DateTime day, DateTime today) => switch (daysBetween(today, day)) {
  0 => texts.today,
  1 => texts.tomorrow,
  -1 => texts.yesterday,
  _ => Fmt.day(day),
};

/// The day on the screen: a step back, a step on, and the calendar.
class BusDayBar extends StatelessWidget {
  final DateTime day;
  final DateTime today;
  final bool isFinal;
  final ValueChanged<DateTime> onDay;
  final VoidCallback onCalendar;

  const BusDayBar({super.key, required this.day, required this.today, required this.isFinal, required this.onDay, required this.onCalendar});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final title = busDayTitle(day, today);
    return Row(
      children: [
        IconButton(tooltip: busWords.dayBefore, onPressed: () => onDay(dayAfter(day, -1)), icon: const Icon(Icons.chevron_left_rounded)),
        Expanded(
          child: InkWell(
            borderRadius: BorderRadius.circular(AppTheme.radius),
            onTap: onCalendar,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(title, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      children: [
                        if (isFinal) ...[const FinalMark(), const SizedBox(width: 8)],
                        if (day != today) ...[Icon(Icons.calendar_month_outlined, size: 13, color: c.muted), const SizedBox(width: 4)],
                        Text(title == Fmt.day(day) ? busWords.calendar : Fmt.day(day), style: t.labelSmall?.copyWith(color: c.muted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        IconButton(tooltip: busWords.dayAfterTip, onPressed: () => onDay(dayAfter(day, 1)), icon: const Icon(Icons.chevron_right_rounded)),
        if (day != today)
          TextButton(onPressed: () => onDay(today), child: Text(texts.today))
        else
          IconButton(tooltip: busWords.calendar, onPressed: onCalendar, icon: const Icon(Icons.calendar_month_outlined)),
      ],
    );
  }
}

/// A month with a bar on each day that has trips, so the full days are seen at once. Returns the day tapped.
Future<DateTime?> showBusCalendar(BuildContext context, BusController c) => showDialog<DateTime>(
  context: context,
  builder: (_) => Dialog(
    child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: _BusCalendar(c)),
  ),
);

class _BusCalendar extends StatefulWidget {
  final BusController c;

  const _BusCalendar(this.c);

  @override
  State<_BusCalendar> createState() => _BusCalendarState();
}

class _BusCalendarState extends State<_BusCalendar> {
  late DateTime _month = DateTime(widget.c.day.year, widget.c.day.month);
  Map<DateTime, TripSums> _days = const {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final of = _month;
    final last = DateTime(of.year, of.month + 1, 0);
    final book = await widget.c.repo.book(widget.c.accountId, of, last);
    if (!mounted || of != _month) return;
    setState(() => _days = {for (final d in book.days(of, last)) if (d.trips.isNotEmpty) d.day: d.sums});
  }

  void _go(int by) {
    setState(() {
      _month = DateTime(_month.year, _month.month + by);
      _days = const {};
    });
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final scheme = Theme.of(context).colorScheme;
    final count = DateTime(_month.year, _month.month + 1, 0).day;
    final lead = _month.weekday - 1;
    final rows = ((lead + count) / 7).ceil();
    final today = widget.c.today;

    Widget cell(int n) {
      final d = DateTime(_month.year, _month.month, n);
      final sums = _days[d];
      final chosen = d == widget.c.day;
      final past = d.isBefore(today);
      return Padding(
        padding: const EdgeInsets.all(2),
        child: Material(
          color: chosen ? scheme.primary.withValues(alpha: 0.14) : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: d == today ? BorderSide(color: scheme.primary, width: 1.5) : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: Semantics(
            button: true,
            label: sums == null ? Fmt.day(d) : busWords.calendarDay(Fmt.day(d), sums.trips, sums.fullText),
            excludeSemantics: true,
            child: InkWell(
              onTap: () => Navigator.pop(context, d),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(5, 5, 5, 6),
                child: Column(
                  children: [
                    Text('$n', style: t.bodyMedium?.copyWith(fontWeight: d == today || sums != null ? FontWeight.w700 : null, color: past ? c.muted : null)),
                    const Spacer(),
                    if (sums != null) ...[
                      Text(sums.fullText, style: t.labelSmall?.copyWith(fontSize: 10, color: c.muted)),
                      const SizedBox(height: 2),
                      Opacity(opacity: past ? 0.5 : 1, child: FullBar.of(sums, height: 6)),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              IconButton(tooltip: busWords.monthBefore, onPressed: () => _go(-1), icon: const Icon(Icons.chevron_left_rounded)),
              Expanded(
                child: Text(Fmt.month(_month), textAlign: TextAlign.center, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              ),
              IconButton(tooltip: busWords.monthAfter, onPressed: () => _go(1), icon: const Icon(Icons.chevron_right_rounded)),
            ],
          ),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Text(
                    Fmt.weekdayShort(i + 1).substring(0, 2),
                    textAlign: TextAlign.center,
                    style: t.labelSmall?.copyWith(color: c.muted, fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          for (var r = 0; r < rows; r++)
            Row(
              children: [
                for (var col = 0; col < 7; col++)
                  Expanded(
                    child: SizedBox(
                      height: 58,
                      child: () {
                        final n = r * 7 + col - lead + 1;
                        return n < 1 || n > count ? const SizedBox() : cell(n);
                      }(),
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 8),
          Text(busWords.calendarHelp, textAlign: TextAlign.center, style: t.bodySmall?.copyWith(color: c.muted)),
        ],
      ),
    );
  }
}

class PayMethodChips extends StatelessWidget {
  final PayMethod method;
  final ValueChanged<PayMethod> onMethod;

  const PayMethodChips({super.key, required this.method, required this.onMethod});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final m in PayMethod.values)
        ChoiceChip(label: Text(m.label), selected: method == m, showCheckmark: false, onSelected: (_) => onMethod(m)),
    ],
  );
}
