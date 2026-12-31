import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/shared_texts.dart';
import '../../state/entry_memory.dart';
import '../../state/ledger_controller.dart';
import '../../state/quick_line.dart';
import '../widgets/common.dart';
import 'entry_questions.dart';

/// The entry saved last in the line, so that its Undo can go on when the line is closed.
class _LastSaved {
  Entry? entry;
  DateTime at = DateTime(0);
}

String _savedText(Entry e) =>
    e.note.isEmpty
    ? (e.isIn ? texts.entrySavedIn : texts.entrySavedOut)(Fmt.money(e.amount))
    : (e.isIn ? texts.entrySavedForIn : texts.entrySavedForOut)(Fmt.money(e.amount), briefNote(e.note));

Future<void> openQuickLine(BuildContext context) async {
  final ledger = context.read<LedgerController>();
  final bar = ScaffoldMessenger.of(context);
  final last = _LastSaved();
  if (context.isPhone) {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _QuickLineSheet(last),
    );
  } else {
    await showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        clipBehavior: Clip.antiAlias,
        child: SizedBox(width: 520, child: Padding(padding: const EdgeInsets.only(top: 20), child: _QuickLineSheet(last))),
      ),
    );
  }
  final e = last.entry;
  if (e != null && DateTime.now().difference(last.at) < const Duration(seconds: 8)) {
    await offerUndo(bar, _savedText(e), () => ledger.deleteEntry(e));
  }
}

class _QuickLineSheet extends StatefulWidget {
  final _LastSaved last;

  const _QuickLineSheet(this.last);

  @override
  State<_QuickLineSheet> createState() => _QuickLineSheetState();
}

class _QuickLineSheetState extends State<_QuickLineSheet> {
  final _line = TextEditingController();
  final _focus = FocusNode();

  /// Kept from the start: a sync may take the account away and open another one.
  late final String _account;
  late String _accountName;

  EntryMemory _memory = EntryMemory.none;

  /// The direction the person tapped, and which number of the line is the amount.
  EntryType? _tapped;
  int _pick = 0;

  TextEditingValue _was = TextEditingValue.empty;

  bool _tried = false;
  bool _saving = false;
  String? _said;
  bool _refused = false;

  @override
  void initState() {
    super.initState();
    final account = context.read<LedgerController>().current!;
    _account = account.id;
    _accountName = account.name;
    _memory = EntryMemory.of(_book);
    _line.addListener(_onText);
  }

  @override
  void dispose() {
    _line.dispose();
    _focus.dispose();
    super.dispose();
  }

  Iterable<Entry> get _book {
    final ledger = context.read<LedgerController>();
    return ledger.current?.id == _account ? ledger.allEntries : const [];
  }

  void _onText() {
    final was = _was;
    _was = _line.value;
    if (_line.text == was.text) return;
    final empty = _line.text.trim().isEmpty;
    // Pasted or spoken over everything that was there.
    final replaced = was.selection.isValid && was.selection.textInside(was.text) == was.text;
    setState(() {
      if (empty || replaced) {
        _tapped = null;
        _pick = 0;
      } else if (_pick > 0) {
        _pick = QuickLine.follow(_pick, _readOf(was.text).numbers, _readOf(_line.text).numbers);
      }
      if (!empty) _said = null;
      _tried = false;
    });
  }

