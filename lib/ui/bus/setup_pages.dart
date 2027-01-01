import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/bus_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/bus_controller.dart';
import '../guide/spot.dart';
import '../widgets/common.dart';
import 'bus_form.dart';
import 'bus_widgets.dart';
import 'trip_form.dart';


String weekdaysText(int days) => days == 127
    ? busWords.everyDay
    : [for (var i = 0; i < 7; i++) if (days & (1 << i) != 0) Fmt.weekdayShort(i + 1)].join(texts.comma);

/// The company, the first bus and the first route on one page: enough to sell a seat.
Future<void> openBusSetup(BuildContext context) => _open(context, const _SetupPage(), width: 640, height: 900);

Future<void> openCompanyForm(BuildContext context) => _open(context, const _CompanyForm(), width: 560, height: 720);

Future<void> openRoutesPage(BuildContext context) => _open(context, const _RoutesPage(), width: 620, height: 760);

Future<void> openTimetablePage(BuildContext context) => _open(context, const _TimetablePage(), width: 620, height: 760);

Future<void> _open(BuildContext context, Widget page, {required double width, required double height}) {
  final c = context.read<BusController>();
  return openAdaptive<void>(context, ChangeNotifierProvider.value(value: c, child: page), width: width, height: height);
}

Widget _field(
  TextEditingController c,
  String label, {
  String? error,
  String? helper,
  String? hint,
  IconData? icon,
  int max = 60,
  int lines = 1,
  TextInputType? keys,
  TextCapitalization caps = TextCapitalization.words,
  bool dense = false,
  ValueChanged<String>? onChanged,
}) => TextField(
  controller: c,
  maxLength: max,
  maxLines: lines,
  minLines: 1,
  keyboardType: keys,
  textCapitalization: caps,
  onChanged: onChanged,
  decoration: InputDecoration(
    labelText: label,
    counterText: '',
    errorText: error,
    helperText: helper,
    helperMaxLines: 3,
    hintText: hint,
    isDense: dense,
    prefixIcon: icon == null ? null : Icon(icon),
  ),
);

class _WeekdayChips extends StatelessWidget {
  final int days;
  final ValueChanged<int> onDays;

  const _WeekdayChips({required this.days, required this.onDays});

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [
      for (var i = 0; i < 7; i++)
        FilterChip(
          label: Text(Fmt.weekdayShort(i + 1)),
          selected: days & (1 << i) != 0,
          showCheckmark: false,
          onSelected: (_) => onDays(days ^ (1 << i)),
        ),
    ],
  );
}

class _SetupPage extends StatefulWidget {
  const _SetupPage();

