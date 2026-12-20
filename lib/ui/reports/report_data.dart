import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/models.dart';
import '../../state/ledger_controller.dart';

/// Cash books only: other account types are left out.
class AllData {
  final List<Account> accounts;
  final List<Entry> entries;

  const AllData(this.accounts, this.entries);

  Map<String, Account> get byId => {for (final a in accounts) a.id: a};

  List<Entry> of(String? accountId) =>
      accountId == null ? entries : entries.where((e) => e.accountId == accountId).toList();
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
    final ids = accounts.map((a) => a.id).toSet();
    if (mounted) {
      setState(() => _data = AllData(accounts, entries.where((e) => ids.contains(e.accountId)).toList()));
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

class ScopePicker extends StatelessWidget {
  final bool allAccounts;
  final ValueChanged<bool> onChanged;

  const ScopePicker({super.key, required this.allAccounts, required this.onChanged});

  @override
  Widget build(BuildContext context) {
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