  /// The cursor goes back to the line after a tap on a chip, so that Enter saves.
  void _change(VoidCallback by) {
    final cursor = _line.selection;
    setState(by);
    _focus.requestFocus();
    // On the web and on a computer the focus selects the whole line, and the next key would replace it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && cursor.isValid) _line.selection = cursor;
    });
  }

  QuickLine _readOf(String line) => QuickLine.read(line, _memory, pick: _pick, currency: Fmt.currency, symbolAfter: Fmt.symbolAfter);

  QuickLine get _read => _readOf(_line.text);

  Future<void> _save() async {
    if (_saving) return;
    final read = _read;
    final amount = read.amount;
    if (amount == null) {
      setState(() => _tried = true);
      _focus.requestFocus();
      return;
    }
    final type = _tapped ?? read.type;
    final ledger = context.read<LedgerController>();
    final now = DateTime.now();
    setState(() => _saving = true);
    try {
      final sure = await askIfSure(
        context,
        type: type,
        amount: amount,
        note: read.note,
        at: now,
        book: _book,
        memory: _memory,
      );
      if (sure != Sure.yes || !mounted) return;
      final e = await ledger.addEntry(account: _account, type: type, amount: amount, note: read.note, at: now);
      widget.last
        ..entry = e
        ..at = DateTime.now();
      if (!mounted) return;
      _line.clear();
      _memory = EntryMemory.of(_book);
      _say(_savedText(e));
    } on ViewOnly catch (e) {
      if (mounted) _say('$e', refused: true);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
        _focus.requestFocus();
      }
    }
  }

  Future<void> _undo() async {
    final e = widget.last.entry;
    if (e == null || _saving) return;
    setState(() => _saving = true);
    try {
      await context.read<LedgerController>().deleteEntry(e);
      widget.last.entry = null;
      if (!mounted) return;
      _memory = EntryMemory.of(_book);
      _say(texts.quickLineUndone);
    } on ViewOnly catch (e) {
      if (mounted) _say('$e', refused: true);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
        _focus.requestFocus();
      }
    }
  }

  void _say(String text, {bool refused = false}) => setState(() {
    _said = text;
    _refused = refused;
  });

  @override
  Widget build(BuildContext context) {
    _accountName = context.select<LedgerController, String?>((l) => l.nameOf(_account)) ?? _accountName;
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final read = _read;
    final type = _tapped ?? read.type;
    final amount = read.amount;
    final color = type.isIn ? c.inText : c.outText;
    final button = type.isIn ? c.inButton : c.outButton;
    final said = _said;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(texts.quickLine, style: t.titleMedium),
            Text(_accountName, style: t.labelSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 14),
            TextField(
              controller: _line,
              focusNode: _focus,
              autofocus: true,
              // It would turn a word it does not know into another one.
              autocorrect: false,
              textInputAction: TextInputAction.done,
              // In place of onSubmitted, which would close the keyboard.
              onEditingComplete: _save,
              decoration: InputDecoration(labelText: texts.quickLineLabel, hintText: texts.quickLineExample),
            ),
            const SizedBox(height: 10),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: amount == null
                  ? Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        texts.quickLineHint,
                        style: t.bodyMedium?.copyWith(color: _tried ? AppTheme.errorColor : c.muted),
                      ),
                    )
                  : Row(
                      children: [
                        ActionChip(
                          tooltip: type.isIn ? texts.changeToOut : texts.changeToIn,
                          avatar: Icon(Icons.swap_vert_rounded, color: color),
                          label: Text(type.label),
                          labelStyle: TextStyle(fontWeight: FontWeight.w600, color: color),
                          backgroundColor: type.isIn ? c.inSoft : c.outSoft,
                          side: BorderSide(color: color.withValues(alpha: 0.35)),
                          onPressed: () =>
                              _change(() => _tapped = type.isIn ? EntryType.cashOut : EntryType.cashIn),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: Fmt.money(amount),
                                  style: TextStyle(fontWeight: FontWeight.w700, color: color),
                                ),
                                if (read.note.isNotEmpty) TextSpan(text: '${texts.comma}${read.note}'),
                              ],
                            ),
                            style: t.titleMedium,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
            ),
            if (read.others.isNotEmpty)
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(texts.quickLineOther, style: t.bodySmall),
                  for (final (place, value) in read.others)
                    ActionChip(label: Text(Fmt.money(value)), onPressed: () => _change(() => _pick = place)),
                ],
              ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: said == null
                      ? const SizedBox.shrink()
                      : Semantics(
                          liveRegion: true,
                          child: Text(
                            said,
                            style: t.bodySmall?.copyWith(color: _refused ? AppTheme.errorColor : null),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                ),
                if (said != null && !_refused && widget.last.entry != null)
                  TextButton(onPressed: _saving ? null : _undo, child: Text(texts.undo)),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _saving || amount == null ? null : _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: button,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(96, 48),
                  ),
                  child: Text(texts.save),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
