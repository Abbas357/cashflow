import 'dart:convert';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/calculator.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../state/entry_memory.dart';
import '../../state/ledger_controller.dart';
import '../../state/settings_controller.dart';
import '../guide/spot.dart';
import '../widgets/amount_input.dart';
import '../widgets/common.dart';
import '../widgets/note_field.dart';
import 'attachments.dart';
import 'calculator_sheet.dart';
import 'category_sheet.dart';
import 'entry_questions.dart';

class EntryFormPage extends StatefulWidget {
  final EntryType type;
  /// The entry to change.
  final Entry? entry;

  /// An entry whose direction, amount and note a new one starts with.
  final Entry? repeat;

  final bool routed;

  /// Goes up each time a shortcut on the app's icon asks for this form. 0 until the first one.
  final int asked;

  const EntryFormPage({
    super.key,
    this.type = EntryType.cashIn,
    this.entry,
    this.repeat,
    this.routed = false,
    this.asked = 0,
  });

  @override
  State<EntryFormPage> createState() => _EntryFormPageState();
}

class _EntryFormPageState extends State<EntryFormPage> {
  late final _from = widget.entry ?? widget.repeat;
  late EntryType _type = _from?.type ?? widget.type;
  late final _amount = TextEditingController(text: _from == null ? '' : amountText(_from.amount));
  late final _note = TextEditingController(text: _from?.note ?? '');
  late DateTime _date = widget.entry?.occurredAt ?? DateTime.now();
  late String? _attachment = widget.entry?.attachment;
  final _amountFocus = FocusNode();
  final _noteFocus = FocusNode();
  List<String> _suggestions = [];
  String? _error;
  bool _saving = false;
  int _savedCount = 0;

  EntryMemory _memory = EntryMemory.none;
  late final _typing = Listenable.merge([_amount, _note]);

  /// The direction the person opened or tapped. [_type] is another one only while [_changedFor] has the note that changed it.
  late EntryType _own;
  bool _tapped = false;
  String? _changedFor;
  late bool _repeated = widget.repeat != null;

  late final CashCategory? _had = _from == null ? null : context.read<LedgerController>().filed[_from.id];

  /// Once [_filed], what the person chose, or what the entry had. Until then the note says which it had last time.
  late String? _categoryId = _had?.id;
  late bool _filed = _editing || _had != null;

  final _row = GlobalKey();
  double _rowHeight = 0;

  /// What is typed began in the other direction, and a shortcut turned it round.
  bool _turned = false;

  /// The time the form gave itself, so a date the person chose can be told from it.
  late DateTime _given;

  /// Kept from the start: a sync that takes the account away opens another one under this form.
  late final String _account;
  late String _accountName;

  late final SettingsController _settings = context.read<SettingsController>();

  bool get _editing => widget.entry != null;

  EntryType get _other => _type.isIn ? EntryType.cashOut : EntryType.cashIn;

  /// Drafts older than this are stale and not restored.
  static const _draftLife = Duration(hours: 2);

  @override
  void initState() {
    super.initState();
    final ledger = context.read<LedgerController>();
    _account = widget.entry?.accountId ?? ledger.current!.id;
    _accountName = ledger.current?.name ?? '';
    _given = _date;
    _loadSuggestions();
    if (widget.routed) {
      _restoreDraft();
      _amount.addListener(_saveDraft);
      _note.addListener(_saveDraft);
    }
    _note.addListener(_onNote);
    if (widget.repeat != null) _selectAmount();
    _own = _type;
    _memory = EntryMemory.of(_book, categories: ledger.filed);
  }

  /// Null as well when the chosen one is no longer in the list.
  CashCategory? get _category {
    final id = _filed ? _categoryId : _memory.category(_note.text);
    return id == null ? null : context.read<LedgerController>().categories.where((c) => c.id == id).firstOrNull;
  }

  void _file(CashCategory? category) {
    setState(() {
      _filed = true;
      _categoryId = category?.id;
    });
    _saveDraft();
  }

  void _measureRow(_) {
    final height = _row.currentContext?.size?.height ?? 0;
    if (mounted && height != _rowHeight) setState(() => _rowHeight = height);
  }

  Future<void> _pickCategory() async {
    final c = await pickCategory(context, account: _account, chosen: _category?.id);
    if (c != null && mounted) _file(c);
  }

  bool get _typed => _amount.text.isNotEmpty || _note.text.isNotEmpty;

