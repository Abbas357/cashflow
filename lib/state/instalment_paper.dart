import '../core/utils/formatters.dart';
import '../core/utils/id_card.dart';
import '../l10n/instalments_texts.dart';
import '../l10n/shared_texts.dart';
import '../services/receipt.dart' show receiptNumber;
import 'how_to_pay.dart';
import 'instalments.dart';
import 'sheet.dart';
import '../data/models/models.dart';

export 'sheet.dart';

List<String> _given(List<String> lines) => [for (final l in lines) if (l.trim().isNotEmpty) l.trim()];

SheetHead _head(InstalmentSettings s, String shop) => SheetHead(shop, _given([s.address, s.phone]));

SheetRow _row(String label, String value, {String under = '', bool strong = false}) => (label: label, under: under, value: value, strong: strong);

List<SheetPart> _footer(InstalmentSettings s) => s.footer.trim().isEmpty ? const [] : [const SheetRule(), SheetNote(s.footer.trim())];

String _nextText(PlanLine l, SharedTexts say) => [Fmt.day(l.day), Fmt.money(l.left)].join(say.comma);

String _method(PayMethod m, SharedTexts say) => switch (m) {
  PayMethod.cash => say.methodCash,
  PayMethod.card => say.methodCard,
  PayMethod.bank => say.methodBank,
  PayMethod.wallet => say.methodWallet,
};

String receiptKind(PlanReceipt r, {InstalmentsTexts? texts}) {
  final words = texts ?? instalmentsWords;
  return switch (r.kind) {
    PlanMoneyKind.advance => words.advance,
    PlanMoneyKind.back => words.paperGivenBack,
    _ => r.plan.collecting ? words.receipt : words.payment,
  };
}

String receiptWho(PlanReceipt r, {InstalmentsTexts? texts}) {
  final words = texts ?? instalmentsWords;
  return r.plan.collecting == (r.kind != PlanMoneyKind.back) ? words.receivedFromName(r.plan.name) : words.paidToName(r.plan.name);
}

/// How to pay goes only on what I collect, while something is left to pay after this receipt.
bool _asks(PlanReceipt r) => r.plan.collecting && r.kind != PlanMoneyKind.back && r.leftAfter >= 0.005;

/// For the other person: never an identity card number.
Sheet planReceipt(PlanReceipt r, InstalmentSettings s, {required String shop, PayDetails? pay, InstalmentsTexts? texts, SharedTexts? say}) {
  final words = texts ?? instalmentsWords;
  final shared = say ?? sharedTexts.now;
  final p = r.plan;
  return Sheet(
    texts: shared,
    kind: receiptKind(r, texts: words),
    number: receiptNumber(r.id),
    parts: [
      _head(s, shop),
      const SheetRule(),
      SheetTitle(Fmt.money(r.amount), under: receiptWho(r, texts: words)),
      SheetFacts([
        (shared.date, Fmt.day(r.at)),
        (words.paidBy, _method(r.first.method, shared)),
        if (p.plan.item.trim().isNotEmpty) (shared.receiptForLabel, p.plan.item.trim()),
        if (p.plan.serial.trim().isNotEmpty) (words.serialNumber, p.plan.serial.trim()),
        if (r.kind != PlanMoneyKind.back) (words.pays, r.paidIn(words, shared)),
        if (r.first.note.trim().isNotEmpty) (words.note, r.first.note.trim()),
      ]),
      if (r.kind != PlanMoneyKind.back) ...[
        const SheetRule(),
        SheetSums([
          _row(words.price, Fmt.money(p.plan.price)),
          if (r.discount >= 0.005) _row(words.discount, '-${Fmt.money(r.discount)}'),
          _row(words.leftToPay, r.leftAfter >= 0.005 ? Fmt.money(r.leftAfter) : words.paperAllPaid, strong: true),
        ]),
        if (r.nextAfter case final next?) SheetFacts([(words.nextDue, _nextText(next, shared))]),
      ],
      if (_asks(r) && pay != null) ...[const SheetRule(), SheetPay(pay)],
      ..._footer(s),
    ],
  );
}

/// The same as a message.
String receiptText(PlanReceipt r, InstalmentSettings s, {required String shop, PayDetails? pay, InstalmentsTexts? texts, SharedTexts? say}) {
  final words = texts ?? instalmentsWords;
  final shared = say ?? sharedTexts.now;
  final line = shared.labelled;
  final text = [
    shop,
    shared.receiptHead(receiptKind(r, texts: words), receiptNumber(r.id), Fmt.dayShort(r.at)),
    '',
    line(receiptWho(r, texts: words), Fmt.money(r.amount)),
    if (r.plan.plan.item.trim().isNotEmpty) line(shared.receiptForLabel, r.plan.plan.item.trim()),
    if (r.kind != PlanMoneyKind.back) ...[
      line(words.pays, r.paidIn(words, shared)),
      if (r.discount >= 0.005) line(words.discount, Fmt.money(r.discount)),
      line(words.leftToPay, r.leftAfter >= 0.005 ? Fmt.money(r.leftAfter) : words.paperAllPaidInside),
      if (r.nextAfter case final next?) line(words.nextDue, _nextText(next, shared)),
    ],
    if (s.footer.trim().isNotEmpty) ...['', s.footer.trim()],
  ].join('\n');
  return withHowToPay(text, _asks(r) ? pay : null, say: shared);
}

