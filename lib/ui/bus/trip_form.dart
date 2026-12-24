import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../state/bus_controller.dart';
import '../widgets/common.dart';
import 'bus_widgets.dart';

/// A trip added by hand for the day on the screen, or [trip] changed for itself alone. Returns its id.
Future<String?> openTripForm(BuildContext context, {TripState? trip}) {
  final c = context.read<BusController>();
  return openAdaptive<String>(
    context,
    ChangeNotifierProvider.value(value: c, child: _TripForm(trip: trip)),
    width: 620,
    height: 900,
  );
}

class _TripForm extends StatefulWidget {
  final TripState? trip;

  const _TripForm({this.trip});

  @override
  State<_TripForm> createState() => _TripFormState();
}

class _TripFormState extends State<_TripForm> {
  late final _c = context.read<BusController>();
  late DateTime _day;
  late int _leaves;
  String? _routeId;
  String? _busId;
  late BusRoad _road;
  final _fare = TextEditingController();
  final _parts = <(String, String), TextEditingController>{};
  final _driver = TextEditingController();
  final _driverPhone = TextEditingController();
  final _conductor = TextEditingController();
  final _conductorPhone = TextEditingController();
  bool _busy = false;

  TripState? get _old => widget.trip;

  @override
  void initState() {
    super.initState();
    final setup = _c.setup;
    if (_old case final t?) {
      _day = t.trip.day;
      _leaves = t.trip.leaves;
      _routeId = t.trip.routeId;
      _busId = t.trip.vehicleId;
      _fill(t.trip.road);
      _driver.text = t.trip.crew.driver;
      _driverPhone.text = t.trip.crew.driverPhone;
      _conductor.text = t.trip.crew.conductor;
      _conductorPhone.text = t.trip.crew.conductorPhone;
    } else {
      final now = TimeOfDay.fromDateTime(_c.now);
      _day = _c.toCome ? _c.day : _c.today;
      _leaves = _day == _c.today ? (now.hour + 1).clamp(0, 23) * 60 : 8 * 60;
      final route = setup.routes.first;
      _routeId = route.id;
      _busId = setup.vehicles.first.id;
      _fill(route.road);
    }
  }

  void _fill(BusRoad road) {
    _road = road;
    _fare.text = plainMoney(road.fare);
    for (final p in _parts.values) {
      p.dispose();
    }
    _parts
      ..clear()
      ..addAll({for (final p in road.parts) (p.from, p.to): TextEditingController(text: plainMoney(p.fare))});
  }

  @override
  void dispose() {
    for (final c in [_fare, _driver, _driverPhone, _conductor, _conductorPhone, ..._parts.values]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDay() async {
    final d = await showDatePicker(context: context, initialDate: _day, firstDate: _c.today, lastDate: dayAfter(_c.today, 400));
    if (d != null && mounted) setState(() => _day = dayOf(d));
  }

  Future<void> _pickTime() async {
    final t = await pickClock(context, _leaves);
    if (t != null && mounted) setState(() => _leaves = t);
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    final road = _road.copyWith(
      fare: typedMoney(_fare),
      parts: [for (final MapEntry(:key, :value) in _parts.entries) (from: key.$1, to: key.$2, fare: typedMoney(value))],
    );
    final crew = (
      driver: _driver.text.trim(),
      driverPhone: _driverPhone.text.trim(),
      conductor: _conductor.text.trim(),
      conductorPhone: _conductorPhone.text.trim(),
    );
    String? id = _old?.id;
    final done = await busTry(context, () async {
      final bus = _c.setup.vehicle(_busId);
      if (_old case final t?) {
        // The bus is only written again when another one takes the trip.
        await _c.changeTrip(t.id, leaves: _leaves, road: road, bus: _busId == t.trip.vehicleId ? null : bus, crew: crew);
      } else {
        id = (await _c.addTrip(day: _day, leaves: _leaves, road: road, bus: bus!, routeId: _routeId, crew: crew)).id;
      }
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (done) Navigator.pop(context, id);
  }

  Widget _box(String label, String value, IconData icon, VoidCallback? onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(AppTheme.radius),
    child: InputDecorator(
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon), isDense: true, enabled: onTap != null),
      child: Text(value, maxLines: 1, overflow: TextOverflow.ellipsis),
    ),
  );

  Widget _person(TextEditingController name, String label, TextEditingController phone) => Row(
    children: [
      Expanded(
        flex: 3,
        child: TextField(
          controller: name,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: label, isDense: true),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        flex: 2,
        child: TextField(
          controller: phone,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'Phone', isDense: true),
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final setup = context.watch<BusController>().setup;
    final side = context.isPhone ? 16.0 : 24.0;
    final old = _old;
    final arrives = _road.takes == 0 ? null : clock((_leaves + _road.takes) % (24 * 60));

    return Scaffold(
      appBar: AppBar(title: Text(old == null ? 'Add a trip' : 'Change the trip')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 4, side, 24),
        children: [
          const BusSection('Route'),
          if (old != null)
            Text(old.title, style: t.titleMedium)
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in setup.routes)
                  ChoiceChip(
                    label: Text(r.title),
                    selected: r.id == _routeId,
                    showCheckmark: false,
                    onSelected: (_) => setState(() {
                      _routeId = r.id;
                      _fill(r.road);
                    }),
                  ),
              ],
            ),
          const BusSection('Bus'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (old != null && setup.vehicle(old.trip.vehicleId) == null)
                ChoiceChip(
                  label: Text(old.trip.bus.title),
                  selected: _busId == old.trip.vehicleId,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _busId = old.trip.vehicleId),
                ),
              for (final v in setup.vehicles)
                ChoiceChip(
                  label: Text('${v.look.title}, ${v.look.seats.count} seats'),
                  selected: v.id == _busId,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _busId = v.id),
                ),
            ],
          ),
          if (old != null && _busId != old.trip.vehicleId) ...[
            const SizedBox(height: 10),
            const BusNotice('Passengers keep the seats that this bus has too. The others are listed on the trip, to be placed by hand.'),
          ],
          const BusSection('When'),
          Row(
            children: [
              if (old == null) ...[
                Expanded(child: _box('Day', busDayTitle(_day, _c.today), Icons.event_outlined, _pickDay)),
                const SizedBox(width: 8),
              ],
              Expanded(child: _box('Leaves at', clock(_leaves), Icons.schedule_rounded, _pickTime)),
            ],
          ),
          if (arrives != null)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 4),
              child: Text('Takes ${takesText(_road.takes)}, arrives about $arrives.', style: t.bodySmall?.copyWith(color: c.muted)),
            ),
          BusSection('Fares of this trip', under: old == null ? null : 'A new fare never changes a seat already booked.'),
          BusMoney(_fare, _road.title),
          for (final MapEntry(:key, :value) in _parts.entries) ...[
            const SizedBox(height: 10),
            BusMoney(value, '${key.$1} to ${key.$2}', dense: true),
          ],
          const BusSection('Driver and conductor', under: 'Optional. They print on the passenger list.'),
          _person(_driver, 'Driver', _driverPhone),
          const SizedBox(height: 10),
          _person(_conductor, 'Conductor', _conductorPhone),
        ],
      ),
      bottomNavigationBar: busSaveBar(
        context,
        label: old == null ? 'Add the trip' : 'Save the trip',
        onTap: _busy || _busId == null ? null : _save,
      ),
    );
  }
}

/// A time of the day as minutes after midnight.
Future<int?> pickClock(BuildContext context, int minutes) async {
  final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: minutes ~/ 60 % 24, minute: minutes % 60));
  return t == null ? null : t.hour * 60 + t.minute;
}
