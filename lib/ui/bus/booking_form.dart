import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/bus_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../services/contact_picker.dart';
import '../../state/bus_controller.dart';
import '../debt/debt_widgets.dart' show DebtButton;
import '../guide/spot.dart';
import '../people/id_card_field.dart';
import '../people/person_fields.dart';
import '../widgets/common.dart';
import 'bus_widgets.dart';

/// The form over the bus on a phone: for the chosen [seats], or for [ticketId] being changed. Returns the ticket.
Future<String?> openBookingForm(BuildContext context, {required String tripId, List<String> seats = const [], String? ticketId, bool reserve = false}) {
  final c = context.read<BusController>();
  return openAdaptive<String>(
    context,
    ChangeNotifierProvider.value(
      value: c,
      child: _BookingPage(tripId: tripId, seats: seats, ticketId: ticketId, reserve: reserve),
    ),
    width: 620,
    height: 900,
  );
}

class _BookingPage extends StatefulWidget {
  final String tripId;
  final List<String> seats;
  final String? ticketId;
  final bool reserve;

  const _BookingPage({required this.tripId, required this.seats, this.ticketId, required this.reserve});

  @override
  State<_BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<_BookingPage> {
  final _form = GlobalKey<BookingFormState>();
  bool _busy = false;

  /// For a trip of a day that is not on the screen.
  TripState? _far;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final c = context.read<BusController>();
    if (c.book.trip(widget.tripId) != null) return;
    _loading = true;
    c.repo.trip(widget.tripId).then((t) {
      if (mounted) {
        setState(() {
          _far = t;
          _loading = false;
        });
      }
    });
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    final id = await _form.currentState?.submit(reserve: widget.reserve);
    if (!mounted) return;
    setState(() => _busy = false);
    if (id != null) Navigator.pop(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final trip = context.watch<BusController>().book.trip(widget.tripId) ?? _far;
    final change = widget.ticketId != null;
    final side = context.isPhone ? 16.0 : 24.0;
    final colors = busColors(context);
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(change ? busWords.ticketChange : (widget.reserve ? busWords.reserve : busWords.ticketIssue)),
            if (trip != null) Text('${trip.title}, ${Fmt.dayShort(trip.trip.day)}, ${clock(trip.trip.leaves)}', style: t.labelSmall),
          ],
        ),
      ),
      body: trip == null
          ? Center(child: _loading ? const CircularProgressIndicator() : Text(busWords.tripGone))
          : ListView(
              padding: EdgeInsets.fromLTRB(side, 4, side, 24),
              children: [
                BookingForm(key: _form, trip: trip, seats: widget.seats, ticketId: widget.ticketId, takesMoney: !widget.reserve && !change),
              ],
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 8, side, 12 + MediaQuery.viewInsetsOf(context).bottom),
          child: Spot(
            'issue',
            child: DebtButton(
              label: change ? busWords.ticketSave : (widget.reserve ? busWords.reserve : busWords.ticketIssue),
              icon: change ? Icons.check_rounded : (widget.reserve ? reserveIcon : issueIcon),
              color: change || widget.reserve ? colors.add : colors.collect,
              onTap: _busy || trip == null ? null : _save,
            ),
          ),
        ),
      ),
    );
  }
}

/// One seat of the ticket being written.
class _Line {
  final String? id;
  final String seat;
  String from;
  String to;
  final TextEditingController fare;
  final name = TextEditingController();
  final card = TextEditingController();
  bool own;
  SeatSex? sex;

  _Line(this.seat, this.from, this.to, double fare, {this.id, this.own = false, this.sex}) : fare = TextEditingController(text: plainMoney(fare));

  void dispose() {
    for (final c in [fare, name, card]) {
      c.dispose();
    }
  }
}

class BookingForm extends StatefulWidget {
  final TripState trip;
  final List<String> seats;
  final String? ticketId;

  /// Shows "Paid now".
  final bool takesMoney;

  final ValueChanged<String>? onLetGo;

  const BookingForm({super.key, required this.trip, this.seats = const [], this.ticketId, this.takesMoney = true, this.onLetGo});

  @override
  State<BookingForm> createState() => BookingFormState();
}