  @override
  State<_SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends State<_SetupPage> {
  late final _c = context.read<BusController>();
  late final _company = TextEditingController(text: _c.setup.settings.name);
  late final _phone = TextEditingController(text: _c.setup.settings.phone);
  final _bus = TextEditingController();
  final _count = TextEditingController(text: '45');
  final _from = TextEditingController();
  final _to = TextEditingController();
  final _fare = TextEditingController();
  SeatPlan _plan = SeatPlan.make(45);
  int? _leaves;
  int _days = 127;
  String? _busError, _countError, _fromError, _toError;
  bool _busy = false;

  bool get _needsBus => _c.setup.vehicles.isEmpty;
  bool get _needsRoute => _c.setup.routes.isEmpty;

  @override
  void initState() {
    super.initState();
    for (final c in [_from, _to]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [_company, _phone, _bus, _count, _from, _to, _fare]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() {
      _busError = _needsBus && _bus.text.trim().isEmpty ? busWords.busNameMissing : null;
      _countError = _needsBus && _plan.count == 0 ? busWords.planCountMissing : null;
      _fromError = _needsRoute && _from.text.trim().isEmpty ? busWords.fromMissing : null;
      _toError = _needsRoute && _to.text.trim().isEmpty ? busWords.toMissing : null;
    });
    if ([_busError, _countError, _fromError, _toError].any((e) => e != null)) {
      return toast(context, busWords.setupIncomplete);
    }
    setState(() => _busy = true);
    final done = await busTry(context, () async {
      final s = _c.setup.settings;
      await _c.saveSettings(
        BusSettings(
          accountId: _c.accountId,
          name: _company.text,
          address: s.address,
          phone: _phone.text,
          footer: s.footer,
          holdMinutes: s.holdMinutes,
        ),
      );
      final bus = _needsBus ? await _c.saveVehicle(look: BusLook(name: _bus.text.trim(), seats: _plan)) : _c.setup.vehicles.first;
      final route = _needsRoute
          ? await _c.saveRoute(road: BusRoad(from: _from.text.trim(), to: _to.text.trim(), fare: typedMoney(_fare)))
          : _c.setup.routes.first;
      if (_leaves case final at? when _days != 0) await _c.saveTiming(routeId: route.id, vehicleId: bus.id, leaves: at, weekdays: _days);
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (done) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final side = context.isPhone ? 16.0 : 24.0;
    return Scaffold(
      appBar: AppBar(title: Text(busWords.setupTitle)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 0, side, 24),
        children: [
          BusSection(busWords.company, under: busWords.companyText),
          _field(_company, busWords.companyOptional, icon: Icons.storefront_outlined),
          const SizedBox(height: 12),
          _field(_phone, texts.phoneOptional, icon: Icons.phone_outlined, keys: TextInputType.phone, max: 40),
          if (_needsRoute) ...[
            BusSection(busWords.setupRoute),
            Spot(
              'route',
              ready: _from.text.trim().isNotEmpty && _to.text.trim().isNotEmpty,
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _field(_from, busWords.placeFrom, error: _fromError)),
                      const SizedBox(width: 10),
                      Expanded(child: _field(_to, busWords.placeTo, error: _toError)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  BusMoney(_fare, busWords.setupFare, helper: busWords.setupFareHelp),
                ],
              ),
            ),
          ],
          BusSection(busWords.setupLeaves, under: busWords.setupLeavesText),
          Row(
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: () async {
                  final t = await pickClock(context, _leaves ?? 8 * 60);
                  if (t != null && mounted) setState(() => _leaves = t);
                },
                icon: const Icon(Icons.schedule_rounded),
                label: Text(_leaves == null ? busWords.setupTime : clock(_leaves!)),
              ),
              if (_leaves != null)
                IconButton(tooltip: busWords.setupNoTime, onPressed: () => setState(() => _leaves = null), icon: const Icon(Icons.close_rounded)),
            ],
          ),
          if (_leaves != null) ...[const SizedBox(height: 12), _WeekdayChips(days: _days, onDays: (d) => setState(() => _days = d))],
          if (_needsBus) ...[
            BusSection(busWords.setupBus),
            Spot('bus', child: _field(_bus, busWords.busName, error: _busError, icon: Icons.directions_bus_outlined)),
            const SizedBox(height: 12),
            SeatChooser(
              short: true,
              plan: _plan,
              count: _count,
              error: _countError,
              onPlan: (p) => setState(() {
                _plan = p;
                _countError = null;
              }),
            ),
          ],
        ],
      ),
      bottomNavigationBar: busSaveBar(context, label: busWords.setupSave, onTap: _busy ? null : _save),
    );
  }
}

class _CompanyForm extends StatefulWidget {
  const _CompanyForm();

  @override
  State<_CompanyForm> createState() => _CompanyFormState();
}

