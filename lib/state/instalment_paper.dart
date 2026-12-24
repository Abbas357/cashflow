import '../core/utils/formatters.dart';
import '../core/utils/id_card.dart';
import '../services/receipt.dart' show receiptNumber;
import 'instalments.dart';
import 'sheet.dart';
import '../data/models/models.dart';

export 'sheet.dart';

List<String> _given(List<String> lines) => [for (final l in lines) if (l.trim().isNotEmpty) l.trim()];

SheetHead _head(InstalmentSettings s, String shop) => SheetHead(shop, _given([s.address, s.phone]));

SheetRow _row(String label, String value, {String under = '', bool strong = false}) => (label: label, under: under, value: value, strong: strong);

List<SheetPart> _footer(InstalmentSettings s) => s.footer.trim().isEmpty ? const [] : [const SheetRule(), SheetNote(s.footer.trim())];

String _nextText(PlanLine l) => '${Fmt.day(l.day)}, ${Fmt.money(l.left)}';

String receiptKind(PlanReceipt r) => switch (r.kind) {
  PlanMoneyKind.advance => 'Advance',
  PlanMoneyKind.back => 'Money given back',
  _ => r.plan.collecting ? 'Receipt' : 'Payment',
};

String receiptWho(PlanReceipt r) => r.plan.collecting == (r.kind != PlanMoneyKind.back) ? 'Received from ${r.plan.name}' : 'Paid to ${r.plan.name}';

/// For the other person: never an identity card number.
Sheet planReceipt(PlanReceipt r, InstalmentSettings s, {required String shop}) {
  final p = r.plan;
  return Sheet(
    kind: receiptKind(r),
    number: receiptNumber(r.id),
    parts: [
      _head(s, shop),
      const SheetRule(),
      SheetTitle(Fmt.money(r.amount), under: receiptWho(r)),
      SheetFacts([
        ('Date', Fmt.day(r.at)),
        ('Paid by', r.first.method.label),
        if (p.plan.item.trim().isNotEmpty) ('For', p.plan.item.trim()),
        if (p.plan.serial.trim().isNotEmpty) ('Serial number', p.plan.serial.trim()),
        if (r.kind != PlanMoneyKind.back) ('Pays', r.paidText),
        if (r.first.note.trim().isNotEmpty) ('Note', r.first.note.trim()),
      ]),
      if (r.kind != PlanMoneyKind.back) ...[
        const SheetRule(),
        SheetSums([
          _row('Price', Fmt.money(p.plan.price)),
          if (r.discount >= 0.005) _row('Discount', '-${Fmt.money(r.discount)}'),
          _row('Left to pay', r.leftAfter >= 0.005 ? Fmt.money(r.leftAfter) : 'Nothing, all paid', strong: true),
        ]),
        if (r.nextAfter case final next?) SheetFacts([('Next due', _nextText(next))]),
      ],
      ..._footer(s),
    ],
  );
}

/// The same as a message.
String receiptText(PlanReceipt r, InstalmentSettings s, {required String shop}) => [
  shop,
  '${receiptKind(r)} ${receiptNumber(r.id)}, ${Fmt.dayShort(r.at)}',
  '',
  '${receiptWho(r)}: ${Fmt.money(r.amount)}',
  if (r.plan.plan.item.trim().isNotEmpty) 'For: ${r.plan.plan.item.trim()}',
  if (r.kind != PlanMoneyKind.back) ...[
    'Pays: ${r.paidText}',
    if (r.discount >= 0.005) 'Discount: ${Fmt.money(r.discount)}',
    'Left to pay: ${r.leftAfter >= 0.005 ? Fmt.money(r.leftAfter) : 'nothing, all paid'}',
    if (r.nextAfter case final next?) 'Next due: ${_nextText(next)}',
  ],
  if (s.footer.trim().isNotEmpty) ...['', s.footer.trim()],
].join('\n');

/// A long table goes on over as many pages as it needs, so that a drawn page stays readable.
List<List<List<String>>> _split(List<List<String>> rows, int first, int next) {
  final out = [rows.take(first).toList()];
  for (var i = first; i < rows.length; i += next) {
    out.add(rows.skip(i).take(next).toList());
  }
  return out;
}

