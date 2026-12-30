import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../data/repositories/ledger_repository.dart' show DeletedEntry;
import '../../state/ledger_controller.dart';
import '../widgets/common.dart';
import '../widgets/entry_tile.dart';
import '../widgets/lazy_rows.dart';

/// The open cash book's entries of the last 30 days that were deleted, each with a way back.
class RecentlyDeletedPage extends StatefulWidget {
  const RecentlyDeletedPage({super.key});

  static const days = 30;

  @override
  State<RecentlyDeletedPage> createState() => _RecentlyDeletedPageState();
}

class _RecentlyDeletedPageState extends State<RecentlyDeletedPage> {
  late final LedgerController _ledger = context.read<LedgerController>();
  late final Account _account = _ledger.current!;
  List<DeletedEntry>? _list;
  int _seen = -1;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _ledger.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    _ledger.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final revision = _ledger.revision;
    if (_seen == revision) return;
    _seen = revision;
    final since = DateTime.now().subtract(const Duration(days: RecentlyDeletedPage.days));
    final list = await _ledger.repo.deletedEntries(_account.id, since: since);
    if (mounted && _seen == revision) setState(() => _list = list);
  }

  Future<void> _putBack(Entry e) async {
    setState(() => _busy = true);
    try {
      await _ledger.restoreEntry(e);
      if (mounted) toast(context, e.transferId == null ? 'Entry put back' : 'Transfer put back');
    } on ViewOnly catch (e) {
      if (mounted) toast(context, '$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final list = _list;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [const Text('Recently deleted'), Text(_account.name, style: t.labelSmall)],
        ),
      ),
      body: list == null
          ? const Center(child: CircularProgressIndicator())
          : list.isEmpty
          ? const EmptyState(
              icon: Icons.restore_from_trash_outlined,
              title: 'Nothing was deleted',
              message: 'An entry you delete stays here for ${RecentlyDeletedPage.days} days, so you can put it back.',
            )
          : LazyList(
              padding: const EdgeInsets.all(16).clearOfSystemBars(context),
              head: [
                Text(
                  'Entries deleted in the last ${RecentlyDeletedPage.days} days. Put back returns one just as it was.',
                  style: t.bodyMedium,
                ),
                const SizedBox(height: 12),
              ],
              count: list.length,
              row: (context, i) => CardRow(
                index: i,
                count: list.length,
                divider: Divider(height: 1, color: context.cash.hairline),
                child: _Row(list[i], onPutBack: _busy ? null : () => _putBack(list[i].entry)),
              ),
            ),
    );
  }
}

class _Row extends StatelessWidget {
  final DeletedEntry deleted;
  final VoidCallback? onPutBack;

  const _Row(this.deleted, {required this.onPutBack});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    // Someone without a name writes as 'You'.
    final by = deleted.by.isEmpty || deleted.by == 'You' ? 'you' : deleted.by;
    return Column(
      children: [
        EntryTile(entry: deleted.entry, showDate: true, veil: false),
        Padding(
          padding: const EdgeInsets.fromLTRB(70, 0, 8, 8),
          child: Row(
            children: [
              Expanded(child: Text('Deleted by $by\n${Fmt.stamp(deleted.at)}', style: t.bodySmall)),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: onPutBack,
                icon: const Icon(Icons.undo_rounded, size: 18),
                label: const Text('Put back'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
