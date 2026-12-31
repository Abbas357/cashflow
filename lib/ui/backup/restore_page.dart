import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/platform.dart';
import '../../data/db/app_database.dart';
import '../../data/models/models.dart' show BookCurrency;
import '../../data/repositories/restore_repository.dart';
import '../../l10n/shared_texts.dart';
import '../../services/restore.dart';
import '../accounts/type_icon.dart';
import '../widgets/common.dart';

/// What is in a backup beside what is on the device, and the choice of what to put back. Nothing is written before that.
class RestorePage extends StatefulWidget {
  final Restore restore;

  const RestorePage(this.restore, {super.key});

  @override
  State<RestorePage> createState() => _RestorePageState();
}

class _RestorePageState extends State<RestorePage> {
  late final _ledger = widget.restore.ledger;
  late final _file = widget.restore.file;
  List<AccountLook>? _accounts;
  final _ticked = <String>{};
  late bool _settings = _file.maker.settings != null && _ledger.settings.name.trim().isEmpty;
  Object? _error;
  int _seen = -1;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _ledger.addListener(_look);
    _look();
  }

  @override
  void dispose() {
    _ledger.removeListener(_look);
    super.dispose();
  }

  /// Again when a sync brings something.
  Future<void> _look() async {
    final revision = _ledger.revision;
    if (_seen == revision || _busy) return;
    _seen = revision;
    try {
      final all = await widget.restore.look();
      if (!mounted || _seen != revision) return;
      setState(() {
        if (_accounts == null) {
          _ticked.addAll([for (final a in all) if (a.state == AccountState.missing) a.id]);
        }
        _ticked.retainAll({for (final a in all) if (a.canRestore) a.id});
        _accounts = all;
      });
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _restore() async {
    final bar = ScaffoldMessenger.of(context);
    void say(String what) => bar
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(what)));
    setState(() => _busy = true);
    try {
      final undo = await widget.restore.run({..._ticked}, seen: _accounts!, settingsToo: _settings);
      final done = _ticked.isEmpty ? texts.restoredSettings : texts.restoredAccounts(_ticked.length);
      final saved = await AppDatabase.saved().catchError((_) => false);
      if (mounted) Navigator.of(context).pop();
      offerUndo(bar, saved ? done : texts.restoreNotSaved(done), () async {
        try {
          await undo();
          say(texts.restoreUndone);
        } catch (e) {
          say(texts.restoreUndoFailed('$e'));
        }
      });
    } catch (e) {
      say(texts.restoreNothing('$e'));
      if (mounted) setState(() => _busy = false);
      _seen = -1;
      await _look();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final accounts = _accounts;
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: AppBar(title: Text(texts.restoreTitle)),
        body: _error != null
            ? EmptyState(icon: Icons.error_outline_rounded, title: texts.restoreUnreadable, message: '$_error')
            : accounts == null
            ? const Center(child: CircularProgressIndicator())
            : PageBody(
                maxWidth: 640,
                children: [
                  if (_note case final note?) ...[
                    _Note(note),
                    const SizedBox(height: 12),
                  ],
                  SectionCard(
                    title: texts.restoreOf(Fmt.stamp(_file.at)),
                    child: Text(
                      texts.restoreChoose(deviceKind),
                      style: t.bodyMedium,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (accounts.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Text(texts.restoreNoAccounts, style: t.bodyMedium),
                          ),
                        for (final (i, a) in accounts.indexed) ...[
                          if (i > 0) Divider(height: 1, color: context.cash.hairline),
                          _AccountRow(
                            a,
                            signedIn: widget.restore.signedIn,
                            symbol: _ledger.settings.currency,
                            ticked: _ticked,
                            onChanged: _busy || !a.canRestore
                                ? null
                                : (on) => setState(() => on ? _ticked.add(a.id) : _ticked.remove(a.id)),
                          ),
                        ],
                        if (_file.maker.settings != null) ...[
                          Divider(height: 1, color: context.cash.hairline),
                          CheckboxListTile(
                            value: _settings,
                            onChanged: _busy ? null : (on) => setState(() => _settings = on ?? false),
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Text(texts.restoreSettings),
                            subtitle: Text(texts.restoreSettingsText),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _busy || _ticked.isEmpty && !_settings ? null : _restore,
                    icon: const Icon(Icons.settings_backup_restore_rounded),
                    label: Text(
                      _ticked.isNotEmpty
                          ? texts.restoreAccounts(_ticked.length)
                          : _settings
                          ? texts.restoreTheSettings
                          : texts.restore,
                    ),
                  ),
                  if (_busy) ...[
                    const SizedBox(height: 16),
                    LinearProgressIndicator(color: AppTheme.brandColor),
                  ],
                ],
              ),
      ),
    );
  }

  String? get _note {
    final maker = _file.maker;
    if (!widget.restore.signedIn) {
      return maker.signedIn
          ? texts.restoreSignIn
          : null;
    }
    final own = _file.data['accounts']?.any((a) => a['owner_id'] == _ledger.settings.cloudUserId) ?? false;
    if (maker.userId != null || own) return null;
    return texts.restoreWhose;
  }
}

class _Note extends StatelessWidget {
  final String text;

  const _Note(this.text);

  @override
  Widget build(BuildContext context) {
    final tone = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(color: tone.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: tone),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

class _AccountRow extends StatelessWidget {
  final AccountLook a;
  final bool signedIn;

  /// The device's, for an account with no currency of its own.
  final String symbol;
  final Set<String> ticked;
  final ValueChanged<bool>? onChanged;

  const _AccountRow(this.a, {required this.signedIn, required this.symbol, required this.ticked, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final on = ticked.contains(a.id);
    final here = a.here;
    final row = InkWell(
      onTap: onChanged == null ? null : () => onChanged!(!on),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 10, 16, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Checkbox(
              value: on,
              onChanged: onChanged == null ? null : (v) => onChanged!(v ?? false),
            ),
            Padding(padding: const EdgeInsets.only(top: 6), child: TypeIcon(a.type, size: 36)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(a.name, style: t.titleSmall),
                      _Mark(a.state),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(texts.restoreIn(_side(a.file, a.currency)), style: t.bodySmall),
                  if (here != null) Text(texts.restoreHere(deviceKind, _side(here, a.currencyHere)), style: t.bodySmall),
                  if (!a.mine && a.state != AccountState.same)
                    _Line(
                      signedIn || here != null
                          ? texts.restoreNotYours
                          : texts.restoreComesBack,
                    ),
                  if (on)
                    for (final (what, goes) in _changes) _Line(what, warns: goes),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    // One thing to a screen reader, not a box and a text apart.
    return MergeSemantics(child: row);
  }

  String _side(AccountSide s, BookCurrency? currency) => [
    _counted(s.records, a.isCashBook ? texts.restoreEntries : texts.restoreRecords),
    if (s.balance case final b?) texts.restoreBalance(Fmt.money(b, symbol: currency?.symbol ?? symbol)),
    if (s.last case final d?) texts.restoreLastChange(Fmt.dayAgo(d)),
  ].join(texts.comma);

  static String _counted(int n, String Function(int count, String shown) text) => text(n, Fmt.number(n));

  List<(String, bool goes)> get _changes {
    final book = a.isCashBook;
    final since = a.state == AccountState.newer && a.file.last != null ? Fmt.dayAgo(a.file.last!) : null;
    final gone = Fmt.number(a.gone);
    final others = [for (final MapEntry(:key, :value) in a.alongside.entries) if (!ticked.contains(key)) value];
    final recurrency = a.here != null && a.currency != a.currencyHere;
    final onlySettings = a.here != null && a.gone + a.changed + a.back == 0 && a.nameHere == null && !recurrency;

    return [
      if (a.gone > 0)
        (
          since == null
              ? (book ? texts.restoreEntriesGone : texts.restoreRecordsGone)(a.gone, gone)
              : (book ? texts.restoreEntriesGoneSince : texts.restoreRecordsGoneSince)(a.gone, gone, since),
          true,
        ),
      if (a.changed > 0) (_counted(a.changed, book ? texts.restoreEntriesChanged : texts.restoreRecordsChanged), true),
      if (a.nameHere case final name?) (texts.restoreNameBack(name), false),
      if (recurrency)
        (
          switch ((a.currencyHere?.code, a.currency?.code)) {
            (final now?, final then?) => texts.restoreCurrency(now, then),
            (final now?, null) => texts.restoreCurrencyToDevice(now),
            (null, final then) => texts.restoreCurrencyFromDevice(then ?? ''),
          },
          false,
        ),
      if (a.back > 0 && a.state != AccountState.missing) (_counted(a.back, book ? texts.restoreEntriesBack : texts.restoreRecordsBack), false),
      if (onlySettings) (book ? texts.restoreOnlyCategories : texts.restoreOnlySettings, false),
      if (a.leavesLines) (texts.restoreLeavesLines, false),
      for (final MapEntry(key: name, value: n) in a.linesOf.entries)
        (texts.restoreLinesOf(n, Fmt.number(n), name), true),
      for (final o in others)
        o.viewOnly
            ? (texts.restoreTransfersHere(o.transfers, Fmt.number(o.transfers), o.name), true)
            : (texts.restoreTransfersBoth(o.transfers, Fmt.number(o.transfers), o.name), false),
    ];
  }
}

class _Line extends StatelessWidget {
  final String text;
  final bool warns;

  const _Line(this.text, {this.warns = false});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: warns ? context.cash.outText : Theme.of(context).colorScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _Mark extends StatelessWidget {
  final AccountState state;

  const _Mark(this.state);

  @override
  Widget build(BuildContext context) {
    final c = context.cash;
    final (label, color) = switch (state) {
      AccountState.missing => (texts.restoreMissing(deviceKind), c.inText),
      AccountState.same => (texts.restoreSame, c.muted),
      AccountState.newer => (texts.restoreNewer(deviceKind), warnColor(context)),
      AccountState.older => (texts.restoreNewerBackup, c.inText),
      AccountState.deleted => (texts.restoreDeleted(deviceKind), c.outText),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
