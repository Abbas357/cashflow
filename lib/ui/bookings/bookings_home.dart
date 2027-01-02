import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../l10n/bookings_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../services/ads/ads.dart';
import '../../state/booking_controller.dart';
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
import 'booking_form.dart';
import 'booking_pane.dart';
import 'booking_widgets.dart';
import 'items_page.dart';
import 'receive_form.dart';

// Its reports and its texts come in the same download as the type (lib/ui/parts.dart).
export '../../l10n/bookings_texts.dart' show bookingsTexts;
export 'bookings_guide.dart' show bookingsGuide;
export 'booking_reports.dart' show bookingReport;

class BookingsHome extends StatelessWidget {
  const BookingsHome({super.key});

  @override
  Widget build(BuildContext context) {
    final id = context.select<LedgerController, String?>((l) => l.current?.id);
    return ChangeNotifierProvider(
      key: ValueKey(id),
      create: (_) => BookingController(context.read<LedgerController>())..load(),
      child: const _BookingsView(),
    );
  }
}

class _BookingsView extends StatefulWidget {
  const _BookingsView();

  @override
  State<_BookingsView> createState() => _BookingsViewState();
}

class _BookingsViewState extends State<_BookingsView> with OpensThing {
  static const _beside = 900.0;

  String? _selected;
  bool _wide = false;
  DateTime _day = dayOf(DateTime.now());
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  BookingController get _c => context.read<BookingController>();

  bool _writable() {
    if (_c.canEdit) return true;
    toast(context, texts.viewOnlyAccount);
    return false;
  }

  @override
  String? get thingAccount => _c.loading ? null : _c.accountId;

  @override
  void showThing(String id) {
    // A customer: their next booking, or else the last one.
    final theirs = [for (final b in _c.book.bookings) if (b.booking.personId == id) b]..sort((a, b) => a.starts.compareTo(b.starts));
    final booking = _c.booking(id) ?? theirs.where((b) => !b.closed).firstOrNull ?? theirs.lastOrNull;
    if (booking != null) _open(booking);
  }

  void _open(BookingState b) {
    if (_wide) {
      setState(() {
        _selected = b.id;
        if (!b.onDay(_day)) {
          _day = dayOf(b.starts);
          _month = DateTime(_day.year, _day.month);
        }
      });
      return;
    }
    openBookingPage(context, b.id);
  }

  Future<void> _new() async {
    if (!_writable()) return;
    if (_c.book.items.isEmpty) {
      await openBookingItemForm(context);
      if (!mounted || _c.book.items.isEmpty) return;
    }
    final saved = await openBookingForm(context, day: _wide && !_day.isBefore(_c.book.today) ? _day : null);
    if (saved != null && mounted) {
      setState(() {
        _selected = saved.id;
        _day = dayOf(saved.startsAt);
        _month = DateTime(_day.year, _day.month);
      });
    }
  }

  void _receive() {
    if (!_writable()) return;
    final chosen = _wide && _selected != null ? _c.booking(_selected!) : null;
    if (openToPay(_c.book).isEmpty) {
      toast(context, bookingsWords.nothingToCollect);
      return;
    }
    openReceiveForm(context, bookingId: chosen != null && chosen.live && (chosen.owing || chosen.depositDue >= 0.005) ? chosen.id : null);
  }

