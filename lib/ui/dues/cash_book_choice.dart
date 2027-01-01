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

/// For a form with one [CashBookChoice]: on with the cash book used last, off when the last one was not recorded.
mixin CashBookMemory<T extends StatefulWidget> on State<T> {
  bool _record = false;
  bool _chosen = false;
  Account? _book;

  List<Account> get cashBooks;

  /// Where the money is written too, or null.
  Account? get cashBook => _record ? _book ?? cashBooks.firstOrNull : null;

  Future<void> rememberBook(Future<Account?> last) async {
    final book = await last;
    // Tapped before this was read: that stands.
    if (!mounted || _chosen) return;
    setState(() {
      _book = book ?? cashBooks.firstOrNull;
      _record = book != null;
    });
  }

  Widget cashBookChoice({bool cashIn = false, String? none, (String, String)? words}) => CashBookChoice(
    record: _record,
    book: _book,
    books: cashBooks,
    cashIn: cashIn,
    none: none ?? texts.cashBookNone,
    words: words,
    onRecord: (v) => setState(() {
      _chosen = true;
      _record = v;
      _book ??= cashBooks.firstOrNull;
    }),
    onBook: (a) => setState(() => _book = a),
  );
}

/// Where the line of a payment is: the cash book's name, whether it was deleted there, and the book's id.
typedef BookLine = (String, bool, String);

/// Under a payment that wrote a line.
class CashLineText extends StatelessWidget {
  final BookLine line;
  final bool cashIn;

  const CashLineText(this.line, {super.key, this.cashIn = false});

  static String of(BookLine line, {bool cashIn = false}) => switch ((cashIn, line.$2)) {
    (true, false) => texts.cashLineIn(line.$1),
    (true, true) => texts.cashLineInGone(line.$1),
    (false, false) => texts.cashLineOut(line.$1),
    (false, true) => texts.cashLineOutGone(line.$1),
  };

  @override
  Widget build(BuildContext context) => Text(
    of(line, cashIn: cashIn),
    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: context.cash.muted),
  );
}

/// What becomes of the line when its payment is taken back, for the question before it. Null when there is none to say.
String? cashLineAfter(BookLine? line, {required bool goes, bool cashIn = false}) => line == null || line.$2
    ? null
    : cashIn
    ? (goes ? texts.cashLineInGoes(line.$1) : texts.cashLineInStays(line.$1))
    : (goes ? texts.cashLineOutGoes(line.$1) : texts.cashLineOutStays(line.$1));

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