class _CompanyFormState extends State<_CompanyForm> {
  late final _c = context.read<BusController>();
  late final _was = _c.setup.settings;
  late final _name = TextEditingController(text: _was.name);
  late final _address = TextEditingController(text: _was.address);
  late final _phone = TextEditingController(text: _was.phone);
  late final _footer = TextEditingController(text: _was.footer);
  late final _hold = TextEditingController(text: '${_was.holdMinutes}');
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_name, _address, _phone, _footer, _hold]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    final done = await busTry(
      context,
      () => _c.saveSettings(
        BusSettings(
          accountId: _c.accountId,
          name: _name.text,
          address: _address.text,
          phone: _phone.text,
          footer: _footer.text,
          holdMinutes: int.tryParse(_hold.text) ?? _was.holdMinutes,
        ),
      ),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (done) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final side = context.isPhone ? 16.0 : 24.0;
    final edit = _c.canEdit;
    return Scaffold(
      appBar: AppBar(title: Text(busWords.companyAndTicket)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 0, side, 24),
        children: [
          BusSection(busWords.ticketTop),
          _field(_name, busWords.companyName, helper: busWords.companyNameHelp, icon: Icons.storefront_outlined),
          const SizedBox(height: 12),
          _field(_address, busWords.companyAddress, icon: Icons.place_outlined, max: 200, lines: 2),
          const SizedBox(height: 12),
          _field(_phone, texts.phone, icon: Icons.phone_outlined, keys: TextInputType.phone, max: 40),
          BusSection(busWords.ticketFoot),
          _field(
            _footer,
            busWords.ticketFootLine,
            hint: busWords.ticketFootHint,
            max: 200,
            lines: 3,
            caps: TextCapitalization.sentences,
          ),
          BusSection(busWords.reservations),
          TextField(
            controller: _hold,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
            decoration: InputDecoration(
              labelText: busWords.holdUntil,
              helperText: busWords.holdUntilHelp,
              helperMaxLines: 2,
              suffixText: busWords.holdUntilAfter,
            ),
          ),
        ],
      ),
      bottomNavigationBar: edit ? busSaveBar(context, label: texts.save, onTap: _busy ? null : _save) : null,
    );
  }
}

class _RoutesPage extends StatelessWidget {
  const _RoutesPage();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<BusController>();
    return BusListPage(
      title: busWords.routesAndFares,
      empty: busWords.routesEmpty,
      add: busWords.routeAdd,
      onAdd: c.canEdit ? () => _open(context, const _RouteForm(), width: 620, height: 860) : null,
      children: [
        for (final r in c.setup.routes)
          BusListRow(
            icon: Icons.route_outlined,
            title: r.title,
            under: [
              if (r.road.takes > 0) takesText(r.road.takes),
              if (r.road.stops.isNotEmpty) busWords.routeBy(r.road.stops.join(texts.comma)),
            ].join('  ·  '),
            trailing: Fmt.money(r.road.fare),
            onTap: c.canEdit ? () => _open(context, _RouteForm(route: r), width: 620, height: 860) : null,
          ),
      ],
    );
  }
}

class _RouteForm extends StatefulWidget {
  final BusRoute? route;

  const _RouteForm({this.route});

  @override
  State<_RouteForm> createState() => _RouteFormState();
}

