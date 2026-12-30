import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/models.dart';
import '../../data/repositories/category_repository.dart';
import '../../state/ledger_controller.dart';

/// Cash books only: other account types are left out.
class AllData {
  final List<Account> accounts;
  final List<Entry> entries;

  /// By entry.
  final Map<String, CashCategory> categories;

  const AllData(this.accounts, this.entries, [this.categories = const {}]);

  Map<String, Account> get byId => {for (final a in accounts) a.id: a};

  List<Entry> of(String? accountId) =>
      accountId == null ? entries : entries.where((e) => e.accountId == accountId).toList();

  /// Only the books in the currency of the open account: amounts in two currencies are never added together.
  AllData inOpenCurrency(LedgerController ledger) {
    final code = ledger.openCurrency.code;
    final some = [for (final a in accounts) if (ledger.settings.currencyOf(a).code == code) a];
    if (some.length == accounts.length) return this;
    final ids = {for (final a in some) a.id};
    return AllData(some, [for (final e in entries) if (ids.contains(e.accountId)) e], categories);
  }
}

class AllDataBuilder extends StatefulWidget {
  final Widget Function(BuildContext context, AllData data) builder;

  const AllDataBuilder({super.key, required this.builder});

  @override
  State<AllDataBuilder> createState() => _AllDataBuilderState();
}

class _AllDataBuilderState extends State<AllDataBuilder> {
  AllData? _data;
  int _seen = -1;

  Future<void> _load(LedgerController ledger) async {
    final accounts = (await ledger.repo.accounts()).where((a) => a.isCashBook).toList();
    final entries = await ledger.repo.entries();
    final categories = await CategoryRepository(ledger.repo).byEntry();
    final ids = accounts.map((a) => a.id).toSet();
    if (mounted) {
      setState(() => _data = AllData(accounts, entries.where((e) => ids.contains(e.accountId)).toList(), categories));
    }
  }

  @override
  Widget build(BuildContext context) {
    final revision = context.select<LedgerController, int>((l) => l.revision);
    if (_seen != revision) {
      _seen = revision;
      _load(context.read<LedgerController>());
    }
    final d = _data;
    if (d == null) return const Center(child: CircularProgressIndicator());
    return widget.builder(context, d);
  }
}

/// False while an account of another type is open: a cash book report has nothing of that account, so it shows every cash book.
bool cashBookOpen(BuildContext context) =>
    context.select<LedgerController, bool>((l) => l.current?.isCashBook ?? true);

/// Says so on a cash book report opened, by its address, while an account of another type is open.
class AllCashBooksNotice extends StatelessWidget {
  const AllCashBooksNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final other = context.select<LedgerController, (String, String?)?>((l) {
      final a = l.current;
      return a == null || a.isCashBook ? null : (a.name, a.type?.label);
    });
    if (other == null) return const SizedBox.shrink();
    final (name, type) = other;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ReportNotice(
        'Showing all cash books. This page has nothing of $name, '
        'which is ${type == null ? 'not a cash book' : 'a $type account'}.',
      ),
    );
  }
}

class ReportNotice extends StatelessWidget {
  final String text;

  const ReportNotice(this.text, {super.key});

  /// The books that are in another currency than the open account, or null when there is none.
  static String? leftOut(LedgerController ledger, AllData all) {
    final n = all.accounts.length - all.inOpenCurrency(ledger).accounts.length;
    if (n == 0) return null;
    return 'Totals are in ${ledger.openCurrency.code} only. $n ${n == 1 ? 'book in another currency is' : 'books in another currency are'} left out of them.';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 20, color: scheme.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

class ScopePicker extends StatelessWidget {
  final bool allAccounts;
  final ValueChanged<bool> onChanged;

  const ScopePicker({super.key, required this.allAccounts, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    if (!cashBookOpen(context)) return const AllCashBooksNotice();
    final name = context.select<LedgerController, String>((l) => l.current?.name ?? 'This account');
    return SegmentedButton<bool>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(value: false, label: Text(name, overflow: TextOverflow.ellipsis)),
        const ButtonSegment(value: true, label: Text('All accounts')),
      ],
      selected: {allAccounts},
      onSelectionChanged: (s) => onChanged(s.first),
    );
  }
}
