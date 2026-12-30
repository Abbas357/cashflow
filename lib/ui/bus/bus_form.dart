import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../state/app_lock.dart';
import '../../state/bus_controller.dart';
import '../entry/attachments.dart';
import '../guide/spot.dart';
import '../widgets/common.dart';
import 'bus_widgets.dart';

Future<void> openBusForm(BuildContext context, {BusVehicle? bus}) {
  final c = context.read<BusController>();
  return openAdaptive<void>(
    context,
    ChangeNotifierProvider.value(value: c, child: _BusForm(bus: bus)),
    width: 640,
    height: 920,
  );
}

/// The numbers and sides of the seats, and the bus drawn from them at once.
class SeatChooser extends StatefulWidget {
  final SeatPlan plan;
  final ValueChanged<SeatPlan> onPlan;
  final TextEditingController count;
  final String? error;

  /// For the first set up: the number and how they stand, with the rest left for later.
  final bool short;

  const SeatChooser({super.key, required this.plan, required this.onPlan, required this.count, this.error, this.short = false});

  @override
  State<SeatChooser> createState() => _SeatChooserState();
}

class _SeatChooserState extends State<SeatChooser> {
  int _level = 0;

  SeatPlan get _plan => widget.plan;

  int get _typed => (int.tryParse(widget.count.text) ?? 0).clamp(0, SeatPlan.most);

  void _make({SeatStand? stand, SeatStyle? style, BusSide? driver}) => widget.onPlan(
    SeatPlan.make(
      _typed,
      stand: stand ?? _plan.stand,
      style: style ?? _plan.style,
      driver: driver ?? _plan.driver,
      door: _plan.door,
      naming: _plan.naming,
    ),
  );

  void _style(SeatStyle s) {
    if ((s == SeatStyle.sleeper) == (_plan.style == SeatStyle.sleeper)) return widget.onPlan(_plan.copyWith(style: s));
    _level = 0;
    _make(style: s);
  }

  Future<void> _seat(BusSeat seat) async {
    final got = await showModalBottomSheet<(bool, String)>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 440),
      builder: (_) => _SeatSheet(name: seat.name, taken: {for (final s in _plan.seats) if (s.name != seat.name) s.name}),
    );
    if (got == null || !mounted) return;
    widget.onPlan(got.$1 ? _plan.without(seat.name) : _plan.renamed(seat.name, got.$2));
  }

  Widget _choice<T>(String label, List<T> values, T value, String Function(T) name, ValueChanged<T> onPick) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final v in values)
              ChoiceChip(label: Text(name(v)), selected: v == value, showCheckmark: false, onSelected: (_) => v == value ? null : onPick(v)),
          ],
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final level = _level < _plan.levels ? _level : 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Spot(
          'seats',
          child: TextField(
            controller: widget.count,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
            onChanged: (_) => _make(),
            decoration: InputDecoration(
              labelText: 'Number of seats',
              errorText: widget.error,
              helperText: 'At most ${SeatPlan.most}. Typing a number lays the seats out afresh.',
              helperMaxLines: 2,
              prefixIcon: const Icon(Icons.event_seat_outlined),
            ),
          ),
        ),
        _choice('How they stand', SeatStand.values, _plan.stand, (s) => s.label, (s) => _make(stand: s)),
        if (!widget.short) ...[
          _choice('Style', SeatStyle.values, _plan.style, (s) => s.label, _style),
          _choice(
            'Numbered',
            SeatNaming.values,
            _plan.naming,
            (n) => n.label,
            (n) => widget.onPlan(_plan.copyWith(naming: n).numbered()),
          ),
          Wrap(
            spacing: 28,
            children: [
              _choice(
                'Driver\'s side',
                BusSide.values,
                _plan.driver,
                (s) => s.label,
                (s) => _plan.stand == SeatStand.van ? _make(driver: s) : widget.onPlan(_plan.copyWith(driver: s)),
              ),
              _choice('Door\'s side', BusSide.values, _plan.door, (s) => s.label, (s) => widget.onPlan(_plan.copyWith(door: s))),
            ],
          ),
        ],
        const SizedBox(height: 18),
        Text(
          _plan.count == 0 ? 'No seats yet' : '${_plan.count} seats: ${_plan.rowsText}',
          textAlign: TextAlign.center,
          style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          widget.short ? 'Seats can be renamed, taken out or put in later.' : 'Tap a seat to rename it or take it out, or an empty place to put one in.',
          textAlign: TextAlign.center,
          style: t.bodySmall?.copyWith(color: c.muted),
        ),
        const SizedBox(height: 12),
        if (_plan.levels > 1) ...[
          Center(child: LevelSwitch(level: level, onLevel: (v) => setState(() => _level = v))),
          const SizedBox(height: 12),
        ],
        if (_plan.count > 0)
          SeatMap(
            plan: _plan,
            level: level,
            face: (_) => const SeatFace(said: ''),
            maxWidth: widget.short ? 260 : 400,
            onSeat: widget.short ? null : _seat,
            onPlace: widget.short
                ? null
                : (row, col) => _plan.count >= SeatPlan.most
                      ? toast(context, 'A bus has at most ${SeatPlan.most} seats here.')
                      : widget.onPlan(_plan.withSeat(level, row, col)),
          ),
      ],
    );
  }
}

