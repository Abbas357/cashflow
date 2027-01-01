import '../core/utils/formatters.dart';
import '../data/models/models.dart';
import '../l10n/shared_texts.dart';
import '../l10n/tailor_texts.dart';
import 'how_to_pay.dart';
import 'sheet.dart';
import 'tailor.dart';

export 'sheet.dart';

SheetHead _shop(TailorSettings s, String shop) => SheetHead(shop, [for (final l in [s.address, s.phone]) if (l.trim().isNotEmpty) l.trim()]);

SheetRow _row(String label, String value, {String under = '', bool strong = false}) => (label: label, under: under, value: value, strong: strong);

String clothText(TailorItem i) => [
  i.clothFrom.label,
  if (i.clothAmount.trim().isNotEmpty) i.clothAmount.trim(),
  if (i.colour.trim().isNotEmpty) i.colour.trim(),
].join(texts.comma);

/// For the customer: never a measurement or an identity card number.
Sheet orderReceipt(OrderState o, TailorBook book, {required String shop, PayDetails? pay, TailorTexts? texts, SharedTexts? say}) {
  final t = texts ?? tailorWords;
  final shared = say ?? sharedTexts.now;
  return Sheet(
    texts: shared,
    kind: t.receipt,
    number: t.orderNumbered(o.number),
    parts: [
      _shop(book.settings, shop),
      const SheetRule(),
      SheetFacts([
        (t.customer, o.name),
        if (o.customer != null) (t.customerNumber, '${o.customer!.number}'),
        if (o.person?.phone.isNotEmpty ?? false) (shared.phone, o.person!.phone),
        (t.taken, Fmt.day(o.order.takenOn)),
      ]),
      const SheetRule(),
      SheetSums([
        for (final i in o.items)
          _row(
            i.quantity == 1 ? i.name : '${i.quantity} ${i.name}',
            Fmt.money(i.total),
            under: i.quantity == 1 ? '' : t.paperQuantity(i.quantity, Fmt.money(i.price)),
          ),
      ]),
      const SheetRule(),
      SheetSums([
        if (o.order.discount >= 0.005) ...[_row(t.paperSubtotal, Fmt.money(o.subtotal)), _row(t.discount, '-${Fmt.money(o.order.discount)}')],
        _row(shared.total, Fmt.money(o.total), strong: true),
        _row(t.paid, Fmt.money(o.paid)),
        _row(t.balance, o.owing ? Fmt.money(o.balance) : t.paperNothing, strong: true),
      ]),
      if (o.owing && pay != null) ...[const SheetRule(), SheetPay(pay)],
      const SheetRule(),
      if (o.order.cancelled)
        SheetTitle(t.cancelled)
      else if (o.deliveredAt case final day?)
        SheetTitle(t.deliveredOn(Fmt.day(day)))
      else ...[
        if (o.order.trialOn case final trial?) SheetFacts([(t.trial, Fmt.day(trial))]),
        SheetTitle(Fmt.day(o.order.deliveryOn), under: t.deliveryDay),
      ],
      if (book.settings.footer.trim().isNotEmpty) ...[const SheetRule(), SheetNote(book.settings.footer.trim())],
    ],
  );
}

/// The same as a message.
String orderText(OrderState o, String shop, {String footer = '', PayDetails? pay, TailorTexts? texts, SharedTexts? say}) {
  final t = texts ?? tailorWords;
  final shared = say ?? sharedTexts.now;
  final line = shared.labelled;
  final text = [
    shop,
    t.orderAndDay(o.number, Fmt.dayShort(o.order.takenOn)),
    '',
    for (final i in o.items) line('${i.quantity} ${i.name}', Fmt.money(i.total)),
    if (o.order.discount >= 0.005) line(t.discount, '-${Fmt.money(o.order.discount)}'),
    line(shared.total, Fmt.money(o.total)),
    line(t.paid, Fmt.money(o.paid)),
    line(t.balance, o.owing ? Fmt.money(o.balance) : t.paperNothingInside),
    '',
    if (o.open && o.order.trialOn != null) line(t.trial, Fmt.day(o.order.trialOn!)),
    if (o.open) line(t.paperDeliveryOn, Fmt.day(o.order.deliveryOn)),
    if (o.deliveredAt case final day?) line(t.delivered, Fmt.day(day)),
    if (footer.trim().isNotEmpty) ...['', footer.trim()],
  ].join('\n').trimRight();
  return withHowToPay(text, o.owing ? pay : null, say: shared);
}