/// A long table goes on over as many pages as it needs, so that a drawn page stays readable.
List<List<List<String>>> _split(List<List<String>> rows, int first, int next) {
  final out = [rows.take(first).toList()];
  for (var i = first; i < rows.length; i += next) {
    out.add(rows.skip(i).take(next).toList());
  }
  return out;
}

/// The only paper with whole identity card numbers: it is signed (decision 29).
List<Sheet> agreementPapers(PlanState p, InstalmentSettings s, {required String shop, String? country, InstalmentsTexts? texts, SharedTexts? say}) {
  final words = texts ?? instalmentsWords;
  final shared = say ?? sharedTexts.now;
  final plan = p.plan;
  SheetFacts person(String card, String phone, String address, String email) => SheetFacts([
    (words.paperCard, card.trim().isEmpty ? '-' : idCardText(card, country: country)),
    (shared.phone, phone.trim().isEmpty ? '-' : phone.trim()),
    (shared.address, address.trim().isEmpty ? '-' : address.trim()),
    if (email.trim().isNotEmpty) (shared.email, email.trim()),
  ]);
  List<SheetPart> party(String role, PartyState x) => [SheetTitle(x.name, under: role), person(x.card, x.phone, x.address, x.email)];
  final mine = [SheetTitle(shop, under: p.collecting ? words.seller : words.buyer), person(s.card, s.phone, s.address, '')];
  final other = party(p.collecting ? words.buyer : words.seller, p.other);

  final dues = p.dues;
  List<String> cells(int i) => i >= dues.length ? const ['', '', ''] : ['${i + 1}', Fmt.day(dues[i].day), Fmt.money(dues[i].amount)];
  // Two lists beside each other, read down the first and then the second.
  List<List<String>> beside(int from, int to) {
    final half = (to - from + 1) ~/ 2;
    return [for (var i = from; i < from + half; i++) [...cells(i), '', ...(i + half < to ? cells(i + half) : cells(dues.length))]];
  }

  final columns = <SheetColumn>[
    (label: words.paperNo, flex: 2, end: false),
    (label: words.dueDay, flex: 7, end: false),
    (label: shared.amount, flex: 5, end: true),
    (label: '', flex: 1, end: false),
    (label: words.paperNo, flex: 2, end: false),
    (label: words.dueDay, flex: 7, end: false),
    (label: shared.amount, flex: 5, end: true),
  ];
  const firstPage = 32, page = 80;
  final cuts = [0, for (var i = firstPage; i < dues.length; i += page) i, dues.length];
  final number = receiptNumber(p.id).substring(2);
  final sign = SheetSign([
    (role: p.collecting ? words.seller : words.buyer, name: shop),
    (role: p.collecting ? words.buyer : words.seller, name: p.name),
    for (final g in p.guarantors) (role: words.guarantor, name: g.name),
  ]);
  return [
    for (var i = 0; i + 1 < cuts.length; i++)
      Sheet(
        texts: shared,
        kind: words.paperAgreement,
        number: cuts.length > 2 ? words.paperNumberPage(number, i + 1, cuts.length - 1) : words.paperNumber(number),
        wide: true,
        parts: [
          if (i == 0) ...[
            SheetBeside(p.collecting ? [mine, other] : [other, mine]),
            if (p.guarantors.isNotEmpty) ...[
              const SheetRule(),
              SheetBeside([for (final g in p.guarantors) party(words.guarantor, g), if (p.guarantors.length == 1) const <SheetPart>[]]),
            ],
            const SheetRule(),
            SheetBeside([
              [
                SheetFacts([
                  (shared.receiptForLabel, plan.item.trim().isEmpty ? '-' : plan.item.trim()),
                  if (plan.serial.trim().isNotEmpty) (words.serialNumber, plan.serial.trim()),
                  (words.agreedOn, Fmt.day(plan.startOn)),
                ]),
              ],
              [
                SheetSums([
                  _row(words.price, Fmt.money(plan.price), strong: true),
                  _row(words.advance, plan.advance >= 0.005 ? Fmt.money(plan.advance) : words.paperNoAdvance),
                  _row(words.paperBy(dues.length), Fmt.money(amountOf([for (final d in dues) (day: d.day, amount: d.amount)]))),
                ]),
              ],
            ]),
            const SheetRule(),
          ],
          SheetTable(columns, beside(cuts[i], cuts[i + 1])),
          if (i + 2 == cuts.length) ...[
            if (plan.note.trim().isNotEmpty) SheetNote(plan.note.trim()),
            SheetNote(words.paperBuyerPays),
            sign,
            ..._footer(s),
          ],
        ],
      ),
  ];
}