class _RouteFormState extends State<_RouteForm> {
  late final _c = context.read<BusController>();
  late final _road = widget.route?.road;
  late final _from = TextEditingController(text: _road?.from);
  late final _to = TextEditingController(text: _road?.to);
  late final _fare = TextEditingController(text: _road == null ? '' : plainMoney(_road.fare));
  late final _hours = TextEditingController(text: (_road?.takes ?? 0) == 0 ? '' : '${_road!.takes ~/ 60}');
  late final _minutes = TextEditingController(text: (_road?.takes ?? 0) % 60 == 0 ? '' : '${_road!.takes % 60}');
  late final _stops = [for (final s in _road?.stops ?? const <String>[]) TextEditingController(text: s)];
  late final _parts = {for (final p in _road?.parts ?? const <PartFare>[]) (p.from, p.to): TextEditingController(text: plainMoney(p.fare))};
  String? _fromError, _toError;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_from, _to, _fare, _hours, _minutes, ..._stops, ..._parts.values]) {
      c.dispose();
    }
    super.dispose();
  }

  List<String> get _places => [
    for (final c in [_from, ..._stops, _to]) if (c.text.trim().isNotEmpty) c.text.trim(),
  ];

  Future<void> _save() async {
    if (_busy) return;
    final places = _places;
    setState(() {
      _fromError = _from.text.trim().isEmpty ? busWords.fromMissing : null;
      _toError = _to.text.trim().isEmpty ? busWords.toMissing : null;
    });
    if (_fromError != null || _toError != null) return;
    if ({for (final p in places) p.toLowerCase()}.length != places.length) return toast(context, busWords.routePlaceTwice);
    setState(() => _busy = true);
    int of(TextEditingController c) => int.tryParse(c.text) ?? 0;
    final done = await busTry(
      context,
      () => _c.saveRoute(
        id: widget.route?.id,
        road: BusRoad(
          from: places.first,
          to: places.last,
          stops: places.sublist(1, places.length - 1),
          takes: of(_hours) * 60 + of(_minutes),
          fare: typedMoney(_fare),
          parts: [
            for (final (a, b) in _pairs(places))
              if (_parts[(a, b)] case final f? when f.text.trim().isNotEmpty) (from: a, to: b, fare: typedMoney(f)),
          ],
        ),
      ),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (done) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final yes = await confirm(
      context,
      title: busWords.deleteTitle(widget.route!.title),
      message: busWords.routeDeleteText,
    );
    if (yes && mounted && await busTry(context, () => _c.deleteRoute(widget.route!)) && mounted) Navigator.pop(context);
  }

  /// Every part of the way that is not the whole of it.
  static List<(String, String)> _pairs(List<String> places) => [
    for (var i = 0; i < places.length; i++)
      for (var j = i + 1; j < places.length; j++)
        if (!(i == 0 && j == places.length - 1)) (places[i], places[j]),
  ];

  Widget _number(TextEditingController c, String label) => Expanded(
    child: TextField(
      controller: c,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(2)],
      decoration: InputDecoration(labelText: label),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final side = context.isPhone ? 16.0 : 24.0;
    final pairs = _pairs(_places);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.route == null ? busWords.routeAdd : busWords.routeChange),
        actions: [if (widget.route != null) IconButton(tooltip: texts.delete, onPressed: _delete, icon: const Icon(Icons.delete_outline_rounded))],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 8, side, 24),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _field(_from, busWords.placeFrom, error: _fromError, onChanged: (_) => setState(() => _fromError = null))),
              const SizedBox(width: 10),
              Expanded(child: _field(_to, busWords.placeTo, error: _toError, onChanged: (_) => setState(() => _toError = null))),
            ],
          ),
          const SizedBox(height: 12),
          BusMoney(_fare, busWords.routeFare),
          const SizedBox(height: 12),
          Row(children: [_number(_hours, busWords.routeHours), const SizedBox(width: 10), _number(_minutes, busWords.routeMinutes)]),
          const SizedBox(height: 6),
          Text(
            busWords.routeTakesHelp,
            style: t.bodySmall?.copyWith(color: c.muted),
          ),
          BusSection(
            busWords.routeStops,
            under: _stops.isEmpty ? busWords.routeStopsText : busWords.routeStopsOrder,
            action: TextButton.icon(
              onPressed: () => setState(() => _stops.add(TextEditingController())),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(busWords.routeStopAdd),
            ),
          ),
          for (final (i, s) in _stops.indexed)
            Padding(
              key: ObjectKey(s),
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(child: _field(s, busWords.routeStop(i + 1), dense: true, onChanged: (_) => setState(() {}))),
                  IconButton(
                    tooltip: busWords.routeStopEarlier,
                    onPressed: i == 0 ? null : () => setState(() => _stops.insert(i - 1, _stops.removeAt(i))),
                    icon: const Icon(Icons.arrow_upward_rounded, size: 20),
                  ),
                  IconButton(
                    tooltip: busWords.routeStopRemove,
                    onPressed: () => setState(() {
                      final gone = _stops.removeAt(i);
                      WidgetsBinding.instance.addPostFrameCallback((_) => gone.dispose());
                    }),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
            ),
          if (pairs.isNotEmpty) ...[
            BusSection(busWords.routeParts, under: busWords.routePartsText),
            for (final (a, b) in pairs)
              Padding(
                key: ValueKey('$a|$b'),
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Expanded(flex: 3, child: Text(busWords.fromTo(a, b), style: t.bodyMedium)),
                    const SizedBox(width: 10),
                    Expanded(flex: 2, child: BusMoney(_parts.putIfAbsent((a, b), TextEditingController.new), busWords.fare, dense: true)),
                  ],
                ),
              ),
          ],
        ],
      ),
      bottomNavigationBar: busSaveBar(context, label: busWords.routeSave, onTap: _busy ? null : _save),
    );
  }
}