class BookingFormState extends State<BookingForm> {
  final _name = TextEditingController();
  final _nameFocus = FocusNode();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _card = TextEditingController();
  final _discount = TextEditingController();
  final _note = TextEditingController();
  final _paid = TextEditingController();
  final _lines = <_Line>[];
  List<Person> _people = const [];
  Person? _person, _filled;
  PayMethod _method = PayMethod.cash;
  bool _more = false;
  bool _paidTyped = false;
  String? _nameError, _paidError;

  BusController get _c => context.read<BusController>();

  TicketState? get _old => widget.ticketId == null ? null : widget.trip.ticket(widget.ticketId!);

  @override
  void initState() {
    super.initState();
    if (_old case final t?) {
      final k = t.ticket;
      _name.text = k.name;
      _phone.text = k.phone;
      _email.text = k.email;
      _card.text = k.card;
      _note.text = k.note;
      if (t.discount >= 0.005) _discount.text = plainMoney(t.discount);
      _more = k.email.isNotEmpty || k.note.isNotEmpty;
      for (final s in t.seats) {
        _lines.add(
          _Line(s.seat.seat, s.seat.from, s.seat.to, s.seat.fare, id: s.id, own: s.seat.name.isNotEmpty || s.seat.card.isNotEmpty, sex: s.seat.sex)
            ..name.text = s.seat.name
            ..card.text = s.seat.card,
        );
      }
    } else {
      _match();
    }
    _c.people().then((p) {
      if (mounted) setState(() => _people = p);
    });
  }

