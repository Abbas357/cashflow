import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/platform.dart';
import '../../data/db/app_database.dart';
import '../../data/models/models.dart' show BookCurrency;
import '../../data/repositories/restore_repository.dart';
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
      final done = '${_ticked.isEmpty ? 'Settings' : _count(_ticked.length, 'account')} restored';
      final saved = await AppDatabase.saved().catchError((_) => false);
      if (mounted) Navigator.of(context).pop();
      offerUndo(bar, saved ? done : '$done, but not saved yet. Keep this page open for now.', () async {
        try {
          await undo();
          say('Everything is as it was before the restore');
        } catch (e) {
          say('It could not be undone: $e');
        }
      });
    } catch (e) {
      say('Nothing was restored: $e');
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
        appBar: AppBar(title: const Text('Restore a backup')),
        body: _error != null
            ? EmptyState(icon: Icons.error_outline_rounded, title: 'This backup cannot be read', message: '$_error')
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
                    title: 'Backup of ${Fmt.stamp(_file.at)}',
                    child: Text(
                      'Choose what to put back. A copy of everything $onThisDevice is kept first, '
                      'under Automatic backups. Accounts that are not ticked or not in this backup stay as they are.',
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
                            child: Text('This backup has no accounts.', style: t.bodyMedium),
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
                            title: const Text('Settings too'),
                            subtitle: const Text('Your name, address and phone, the currency, how numbers are shown, the first day of the week and the theme.'),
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
                          ? 'Restore ${_count(_ticked.length, 'account')}'
                          : _settings
                          ? 'Restore the settings'
                          : 'Restore',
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
          ? 'Sign in with Google and your books come back by themselves. '
                'Use the Google account they belong to: another one cannot save them online.'
          : null;
    }
    final own = _file.data['accounts']?.any((a) => a['owner_id'] == _ledger.settings.cloudUserId) ?? false;
    if (maker.userId != null || own) return null;
    return 'This backup does not say whose it is. Restore it only if these are your own books.';
  }
}

String _count(int n, String what) => '${Fmt.number(n)} ${n == 1 ? what : (what.endsWith('y') ? '${what.substring(0, what.length - 1)}ies' : '${what}s')}';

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
                  Text('In the backup: ${_side(a.file, a.currency)}', style: t.bodySmall),
                  if (here != null) Text('${onThisDevice.characters.first.toUpperCase()}${onThisDevice.substring(1)}: ${_side(here, a.currencyHere)}', style: t.bodySmall),
                  if (!a.mine && a.state != AccountState.same)
                    _Line(
                      signedIn || here != null
                          ? 'Somebody shares this one with you. Only its owner can restore it.'
                          : 'It comes back by itself when you sign in.',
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
    _count(s.records, a.isCashBook ? 'entry' : 'record'),
    if (s.balance case final b?) 'balance ${Fmt.money(b, symbol: currency?.symbol ?? symbol)}',
    if (s.last case final d?) 'last change ${Fmt.dayAgo(d)}',
  ].join(', ');

  List<(String, bool goes)> get _changes {
    final what = a.isCashBook ? 'entry' : 'record';
    final last = a.file.last;
    final since = a.state == AccountState.newer && last != null ? 'written since ${Fmt.dayAgo(last)}' : 'not in the backup';
    final others = [for (final MapEntry(:key, :value) in a.alongside.entries) if (!ticked.contains(key)) value];
    final recurrency = a.here != null && a.currency != a.currencyHere;
    final onlySettings = a.here != null && a.gone + a.changed + a.back == 0 && a.nameHere == null && !recurrency;
    String of(BookCurrency? c) => c?.code ?? 'the currency of the device';
    return [
      if (a.gone > 0)
        (
          '${_count(a.gone, what)} $since will be removed. '
              '${a.isCashBook ? '${a.gone == 1 ? 'It' : 'They'} can be put back from Recently deleted.' : 'The copy that is kept first still has ${a.gone == 1 ? 'it' : 'them'}.'}',
          true,
        ),
      if (a.changed > 0) ('${_count(a.changed, what)} changed since will be as in the backup.', true),
      if (a.nameHere case final name?) ('It is named $name now, and gets its old name back.', false),
      if (recurrency) ('It is in ${of(a.currencyHere)} now, and will be in ${of(a.currency)} again. No amount is converted.', false),
      if (a.back > 0 && a.state != AccountState.missing) ('${_count(a.back, what)} will come back.', false),
      if (onlySettings) ('Its ${a.isCashBook ? 'categories and monthly limit' : 'settings'} will be as in the backup.', false),
      if (a.leavesLines) ('The lines it wrote in your cash books stay as they are.', false),
      for (final MapEntry(key: name, value: n) in a.linesOf.entries)
        ('${Fmt.number(n)} of these entries ${n == 1 ? 'is the line of a payment' : 'are lines of payments'} in $name, which stays as it is.', true),
      for (final o in others)
        o.viewOnly
            ? ('${_count(o.transfers, 'transfer')} will change here only: you can only view ${o.name}, which has the other half.', true)
            : ('${_count(o.transfers, 'transfer')} will change in ${o.name} too, which has the other half.', false),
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
      AccountState.missing => ('Not $onThisDevice', c.inText),
      AccountState.same => ('The same', c.muted),
      AccountState.newer => ('Newer $onThisDevice', warnColor(context)),
      AccountState.older => ('Newer in the backup', c.inText),
      AccountState.deleted => ('Deleted $onThisDevice', c.outText),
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
