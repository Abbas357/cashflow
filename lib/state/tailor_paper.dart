import '../core/utils/formatters.dart';
import '../data/models/models.dart';
import 'sheet.dart';
import 'tailor.dart';

export 'sheet.dart';

SheetHead _shop(TailorSettings s, String shop) => SheetHead(shop, [for (final l in [s.address, s.phone]) if (l.trim().isNotEmpty) l.trim()]);

SheetRow _row(String label, String value, {String under = '', bool strong = false}) => (label: label, under: under, value: value, strong: strong);

String clothText(TailorItem i) => [
  i.clothFrom.label,
  if (i.clothAmount.trim().isNotEmpty) i.clothAmount.trim(),
  if (i.colour.trim().isNotEmpty) i.colour.trim(),
].join(', ');

/// For the customer: never a measurement or an identity card number.
Sheet orderReceipt(OrderState o, TailorBook book, {required String shop}) => Sheet(
  kind: 'Receipt',
  number: 'Order ${o.number}',
  parts: [
    _shop(book.settings, shop),
    const SheetRule(),
    SheetFacts([
      ('Customer', o.name),
      if (o.customer != null) ('Customer number', '${o.customer!.number}'),
      if (o.person?.phone.isNotEmpty ?? false) ('Phone', o.person!.phone),
      ('Taken', Fmt.day(o.order.takenOn)),
    ]),
    const SheetRule(),
    SheetSums([
      for (final i in o.items)
        _row(
          i.quantity == 1 ? i.name : '${i.quantity} ${i.name}',
          Fmt.money(i.total),
          under: i.quantity == 1 ? '' : '${i.quantity} at ${Fmt.money(i.price)}',
        ),
    ]),
    const SheetRule(),
    SheetSums([
      if (o.order.discount >= 0.005) ...[_row('Subtotal', Fmt.money(o.subtotal)), _row('Discount', '-${Fmt.money(o.order.discount)}')],
      _row('Total', Fmt.money(o.total), strong: true),
      _row('Paid', Fmt.money(o.paid)),
      _row('Balance', o.owing ? Fmt.money(o.balance) : 'Nothing', strong: true),
    ]),
    const SheetRule(),
    if (o.order.cancelled)
      const SheetTitle('Cancelled')
    else if (o.deliveredAt case final day?)
      SheetTitle('Delivered ${Fmt.day(day)}')
    else ...[
      if (o.order.trialOn case final trial?) SheetFacts([('Trial', Fmt.day(trial))]),
      SheetTitle(Fmt.day(o.order.deliveryOn), under: 'Delivery day'),
    ],
    if (book.settings.footer.trim().isNotEmpty) ...[const SheetRule(), SheetNote(book.settings.footer.trim())],
  ],
);

/// The same as a message.
String orderText(OrderState o, String shop, {String footer = ''}) => [
  shop,
  'Order ${o.number}, ${Fmt.dayShort(o.order.takenOn)}',
  '',
  for (final i in o.items) '${i.quantity} ${i.name}: ${Fmt.money(i.total)}',
  if (o.order.discount >= 0.005) 'Discount: -${Fmt.money(o.order.discount)}',
  'Total: ${Fmt.money(o.total)}',
  'Paid: ${Fmt.money(o.paid)}',
  'Balance: ${o.owing ? Fmt.money(o.balance) : 'nothing'}',
  '',
  if (o.open && o.order.trialOn != null) 'Trial: ${Fmt.day(o.order.trialOn!)}',
  if (o.open) 'Delivery: ${Fmt.day(o.order.deliveryOn)}',
  if (o.deliveredAt case final day?) 'Delivered: ${Fmt.day(day)}',
  if (footer.trim().isNotEmpty) ...['', footer.trim()],
].join('\n').trimRight();

/// [country] is where the phone is: the local words go beside the English in Pakistan.
SheetFigures _figures(TailorSet s, TailorGarment? g, String country, {bool both = false}) => SheetFigures([
  for (final f in g?.fields ?? const <TailorField>[])
    if (s.values[f.id] case final v?)
      (
        label: f.name,
        under: [localWord(f.name, country), if (both) s.unit.other.textWithUnit(s.unit.other.from(v, s.unit))].where((w) => w.isNotEmpty).join(', '),
        value: s.unit.text(v),
      ),
]);

String styleText(List<String> style, String note) => [style.join(', '), note.trim()].where((s) => s.isNotEmpty).join('\n');

/// For the one who cuts and sews, a page for each garment: never a price, a phone number or an identity card number.
List<Sheet> workSlips(OrderState o, TailorBook book, {required String country, String? itemId}) => [
  for (final i in o.items)
    if (itemId == null || i.id == itemId)
      Sheet(
        kind: 'Work slip',
        number: 'Order ${o.number}',
        parts: [
          SheetTitle(
            i.quantity == 1 ? i.name : '${i.quantity} ${i.name}',
            under: [if (o.customer != null) 'Customer ${o.customer!.number}', o.name].join(', '),
            mark: o.order.urgent ? 'Urgent' : '',
          ),
          SheetFacts([
            ('Delivery', Fmt.day(o.order.deliveryOn)),
            if (o.order.trialOn case final trial?) ('Trial', Fmt.day(trial)),
            ('Cloth', clothText(i)),
          ]),
          const SheetRule(),
          ...switch (i.setId == null ? null : book.sets[i.setId]) {
            null => const [SheetNote('No measurements are written for this garment.')],
            final s => [
              _figures(s, book.garment(s.garmentId), country),
              SheetNote(
                [
                  s.unit.label,
                  s.from == MeasuredFrom.body ? 'taken on the body' : 'taken from a garment',
                  Fmt.dayShort(s.day),
                  if (s.personId != o.order.personId) 'measurements of ${book.customer(s.personId)?.name ?? 'another customer'}',
                ].join(', '),
              ),
              if (s.note.trim().isNotEmpty) SheetNote(s.note.trim(), strong: true),
            ],
          },
          if (styleText(i.style, i.note).isNotEmpty) ...[const SheetRule(), SheetNote(styleText(i.style, i.note), strong: true)],
          if (o.order.note.trim().isNotEmpty) SheetNote(o.order.note.trim(), strong: true),
        ],
      ),
];

/// A customer's own numbers, a page for each garment they were measured for.
List<Sheet> measurementCards(ClientState c, TailorBook book, {required String shop, required String country, String? garmentId}) => [
  for (final g in book.garments)
    if (garmentId == null || g.id == garmentId)
      if (c.latest(g.id) case final s?)
        Sheet(
          kind: 'Measurements',
          number: c.number.isEmpty ? '' : 'Customer ${c.number}',
          parts: [
            _shop(book.settings, shop),
            const SheetRule(),
            SheetTitle(c.name, under: '${g.name}, ${Fmt.day(s.day)}'),
            _figures(s, g, country, both: true),
            SheetNote('${s.unit.label}, ${s.from == MeasuredFrom.body ? 'taken on the body' : 'taken from a garment'}'),
            if (styleText(s.style, s.note).isNotEmpty) ...[const SheetRule(), SheetNote(styleText(s.style, s.note))],
          ],
        ),
];
