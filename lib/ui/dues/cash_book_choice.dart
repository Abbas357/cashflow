import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/models.dart';
import '../../state/ledger_controller.dart';

/// Why no cash book is offered: there is [none], or none in the currency of the account.
String noCashBook(BuildContext context, String none, {bool shops = true}) =>
    context.read<LedgerController>().writableCashBooks.any((a) => shops || a.type == AccountType.expense)
    ? 'Your cash books are in another currency than this account.'
    : none;

/// "Also record as Cash In or Cash Out": the money is written as an ordinary line in a cash book too.
class CashBookChoice extends StatelessWidget {
  final bool record;
  final Account? book;
  final List<Account> books;
  final ValueChanged<bool> onRecord;
  final ValueChanged<Account> onBook;

  /// Money in: a Cash In line, else a Cash Out line.
  final bool cashIn;

  /// What to say when there is no cash book to write in.
  final String none;

  /// In place of the usual words, for what writes more than one line.
  final (String title, String under)? words;

  const CashBookChoice({
    super.key,
    required this.record,
    required this.book,
    required this.books,
    required this.onRecord,
    required this.onBook,
    required this.none,
    this.cashIn = false,
    this.words,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final held = book == null || books.any((a) => a.id == book!.id);
    final on = record && books.isNotEmpty && held;
    if (!held) {
      // The chosen book became view only, or is in another currency now. The switch goes off, so that no line is written in a book nobody chose.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        if (record) onRecord(false);
        if (books.isNotEmpty) onBook(books.first);
      });
    }
    final tone = cashIn ? c.inText : c.outText;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: on ? tone.withValues(alpha: 0.5) : c.hairline),
        borderRadius: BorderRadius.circular(AppTheme.radius),
      ),
      child: Column(
        children: [
          SwitchListTile(
            value: on,
            onChanged: books.isEmpty ? null : onRecord,
            secondary: Icon(Icons.menu_book_outlined, color: on ? tone : c.muted),
            title: Text(words?.$1 ?? (cashIn ? 'Also record as Cash In' : 'Also record as Cash Out')),
            subtitle: Text(
              books.isEmpty ? noCashBook(context, none) : (words?.$2 ?? 'An ordinary line in a cash book. Taking it back here takes the line away too.'),
              style: t.bodySmall,
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radius)),
          ),
          if (on)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: DropdownButtonFormField<String>(
                key: ValueKey(book?.id),
                initialValue: book?.id,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'In the cash book'),
                items: [
                  for (final a in books) DropdownMenuItem(value: a.id, child: Text(a.name, overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (id) => onBook(books.firstWhere((a) => a.id == id)),
              ),
            ),
        ],
      ),
    );
  }
}
