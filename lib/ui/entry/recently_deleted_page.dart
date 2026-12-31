import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../data/repositories/ledger_repository.dart' show DeletedEntry;
import '../../l10n/shared_texts.dart';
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
      if (mounted) toast(context, e.transferId == null ? texts.entryPutBack : texts.transferPutBack);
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
          children: [Text(texts.recentlyDeleted), Text(_account.name, style: t.labelSmall)],
        ),
      ),
      body: list == null
          ? const Center(child: CircularProgressIndicator())
          : list.isEmpty
          ? EmptyState(
              icon: Icons.restore_from_trash_outlined,
              title: texts.deletedNone,
              message: texts.deletedNoneText(RecentlyDeletedPage.days),
            )
          : LazyList(
              padding: const EdgeInsets.all(16).clearOfSystemBars(context),
              head: [
                Text(
                  texts.deletedText(RecentlyDeletedPage.days),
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

    final at = Fmt.stamp(deleted.at);
    final by = deleted.by.isEmpty || deleted.by == namelessYou ? texts.deletedByYou(at) : texts.deletedBy(deleted.by, at);
    return Column(
      children: [
        EntryTile(entry: deleted.entry, showDate: true, veil: false),
        Padding(
          padding: const EdgeInsets.fromLTRB(70, 0, 8, 8),
          child: Row(
            children: [
              Expanded(child: Text(by, style: t.bodySmall)),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: onPutBack,
                icon: const Icon(Icons.undo_rounded, size: 18),
                label: Text(texts.putBack),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