  /// A shortcut asked for this form while it was open. What is in it stays; a blank one starts anew.
  @override
  void didUpdateWidget(EntryFormPage old) {
    super.didUpdateWidget(old);
    if (widget.asked == old.asked) return;
    final blank = !_typed && _attachment == null && _date == _given && !_filed;
    if (blank) {
      _date = _given = DateTime.now();
      _error = null;
      _amountFocus.requestFocus();
    }
    if (widget.type == _type) return;
    _tapped = !blank;
    _turned = _typed && !_turned;
    _own = _type = widget.type;
    _changedFor = null;
    _saveDraft();
  }

  /// The other entries of the account. None when a sync has opened another account under this form.
  Iterable<Entry> get _book {
    final ledger = context.read<LedgerController>();
    if (ledger.current?.id != _account) return const [];
    return ledger.allEntries.where((e) => e.id != widget.entry?.id);
  }

  void _selectAmount() => _amount.selection = TextSelection(baseOffset: 0, extentOffset: _amount.text.length);

  void _restoreDraft() {
    final raw = _settings.entryDraft;
    if (raw == null) return;
    try {
      final d = jsonDecode(raw) as Map<String, dynamic>;
      final saved = DateTime.parse(d['saved'] as String);
      if (d['account'] != _account || DateTime.now().difference(saved) > _draftLife) {
        _settings.setEntryDraft(null);
        return;
      }
      final type = EntryType.parse(d['type'] as String);
      if (widget.asked == 0) {
        _type = type;
      } else {
        _turned = _tapped = type != _type;
      }
      _amount.text = d['amount'] as String? ?? '';
      _note.text = d['note'] as String? ?? '';
      _date = DateTime.tryParse(d['at'] as String? ?? '') ?? _date;
      if (d.containsKey('category')) {
        _filed = true;
        _categoryId = d['category'] as String?;
      }
    } catch (_) {
      _settings.setEntryDraft(null);
    }
  }

  void _saveDraft() {
    if (!widget.routed) return;
    if (!_typed) {
      if (_turned) setState(() => _turned = false);
      _settings.setEntryDraft(null);
      return;
    }
    _settings.setEntryDraft(jsonEncode({
      'account': _account,
      'type': _type.code,
      'amount': _amount.text,
      'note': _note.text,
      'at': _date.toIso8601String(),
      if (_filed) 'category': _categoryId,
      'saved': DateTime.now().toIso8601String(),
    }));
  }

  void _setType(EntryType type) {
    if (type == _type) return;
    setState(() => _type = type);
    _saveDraft();
    final ledger = context.read<LedgerController>();
    if (widget.routed && ledger.current?.id == _account) {
      // Same popup, new address; neglect() replaces it rather than adding a history step.
      Router.neglect(
        context,
        () => context.go(Routes.withQuery(Routes.newEntry(type, _account), ledger.viewQuery)),
      );
    }
  }

  void _tapType(EntryType type) {
    setState(() {
      _tapped = true;
      _own = type;
      _changedFor = null;
      _turned = false;
    });
    _setType(type);
  }

  void _picked(String note) {
    if (_editing || _tapped) return;
    final to = _memory.onlyType(note) ?? _own;
    setState(() => _changedFor = to == _own ? null : note);
    _setType(to);
  }

  /// The note that changed the direction is gone, so its direction goes too. "Salary May" after "Salary" keeps it.
  void _onNote() {
    if (_changedFor == null) return;
    final now = noteKey(_note.text), was = noteKey(_changedFor!);
    if (now.isNotEmpty && (now.startsWith(was) || was.startsWith(now))) return;
    setState(() => _changedFor = null);
    _setType(_own);
  }

