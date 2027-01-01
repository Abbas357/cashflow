import '../core/utils/formatters.dart';
import '../core/utils/id_card.dart';
import '../services/receipt.dart' show receiptNumber;
import 'instalments.dart';
import 'sheet.dart';
import '../data/models/models.dart';
import '../l10n/instalments_texts.dart';
import '../l10n/shared_texts.dart';

export 'sheet.dart';

List<String> _given(List<String> lines) => [for (final l in lines) if (l.trim().isNotEmpty) l.trim()];

SheetHead _head(InstalmentSettings s, String shop) => SheetHead(shop, _given([s.address, s.phone]));

SheetRow _row(String label, String value, {String under = '', bool strong = false}) => (label: label, under: under, value: value, strong: strong);

List<SheetPart> _footer(InstalmentSettings s) => s.footer.trim().isEmpty ? const [] : [const SheetRule(), SheetNote(s.footer.trim())];

String _nextText(PlanLine l, SharedTexts say) => [Fmt.day(l.day), Fmt.money(l.left)].join(say.comma);

String receiptKind(PlanReceipt r, [InstalmentsTexts? texts]) {
  final t = texts ?? instalmentsWords;
  return switch (r.kind) {
    PlanMoneyKind.advance => t.advance,
    PlanMoneyKind.back => t.kindBack,
    _ => r.plan.collecting ? t.kindReceipt : t.kindPayment,
  };
}

String receiptWho(PlanReceipt r, [InstalmentsTexts? texts]) {
  final t = texts ?? instalmentsWords;
  return r.plan.collecting == (r.kind != PlanMoneyKind.back) ? t.whoReceived(r.plan.name) : t.whoPaid(r.plan.name);
}

/// For the other person: never an identity card number.
Sheet planReceipt(PlanReceipt r, InstalmentSettings s, {required String shop, InstalmentsTexts? texts, SharedTexts? say}) {
  final t = texts ?? instalmentsWords;
  final shared = say ?? sharedTexts.now;
  final p = r.plan;
  return Sheet(
    texts: shared,
    kind: receiptKind(r, t),
    number: receiptNumber(r.id),
    parts: [
      _head(s, shop),
      const SheetRule(),
      SheetTitle(Fmt.money(r.amount), under: receiptWho(r, t)),
      SheetFacts([
        (shared.date, Fmt.day(r.at)),
        (t.methodTitle, r.first.method.label),
        if (p.plan.item.trim().isNotEmpty) (shared.receiptForLabel, p.plan.item.trim()),
        if (p.plan.serial.trim().isNotEmpty) (t.serialNumber, p.plan.serial.trim()),
        if (r.kind != PlanMoneyKind.back) (t.pays, r.paidIn(t, shared)),
        if (r.first.note.trim().isNotEmpty) (t.noteTitle, r.first.note.trim()),
      ]),
      if (r.kind != PlanMoneyKind.back) ...[
        const SheetRule(),
        SheetSums([
          _row(t.price, Fmt.money(p.plan.price)),
          if (r.discount >= 0.005) _row(t.discount, '-${Fmt.money(r.discount)}'),
          _row(t.leftToPay, r.leftAfter >= 0.005 ? Fmt.money(r.leftAfter) : t.nothingAllPaid, strong: true),
        ]),
        if (r.nextAfter case final next?) SheetFacts([(t.nextDue, _nextText(next, shared))]),
      ],
      ..._footer(s),
    ],
  );
}

