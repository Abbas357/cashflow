import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/utils/formatters.dart';
import '../data/models/models.dart';
import '../data/repositories/todo_repository.dart';
import '../l10n/bills_texts.dart';
import '../l10n/shared_texts.dart';
import '../state/ledger_controller.dart';
import '../state/settings_controller.dart';
import '../state/todo.dart';
import 'notifier.dart';

/// In a shared account: what someone else finished, told once on this device when it arrives.
class TodoNotices {
  final LedgerController ledger;
  final SettingsController settings;

  TodoNotices(this.ledger, this.settings);

  int _seen = -1;
  Timer? _soon;

  void start() {
    ledger.addListener(_onChange);
    _onChange();
  }

  void _onChange() {
    if (ledger.loading || _seen == ledger.revision) return;
    _seen = ledger.revision;
    _soon?.cancel();
    _soon = Timer(const Duration(seconds: 2), check);
  }

  Future<void> check() async {
    try {
      await billsTexts.follow();
      final repo = TodoRepository(ledger.repo);
      final told = settings.todoTold;
      final now = <String>{};
      final say = <(String, String, String?)>[];
      for (final a in await ledger.repo.accounts()) {
        if (a.type != AccountType.bills || !a.isShared) continue;
        final book = TodoBook.of(await repo.read(a.id), await ledger.repo.people(accountId: a.id));
        final (seen, news) = finishedByOthers(a.id, book, told, me: ledger.repo.actor.id);
        now.addAll(seen);
        if (news.isEmpty) continue;
        final names = {for (final m in await ledger.repo.members(a.id)) m.userId: m.label.trim()};
        final byWho = <String, List<TodoState>>{};
        for (final s in news) {
          (byWho[names[s.item.finishedBy] ?? ''] ??= []).add(s);
        }
        for (final MapEntry(key: who, value: states) in byWho.entries) {
          final text = Fmt.inBook(settings.currencyOf(a).symbol, () => finishedText(who.isEmpty ? texts.someone : who, states));
          say.add((a.name, text, states.length == 1 ? thingAddress(a.id, states.single.id) : null));
        }
      }
      if (!setEquals(now, told)) await settings.setTodoTold(now);
      if (!settings.notifyChanges) return;
      for (final (title, body, address) in say) {
        await Notifier.show(title, body, address: address);
      }
    } catch (e) {
      debugPrint('Cash Flow: could not check what others finished: $e');
    }
  }
}