  @override
  void didUpdateWidget(BookingForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.ticketId == null) _match();
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _card, _discount, _note, _paid]) {
      c.dispose();
    }
    for (final l in _lines) {
      l.dispose();
    }
    _nameFocus.dispose();
    super.dispose();
  }

  /// A line for each seat that is chosen on the bus.
  void _match() {
    _lines.removeWhere((l) {
      final gone = !widget.seats.contains(l.seat);
      if (gone) WidgetsBinding.instance.addPostFrameCallback((_) => l.dispose());
      return gone;
    });
    final road = widget.trip.trip.road;
    for (final s in widget.seats) {
      if (!_lines.any((l) => l.seat == s)) _lines.add(_Line(s, road.from, road.to, road.fare));
    }
    _fillPaid();
  }

  TicketSums get _sums => TicketSums.of([for (final l in _lines) typedMoney(l.fare)], discount: typedMoney(_discount));

  void _fillPaid() {
    if (_paidTyped) return;
    final due = _sums.chargedAmount;
    _paid.text = due < 0.005 ? '' : plainMoney(due);
  }

  void _pick(Person p) => setState(() {
    // What the one picked before filled in goes, also when this one has none.
    if (p.phone.isNotEmpty || _phone.text == _filled?.phone) _phone.text = p.phone;
    if (p.email.isNotEmpty || _email.text == _filled?.email) _email.text = p.email;
    if (p.email.isNotEmpty) _more = true;
    _person = _filled = p;
    _nameError = null;
  });

  Future<void> _contacts() async {
    final picked = await ContactPicker.pick();
    if (picked == null || !mounted) return;
    setState(() {
      _person = null;
      if (picked.name.isNotEmpty) _name.text = picked.name;
      if (picked.phone.isNotEmpty) _phone.text = picked.phone;
      _nameError = null;
    });
  }

  static String _digits(String s) => s.replaceAll(RegExp(r'\D'), '');

  /// Someone who came before: picked from the list, or the same name with the same phone.
  String? _knownId(String name) {
    if (_person case final p? when p.name == name) return p.id;
    if (_old case final t? when t.ticket.name == name) return t.ticket.personId;
    final phone = _digits(_phone.text);
    return _people.where((p) => p.name.toLowerCase() == name.toLowerCase() && _digits(p.phone) == phone).firstOrNull?.id;
  }

  /// Saves the ticket and returns its id, or null with the reason on the screen.
  Future<String?> submit({required bool reserve}) async {
    var name = _name.text.trim();
    if (_person == null && RegExp(r'^\+?[\d\s-]{5,}$').hasMatch(name)) {
      // A number typed in "Name or phone" that found nobody is a phone, not a name.
      if (_phone.text.trim().isEmpty) _phone.text = name;
      _name.clear();
      name = '';
    }
    final paid = widget.takesMoney && !(reserve && !_paidTyped) ? typedMoney(_paid) : 0.0;
    final due = _sums.chargedAmount;
    setState(() {
      _nameError = name.isEmpty ? busWords.passengerMissing : null;
      _paidError = paid > due + 0.004 ? busWords.bookTooMuch(Fmt.money(due)) : null;
    });
    if (_nameError != null) _nameFocus.requestFocus();
    if (_nameError != null || _paidError != null) return null;
    String? id;
    await busTry(context, () async {
      id = await _c.saveTicket(
        tripId: widget.trip.id,
        id: widget.ticketId,
        who: (personId: _knownId(name), name: name, phone: _phone.text.trim(), email: _email.text.trim(), card: _card.text.trim()),
        seats: [
          for (final l in _lines)
            (
              id: l.id,
              seat: l.seat,
              from: l.from,
              to: l.to,
              fare: typedMoney(l.fare),
              name: l.own ? l.name.text.trim() : '',
              card: l.own ? l.card.text.trim() : '',
              sex: l.sex,
            ),
        ],
        discount: typedMoney(_discount),
        note: _note.text,
        reserve: reserve,
        paidNow: paid,
        method: _method,
      );
    });
    return id;
  }

  void _setPlace(_Line l, {String? from, String? to}) => setState(() {
    final road = widget.trip.trip.road;
    l.from = from ?? l.from;
    l.to = to ?? l.to;
    if (!road.has(l.from, l.to)) l.to = road.to;
    if (road.fareOf(l.from, l.to) case final f?) l.fare.text = plainMoney(f);
    _fillPaid();
  });

  void _sameForAll() => setState(() {
    final first = _lines.first;
    for (final l in _lines.skip(1)) {
      l
        ..from = first.from
        ..to = first.to
        ..fare.text = first.fare.text;
    }
    _fillPaid();
  });

  Widget _place(String label, String value, List<String> options, ValueChanged<String> onPick) => DropdownButtonFormField<String>(
    key: ValueKey('$label $value ${options.length}'),
    initialValue: options.contains(value) ? value : null,
    isExpanded: true,
    decoration: InputDecoration(labelText: label, isDense: true),
    items: [for (final o in options) DropdownMenuItem(value: o, child: Text(o, overflow: TextOverflow.ellipsis))],
    onChanged: (v) => v == null ? null : onPick(v),
  );

  Widget _seat(_Line l) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final road = widget.trip.trip.road;
    final places = road.places;
    final at = places.indexOf(l.from);
    final beside = l.sex == SeatSex.man ? widget.trip.womenBeside(l.seat, ticketId: widget.ticketId) : const <SeatOf>[];
    final seat = widget.trip.plan.seat(l.seat);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                SeatBadge(l.seat, _old?.booked ?? false ? SeatLook.booked : SeatLook.reserved),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(busWords.seatNamed(l.seat), style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      Text(
                        road.stops.isEmpty ? road.title : (seat == null ? '' : widget.trip.plan.placeOf(seat)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodySmall?.copyWith(color: c.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 128,
                  child: BusMoney(l.fare, busWords.fare, dense: true, onChanged: (_) => setState(_fillPaid)),
                ),
                if (widget.onLetGo != null)
                  IconButton(tooltip: busWords.bookLetGo(l.seat), onPressed: () => widget.onLetGo!(l.seat), icon: const Icon(Icons.close_rounded, size: 20)),
              ],
            ),
            if (road.stops.isNotEmpty) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: _place(busWords.placeFrom, l.from, places.sublist(0, places.length - 1), (v) => _setPlace(l, from: v))),
                  const SizedBox(width: 8),
                  Expanded(child: _place(busWords.placeTo, l.to, places.sublist(at < 0 ? 1 : at + 1), (v) => _setPlace(l, to: v))),
                ],
              ),
            ],
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final s in SeatSex.values)
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    label: Text(s.label),
                    selected: l.sex == s,
                    showCheckmark: false,
                    onSelected: (on) => setState(() => l.sex = on ? s : null),
                  ),
                if (_lines.length > 1)
                  TextButton.icon(
                    onPressed: () => setState(() => l.own = !l.own),
                    icon: Icon(l.own ? Icons.remove_rounded : Icons.person_add_alt_rounded, size: 18),
                    label: Text(l.own ? busWords.bookSameName : busWords.bookOwnName),
                  ),
              ],
            ),
            if (beside.isNotEmpty) ...[
              const SizedBox(height: 6),
              BusNotice(
                busWords.bookBeside(beside.map((s) => s.seat.seat).reduce(texts.listAnd), beside.map((s) => s.name).join(texts.comma)),
                color: warnColor(context),
              ),
            ],
            if (l.own && _lines.length > 1) ...[
              const SizedBox(height: 8),
              TextField(
                controller: l.name,
                maxLength: 100,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: busWords.bookPassengerIn(l.seat), counterText: '', isDense: true),
              ),
              const SizedBox(height: 8),
              IdCardField(controller: l.card, dense: true),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final sums = _sums;
    final n = _lines.length;
    final paid = widget.takesMoney ? typedMoney(_paid) : 0.0;
    final left = sums.chargedAmount - paid;
    final old = _old;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BusSection(busWords.passenger),
        Spot(
          'passenger',
          child: PersonNameField(
            controller: _name,
            focusNode: _nameFocus,
            people: _people,
            autofocus: old == null && !context.isPhone,
            byPhone: true,
            error: _nameError,
            onPicked: _pick,
            onChanged: (_) => setState(() {
              if (_person != null && _person!.name != _name.text.trim()) _person = null;
              _nameError = null;
            }),
            onContacts: _contacts,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          maxLength: 30,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: busWords.mobileOptional, counterText: '', prefixIcon: const Icon(Icons.phone_outlined)),
        ),
        const SizedBox(height: 12),
        IdCardField(controller: _card, helper: busWords.bookCardHelp),
        if (_more) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            maxLength: 200,
            decoration: InputDecoration(labelText: texts.emailOptional, counterText: '', prefixIcon: const Icon(Icons.mail_outline_rounded)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            maxLength: 200,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: busWords.bookNoteOptional, counterText: '', prefixIcon: const Icon(Icons.notes_rounded)),
          ),
        ] else
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => _more = true),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(busWords.bookEmailNote),
            ),
          ),
        BusSection(
          busWords.seatsCount(n),
          action: n > 1 ? TextButton(onPressed: _sameForAll, child: Text(busWords.bookAllLike(_lines.first.seat))) : null,
        ),
        for (final l in _lines) KeyedSubtree(key: ValueKey(l.seat), child: _seat(l)),
        const SizedBox(height: 4),
        BusMoney(_discount, busWords.bookDiscount, onChanged: (_) => setState(_fillPaid)),
        const SizedBox(height: 10),
        if (sums.discount > 0) ...[
          BusSum(n == 1 ? busWords.fare : busWords.fares, Fmt.money(sums.totalAmount)),
          BusSum(busWords.discount, '-${Fmt.money(sums.discountAmount)}'),
        ],
        BusSum(texts.total, Fmt.money(sums.chargedAmount), strong: true),
        if (old != null && old.paid >= 0.005) ...[
          BusSum(busWords.paid, Fmt.money(old.paid), color: c.inText),
          if ((sums.chargedAmount - old.paid).abs() >= 0.005)
            BusSum(
              sums.chargedAmount > old.paid ? busWords.balance : busWords.toGiveBack,
              Fmt.money((sums.chargedAmount - old.paid).abs()),
              color: c.outText,
            ),
        ],
        if (widget.takesMoney) ...[
          BusSection(busWords.paidNow),
          BusMoney(
            _paid,
            busWords.paidNow,
            error: _paidError,
            helper: left >= 0.005 && _paidError == null ? busWords.staysToPay(Fmt.money(left)) : null,
            onChanged: (_) => setState(() {
              _paidTyped = true;
              _paidError = null;
            }),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ActionChip(
                label: Text(busWords.bookPayAll),
                onPressed: () => setState(() {
                  _paidTyped = false;
                  _paidError = null;
                  _fillPaid();
                }),
              ),
              ActionChip(
                label: Text(busWords.bookPayLater),
                onPressed: () => setState(() {
                  _paidTyped = true;
                  _paidError = null;
                  _paid.clear();
                }),
              ),
            ],
          ),
          if (paid >= 0.005) ...[
            const SizedBox(height: 12),
            Text(busWords.bookPaidBy, style: t.labelLarge),
            const SizedBox(height: 8),
            PayMethodChips(method: _method, onMethod: (m) => setState(() => _method = m)),
          ],
        ],
      ],
    );
  }
}