/// The same as a message.
String receiptText(PlanReceipt r, InstalmentSettings s, {required String shop, InstalmentsTexts? texts, SharedTexts? say}) {
  final t = texts ?? instalmentsWords;
  final shared = say ?? sharedTexts.now;
  final line = shared.labelled;
  return [
    shop,
    shared.receiptHead(receiptKind(r, t), receiptNumber(r.id), Fmt.dayShort(r.at)),
    '',
    line(receiptWho(r, t), Fmt.money(r.amount)),
    if (r.plan.plan.item.trim().isNotEmpty) line(shared.receiptForLabel, r.plan.plan.item.trim()),
    if (r.kind != PlanMoneyKind.back) ...[
      line(t.pays, r.paidIn(t, shared)),
      if (r.discount >= 0.005) line(t.discount, Fmt.money(r.discount)),
      line(t.leftToPay, r.leftAfter >= 0.005 ? Fmt.money(r.leftAfter) : t.nothingAllPaidInside),
      if (r.nextAfter case final next?) line(t.nextDue, _nextText(next, shared)),
    ],
    if (s.footer.trim().isNotEmpty) ...['', s.footer.trim()],
  ].join('\n');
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
List<Sheet> agreementPapers(
  PlanState p,
  InstalmentSettings s, {
  required String shop,
  String? country,
  InstalmentsTexts? texts,
  SharedTexts? say,
}) {
  final t = texts ?? instalmentsWords;
  final shared = say ?? sharedTexts.now;
  final plan = p.plan;
  SheetFacts person(String card, String phone, String address, String email) => SheetFacts([
    (t.idCard, card.trim().isEmpty ? '-' : idCardText(card, country: country)),
    (shared.phone, phone.trim().isEmpty ? '-' : phone.trim()),
    (shared.address, address.trim().isEmpty ? '-' : address.trim()),
    if (email.trim().isNotEmpty) (shared.email, email.trim()),
  ]);
  List<SheetPart> party(String role, PartyState x) => [SheetTitle(x.name, under: role), person(x.card, x.phone, x.address, x.email)];
  final mine = [SheetTitle(shop, under: p.collecting ? t.seller : t.buyer), person(s.card, s.phone, s.address, '')];
  final other = party(p.collecting ? t.buyer : t.seller, p.other);

  final dues = p.dues;
  List<String> cells(int i) => i >= dues.length ? const ['', '', ''] : ['${i + 1}', Fmt.day(dues[i].day), Fmt.money(dues[i].amount)];
  // Two lists beside each other, read down the first and then the second.
  List<List<String>> beside(int from, int to) {
    final half = (to - from + 1) ~/ 2;
    return [for (var i = from; i < from + half; i++) [...cells(i), '', ...(i + half < to ? cells(i + half) : cells(dues.length))]];
  }

  final columns = <SheetColumn>[
    (label: t.columnNumber, flex: 2, end: false),
    (label: t.dueDay, flex: 7, end: false),
    (label: shared.amount, flex: 5, end: true),
    (label: '', flex: 1, end: false),
    (label: t.columnNumber, flex: 2, end: false),
    (label: t.dueDay, flex: 7, end: false),
    (label: shared.amount, flex: 5, end: true),
  ];
  const firstPage = 32, page = 80;
  final cuts = [0, for (var i = firstPage; i < dues.length; i += page) i, dues.length];
  final number = t.agreementNumber(receiptNumber(p.id).substring(2));
  final sign = SheetSign([
    (role: p.collecting ? t.seller : t.buyer, name: shop),
    (role: p.collecting ? t.buyer : t.seller, name: p.name),
    for (final g in p.guarantors) (role: t.guarantor, name: g.name),
  ]);
  return [
    for (var i = 0; i + 1 < cuts.length; i++)
      Sheet(
        texts: shared,
        kind: t.agreementTitle,
        number: cuts.length > 2 ? t.pageOf(number, i + 1, cuts.length - 1) : number,
        wide: true,
        parts: [
          if (i == 0) ...[
            SheetBeside(p.collecting ? [mine, other] : [other, mine]),
            if (p.guarantors.isNotEmpty) ...[
              const SheetRule(),
              SheetBeside([for (final g in p.guarantors) party(t.guarantor, g), if (p.guarantors.length == 1) const <SheetPart>[]]),
            ],
            const SheetRule(),
            SheetBeside([
              [
                SheetFacts([
                  (shared.receiptForLabel, plan.item.trim().isEmpty ? '-' : plan.item.trim()),
                  if (plan.serial.trim().isNotEmpty) (t.serialNumber, plan.serial.trim()),
                  (t.agreedOn, Fmt.day(plan.startOn)),
                ]),
              ],
              [
                SheetSums([
                  _row(t.price, Fmt.money(plan.price), strong: true),
                  _row(t.advance, plan.advance >= 0.005 ? Fmt.money(plan.advance) : t.advanceNone),
                  _row(t.byInstalments(dues.length), Fmt.money(amountOf([for (final d in dues) (day: d.day, amount: d.amount)]))),
                ]),
              ],
            ]),
            const SheetRule(),
          ],
          SheetTable(columns, beside(cuts[i], cuts[i + 1])),
          if (i + 2 == cuts.length) ...[
            if (plan.note.trim().isNotEmpty) SheetNote(plan.note.trim()),
            SheetNote(t.signText),
            sign,
            ..._footer(s),
          ],
        ],
      ),
  ];
}

/// Every due day and every payment: never an identity card number.
List<Sheet> statementPapers(PlanState p, InstalmentSettings s, {required String shop, InstalmentsTexts? texts, SharedTexts? say}) {
  final t = texts ?? instalmentsWords;
  final shared = say ?? sharedTexts.now;
  final plan = p.plan;
  final lines = <SheetColumn>[
    (label: t.instalment, flex: 6, end: false),
    (label: t.dueDay, flex: 7, end: false),
    (label: shared.amount, flex: 5, end: true),
    (label: shared.paid, flex: 5, end: true),
    (label: t.left, flex: 5, end: true),
    (label: '', flex: 5, end: false),
  ];
  final paid = <SheetColumn>[
    (label: t.columnDay, flex: 6, end: false),
    (label: t.whatTitle, flex: 6, end: false),
    (label: t.methodTitle, flex: 5, end: false),
    (label: t.pays, flex: 11, end: false),
    (label: shared.amount, flex: 5, end: true),
  ];
  final dues = [
    for (final l in p.lines)
      [l.nameIn(t), Fmt.day(l.day), Fmt.money(l.amount), Fmt.money(l.paid), plan.stopped ? '-' : Fmt.money(l.left), plan.stopped && !l.settled ? t.stopped : planMarkText(l.mark(p.today), shared)],
  ];
  final money = [
    for (final r in p.receipts.reversed) ...[
      if (r.amount >= 0.005)
        [
          Fmt.dayShort(r.at),
          r.kind.labelIn(t),
          r.kind == PlanMoneyKind.charge ? '' : r.first.method.label,
          r.paidIn(t, shared),
          '${r.kind == PlanMoneyKind.back ? '-' : ''}${Fmt.money(r.amount)}',
        ],
      if (r.discount >= 0.005) [Fmt.dayShort(r.at), t.discount, '', r.amount < 0.005 ? r.paidIn(t, shared) : '', Fmt.money(r.discount)],
    ],
  ];
  final head = <SheetPart>[
    _head(s, shop),
    const SheetRule(),
    SheetBeside([
      [
        SheetTitle(p.name, under: p.collecting ? t.buyer : t.seller),
        SheetFacts([
          if (plan.item.trim().isNotEmpty) (shared.receiptForLabel, plan.item.trim()),
          if (plan.serial.trim().isNotEmpty) (t.serialNumber, plan.serial.trim()),
          (t.agreedOn, Fmt.day(plan.startOn)),
          (t.state, shared.labelled(p.status.labelIn(t, shared), p.statusIn(t, shared))),
        ]),
      ],
      [
        SheetSums([
          _row(t.price, Fmt.money(plan.price)),
          if (p.charges >= 0.005) _row(t.lateCharges, Fmt.money(p.charges)),
          if (p.discount >= 0.005) _row(t.discount, '-${Fmt.money(p.discount)}'),
          _row(p.side.doneIn(t, shared), Fmt.money(p.moved), under: plan.advance >= 0.005 ? t.withAdvance(Fmt.money(plan.advance)) : ''),
          if (p.givenBack >= 0.005) _row(t.givenBack, Fmt.money(p.givenBack)),
          _row(t.leftToPay, plan.stopped || p.left < 0.005 ? t.nothing : Fmt.money(p.left), strong: true),
        ]),
      ],
    ]),
    const SheetRule(),
  ];
  const first = 24, page = 34;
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
      final table = [if (i == 0 || parts.first.isEmpty && i == 1) SheetTitle(t.payments), SheetTable(paid, rows)];
      i == 0 ? pages.last.addAll(table) : pages.add(table);
    }
  }
  pages.last.addAll(_footer(s));
  return [
    for (final (i, parts) in pages.indexed)
      Sheet(
        texts: shared,
        kind: t.statement,
        number: pages.length > 1 ? t.pageOf(Fmt.dayShort(p.today), i + 1, pages.length) : Fmt.dayShort(p.today),
        wide: true,
        parts: parts,
      ),
  ];
}

String planMarkText(MonthMark mark, [SharedTexts? say]) {
  final shared = say ?? sharedTexts.now;
  return switch (mark) {
    MonthMark.paid => shared.paid,
    MonthMark.part => shared.partPaid,
    MonthMark.late => shared.late,
    MonthMark.due => shared.dueToday,
    MonthMark.upcoming => shared.toCome,
  };
}
