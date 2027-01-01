import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../l10n/shared_texts.dart';
import '../../l10n/tailor_texts.dart';
import '../../state/settings_controller.dart';
import '../../state/tailor_controller.dart';
import '../widgets/common.dart';
import 'garments_page.dart';
import 'tailor_widgets.dart';

/// New measurements of [personId] for one garment, starting from the last ones. Returns what was saved.
Future<TailorSet?> openMeasure(BuildContext context, {required String personId, required String garmentId}) {
  final c = context.read<TailorController>();
  return openAdaptive<TailorSet>(
    context,
    ChangeNotifierProvider.value(value: c, child: MeasurePage(personId: personId, garmentId: garmentId)),
    width: 1000,
    height: 860,
  );
}

/// Which garment to measure for, with the day each was last measured. Null when nothing was chosen.
Future<String?> chooseGarment(BuildContext context, {String? personId}) {
  final c = context.read<TailorController>();
  final client = personId == null ? null : c.book.customer(personId);
  return showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    constraints: BoxConstraints(maxWidth: 520, maxHeight: MediaQuery.sizeOf(context).height * 0.85),
    builder: (ctx) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: 12),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(client == null ? tailorWords.measureFor : texts.labelled(tailorWords.measureFor, client.name), style: Theme.of(ctx).textTheme.titleMedium),
          ),
          for (final g in c.book.made)
            ListTile(
              leading: FigureThumb(client?.figure ?? TailorFigure.man, g.shown.map((f) => f.picture).where((p) => p.isNotEmpty).firstOrNull ?? ''),
              title: Text(g.name),
              subtitle: client == null
                  ? null
                  : Text(switch (client.latest(g.id)) {
                      null => tailorWords.measureNotYet,
                      final s => tailorWords.measuredOn(Fmt.dayShort(s.day)),
                    }),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.pop(ctx, g.id),
            ),
        ],
      ),
    ),
  );
}

/// What a tap on [key] makes of what is typed. On a [fresh] field a digit starts a new number, and a fraction goes on the one there.
String typeMeasure(String text, String key, {bool fresh = false}) {
  const parts = '¼½¾';
  final glyph = text.isEmpty || !parts.contains(text[text.length - 1]) ? '' : text[text.length - 1];
  final whole = glyph.isEmpty ? text : text.substring(0, text.length - 1);
  if (key == 'back') return text.isEmpty ? '' : text.substring(0, text.length - 1);
  if (parts.contains(key)) return '${whole.split('.').first}$key';
  if (key == '.') return fresh ? '0.' : (whole.contains('.') ? whole : '${whole.isEmpty ? '0' : whole}.');
  if (fresh) return key;
  if (whole.contains('.')) return whole.split('.').last.length >= 2 ? whole : '$whole$key';
  if (whole == '0') return '$key$glyph';
  return whole.length >= 3 ? text : '$whole$key$glyph';
}

class MeasurePage extends StatefulWidget {
  final String personId;
  final String garmentId;

  const MeasurePage({super.key, required this.personId, required this.garmentId});

  @override
  State<MeasurePage> createState() => _MeasurePageState();
}

class _MeasurePageState extends State<MeasurePage> {
  final _text = <String, TextEditingController>{};
  final _focus = <String, FocusNode>{};
  final _chips = <String, GlobalKey>{};
  final _note = TextEditingController();
  final _keys = FocusNode();
  final _asked = <String>{};

  /// What a number was before the unit was changed, so that changing back gives it again and not a rounded one.
  final _other = <String, (String was, String now)>{};
  late TailorUnit _unit;
  MeasuredFrom _from = MeasuredFrom.body;
  List<String> _style = const [];
  TailorSet? _last;

  /// The measurement that is on, by its id: the list can be changed while measuring. Null is the style and the note.
  String? _on = '';
  bool _fresh = true;
  bool _saving = false;
  bool _touched = false;

  TailorController get _c => context.read<TailorController>();