class _TimetablePage extends StatelessWidget {
  const _TimetablePage();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<BusController>();
    final setup = c.setup;
    return BusListPage(
      title: busWords.timetable,
      empty: busWords.timesEmpty,
      add: busWords.timeAdd,
      onAdd: c.canEdit && setup.ready ? () => _open(context, const _TimingForm(), width: 560, height: 700) : null,
      children: [
        for (final x in setup.timings)
          BusListRow(
            icon: Icons.schedule_rounded,
            title: '${clock(x.leaves)}  ${setup.route(x.routeId)?.title ?? ''}',
            under: '${weekdaysText(x.weekdays)}  ·  ${setup.vehicle(x.vehicleId)?.name ?? ''}',
            onTap: c.canEdit ? () => _open(context, _TimingForm(timing: x), width: 560, height: 700) : null,
          ),
      ],
    );
  }
}

class _TimingForm extends StatefulWidget {
  final BusTiming? timing;

  const _TimingForm({this.timing});

  @override
  State<_TimingForm> createState() => _TimingFormState();
}

class _TimingFormState extends State<_TimingForm> {
  late final _c = context.read<BusController>();
  late String _route = widget.timing?.routeId ?? _c.setup.routes.first.id;
  late String _bus = widget.timing?.vehicleId ?? _c.setup.vehicles.first.id;
  late int _leaves = widget.timing?.leaves ?? 8 * 60;
  late int _days = widget.timing?.weekdays ?? 127;
  bool _busy = false;

  Future<void> _run(Future<void> Function() work) async {
    if (_busy) return;
    setState(() => _busy = true);
    final done = await busTry(context, work);
    if (!mounted) return;
    setState(() => _busy = false);
    if (done) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final side = context.isPhone ? 16.0 : 24.0;
    Widget chips(List<(String, String)> options, String value, ValueChanged<String> onPick) => Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (id, label) in options) ChoiceChip(label: Text(label), selected: id == value, showCheckmark: false, onSelected: (_) => onPick(id)),
      ],
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.timing == null ? busWords.timeAdd : busWords.timeChange),
        actions: [
          if (widget.timing != null)
            IconButton(tooltip: texts.delete, onPressed: () => _run(() => _c.deleteTiming(widget.timing!)), icon: const Icon(Icons.delete_outline_rounded)),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 0, side, 24),
        children: [
          BusSection(busWords.route),
          chips([for (final r in _c.setup.routes) (r.id, r.title)], _route, (v) => setState(() => _route = v)),
          BusSection(busWords.bus),
          chips([for (final v in _c.setup.vehicles) (v.id, v.look.title)], _bus, (v) => setState(() => _bus = v)),
          BusSection(busWords.leavesAt),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
              onPressed: () async {
                final t = await pickClock(context, _leaves);
                if (t != null && mounted) setState(() => _leaves = t);
              },
              icon: const Icon(Icons.schedule_rounded),
              label: Text(clock(_leaves)),
            ),
          ),
          BusSection(busWords.timeDays),
          _WeekdayChips(days: _days, onDays: (d) => setState(() => _days = d)),
          const SizedBox(height: 16),
          BusNotice(busWords.timeKept),
        ],
      ),
      bottomNavigationBar: busSaveBar(
        context,
        label: busWords.timeSave,
        onTap: _busy || _days == 0
            ? null
            : () => _run(() => _c.saveTiming(id: widget.timing?.id, routeId: _route, vehicleId: _bus, leaves: _leaves, weekdays: _days)),
      ),
    );
  }
}