/// The only paper with whole identity card numbers: it is signed (decision 29).
List<Sheet> agreementPapers(PlanState p, InstalmentSettings s, {required String shop, String? country}) {
  final plan = p.plan;
  SheetFacts person(String card, String phone, String address, String email) => SheetFacts([
    ('Identity card', card.trim().isEmpty ? '-' : idCardText(card, country: country)),
    ('Phone', phone.trim().isEmpty ? '-' : phone.trim()),
    ('Address', address.trim().isEmpty ? '-' : address.trim()),
    if (email.trim().isNotEmpty) ('Email', email.trim()),
  ]);
  List<SheetPart> party(String role, PartyState x) => [SheetTitle(x.name, under: role), person(x.card, x.phone, x.address, x.email)];
  final mine = [SheetTitle(shop, under: p.collecting ? 'Seller' : 'Buyer'), person(s.card, s.phone, s.address, '')];
  final other = party(p.collecting ? 'Buyer' : 'Seller', p.other);

  final dues = p.dues;
  List<String> cells(int i) => i >= dues.length ? const ['', '', ''] : ['${i + 1}', Fmt.day(dues[i].day), Fmt.money(dues[i].amount)];
  // Two lists beside each other, read down the first and then the second.
  List<List<String>> beside(int from, int to) {
    final half = (to - from + 1) ~/ 2;
    return [for (var i = from; i < from + half; i++) [...cells(i), '', ...(i + half < to ? cells(i + half) : cells(dues.length))]];
  }

  const columns = <SheetColumn>[
    (label: 'No.', flex: 2, end: false),
    (label: 'Due day', flex: 7, end: false),
    (label: 'Amount', flex: 5, end: true),
    (label: '', flex: 1, end: false),
    (label: 'No.', flex: 2, end: false),
    (label: 'Due day', flex: 7, end: false),
    (label: 'Amount', flex: 5, end: true),
  ];
  const firstPage = 32, page = 80;
  final cuts = [0, for (var i = firstPage; i < dues.length; i += page) i, dues.length];
  final number = 'No. ${receiptNumber(p.id).substring(2)}';
  final sign = SheetSign([
    (role: p.collecting ? 'Seller' : 'Buyer', name: shop),
    (role: p.collecting ? 'Buyer' : 'Seller', name: p.name),
    for (final g in p.guarantors) (role: 'Guarantor', name: g.name),
  ]);
  return [
    for (var i = 0; i + 1 < cuts.length; i++)
      Sheet(
        kind: 'Instalment agreement',
        number: cuts.length > 2 ? '$number, page ${i + 1} of ${cuts.length - 1}' : number,
        wide: true,
        parts: [
          if (i == 0) ...[
            SheetBeside(p.collecting ? [mine, other] : [other, mine]),
            if (p.guarantors.isNotEmpty) ...[
              const SheetRule(),
              SheetBeside([for (final g in p.guarantors) party('Guarantor', g), if (p.guarantors.length == 1) const <SheetPart>[]]),
            ],
            const SheetRule(),
            SheetBeside([
              [
                SheetFacts([
                  ('For', plan.item.trim().isEmpty ? '-' : plan.item.trim()),
                  if (plan.serial.trim().isNotEmpty) ('Serial number', plan.serial.trim()),
                  ('Agreed on', Fmt.day(plan.startOn)),
                ]),
              ],
              [
                SheetSums([
                  _row('Price', Fmt.money(plan.price), strong: true),
                  _row('Advance', plan.advance >= 0.005 ? Fmt.money(plan.advance) : 'None'),
                  _row('By ${instalmentsText(dues.length)}', Fmt.money(amountOf([for (final d in dues) (day: d.day, amount: d.amount)]))),
                ]),
              ],
            ]),
            const SheetRule(),
          ],
          SheetTable(columns, beside(cuts[i], cuts[i + 1])),
          if (i + 2 == cuts.length) ...[
            if (plan.note.trim().isNotEmpty) SheetNote(plan.note.trim()),
            const SheetNote('The buyer pays each instalment on or before its due day.'),
            sign,
            ..._footer(s),
          ],
        ],
      ),
  ];
}