/// [country] is where the phone is: the local words go beside the English in Pakistan.
SheetFigures _figures(TailorSet s, TailorGarment? g, String country, {bool both = false}) => SheetFigures([
  for (final f in g?.fields ?? const <TailorField>[])
    if (s.values[f.id] case final v?)
      (
        label: f.name,
        under: [localWord(f.name, country), if (both) s.unit.other.textWithUnit(s.unit.other.from(v, s.unit))].where((w) => w.isNotEmpty).join(texts.comma),
        value: s.unit.text(v),
      ),
]);

String styleText(List<String> style, String note) => [style.join(texts.comma), note.trim()].where((s) => s.isNotEmpty).join('\n');

/// For the one who cuts and sews, a page for each garment: never a price, a phone number or an identity card number.
List<Sheet> workSlips(OrderState o, TailorBook book, {required String country, String? itemId, TailorTexts? texts, SharedTexts? say}) {
  final t = texts ?? tailorWords;
  final shared = say ?? sharedTexts.now;
  return [
    for (final i in o.items)
      if (itemId == null || i.id == itemId)
        Sheet(
          texts: shared,
          kind: t.workSlip,
          number: t.orderNumbered(o.number),
          parts: [
            SheetTitle(
              i.quantity == 1 ? i.name : '${i.quantity} ${i.name}',
              under: [if (o.customer != null) t.customerNumbered('${o.customer!.number}'), o.name].join(shared.comma),
              mark: o.order.urgent ? t.urgent : '',
            ),
            SheetFacts([
              (t.paperDeliveryOn, Fmt.day(o.order.deliveryOn)),
              if (o.order.trialOn case final trial?) (t.trial, Fmt.day(trial)),
              (t.cloth, clothText(i)),
            ]),
            const SheetRule(),
            ...switch (i.setId == null ? null : book.sets[i.setId]) {
              null => [SheetNote(t.paperNoSet)],
              final s => [
                _figures(s, book.garment(s.garmentId), country),
                SheetNote(
                  [
                    s.unit.label,
                    t.takenFrom(s.from.name),
                    Fmt.dayShort(s.day),
                    if (s.personId != o.order.personId)
                      switch (book.customer(s.personId)?.name) {
                        final name? => t.paperSetOf(name),
                        null => t.paperSetOfAnother,
                      },
                  ].join(shared.comma),
                ),
                if (s.note.trim().isNotEmpty) SheetNote(s.note.trim(), strong: true),
              ],
            },
            if (styleText(i.style, i.note).isNotEmpty) ...[const SheetRule(), SheetNote(styleText(i.style, i.note), strong: true)],
            if (o.order.note.trim().isNotEmpty) SheetNote(o.order.note.trim(), strong: true),
          ],
        ),
  ];
}

/// A customer's own numbers, a page for each garment they were measured for.
List<Sheet> measurementCards(
  ClientState c,
  TailorBook book, {
  required String shop,
  required String country,
  String? garmentId,
  TailorTexts? texts,
  SharedTexts? say,
}) {
  final t = texts ?? tailorWords;
  final shared = say ?? sharedTexts.now;
  return [
    for (final g in book.garments)
      if (garmentId == null || g.id == garmentId)
        if (c.latest(g.id) case final s?)
          Sheet(
            texts: shared,
            kind: t.measurements,
            number: c.number.isEmpty ? '' : t.customerNumbered(c.number),
            parts: [
              _shop(book.settings, shop),
              const SheetRule(),
              SheetTitle(c.name, under: '${g.name}${shared.comma}${Fmt.day(s.day)}'),
              _figures(s, g, country, both: true),
              SheetNote(t.setTakenIn(s.unit.name, s.from.name)),
              if (styleText(s.style, s.note).isNotEmpty) ...[const SheetRule(), SheetNote(styleText(s.style, s.note))],
            ],
          ),
  ];
}