  void _calendar() {
    final c = _c;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: thingPageRoute),
        builder: (_) => ChangeNotifierProvider.value(value: c, child: const _CalendarPage()),
      ),
    );
  }

  void _menu(String v) => switch (v) {
    'items' => openBookingItems(context),
    'calendar' => _calendar(),
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    lookForThing();
    final c = context.watch<BookingController>();
    final menuButton = MediaQuery.sizeOf(context).width < Breakpoints.desktop;
    final book = c.book;

    final appBar = AppBar(
      automaticallyImplyLeading: false,
      leading: menuButton ? const MenuButton() : null,
      titleSpacing: menuButton ? 0 : 20,
      title: const AccountTitle(),
      actions: [
        AccountActions(
          children: [
            if (!_wide && book.items.isNotEmpty)
              Spot(
                'calendar',
                child: IconButton(tooltip: bookingsWords.calendar, icon: const Icon(Icons.calendar_month_outlined), onPressed: _calendar),
              ),
            PopupMenuButton<String>(
              tooltip: texts.more,
              onSelected: _menu,
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'items',
                  height: menuRowHeight,
                  child: MoreRow(leading: const Icon(Icons.inventory_2_outlined), title: Text(bookingsWords.thingsYouHire)),
                ),
                if (!_wide)
                  PopupMenuItem(
                    value: 'calendar',
                    height: menuRowHeight,
                    child: MoreRow(leading: const Icon(Icons.calendar_month_outlined), title: Text(bookingsWords.calendar)),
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
                    if (book.items.isEmpty) {
                      return EmptyState(
                        icon: Icons.event_available_outlined,
                        title: bookingsWords.homeEmpty,
                        message: bookingsWords.homeEmptyText,
                        help: true,
                        action: c.canEdit
                            ? Spot(
                                'add',
                                child: FilledButton.icon(
                                  onPressed: () => openBookingItemForm(context),
                                  icon: const Icon(Icons.add_rounded),
                                  label: Text(bookingsWords.homeEmptyAdd),
                                ),
                              )
                            : null,
                      );
                    }
                    if (!wide) return _Today(book: book, onOpen: _open, canEdit: c.canEdit, onNew: _new);
                    final onDay = book.onDay(_day);
                    final selected = _selected != null && book.booking(_selected!) != null && onDay.any((b) => b.id == _selected)
                        ? _selected
                        : onDay.firstOrNull?.id;
                    final left = box.maxWidth >= 1340 ? 440.0 : 390.0;
                    return Row(
                      children: [
                        SizedBox(
                          width: left,
                          child: ListView(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                            children: [
                              Card(
                                margin: EdgeInsets.zero,
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(8, 6, 8, 10),
                                  child: Spot(
                                    'calendar',
                                    child: BookingCalendar(
                                      month: _month,
                                      selected: _day,
                                      today: book.today,
                                      marks: book.marks(_month),
                                      clashes: clashDays(book, _month),
                                      onDay: (d) => setState(() {
                                        _day = d;
                                        _selected = null;
                                      }),
                                      onMonth: (m) => setState(() => _month = m),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              _TodayCard(book: book),
                              for (final b in book.overbooked.take(3)) ...[
                                const SizedBox(height: 10),
                                _ClashNotice(booking: b, onTap: () => _open(b)),
                              ],
                            ],
                          ),
                        ),
                        VerticalDivider(width: 1, color: Theme.of(context).dividerTheme.color),
                        Expanded(
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 780),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _DayHead(day: _day, count: onDay.length, canEdit: c.canEdit, onNew: _new),
                                  if (onDay.isNotEmpty)
                                    ConstrainedBox(
                                      constraints: BoxConstraints(maxHeight: box.maxHeight * 0.36),
                                      child: ListView(
                                        shrinkWrap: true,
                                        padding: const EdgeInsets.symmetric(horizontal: 16),
                                        children: [
                                          for (final (i, b) in onDay.indexed)
                                            CardRow(
                                              index: i,
                                              count: onDay.length,
                                              divider: Divider(height: 1, indent: 70, color: context.cash.hairline),
                                              child: BookingTile(booking: b, selected: b.id == selected, onTap: () => _open(b)),
                                            ),
                                        ],
                                      ),
                                    ),
                                  const SizedBox(height: 8),
                                  Divider(height: 1, color: Theme.of(context).dividerTheme.color),
                                  Expanded(
                                    child: selected == null
                                        ? EmptyState(
                                            icon: Icons.event_outlined,
                                            title: bookingsWords.homeDayFree,
                                            message: bookingsWords.homeDayFreeText(Fmt.dayShort(_day)),
                                          )
                                        : BesideList(
                                            id: selected,
                                            picked: _selected == selected,
                                            child: BookingPane(
                                              key: ValueKey(selected),
                                              bookingId: selected,
                                              onGone: () => setState(() => _selected = null),
                                            ),
                                          ),
                                  ),
                                ],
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
                canEdit: c.canEdit,
                collect: (
                  spot: 'receive',
                  label: bookingsWords.receive,
                  tip: bookingsWords.homeReceiveHint,
                  icon: collectIcon,
                  color: bookingColors(context).collect,
                  onTap: _receive,
                ),
                add: (
                  spot: 'book',
                  label: bookingsWords.bookingNew,
                  tip: bookingsWords.homeBookHint,
                  icon: newBookingIcon,
                  color: bookingColors(context).add,
                  onTap: _new,
                ),
                labels: (texts.thisMonth, bookingsWords.received, bookingsWords.toCollect, bookingsWords.depositsHeld),
                expected: book.valueThisMonth,
                collected: book.receivedThisMonth,
                outstanding: book.toCollect,
                arrears: book.depositsHeld,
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

class _DayHead extends StatelessWidget {
  final DateTime day;
  final int count;
  final bool canEdit;
  final VoidCallback onNew;

  const _DayHead({required this.day, required this.count, required this.canEdit, required this.onNew});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(Fmt.day(day), style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                Text(
                  count == 0 ? bookingsWords.homeDayNone : bookingsWords.bookingsCount(count),
                  style: t.bodySmall?.copyWith(color: context.cash.muted),
                ),
              ],
            ),
          ),
          if (canEdit && !day.isBefore(dayOf(DateTime.now())))
            TextButton.icon(onPressed: onNew, icon: const Icon(Icons.add_rounded), label: Text(bookingsWords.bookThisDay)),
        ],
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  final BookingBook book;

  const _TodayCard({required this.book});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final going = book.goingOut.length, back = book.comingBack.length;
    final late = book.comingBack.where((b) => b.late).length;
    final due = book.dueNow.fold(0.0, (s, b) => s + b.balance);

    Widget figure(String value, String label, Color? color) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: moneyStyle(t.titleLarge, weight: FontWeight.w800, color: color)),
          Text(label, style: t.labelSmall?.copyWith(color: c.muted)),
        ],
      ),
    );

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(bookingsWords.homeToday(Fmt.dayShort(book.today)), style: t.labelLarge?.copyWith(color: c.muted)),
            const SizedBox(height: 10),
            Row(
              children: [
                figure('$going', bookingsWords.homeGoes, null),
                figure('$back', late > 0 ? bookingsWords.homeBackLate(late) : bookingsWords.homeBack, late > 0 ? c.outText : null),
                figure(veiled(context, Fmt.compact(due)), bookingsWords.toCollectInside, due >= 0.005 ? c.outText : null),
              ],
            ),
            if (book.depositsHeld >= 0.005) ...[
              const SizedBox(height: 10),
              Text(bookingsWords.homeDepositsHeld(veiled(context, Fmt.money(book.depositsHeld))), style: t.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}

class _ClashNotice extends StatelessWidget {
  final BookingState booking;
  final VoidCallback onTap;

  const _ClashNotice({required this.booking, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(AppTheme.radius),
    child: BookingNotice(
      bookingsWords.homeClash(booking.overBy, booking.overWhat, booking.name, booking.when),
      color: context.cash.outText,
    ),
  );
}

/// On a phone: today, then what is out and what is coming.
class _Today extends StatelessWidget {
  final BookingBook book;
  final ValueChanged<BookingState> onOpen;
  final bool canEdit;
  final VoidCallback onNew;

  const _Today({required this.book, required this.onOpen, required this.canEdit, required this.onNew});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final side = context.isPhone ? 12.0 : 16.0;
    final shown = <String>{};
    List<BookingState> fresh(Iterable<BookingState> list) => [for (final b in list) if (shown.add(b.id)) b];
    final today = book.today;
    final going = fresh(book.goingOut);
    final back = fresh(book.comingBack);
    final collect = fresh(book.dueNow);
    final out = fresh(book.bookings.where((b) => b.status == BookingStatus.out));
    final coming = fresh(book.upcoming);

    String goingText(BookingState b) {
      if (dayOf(b.starts) != today) return bookingsWords.homeGoesWas(dayMonth(b.starts));
      return b.timed ? bookingsWords.homeGoesTodayAt(Fmt.time(b.starts)) : bookingsWords.homeGoesToday;
    }

    String backText(BookingState b) {
      if (b.late) return bookingsWords.homeBackWas(dayMonth(b.ends));
      return b.timed ? bookingsWords.homeBackTodayAt(Fmt.time(b.ends)) : bookingsWords.homeBackToday;
    }

    String outText(BookingState b) =>
        b.timed ? bookingsWords.homeDueBackAt(dayMonth(b.ends), Fmt.time(b.ends)) : bookingsWords.homeDueBack(dayMonth(b.ends));

    Widget group(String title, List<BookingState> list, {String Function(BookingState)? under}) {
      if (list.isEmpty) return const SizedBox.shrink();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
            child: Text('$title  ${list.length}', style: t.titleSmall?.copyWith(color: c.muted)),
          ),
          for (final (i, b) in list.indexed)
            CardRow(
              index: i,
              count: list.length,
              divider: Divider(height: 1, indent: 70, color: c.hairline),
              child: BookingTile(booking: b, under: under?.call(b), onTap: () => onOpen(b)),
            ),
        ],
      );
    }

    final nothing = going.isEmpty && back.isEmpty && collect.isEmpty && out.isEmpty && coming.isEmpty;
    return ListView(
      padding: EdgeInsets.fromLTRB(side, 14, side, 16).clearOfSystemBars(context),
      children: [
        _TodayCard(book: book),
        for (final b in book.overbooked.take(3)) ...[
          const SizedBox(height: 10),
          _ClashNotice(booking: b, onTap: () => onOpen(b)),
        ],
        group(bookingsWords.homeGoingOut, going, under: goingText),
        group(bookingsWords.homeComingBack, back, under: backText),
        group(bookingsWords.toCollect, collect),
        group(bookingsWords.homeOutNow, out, under: outText),
        group(bookingsWords.homeComingUp, coming),
        if (nothing)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Column(
              children: [
                Text(bookingsWords.homeNothingAhead, style: t.bodyMedium?.copyWith(color: c.muted), textAlign: TextAlign.center),
                if (canEdit) ...[
                  const SizedBox(height: 12),
                  FilledButton.icon(onPressed: onNew, icon: const Icon(newBookingIcon), label: Text(bookingsWords.bookingNew)),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// On a phone: the month, and the bookings of the chosen day under it.
class _CalendarPage extends StatefulWidget {
  const _CalendarPage();

  @override
  State<_CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<_CalendarPage> {
  DateTime _day = dayOf(DateTime.now());
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  Future<void> _new() async {
    final saved = await openBookingForm(context, day: _day.isBefore(dayOf(DateTime.now())) ? null : _day);
    if (saved != null && mounted) setState(() => _day = dayOf(saved.startsAt));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<BookingController>();
    final book = c.book;
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final onDay = book.onDay(_day);
    return Scaffold(
      appBar: AppBar(title: Text(bookingsWords.calendar)),
      floatingActionButton: c.canEdit && !_day.isBefore(book.today)
          ? FloatingActionButton.extended(
              onPressed: _new,
              backgroundColor: bookingColors(context).add,
              foregroundColor: Colors.white,
              icon: const Icon(newBookingIcon),
              label: Text(bookingsWords.bookThisDay),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 96).clearOfSystemBars(context),
        children: [
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
              child: BookingCalendar(
                month: _month,
                selected: _day,
                today: book.today,
                marks: book.marks(_month),
                clashes: clashDays(book, _month),
                onDay: (d) => setState(() => _day = d),
                onMonth: (m) => setState(() => _month = m),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
            child: Text(Fmt.day(_day), style: t.titleSmall?.copyWith(color: cash.muted)),
          ),
          if (onDay.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(bookingsWords.homeDayEmpty, style: t.bodyMedium?.copyWith(color: cash.muted), textAlign: TextAlign.center),
            )
          else
            for (final (i, b) in onDay.indexed)
              CardRow(
                index: i,
                count: onDay.length,
                divider: Divider(height: 1, indent: 70, color: cash.hairline),
                child: BookingTile(booking: b, onTap: () => openBookingPage(context, b.id)),
              ),
        ],
      ),
    );
  }
}