class _SeatSheet extends StatefulWidget {
  final String name;
  final Set<String> taken;

  const _SeatSheet({required this.name, required this.taken});

  @override
  State<_SeatSheet> createState() => _SeatSheetState();
}

class _SeatSheetState extends State<_SeatSheet> {
  late final _name = TextEditingController(text: widget.name);
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final v = _name.text.trim();
    setState(() => _error = v.isEmpty ? 'Enter a number or a name' : (widget.taken.contains(v) ? 'Another seat is called $v' : null));
    if (_error == null) Navigator.pop(context, (false, v));
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Seat ${widget.name}', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 14),
          TextField(
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [LengthLimitingTextInputFormatter(5)],
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(labelText: 'Number or name of the seat', errorText: _error),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48), foregroundColor: context.cash.outText),
                  onPressed: () => Navigator.pop(context, (true, '')),
                  icon: const Icon(Icons.remove_circle_outline_rounded, size: 20),
                  label: const Text('Take it out'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                  onPressed: _save,
                  child: const Text('Rename'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// Asks when the seats on the drawing are not the number that was typed.
Future<bool> seatsAgree(BuildContext context, SeatPlan plan, String typed) async {
  final n = int.tryParse(typed) ?? 0;
  if (n == plan.count) return true;
  return confirm(
    context,
    title: 'Save with ${plan.count} seats?',
    message: 'You typed $n, and the drawing has ${plan.count}.',
    confirmLabel: 'Save with ${plan.count}',
    destructive: false,
  );
}

/// A picture small enough to travel with the account: at most 640 px wide. Null when it cannot be read.
Future<Uint8List?> smallPhoto(Uint8List bytes) async {
  const enough = 120 * 1024, most = 290 * 1024;
  if (bytes.length <= enough) return bytes;
  try {
    // Only where the picker did not make it small itself.
    for (final width in [640, 480, 360, 240]) {
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: width, allowUpscaling: false);
      final image = (await codec.getNextFrame()).image;
      final out = (await image.toByteData(format: ui.ImageByteFormat.png))?.buffer.asUint8List();
      image.dispose();
      codec.dispose();
      if (out != null && out.length <= most) return out;
    }
  } catch (error) {
    debugPrint('Cash Flow: could not make the photo small: $error');
  }
  return null;
}

class _BusForm extends StatefulWidget {
  final BusVehicle? bus;

  const _BusForm({this.bus});

  @override
  State<_BusForm> createState() => _BusFormState();
}

class _BusFormState extends State<_BusForm> {
  late final _name = TextEditingController(text: widget.bus?.look.name);
  late final _plate = TextEditingController(text: widget.bus?.look.plate);
  late final _class = TextEditingController(text: widget.bus?.look.className);
  late final _onBoard = TextEditingController(text: widget.bus?.look.onBoard);
  late final _count = TextEditingController(text: '${widget.bus?.look.seats.count ?? 45}');
  late SeatPlan _plan = widget.bus?.look.seats ?? SeatPlan.make(45);

  /// The picture shown, and whether it was changed here.
  Uint8List? _photo;
  bool _newPhoto = false;
  String? _nameError, _countError;
  bool _busy = false;

  BusController get _c => context.read<BusController>();

  @override
  void initState() {
    super.initState();
    _c.photo(widget.bus?.id).then((p) {
      if (mounted && !_newPhoto) setState(() => _photo = p);
    });
  }

  @override
  void dispose() {
    for (final c in [_name, _plate, _class, _onBoard, _count]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    final Uint8List? small;
    try {
      AppLock.errand();
      final file = await ImagePicker().pickImage(source: source, maxWidth: 640, imageQuality: 70);
      if (file == null) return;
      small = await smallPhoto(await file.readAsBytes());
    } on PlatformException catch (e) {
      if (mounted) toast(context, 'The photo could not be opened. ${e.message ?? ''}'.trim());
      return;
    }
    if (!mounted) return;
    if (small == null) return toast(context, 'This picture cannot be read. Try a JPG or a PNG.');
    setState(() {
      _photo = small;
      _newPhoto = true;
    });
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() {
      _nameError = _name.text.trim().isEmpty ? 'Enter a name or number' : null;
      _countError = _plan.count == 0 ? 'Enter the number of seats' : null;
    });
    if (_nameError != null || _countError != null) return;
    if (!await seatsAgree(context, _plan, _count.text) || !mounted) return;
    setState(() => _busy = true);
    final done = await busTry(
      context,
      () => _c.saveVehicle(
        id: widget.bus?.id,
        look: BusLook(
          name: _name.text.trim(),
          plate: _plate.text.trim(),
          className: _class.text.trim(),
          onBoard: _onBoard.text.trim(),
          seats: _plan,
        ),
        photo: _newPhoto ? (_photo == null ? '' : base64Encode(_photo!)) : null,
      ),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (done) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final yes = await confirm(
      context,
      title: 'Delete ${widget.bus!.name}?',
      message: 'Its times are taken out of the timetable. Trips already made keep their bus and seats.',
    );
    if (yes && mounted && await busTry(context, () => _c.deleteVehicle(widget.bus!)) && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final side = context.isPhone ? 16.0 : 24.0;
    Widget photoBox() => ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radius),
      child: Container(
        height: 150,
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        alignment: Alignment.center,
        child: _photo == null
            ? Icon(Icons.directions_bus_outlined, size: 44, color: c.muted)
            : Image.memory(_photo!, fit: BoxFit.cover, width: double.infinity, height: 150, gaplessPlayback: true),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.bus == null ? 'Add a bus' : 'Change the bus'),
        actions: [if (widget.bus != null) IconButton(tooltip: 'Delete', onPressed: _delete, icon: const Icon(Icons.delete_outline_rounded))],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 8, side, 24),
        children: [
          TextField(
            controller: _name,
            autofocus: widget.bus == null,
            maxLength: 60,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => _nameError == null ? null : setState(() => _nameError = null),
            decoration: InputDecoration(
              labelText: 'Name or number of the bus',
              counterText: '',
              errorText: _nameError,
              prefixIcon: const Icon(Icons.directions_bus_outlined),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _plate,
                  maxLength: 30,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(labelText: 'Number plate', counterText: ''),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _class,
                  maxLength: 40,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Class, such as AC', counterText: ''),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _onBoard,
            maxLength: 120,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'On board',
              hintText: 'Wi-Fi, charging, meals',
              counterText: '',
              helperText: 'All but the name can be left out. What is typed prints on the ticket.',
              helperMaxLines: 2,
            ),
          ),
          const BusSection('Photo', under: 'Optional. A small copy is kept in the account and shown on the tickets.'),
          photoBox(),
          const SizedBox(height: 4),
          Wrap(
            spacing: 4,
            children: [
              TextButton.icon(
                onPressed: () => _pick(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined, size: 18),
                label: Text(_photo == null ? 'Choose a photo' : 'Change the photo'),
              ),
              if (Attachments.hasCamera)
                TextButton.icon(
                  onPressed: () => _pick(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera_outlined, size: 18),
                  label: const Text('Take one'),
                ),
              if (_photo != null)
                TextButton.icon(
                  onPressed: () => setState(() {
                    _photo = null;
                    _newPhoto = true;
                  }),
                  icon: const Icon(Icons.close_rounded, size: 18),
                  label: const Text('Take it away'),
                ),
            ],
          ),
          const BusSection('Seats'),
          if (widget.bus != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text('Trips already made keep the seats they have.', style: t.bodySmall?.copyWith(color: c.muted)),
            ),
          SeatChooser(
            plan: _plan,
            count: _count,
            error: _countError,
            onPlan: (p) => setState(() {
              _plan = p;
              _countError = null;
            }),
          ),
        ],
      ),
      bottomNavigationBar: busSaveBar(context, label: 'Save the bus, ${_plan.count} seats', onTap: _busy ? null : _save),
    );
  }
}