  List<TailorField> get _shown => _c.book.garment(widget.garmentId)?.shown ?? const [];

  /// Its place in the list as it is now; one past the last is the style and the note.
  int get _at => _on == null ? _shown.length : math.max(0, _shown.indexWhere((f) => f.id == _on));

  @override
  void initState() {
    super.initState();
    _unit = _c.book.settings.unit;
    _last = _c.book.customer(widget.personId)?.latest(widget.garmentId);
    if (_last case final last?) {
      _style = last.style;
      _note.text = last.note;
      _from = last.from;
      for (final id in last.values.keys) {
        _ctrl(id).text = _unit.text(last.valueIn(_unit, id)!);
      }
    }
  }

  @override
  void dispose() {
    for (final c in _text.values) {
      c.dispose();
    }
    for (final f in _focus.values) {
      f.dispose();
    }
    _note.dispose();
    _keys.dispose();
    super.dispose();
  }

  TextEditingController _ctrl(String id) => _text[id] ??= TextEditingController();

  /// The cursor in a field of the wide layout moves the large picture there.
  FocusNode _node(String id) => _focus[id] ??= FocusNode()
    ..addListener(() {
      if (!_focus[id]!.hasFocus || !mounted) return;
      final c = _ctrl(id);
      c.selection = TextSelection(baseOffset: 0, extentOffset: c.text.length);
      if (_on != id) setState(() => _on = id);
    });

  double? _value(String id) => readMeasure(_text[id]?.text ?? '');

  Map<String, double> _values(TailorGarment g) => {for (final f in g.shown) f.id: ?_value(f.id)};

  TailorSet _draft(TailorGarment g) {
    final now = DateTime.now();
    return TailorSet(
      id: '',
      accountId: _c.accountId,
      personId: widget.personId,
      garmentId: g.id,
      day: dayOf(now),
      unit: _unit,
      createdBy: '',
      createdAt: now,
      updatedAt: now,
      values: _values(g),
    );
  }

  void _setUnit(TailorUnit u) {
    if (u == _unit) return;
    setState(() {
      for (final MapEntry(key: id, value: c) in _text.entries) {
        final v = readMeasure(c.text);
        if (v == null) continue;
        final had = _other[id], typed = c.text;
        c.text = had != null && had.$2 == typed ? had.$1 : u.text(u.from(v, _unit));
        _other[id] = (typed, c.text);
      }
      _unit = u;
      _fresh = true;
    });
  }

  bool _far(TailorField f) {
    final now = _value(f.id), was = _last?.valueIn(_unit, f.id);
    return now != null && was != null && !_asked.contains(f.id) && farFrom(now, was);
  }

  /// Asks once about what is far from the last time. False when it is to be changed.
  Future<bool> _sure(List<TailorField> fields) async {
    if (fields.isEmpty) return true;
    final lines = [
      for (final f in fields) tailorWords.measureWas(f.name, _unit.textWithUnit(_value(f.id)!), _unit.textWithUnit(_last!.valueIn(_unit, f.id)!)),
    ];
    _asked.addAll(fields.map((f) => f.id));
    return confirm(
      context,
      title: tailorWords.measureSure,
      message: '${lines.join('\n')}\n\n${tailorWords.measureFar(Fmt.day(_last!.day))}',
      confirmLabel: tailorWords.measureKeep,
      destructive: false,
    );
  }