/// Every due day and every payment: never an identity card number.
List<Sheet> statementPapers(PlanState p, InstalmentSettings s, {required String shop, PayDetails? pay, InstalmentsTexts? texts, SharedTexts? say}) {
  final words = texts ?? instalmentsWords;
  final shared = say ?? sharedTexts.now;
  final plan = p.plan;
  final asks = pay != null && p.collecting && p.left >= 0.005;
  final lines = <SheetColumn>[
    (label: words.instalment, flex: 6, end: false),
    (label: words.dueDay, flex: 7, end: false),
    (label: shared.amount, flex: 5, end: true),
    (label: words.donePaid, flex: 5, end: true),
    (label: words.left, flex: 5, end: true),
    (label: '', flex: 5, end: false),
  ];
  final paid = <SheetColumn>[
    (label: words.paperDay, flex: 6, end: false),
    (label: words.paperWhat, flex: 6, end: false),
    (label: words.paidBy, flex: 5, end: false),
    (label: words.pays, flex: 11, end: false),
    (label: shared.amount, flex: 5, end: true),
  ];
  final dues = [
    for (final l in p.lines)
      [
        l.nameIn(words),
        Fmt.day(l.day),
        Fmt.money(l.amount),
        Fmt.money(l.paid),
        plan.stopped ? '-' : Fmt.money(l.left),
        plan.stopped && !l.settled ? words.stopped : planMarkText(l.mark(p.today), shared),
      ],
  ];
  final money = [
    for (final r in p.receipts.reversed) ...[
      if (r.amount >= 0.005)
        [
          Fmt.dayShort(r.at),
          r.kind.labelIn(words),
          r.kind == PlanMoneyKind.charge ? '' : _method(r.first.method, shared),
          r.paidIn(words, shared),
          '${r.kind == PlanMoneyKind.back ? '-' : ''}${Fmt.money(r.amount)}',
        ],
      if (r.discount >= 0.005) [Fmt.dayShort(r.at), PlanMoneyKind.discount.labelIn(words), '', r.amount < 0.005 ? r.paidIn(words, shared) : '', Fmt.money(r.discount)],
    ],
  ];
  final head = <SheetPart>[
    _head(s, shop),
    const SheetRule(),
    SheetBeside([
      [
        SheetTitle(p.name, under: p.collecting ? words.buyer : words.seller),
        SheetFacts([
          if (plan.item.trim().isNotEmpty) (shared.receiptForLabel, plan.item.trim()),
          if (plan.serial.trim().isNotEmpty) (words.serialNumber, plan.serial.trim()),
          (words.agreedOn, Fmt.day(plan.startOn)),
          (words.state, shared.labelled(p.status.labelIn(words, shared), p.statusIn(words, shared))),
        ]),
      ],
      [
        SheetSums([
          _row(words.price, Fmt.money(plan.price)),
          if (p.charges >= 0.005) _row(words.lateCharges, Fmt.money(p.charges)),
          if (p.discount >= 0.005) _row(words.discount, '-${Fmt.money(p.discount)}'),
          _row(p.side.doneIn(words), Fmt.money(p.moved), under: plan.advance >= 0.005 ? words.paperWithAdvance(Fmt.money(plan.advance)) : ''),
          if (p.givenBack >= 0.005) _row(words.givenBack, Fmt.money(p.givenBack)),
          _row(words.leftToPay, plan.stopped || p.left < 0.005 ? shared.receiptNothing : Fmt.money(p.left), strong: true),
        ]),
      ],
    ]),
    const SheetRule(),
    if (asks) ...[SheetPay(pay), const SheetRule()],
  ];
  // How to pay takes the room of some rows.
  final first = asks ? 24 - pay.rows : 24;
  const page = 34;
  final pages = <List<SheetPart>>[
    for (final (i, rows) in _split(dues, first, page).indexed) [if (i == 0) ...head, SheetTable(lines, rows)],
  ];
  // The payments start on the last page of the days while there is room for them, else on their own.
  final used = dues.length <= first ? dues.length + (page - first) : (dues.length - first - 1) % page + 1;
  final room = page - used - 2;
  if (money.isNotEmpty) {
    final parts = _split(money, room >= 4 ? room : 0, page);
    for (final (i, rows) in parts.indexed) {
      if (rows.isEmpty) continue;
      final table = [if (i == 0 || parts.first.isEmpty && i == 1) SheetTitle(words.payments), SheetTable(paid, rows)];
      i == 0 ? pages.last.addAll(table) : pages.add(table);
    }
  }
  pages.last.addAll(_footer(s));
  return [
    for (final (i, parts) in pages.indexed)
      Sheet(
        texts: shared,
        kind: words.statement,
        number: pages.length > 1 ? words.paperDatePage(Fmt.dayShort(p.today), i + 1, pages.length) : Fmt.dayShort(p.today),
        wide: true,
        parts: parts,
      ),
  ];
}

String planMarkText(MonthMark mark, SharedTexts say) => switch (mark) {
  MonthMark.paid => say.paid,
  MonthMark.part => say.partPaid,
  MonthMark.late => say.late,
  MonthMark.due => say.dueToday,
  MonthMark.upcoming => say.toCome,
};