/// The buses of the company.
Future<void> openBusesPage(BuildContext context) {
  final c = context.read<BusController>();
  return openAdaptive<void>(
    context,
    ChangeNotifierProvider.value(value: c, child: const _BusesPage()),
    width: 620,
    height: 760,
  );
}

class _BusesPage extends StatelessWidget {
  const _BusesPage();

  @override
  Widget build(BuildContext context) {
    final c = context.watch<BusController>();
    return BusListPage(
      title: 'Buses',
      empty: 'No bus yet. Add one with its seats.',
      add: 'Add a bus',
      onAdd: c.canEdit ? () => openBusForm(context) : null,
      children: [
        for (final v in c.setup.vehicles)
          BusListRow(
            icon: Icons.directions_bus_outlined,
            title: v.look.title,
            under: ['${v.look.seats.count} seats, ${v.look.seats.stand.label.toLowerCase()}', if (v.look.extras.isNotEmpty) v.look.extras].join('  ·  '),
            onTap: c.canEdit ? () => openBusForm(context, bus: v) : null,
          ),
      ],
    );
  }
}

class BusListPage extends StatelessWidget {
  final String title;
  final String empty;
  final String add;
  final VoidCallback? onAdd;
  final List<Widget> children;

  const BusListPage({super.key, required this.title, required this.empty, required this.add, required this.onAdd, required this.children});

  @override
  Widget build(BuildContext context) {
    final side = context.isPhone ? 14.0 : 20.0;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 8, side, 24),
        children: [
          if (children.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Text(empty, textAlign: TextAlign.center, style: TextStyle(color: context.cash.muted)),
            )
          else
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(children: [for (final (i, w) in children.indexed) ...[if (i > 0) const Divider(), w]]),
            ),
        ],
      ),
      bottomNavigationBar: onAdd == null ? null : busSaveBar(context, label: add, icon: Icons.add_rounded, onTap: onAdd),
    );
  }
}

class BusListRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String under;
  final String? trailing;
  final VoidCallback? onTap;

  const BusListRow({super.key, required this.icon, required this.title, required this.under, this.trailing, this.onTap});

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(title),
    subtitle: under.isEmpty ? null : Text(under),
    trailing: trailing != null
        ? Text(trailing!, style: moneyStyle(Theme.of(context).textTheme.titleSmall))
        : (onTap == null ? null : const Icon(Icons.chevron_right_rounded)),
    onTap: onTap,
  );
}