  Future<void> _go(TailorGarment g, int to) async {
    final fields = g.shown;
    if (to > _at && _at < fields.length && _far(fields[_at]) && !await _sure([fields[_at]])) return;
    if (!mounted) return;
    setState(() {
      _on = to < fields.length ? fields[math.max(0, to)].id : null;
      _fresh = true;
    });
    if (_keys.context != null) _keys.requestFocus();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chip = _chips['$_at']?.currentContext;
      if (chip != null && chip.mounted) {
        Scrollable.ensureVisible(chip, alignment: 0.5, duration: const Duration(milliseconds: 200), alignmentPolicy: ScrollPositionAlignmentPolicy.explicit);
      }
    });
  }

  void _press(TailorGarment g, String key) {
    if (_at >= g.shown.length) return;
    final c = _ctrl(g.shown[_at].id);
    setState(() {
      c.text = typeMeasure(c.text, key, fresh: _fresh);
      _fresh = false;
      _touched = true;
    });
  }

  KeyEventResult _onKey(TailorGarment g, KeyEvent e) {
    if (e is KeyUpEvent || _at >= g.shown.length) return KeyEventResult.ignored;
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.backspace) {
      _press(g, 'back');
    } else if (k == LogicalKeyboardKey.enter || k == LogicalKeyboardKey.numpadEnter || k == LogicalKeyboardKey.arrowRight) {
      _go(g, _at + 1);
    } else if (k == LogicalKeyboardKey.arrowLeft && _at > 0) {
      _go(g, _at - 1);
    } else if (RegExp(r'^[0-9.]$').hasMatch(e.character ?? '')) {
      _press(g, e.character!);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Future<void> _save(TailorGarment g) async {
    if (_saving) return;
    for (final f in g.shown) {
      if ((_text[f.id]?.text.trim() ?? '').isNotEmpty && _value(f.id) == null) {
        toast(context, tailorWords.measureUnread(f.name));
        setState(() => _on = f.id);
        _focus[f.id]?.requestFocus();
        return;
      }
    }
    if (!await _sure([for (final f in g.shown) if (_far(f)) f]) || !mounted) return;
    setState(() => _saving = true);
    try {
      final saved = await _c.saveSet(
        personId: widget.personId,
        garmentId: g.id,
        day: DateTime.now(),
        unit: _unit,
        from: _from,
        values: _values(g),
        style: _style,
        note: _note.text,
      );
      if (mounted) Navigator.pop(context, saved);
    } on TailorRefused catch (e) {
      if (mounted) toast(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _leave() async {
    if (!_touched) return Navigator.pop(context);
    final ok = await confirm(context, title: tailorWords.leaveTitle, message: tailorWords.leaveText, confirmLabel: tailorWords.leave);
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TailorController>();
    final country = context.select<SettingsController, String?>((s) => s.country) ?? '';
    final t = Theme.of(context).textTheme;
    final client = c.book.customer(widget.personId);
    final g = c.book.garment(widget.garmentId);
    if (client == null || g == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(icon: Icons.person_off_outlined, title: tailorWords.notHere, message: tailorWords.measureGone),
      );
    }

    return PopScope(
      canPop: !_touched,
      onPopInvokedWithResult: (gone, _) {
        if (!gone) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(g.name, maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(
                [client.name, if (client.number.isNotEmpty) tailorWords.customerNumberInside(client.number)].join(texts.comma),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: t.labelSmall,
              ),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: SegmentedButton<TailorUnit>(
                showSelectedIcon: false,
                style: const ButtonStyle(visualDensity: VisualDensity.compact, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                segments: [for (final u in TailorUnit.values) ButtonSegment(value: u, label: Text(u.short), tooltip: u.label)],
                selected: {_unit},
                onSelectionChanged: (s) => _setUnit(s.first),
              ),
            ),
          ],
        ),
        body: g.shown.isEmpty
            ? EmptyState(
                icon: measureIcon,
                title: tailorWords.measureNothing,
                message: tailorWords.measureNoFields(g.name),
                action: FilledButton(onPressed: () => openGarment(context, g.id), child: Text(tailorWords.fieldsAdd)),
              )
            : LayoutBuilder(
                builder: (context, box) => box.maxWidth >= 720 ? _wide(client, g, country) : _narrow(client, g, country),
              ),
      ),
    );
  }

  // One at a time

  Widget _narrow(ClientState client, TailorGarment g, String country) {
    final fields = g.shown;
    final at = _at.clamp(0, fields.length);
    return Focus(
      focusNode: _keys,
      autofocus: true,
      onKeyEvent: (_, e) => at >= fields.length ? KeyEventResult.ignored : _onKey(g, e),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            _strip(g, at),
            Expanded(
              child: at < fields.length
                  ? _one(client, fields[at], country)
                  : ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 16), children: _finish(g)),
            ),
            if (at < fields.length) _pad(g),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              child: Row(
                children: [
                  if (at > 0) ...[
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(minimumSize: const Size(96, 50)),
                      onPressed: () => _go(g, at - 1),
                      child: Text(texts.back),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(minimumSize: const Size(0, 50), backgroundColor: tailorColors(context).add, foregroundColor: Colors.white),
                      onPressed: _saving ? null : () => at < fields.length ? _go(g, at + 1) : _save(g),
                      child: Text(
                        at + 1 < fields.length
                            ? tailorWords.measureNext(fields[at + 1].name)
                            : (at < fields.length ? tailorWords.measureNextStyle : tailorWords.measureSave),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _strip(TailorGarment g, int at) {
    final tone = tailorTone(context);
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        children: [
          for (final (i, (label, value)) in [
            for (final f in g.shown) (f.name, _value(f.id) == null ? '' : _unit.text(_value(f.id)!)),
            (tailorWords.style, _style.isEmpty ? '' : '${_style.length}'),
          ].indexed)
            Padding(
              key: _chips['$i'] ??= GlobalKey(),
              padding: const EdgeInsets.only(right: 6),
              child: Material(
                color: i == at ? tone.withValues(alpha: 0.18) : Colors.transparent,
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: i == at ? tone : context.cash.hairline),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(9),
                  onTap: () => _go(g, i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 11),
                    child: Center(
                      child: Text.rich(
                        TextSpan(
                          text: label,
                          children: [
                            if (value.isNotEmpty) TextSpan(text: '  $value', style: TextStyle(color: tone, fontWeight: FontWeight.w800)),
                          ],
                        ),
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _one(ClientState client, TailorField f, String country) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final p = tailorPictures[f.picture];
    final local = localWord(f.name, country);
    final text = _ctrl(f.id).text;
    final v = _value(f.id);
    final was = _last?.valueIn(_unit, f.id);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 6),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                Expanded(flex: 11, child: _picture(client.figure, f.picture)),
                const SizedBox(width: 12),
                Expanded(
                  flex: 10,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(f.name, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800, height: 1.15)),
                        if (local.isNotEmpty) Text(local, style: t.bodyMedium?.copyWith(color: cash.muted)),
                        const SizedBox(height: 8),
                        Text(p?.how ?? tailorWords.measureYourWay, style: t.bodyMedium?.copyWith(height: 1.35)),
                        if (was != null) ...[
                          const SizedBox(height: 10),
                          Text(tailorWords.measureLast(_unit.textWithUnit(was)), style: t.bodySmall?.copyWith(color: cash.muted)),
                          Text(Fmt.dayShort(_last!.day), style: t.bodySmall?.copyWith(color: cash.muted)),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Container(
            height: 58,
            padding: const EdgeInsets.only(left: 16, right: 4),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLowest,
              border: Border.all(color: tailorTone(context), width: 1.5),
              borderRadius: BorderRadius.circular(AppTheme.radius),
            ),
            child: Row(
              children: [
                Text(
                  text.isEmpty ? '0' : text,
                  style: moneyStyle(t.headlineMedium, weight: FontWeight.w800, color: text.isEmpty ? cash.hairline : null),
                ),
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_unit.short, style: t.titleSmall?.copyWith(color: cash.muted)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        v == null ? tailorWords.measureEmpty : _unit.other.textWithUnit(_unit.other.from(v, _unit)),
                        style: v == null ? t.bodySmall?.copyWith(color: cash.muted) : t.titleMedium?.copyWith(color: cash.muted),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: tailorWords.measureClear,
                  onPressed: text.isEmpty
                      ? null
                      : () => setState(() {
                          _ctrl(f.id).clear();
                          _touched = true;
                        }),
                  icon: const Icon(Icons.close_rounded, size: 20),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _picture(TailorFigure figure, String picture) {
    final p = tailorPictures[picture];
    return Stack(
      children: [
        Positioned.fill(child: FigurePicture(figure, picture)),
        if (p != null)
          Positioned(
            left: 0,
            top: 0,
            child: Text(
              p.back ? tailorWords.figureSideBack : tailorWords.figureSideFront,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: context.cash.muted, fontWeight: FontWeight.w700),
            ),
          ),
      ],
    );
  }

  Widget _pad(TailorGarment g) {
    final scheme = Theme.of(context).colorScheme;
    final tone = tailorTone(context);
    final t = Theme.of(context).textTheme;
    Widget key(String k, {Widget? child, bool part = false}) => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Material(
          color: part ? tone.withValues(alpha: 0.18) : Theme.of(context).cardTheme.color ?? scheme.surface,
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            canRequestFocus: false,
            onTap: () => _press(g, k),
            child: Center(
              child: child ?? Text(k, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700, color: part ? tone : null)),
            ),
          ),
        ),
      ),
    );
    return SizedBox(
      height: 204,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 3,
              child: Column(
                children: [
                  for (final row in const [
                    ['1', '2', '3'],
                    ['4', '5', '6'],
                    ['7', '8', '9'],
                    ['.', '0', 'back'],
                  ])
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final k in row)
                            key(k, child: k == 'back' ? Icon(Icons.backspace_outlined, size: 21, color: scheme.onSurface, semanticLabel: texts.delete) : null),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            if (_unit == TailorUnit.inch)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [for (final k in ['¼', '½', '¾']) key(k, part: true)],
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// What is left once the numbers are in.
  List<Widget> _finish(TailorGarment g) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final changes = changesFrom(_last, _draft(g), g);
    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Text(title, style: t.titleSmall?.copyWith(color: cash.muted)),
    );
    return [
      section(tailorWords.takenHow),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final m in MeasuredFrom.values)
            ChoiceChip(
              label: Text(m == MeasuredFrom.garment ? tailorWords.takenTheirGarment : m.label),
              selected: _from == m,
              showCheckmark: false,
              onSelected: (_) => setState(() {
                _from = m;
                _touched = true;
              }),
            ),
        ],
      ),
      section(tailorWords.style),
      if (g.styles.isEmpty && _style.isEmpty)
        Text(tailorWords.styleNone(g.name), style: t.bodySmall?.copyWith(color: cash.muted))
      else
        StyleChips(
          offered: g.styles,
          chosen: _style,
          onChanged: (s) => setState(() {
            _style = s;
            _touched = true;
          }),
        ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () => openGarment(context, g.id),
          icon: const Icon(Icons.edit_outlined, size: 18),
          label: Text(tailorWords.styleList),
        ),
      ),
      const SizedBox(height: 8),
      TextField(
        controller: _note,
        minLines: 1,
        maxLines: 4,
        maxLength: 1000,
        textCapitalization: TextCapitalization.sentences,
        onChanged: (_) => _touched ? null : setState(() => _touched = true),
        decoration: InputDecoration(labelText: tailorWords.noteOptional, hintText: tailorWords.measureNoteHint, counterText: ''),
      ),
      if (_last != null) ...[
        section(changes.isEmpty ? tailorWords.measureSameSince(Fmt.day(_last!.day)) : tailorWords.measureChangedSince(Fmt.day(_last!.day))),
        for (final ch in changes)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(changeText(ch, _unit), style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          ),
        Text(tailorWords.measureOldStay, style: t.bodySmall?.copyWith(color: cash.muted)),
      ],
    ];
  }

  // All of them beside the large picture

  Widget _wide(ClientState client, TailorGarment g, String country) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final fields = g.shown;
    final f = fields[_at.clamp(0, fields.length - 1)];
    final p = tailorPictures[f.picture];
    final node = _focus[f.id];
    return Row(
      children: [
        Expanded(
          flex: 6,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  children: [
                    for (final (i, f) in fields.indexed) _row(client, g, i, f, country),
                    ..._finish(g),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50), backgroundColor: tailorColors(context).add, foregroundColor: Colors.white),
                  onPressed: _saving ? null : () => _save(g),
                  icon: const Icon(Icons.check_rounded),
                  label: Text(tailorWords.measureSave),
                ),
              ),
            ],
          ),
        ),
        VerticalDivider(width: 1, color: Theme.of(context).dividerTheme.color),
        Expanded(
          flex: 5,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
            child: Column(
              children: [
                Expanded(child: _picture(client.figure, f.picture)),
                const SizedBox(height: 10),
                Text(f.name, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                SizedBox(
                  height: 62,
                  child: Text(p?.how ?? tailorWords.measureYourWay, textAlign: TextAlign.center, style: t.bodyMedium?.copyWith(color: cash.muted)),
                ),
                if (_unit == TailorUnit.inch)
                  TextFieldTapRegion(
                    child: ExcludeFocus(
                      child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (final k in ['¼', '½', '¾'])
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(minimumSize: const Size(60, 44), foregroundColor: tailorTone(context)),
                              onPressed: () {
                                final c = _ctrl(f.id);
                                setState(() {
                                  c.text = typeMeasure(c.text, k);
                                  c.selection = TextSelection.collapsed(offset: c.text.length);
                                  _touched = true;
                                });
                                node?.requestFocus();
                              },
                              child: Text(k, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                            ),
                          ),
                      ],
                    ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _row(ClientState client, TailorGarment g, int i, TailorField f, String country) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final on = _at == i;
    final v = _value(f.id);
    final was = _last?.valueIn(_unit, f.id);
    final local = localWord(f.name, country);
    final node = _node(f.id);
    final bad = v == null && _ctrl(f.id).text.trim().isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: on ? tailorTone(context).withValues(alpha: 0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          canRequestFocus: false,
          onTap: node.requestFocus,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
            child: Row(
              children: [
                FigureThumb(client.figure, f.picture, side: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          text: f.name,
                          children: [if (local.isNotEmpty) TextSpan(text: '  $local', style: t.bodySmall?.copyWith(color: cash.muted))],
                        ),
                        style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      if (was != null)
                        Text(
                          v == was ? tailorWords.measureSame : tailorWords.measureWasOnly(_unit.textWithUnit(was)),
                          style: t.bodySmall?.copyWith(color: v == was ? cash.muted : tailorTone(context), fontWeight: v == was ? null : FontWeight.w600),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 76,
                  child: Text(
                    v == null ? '' : _unit.other.textWithUnit(_unit.other.from(v, _unit)),
                    textAlign: TextAlign.end,
                    style: t.bodySmall?.copyWith(color: cash.muted),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 112,
                  child: TextField(
                    controller: _ctrl(f.id),
                    focusNode: node,
                    autofocus: i == 0,
                    textAlign: TextAlign.end,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    textInputAction: TextInputAction.next,
                    inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9.,/ ¼½¾]')), LengthLimitingTextInputFormatter(9)],
                    style: moneyStyle(t.titleMedium, weight: FontWeight.w700),
                    onChanged: (_) => setState(() => _touched = true),
                    onEditingComplete: () {},
                    onSubmitted: (_) async {
                      if (_far(f) && !await _sure([f])) {
                        node.requestFocus();
                        return;
                      }
                      if (!mounted) return;
                      final next = g.shown.elementAtOrNull(i + 1);
                      next == null ? node.unfocus() : _node(next.id).requestFocus();
                    },
                    decoration: InputDecoration(
                      isDense: true,
                      suffixText: _unit.short,
                      enabledBorder: bad
                          ? OutlineInputBorder(borderRadius: BorderRadius.circular(AppTheme.radius), borderSide: BorderSide(color: Theme.of(context).colorScheme.error))
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
