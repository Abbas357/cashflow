import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/models.dart';
import '../../l10n/shared_texts.dart';
import '../../state/ledger_controller.dart';

/// Why no cash book is offered: there is [none], or none in the currency of the account.
String noCashBook(BuildContext context, String none, {bool shops = true}) =>
    context.read<LedgerController>().writableCashBooks.any((a) => shops || a.type == AccountType.expense)
    ? texts.cashBookOtherCurrency
    : none;

/// What a form holds for a [CashBookChoice].
class CashBookPick {
  bool record = false;
  Account? book;
  bool _touched = false;

  /// On with the cash book used last, off when the last payment was not written in one. It may be read late: what was chosen by then stays.
  void start(Account? last, List<Account> books) {
    if (_touched) return;
    book = last ?? books.firstOrNull;
    record = last != null;
  }

  /// Where to write the line; null for none.
  Account? chosen(List<Account> books) => record ? books.where((a) => a.id == book?.id).firstOrNull : null;

  Widget choice(
    List<Account> books, {
    required String none,
    required StateSetter setState,
    bool cashIn = false,
    (String title, String under)? words,
  }) => CashBookChoice(
    record: record,
    book: book,
    books: books,
    cashIn: cashIn,
    none: none,
    words: words,
    onRecord: (v) => setState(() {
      _touched = true;
      record = v;
      book ??= books.firstOrNull;
    }),
    onBook: (a) => setState(() {
      _touched = true;
      book = a;
    }),
  );
}

/// Under a payment: the line it wrote in a cash book, or that it was deleted there.
class CashBookLineText extends StatelessWidget {
  final (String book, bool gone, String id) line;
  final bool cashIn;

  const CashBookLineText(this.line, {super.key, this.cashIn = false});

  @override
  Widget build(BuildContext context) {
    final side = cashIn ? 'in' : 'out';
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        line.$2 ? texts.cashBookLineGone(side, line.$1) : texts.cashBookLine(side, line.$1),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: context.cash.muted),
      ),
    );
  }
}

/// The same after the date of a payment in a list.
String cashBookRowText((String book, bool gone, String id) line) =>
    line.$2 ? texts.cashBookRowGone(line.$1) : texts.cashBookRow(line.$1);

/// [question], and what becomes of the [line] when the payment goes.
String takingBack(String question, (String book, bool gone, String id)? line, {required bool canTake, bool cashIn = false}) {
  if (line == null || line.$2) return question;
  final side = cashIn ? 'in' : 'out';
  return '$question ${canTake ? texts.cashBookLineTaken(side, line.$1) : texts.cashBookLineStays(side, line.$1)}';
}

/// [question], and that the lines of [payments] stay in the cash books, if they have any.
String leavingLines(String question, Map<String, (String book, bool gone, String id)> lines, Iterable<String> payments) =>
    payments.any((p) => lines[p]?.$2 == false) ? '$question ${texts.cashBookLinesStay}' : question;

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
            // On a narrow phone the words need its room.
            secondary: MediaQuery.sizeOf(context).width < 360 ? null : Icon(Icons.menu_book_outlined, color: on ? tone : c.muted),
            title: Text(words?.$1 ?? (cashIn ? texts.cashBookAlsoIn : texts.cashBookAlsoOut)),
            subtitle: Text(
              books.isEmpty ? noCashBook(context, none) : (words?.$2 ?? texts.cashBookAlsoText),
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
                decoration: InputDecoration(labelText: texts.cashBookIn),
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