/// Every due day and every payment: never an identity card number.
List<Sheet> statementPapers(PlanState p, InstalmentSettings s, {required String shop}) {
  final plan = p.plan;
  const lines = <SheetColumn>[
    (label: 'Instalment', flex: 6, end: false),
    (label: 'Due day', flex: 7, end: false),
    (label: 'Amount', flex: 5, end: true),
    (label: 'Paid', flex: 5, end: true),
    (label: 'Left', flex: 5, end: true),
    (label: '', flex: 5, end: false),
  ];
  const paid = <SheetColumn>[
    (label: 'Day', flex: 6, end: false),
    (label: 'What', flex: 6, end: false),
    (label: 'Paid by', flex: 5, end: false),
    (label: 'Pays', flex: 11, end: false),
    (label: 'Amount', flex: 5, end: true),
  ];
  final dues = [
    for (final l in p.lines)
      [l.name, Fmt.day(l.day), Fmt.money(l.amount), Fmt.money(l.paid), plan.stopped ? '-' : Fmt.money(l.left), plan.stopped && !l.settled ? 'Stopped' : planMarkText(l.mark(p.today))],
  ];
  final money = [
    for (final r in p.receipts.reversed) ...[
      if (r.amount >= 0.005)
        [
          Fmt.dayShort(r.at),
          r.kind.label,
          r.kind == PlanMoneyKind.charge ? '' : r.first.method.label,
          r.paidText,
          '${r.kind == PlanMoneyKind.back ? '-' : ''}${Fmt.money(r.amount)}',
        ],
      if (r.discount >= 0.005) [Fmt.dayShort(r.at), PlanMoneyKind.discount.label, '', r.amount < 0.005 ? r.paidText : '', Fmt.money(r.discount)],
    ],
  ];
  final head = <SheetPart>[
    _head(s, shop),
    const SheetRule(),
    SheetBeside([
      [
        SheetTitle(p.name, under: p.collecting ? 'Buyer' : 'Seller'),
        SheetFacts([
          if (plan.item.trim().isNotEmpty) ('For', plan.item.trim()),
          if (plan.serial.trim().isNotEmpty) ('Serial number', plan.serial.trim()),
          ('Agreed on', Fmt.day(plan.startOn)),
          ('State', [p.status.label, p.statusText].join(': ')),
        ]),
      ],
      [
        SheetSums([
          _row('Price', Fmt.money(plan.price)),
          if (p.charges >= 0.005) _row('Late charges', Fmt.money(p.charges)),
          if (p.discount >= 0.005) _row('Discount', '-${Fmt.money(p.discount)}'),
          _row(p.side.done, Fmt.money(p.moved), under: plan.advance >= 0.005 ? 'with an advance of ${Fmt.money(plan.advance)}' : ''),
          if (p.givenBack >= 0.005) _row('Given back', Fmt.money(p.givenBack)),
          _row('Left to pay', plan.stopped || p.left < 0.005 ? 'Nothing' : Fmt.money(p.left), strong: true),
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
      final table = [if (i == 0 || parts.first.isEmpty && i == 1) const SheetTitle('Payments'), SheetTable(paid, rows)];
      i == 0 ? pages.last.addAll(table) : pages.add(table);
    }
  }
  pages.last.addAll(_footer(s));
  return [
    for (final (i, parts) in pages.indexed)
      Sheet(kind: 'Statement', number: '${Fmt.dayShort(p.today)}${pages.length > 1 ? ', page ${i + 1} of ${pages.length}' : ''}', wide: true, parts: parts),
  ];
}

String planMarkText(MonthMark mark) => switch (mark) {
  MonthMark.paid => 'Paid',
  MonthMark.part => 'Part paid',
  MonthMark.late => 'Late',
  MonthMark.due => 'Due today',
  MonthMark.upcoming => 'To come',
};