  static void _put(TextEditingController field, String text) =>
      field.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));

  void _fill(double amount, [String? note]) {
    _put(_amount, amountText(amount));
    if (note != null) {
      // It was made in the direction the form has now.
      if (_changedFor != null) _changedFor = note;
      _put(_note, note);
      // Its list would open over the form.
      if (_noteFocus.hasFocus) _amountFocus.requestFocus();
    }
    setState(() => _error = null);
  }

  Future<void> _loadSuggestions() async {
    final s = await context.read<LedgerController>().repo.noteSuggestions(_account);
    if (mounted) setState(() => _suggestions = s);
  }

  @override
  void dispose() {
    // Closed on purpose (saved, Back, or the browser's Back button). A refresh never gets here, so its draft survives.
    if (widget.routed) _settings.setEntryDraft(null);
    _amount.dispose();
    _note.dispose();
    _amountFocus.dispose();
    _noteFocus.dispose();
    super.dispose();
  }

  double? get _parsed => readAmount(_amount.text);

  Future<void> _calculator() async {
    final v = await showCalculator(context, initial: plainAmount(_amount.text));
    if (v != null) {
      _amount.text = amountText(double.parse(v.toStringAsFixed(2)));
      setState(() => _error = null);
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5),
    );
    if (d != null) {
      setState(() => _date = DateTime(d.year, d.month, d.day, _date.hour, _date.minute));
      _saveDraft();
    }
  }

  Future<void> _pickTime() async {
    final tm = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_date),
    );
    if (tm != null) {
      setState(() => _date = DateTime(_date.year, _date.month, _date.day, tm.hour, tm.minute));
      _saveDraft();
    }
  }

  void _shiftDay(int by) {
    setState(
      () => _date = DateTime(_date.year, _date.month, _date.day + by, _date.hour, _date.minute),
    );
    _saveDraft();
  }

  Future<void> _attach() async {
    ImageSource? source = ImageSource.gallery;
    if (Attachments.hasCamera) {
      source = await showModalBottomSheet<ImageSource>(
        context: context,
        builder: (ctx) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Take a photo'),
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Choose from gallery'),
                onTap: () => Navigator.pop(ctx, ImageSource.gallery),
              ),
            ],
          ),
        ),
      );
    }
    if (source == null) return;
    try {
      final path = await Attachments.pick(source);
      if (path != null) setState(() => _attachment = path);
    } catch (_) {
      if (mounted) toast(context, 'Could not attach the photo.');
    }
  }

  Future<void> _save({required bool exit}) async {
    if (_saving) return;
    final v = _parsed;
    if (v == null || v <= 0) {
      setState(() => _error = 'Enter an amount greater than zero');
      _amountFocus.requestFocus();
      return;
    }
    final amount = double.parse(v.toStringAsFixed(2));
    final type = _type;
    final note = _note.text.trim();
    final ledger = context.read<LedgerController>();
    setState(() => _saving = true);
    try {
      final sure = await askIfSure(
        context,
        type: type,
        amount: amount,
        note: note,
        at: _date,
        book: _book,
        memory: _memory,
        twice: !_editing && !_repeated,
        far: !_editing || amount != widget.entry!.amount,
      );
      if (!mounted) return;
      if (sure == Sure.changeAmount) {
        _amountFocus.requestFocus();
        _selectAmount();
      }
      if (sure != Sure.yes) return;
      final category = _category;
      if (_editing) {
        final e = widget.entry!;
        final refiled = category?.id != _had?.id;
        final same =
            type == e.type &&
            _amount.text == amountText(e.amount) &&
            note == e.note.trim() &&
            _date == e.occurredAt &&
            _attachment == e.attachment;
        if (!refiled || !same) {
          await ledger.updateEntry(
            e.copyWith(
              type: type,
              amount: amount,
              note: note,
              occurredAt: _date,
              attachment: _attachment,
              clearAttachment: _attachment == null,
            ),
          );
        }
        if (refiled) await ledger.setCategory(e, category);
      } else {
        await ledger.addEntry(
          account: _account,
          type: type,
          amount: amount,
          note: note,
          at: _date,
          attachment: _attachment,
          category: category,
        );
      }
      if (!mounted) return;
      if (exit) {
        Navigator.of(context).pop(true);
        return;
      }
      _savedCount++;
      toast(context, '${type.label} of ${Fmt.money(amount)} saved');
      _amount.clear();
      _note.clear();
      setState(() {
        _attachment = null;
        _error = null;
        _date = _given = DateTime.now();
        _repeated = false;
        _filed = false;
        _memory = EntryMemory.of(_book, categories: ledger.filed);
      });
      _amountFocus.requestFocus();
      _loadSuggestions();
    } on ViewOnly catch (e) {
      if (mounted) toast(context, '$e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final e = widget.entry!;
    final ok = await confirm(
      context,
      title: 'Delete this entry?',
      message: e.transferId != null
          ? 'This is part of a transfer. Both sides will be deleted.'
          : 'It will be removed from the account. The change log keeps a record.',
    );
    if (!ok || !mounted) return;
    final ledger = context.read<LedgerController>();
    final bar = ScaffoldMessenger.of(context);
    try {
      await ledger.deleteEntry(e);
      if (mounted) Navigator.of(context).pop(true);
      offerUndo(bar, 'Entry deleted', () => ledger.restoreEntry(e));
    } on ViewOnly catch (e) {
      if (mounted) toast(context, '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    _accountName = context.select<LedgerController, String?>((l) => l.nameOf(_account)) ?? _accountName;
    // Renamed or removed in the sheet, or by a sync.
    context.select<LedgerController, List<CashCategory>>((l) => l.categories);
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final color = _type.isIn ? c.inText : c.outText;
    final button = _type.isIn ? c.inButton : c.outButton;
    final often = _editing ? const <OftenMade>[] : _memory.often(_type);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter, control: true): () =>
            _save(exit: true),
        const SingleActivator(LogicalKeyboardKey.keyS, control: true): () =>
            _save(exit: _editing),
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Back',
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.of(context).pop(_savedCount > 0),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_editing ? 'Edit entry' : _type.label),
              Text(_accountName, style: t.labelSmall),
            ],
          ),
          actions: [
            if (_editing)
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline_rounded),
                color: AppTheme.errorColor,
                onPressed: _delete,
              ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                for (final type in EntryType.values)
                  ChoiceChip(
                    label: Text(type.label),
                    selected: _type == type,
                    onSelected: (_) => _tapType(type),
                    selectedColor: type.isIn ? c.inButton : c.outButton,
                    side: BorderSide(
                      color: _type == type ? Colors.transparent : Theme.of(context).colorScheme.outline,
                    ),
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: _type == type ? Colors.white : null,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
              ],
            ),
            if (_changedFor != null || _turned)
              Semantics(
                liveRegion: true,
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _turned
                              ? 'This was ${_other.label}, and is not saved yet.'
                              : 'Changed to ${_type.label}, as before for ${briefNote(_changedFor!)}.',
                          style: t.bodyMedium,
                        ),
                      ),
                      TextButton(onPressed: () => _tapType(_turned ? _other : _own), child: const Text('Change back')),
                    ],
                  ),
                ),
              ),
            SizedBox(height: _changedFor == null && !_turned ? 20 : 8),
            if (often.isNotEmpty) ...[
              _OftenRow(often, onTap: (o) => _fill(o.amount, o.note)),
              const SizedBox(height: 20),
            ],
            Spot(
              'amount',
              child: TextField(
                controller: _amount,
                focusNode: _amountFocus,
                autofocus: !_editing,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: amountInput,
                style: t.headlineMedium?.copyWith(color: color),
                onChanged: (_) => setState(() => _error = null),
                // The walkthrough goes on to the notes instead.
                onSubmitted: (_) => Spot.guiding ? null : _save(exit: _editing),
                decoration: InputDecoration(
                  labelText: _type.label,
                  labelStyle: TextStyle(color: color, fontWeight: FontWeight.w600),
                  floatingLabelStyle: TextStyle(color: color, fontWeight: FontWeight.w600),
                  prefixText: Fmt.currency.isEmpty ? null : '${Fmt.currency}  ',
                  errorText: _error,
                  helperText: _amount.text.contains(RegExp(r'[,+\-*/×÷−]')) && _parsed != null
                      ? '= ${Fmt.number(_parsed!)}'
                      : null,
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppTheme.radius),
                    borderSide: BorderSide(color: color, width: 1.5),
                  ),
                  suffixIcon: IconButton(
                    tooltip: 'Calculator',
                    icon: const Icon(Icons.calculate_outlined),
                    onPressed: _calculator,
                  ),
                ),
              ),
            ),
            ListenableBuilder(
              listenable: _typing,
              builder: (context, _) {
                final usual = _amount.text.isEmpty ? _memory.usualAmount(_note.text, _type) : null;
                if (usual == null) return const SizedBox.shrink();
                return Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: ActionChip(
                      avatar: const Icon(Icons.history_rounded),
                      label: Text('${Fmt.money(usual)}, as usual'),
                      onPressed: () => _fill(usual),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            ListenableBuilder(
              listenable: _note,
              builder: (context, _) {
                final category = _category;
                // One that says something is seen before saving, so the list of notes leaves it free.
                final says = category != null || (_editing ? _had != null : _filed);
                WidgetsBinding.instance.addPostFrameCallback(_measureRow);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Spot(
                      'note',
                      child: NoteField(
                        controller: _note,
                        focusNode: _noteFocus,
                        notes: _suggestions,
                        onPicked: _picked,
                        leave: says ? _rowHeight : 0,
                        suffixIcon: Attachments.supported
                            ? IconButton(
                                tooltip: 'Attach a photo',
                                icon: const Icon(Icons.photo_camera_outlined),
                                onPressed: _attach,
                              )
                            : null,
                      ),
                    ),
                    if (_from?.transferId == null)
                      Padding(
                        key: _row,
                        padding: const EdgeInsets.only(top: 8),
                        child: CategoryRow(
                          category,
                          asLastTime: !_filed,
                          onTap: _pickCategory,
                          onClear: () => _file(null),
                        ),
                      ),
                  ],
                );
              },
            ),
            if (_attachment != null) ...[
              const SizedBox(height: 12),
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppTheme.radius),
                    child: SizedBox(
                      height: 140,
                      width: double.infinity,
                      child: Attachments.image(_attachment!),
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: IconButton.filledTonal(
                      tooltip: 'Remove photo',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => setState(() => _attachment = null),
                    ),
                  ),
                ],
              ),
            ],
            SizedBox(height: _attachment == null && _from?.transferId == null ? 8 : 16),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: _FieldBox(
                    child: Row(
                      children: [
                        IconButton(
                          tooltip: 'Previous day',
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.chevron_left_rounded),
                          onPressed: () => _shiftDay(-1),
                        ),
                        Expanded(
                          child: InkWell(
                            onTap: _pickDate,
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(Fmt.formDate(_date), style: t.bodyLarge),
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Next day',
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.chevron_right_rounded),
                          onPressed: () => _shiftDay(1),
                        ),
                        IconButton(
                          tooltip: 'Pick a date',
                          icon: Icon(Icons.calendar_month_outlined, color: Theme.of(context).colorScheme.primary),
                          onPressed: _pickDate,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: _FieldBox(
                    child: InkWell(
                      onTap: _pickTime,
                      borderRadius: BorderRadius.circular(AppTheme.radius),
                      child: Row(
                        children: [
                          const SizedBox(width: 14),
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(Fmt.time(_date), style: t.bodyLarge),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(12),
                            child: Icon(Icons.schedule_rounded, color: Theme.of(context).colorScheme.primary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (_editing) ...[
              const SizedBox(height: 16),
              Text(
                'Changes are recorded in the entry history, so anyone sharing '
                'this account can see the previous values.',
                style: t.bodySmall,
              ),
            ],
          ],
        ),
        // Rides on top of the keyboard while it is open, so Save stays in reach; a bottom bar alone stays put behind it.
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 12 + MediaQuery.viewInsetsOf(context).bottom),
            child: _editing
                ? FilledButton(
                    onPressed: _saving ? null : () => _save(exit: true),
                    style: FilledButton.styleFrom(backgroundColor: button, foregroundColor: Colors.white),
                    child: const Text('Save changes'),
                  )
                : Row(
                    children: [
                      Expanded(
                        child: Spot(
                          'save',
                          child: OutlinedButton(
                            onPressed: _saving ? null : () => _save(exit: true),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: button.withValues(alpha: 0.08),
                              foregroundColor: button,
                              side: BorderSide(color: button.withValues(alpha: 0.35)),
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                            ),
                            child: const Text('Save & exit', maxLines: 1, softWrap: false),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: _saving ? null : () => _save(exit: false),
                          style: FilledButton.styleFrom(
                            backgroundColor: button,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          child: const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text('Save & continue', maxLines: 1, softWrap: false),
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

/// Entries made often, in one row that scrolls sideways.
class _OftenRow extends StatelessWidget {
  final List<OftenMade> often;
  final ValueChanged<OftenMade> onTap;

  const _OftenRow(this.often, {required this.onTap});

  @override
  Widget build(BuildContext context) => ScrollConfiguration(
    // A plain mouse has no other way to the last ones.
    behavior: ScrollConfiguration.of(context).copyWith(dragDevices: PointerDeviceKind.values.toSet(), scrollbars: false),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (final (i, o) in often.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            ActionChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 160),
                    child: Text(o.note.replaceAll('\n', ' '), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  Text(' ${Fmt.number(o.amount)}'),
                ],
              ),
              onPressed: () => onTap(o),
            ),
          ],
        ],
      ),
    ),
  );
}

class _FieldBox extends StatelessWidget {
  final Widget child;

  const _FieldBox({required this.child});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: 58,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(color: scheme.outline),
      ),
      child: child,
    );
  }
}
