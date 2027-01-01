import 'dart:convert';

import 'package:uuid/uuid.dart';

import '../../l10n/tailor_texts.dart';
import 'models.dart';

double _num(Object? v) => (v as num? ?? 0).toDouble();

bool _flag(Object? v) => (v as num? ?? 0) != 0;

T _named<T extends Enum>(List<T> values, Object? v) => values.where((e) => e.name == v).firstOrNull ?? values.first;

List<String> _words(Object? v) {
  try {
    return [for (final w in jsonDecode(v as String? ?? '[]') as List) '$w'];
  } catch (_) {
    return const [];
  }
}

/// The id of a part of something, the same on every device: the starting garments and fields of an account, the values of a set.
String tailorPartId(String id, String part) => const Uuid().v5(Namespace.url.value, 'cashflow:tailor:$id:$part');

/// Which figure the pictures show.
enum TailorFigure { man, woman, child }

/// Extensions, here and below, so that on the web the texts stay out of the first download.
extension TailorFigureText on TailorFigure {
  String get label => switch (this) {
    TailorFigure.man => tailorWords.figureMan,
    TailorFigure.woman => tailorWords.figureWoman,
    TailorFigure.child => tailorWords.figureChild,
  };
}

enum TailorUnit {
  inch,
  cm;

  TailorUnit get other => this == inch ? cm : inch;

  /// To a tenth of a centimetre, or the nearest quarter of an inch, as a tape is read.
  double from(double v, TailorUnit unit) => this == unit
      ? v
      : this == cm
      ? (v * 25.4).roundToDouble() / 10
      : (v / 2.54 * 4).roundToDouble() / 4;

  /// 40.5 inches is 40½; an eighth is written out.
  String text(double v) {
    if (this == inch) {
      final whole = v.floor(), eighths = (v - whole) * 8;
      final n = eighths.round();
      if (n > 0 && n < 8 && (eighths - n).abs() < 0.001) {
        final part = const {2: '¼', 4: '½', 6: '¾'}[n];
        if (part != null) return whole == 0 ? part : '$whole$part';
        return whole == 0 ? '$n/8' : '$whole $n/8';
      }
    }
    return v.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
  }
}

extension TailorUnitText on TailorUnit {
  String get label => this == TailorUnit.inch ? tailorWords.unitInch : tailorWords.unitCm;
  String get short => this == TailorUnit.inch ? tailorWords.unitInchShort : tailorWords.unitCmShort;
  String textWithUnit(double v) => '${text(v)} $short';
}

final _measure = RegExp(r'^(\d+(?:\.\d*)?|\.\d+)?\s*([¼½¾])?$');

/// The whole number needs its space: "401/2" is 401 over 2, not 40 and a half.
final _fraction = RegExp(r'^(?:(\d+)\s+)?(\d+)\s*/\s*(\d+)$');

/// 40.5, 40,5, 40½, 40 1/2 and 1/2 all read. Null when it is not a measurement.
double? readMeasure(String typed) {
  final s = typed.trim().replaceAll(',', '.');
  if (s.isEmpty) return null;
  double number(String? t) => t == null ? 0 : (double.tryParse(t) ?? 0);
  final double part;
  final String? whole;
  if (_fraction.firstMatch(s) case final f?) {
    if (number(f[3]) == 0) return null;
    whole = f[1];
    part = number(f[2]) / number(f[3]);
  } else if (_measure.firstMatch(s) case final m?) {
    whole = m[1];
    part = const {'¼': 0.25, '½': 0.5, '¾': 0.75}[m[2]] ?? 0;
  } else {
    return null;
  }
  final v = ((number(whole) + part) * 1000).roundToDouble() / 1000;
  return v > 0 && v < 1000 ? v : null;
}

/// How far a garment of an order is.
enum TailorStage {
  taken,
  cutting,
  stitching,
  ready,
  delivered;

  TailorStage? get next => this == delivered ? null : values[index + 1];
}

extension TailorStageText on TailorStage {
  String get label => switch (this) {
    TailorStage.taken => tailorWords.taken,
    TailorStage.cutting => tailorWords.stageCutting,
    TailorStage.stitching => tailorWords.stageStitching,
    TailorStage.ready => tailorWords.ready,
    TailorStage.delivered => tailorWords.delivered,
  };
}

enum MeasuredFrom { body, garment }

extension MeasuredFromText on MeasuredFrom {
  String get label => this == MeasuredFrom.body ? tailorWords.takenBody : tailorWords.takenGarment;
}

enum ClothFrom { customer, shop }

extension ClothFromText on ClothFrom {
  String get label => this == ClothFrom.customer ? tailorWords.clothCustomer : tailorWords.clothShop;
}

/// The shop printed at the top of a receipt, and the unit it measures in. One per account: its id is the account's.
class TailorSettings {
  final String accountId;
  final String name;
  final String address;
  final String phone;
  final String footer;
  final TailorUnit unit;
  final DateTime? createdAt;

  const TailorSettings({
    required this.accountId,
    this.name = '',
    this.address = '',
    this.phone = '',
    this.footer = '',
    this.unit = TailorUnit.inch,
    this.createdAt,
  });

  String get id => accountId;

  bool get setUp => createdAt != null;

  factory TailorSettings.fromRow(Map<String, Object?> r) => TailorSettings(
    accountId: r['account_id'] as String,
    name: (r['name'] as String?) ?? '',
    address: (r['address'] as String?) ?? '',
    phone: (r['phone'] as String?) ?? '',
    footer: (r['footer'] as String?) ?? '',
    unit: _named(TailorUnit.values, r['unit']),
    createdAt: fromIso(r['created_at'] as String),
  );

  Map<String, Object?> toRow(DateTime now) => {
    'id': id,
    'account_id': accountId,
    'name': name.trim(),
    'address': address.trim(),
    'phone': phone.trim(),
    'footer': footer.trim(),
    'unit': unit.name,
    'created_at': toIso(createdAt ?? now),
    'updated_at': toIso(now),
  };
}

/// What the shop knows of a person beyond their name and phone. Its id is the person's.
class TailorCustomer {
  final String personId;
  final String accountId;
  final int number;
  final TailorFigure figure;
  final String card;
  final String note;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TailorCustomer({
    required this.personId,
    required this.accountId,
    required this.number,
    this.figure = TailorFigure.man,
    this.card = '',
    this.note = '',
    required this.createdAt,
    required this.updatedAt,
  });

  String get id => personId;

  factory TailorCustomer.fromRow(Map<String, Object?> r) => TailorCustomer(
    personId: r['person_id'] as String,
    accountId: r['account_id'] as String,
    number: (r['number'] as num).toInt(),
    figure: _named(TailorFigure.values, r['figure']),
    card: (r['card'] as String?) ?? '',
    note: (r['note'] as String?) ?? '',
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'person_id': personId,
    'number': number,
    'figure': figure.name,
    'card': card.trim(),
    'note': note.trim(),
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}

/// Hidden, never deleted, so what was measured before keeps its name.
class TailorField {
  final String id;
  final String accountId;
  final String garmentId;

  /// Set only on one of the starting list, as 'kameez.chest'.
  final String code;
  final String name;

  /// A code of `tailorPictures`, or empty.
  final String picture;
  final int sortOrder;
  final bool hidden;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TailorField({
    required this.id,
    required this.accountId,
    required this.garmentId,
    this.code = '',
    required this.name,
    this.picture = '',
    this.sortOrder = 0,
    this.hidden = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TailorField.fromRow(Map<String, Object?> r) => TailorField(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    garmentId: r['garment_id'] as String,
    code: (r['code'] as String?) ?? '',
    name: r['name'] as String,
    picture: (r['picture'] as String?) ?? '',
    sortOrder: _num(r['sort_order']).toInt(),
    hidden: _flag(r['hidden']),
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'garment_id': garmentId,
    'code': code,
    'name': name.trim(),
    'picture': picture,
    'sort_order': sortOrder,
    'hidden': hidden ? 1 : 0,
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}

class TailorGarment {
  final String id;
  final String accountId;
  final String code;
  final String name;
  final double price;

  /// Each is one chip, or a choice of one: 'Collar/Ban'.
  final List<String> styles;
  final int sortOrder;
  final bool hidden;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// In order, hidden ones included.
  final List<TailorField> fields;

  const TailorGarment({
    required this.id,
    required this.accountId,
    this.code = '',
    required this.name,
    this.price = 0,
    this.styles = const [],
    this.sortOrder = 0,
    this.hidden = false,
    required this.createdAt,
    required this.updatedAt,
    this.fields = const [],
  });

  List<TailorField> get shown => [for (final f in fields) if (!f.hidden) f];

  factory TailorGarment.fromRow(Map<String, Object?> r, [List<TailorField> fields = const []]) => TailorGarment(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    code: (r['code'] as String?) ?? '',
    name: r['name'] as String,
    price: _num(r['price']),
    styles: _words(r['styles']),
    sortOrder: _num(r['sort_order']).toInt(),
    hidden: _flag(r['hidden']),
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
    fields: fields,
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'code': code,
    'name': name.trim(),
    'price': price,
    'styles': jsonEncode(styles),
    'sort_order': sortOrder,
    'hidden': hidden ? 1 : 0,
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}

/// One customer's measurements for one garment on one day. Never changed once saved: a new one is taken instead.
class TailorSet {
  final String id;
  final String accountId;
  final String personId;
  final String garmentId;
  final DateTime day;
  final TailorUnit unit;
  final MeasuredFrom from;
  final List<String> style;
  final String note;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// By field id, in [unit].
  final Map<String, double> values;

  const TailorSet({
    required this.id,
    required this.accountId,
    required this.personId,
    required this.garmentId,
    required this.day,
    this.unit = TailorUnit.inch,
    this.from = MeasuredFrom.body,
    this.style = const [],
    this.note = '',
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
    this.values = const {},
  });

  double? valueIn(TailorUnit u, String fieldId) {
    final v = values[fieldId];
    return v == null ? null : u.from(v, unit);
  }

  factory TailorSet.fromRow(Map<String, Object?> r, [Map<String, double> values = const {}]) => TailorSet(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    personId: r['person_id'] as String,
    garmentId: r['garment_id'] as String,
    day: parseDay(r['day'] as String?) ?? fromIso(r['created_at'] as String),
    unit: _named(TailorUnit.values, r['unit']),
    from: _named(MeasuredFrom.values, r['taken_from']),
    style: _words(r['style']),
    note: (r['note'] as String?) ?? '',
    createdBy: r['created_by'] as String,
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
    values: values,
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'person_id': personId,
    'garment_id': garmentId,
    'day': dayCode(day),
    'unit': unit.name,
    'taken_from': from.name,
    'style': jsonEncode(style),
    'note': note.trim(),
    'created_by': createdBy,
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}

class TailorOrder {
  final String id;
  final String accountId;
  final String personId;
  final int number;
  final DateTime takenOn;
  final DateTime? trialOn;
  final DateTime deliveryOn;
  final bool urgent;
  final double discount;
  final String note;
  final DateTime? cancelledAt;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TailorOrder({
    required this.id,
    required this.accountId,
    required this.personId,
    required this.number,
    required this.takenOn,
    this.trialOn,
    required this.deliveryOn,
    this.urgent = false,
    this.discount = 0,
    this.note = '',
    this.cancelledAt,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get cancelled => cancelledAt != null;

  factory TailorOrder.fromRow(Map<String, Object?> r) {
    final taken = parseDay(r['taken_on'] as String?) ?? fromIso(r['created_at'] as String);
    return TailorOrder(
      id: r['id'] as String,
      accountId: r['account_id'] as String,
      personId: r['person_id'] as String,
      number: (r['number'] as num).toInt(),
      takenOn: taken,
      trialOn: parseDay(r['trial_on'] as String?),
      deliveryOn: parseDay(r['delivery_on'] as String?) ?? taken,
      urgent: _flag(r['urgent']),
      discount: _num(r['discount']),
      note: (r['note'] as String?) ?? '',
      cancelledAt: r['cancelled_at'] == null ? null : fromIso(r['cancelled_at'] as String),
      createdBy: r['created_by'] as String,
      createdAt: fromIso(r['created_at'] as String),
      updatedAt: fromIso(r['updated_at'] as String),
    );
  }

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'person_id': personId,
    'number': number,
    'taken_on': dayCode(takenOn),
    'trial_on': trialOn == null ? null : dayCode(trialOn!),
    'delivery_on': dayCode(deliveryOn),
    'urgent': urgent ? 1 : 0,
    'discount': discount,
    'note': note.trim(),
    'cancelled_at': cancelledAt == null ? null : toIso(cancelledAt!),
    'created_by': createdBy,
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}

class TailorItem {
  final String id;
  final String accountId;
  final String orderId;
  final String garmentId;

  /// The garment's name when it was ordered.
  final String name;
  final int quantity;
  final double price;

  /// The measurements it is made to: perhaps another customer's, and never a later set.
  final String? setId;
  final List<String> style;
  final String note;
  final ClothFrom clothFrom;
  final String clothAmount;
  final String colour;

  /// A file on the device that took it; it does not sync.
  final String? photo;
  final TailorStage stage;
  final DateTime? deliveredAt;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TailorItem({
    required this.id,
    required this.accountId,
    required this.orderId,
    required this.garmentId,
    required this.name,
    this.quantity = 1,
    this.price = 0,
    this.setId,
    this.style = const [],
    this.note = '',
    this.clothFrom = ClothFrom.customer,
    this.clothAmount = '',
    this.colour = '',
    this.photo,
    this.stage = TailorStage.taken,
    this.deliveredAt,
    this.sortOrder = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  double get total => (price * 100).round() * quantity / 100;

  factory TailorItem.fromRow(Map<String, Object?> r) => TailorItem(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    orderId: r['order_id'] as String,
    garmentId: r['garment_id'] as String,
    name: r['name'] as String,
    quantity: (r['quantity'] as num).toInt(),
    price: _num(r['price']),
    setId: r['set_id'] as String?,
    style: _words(r['style']),
    note: (r['note'] as String?) ?? '',
    clothFrom: _named(ClothFrom.values, r['cloth_from']),
    clothAmount: (r['cloth_amount'] as String?) ?? '',
    colour: (r['colour'] as String?) ?? '',
    photo: r['photo'] as String?,
    stage: _named(TailorStage.values, r['state']),
    deliveredAt: r['delivered_at'] == null ? null : fromIso(r['delivered_at'] as String),
    sortOrder: _num(r['sort_order']).toInt(),
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'order_id': orderId,
    'garment_id': garmentId,
    'name': name.trim(),
    'quantity': quantity,
    'price': price,
    'set_id': setId,
    'style': jsonEncode(style),
    'note': note.trim(),
    'cloth_from': clothFrom.name,
    'cloth_amount': clothAmount.trim(),
    'colour': colour.trim(),
    'photo': photo,
    'state': stage.name,
    'delivered_at': deliveredAt == null ? null : toIso(deliveredAt!),
    'sort_order': sortOrder,
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}

class TailorPayment {
  final String id;
  final String accountId;
  final String orderId;

  /// The same on every row of one payment, which may pay several orders.
  final String receiptId;
  final double amount;
  final DateTime occurredAt;
  final PayMethod method;
  final String note;
  final String? entryId;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TailorPayment({
    required this.id,
    required this.accountId,
    required this.orderId,
    required this.receiptId,
    required this.amount,
    required this.occurredAt,
    this.method = PayMethod.cash,
    this.note = '',
    this.entryId,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TailorPayment.fromRow(Map<String, Object?> r) => TailorPayment(
    id: r['id'] as String,
    accountId: r['account_id'] as String,
    orderId: r['order_id'] as String,
    receiptId: r['receipt_id'] as String,
    amount: _num(r['amount']),
    occurredAt: fromIso(r['occurred_at'] as String),
    method: PayMethod.parse(r['method'] as String?),
    note: (r['note'] as String?) ?? '',
    entryId: r['entry_id'] as String?,
    createdBy: r['created_by'] as String,
    createdAt: fromIso(r['created_at'] as String),
    updatedAt: fromIso(r['updated_at'] as String),
  );

  Map<String, Object?> toRow() => {
    'id': id,
    'account_id': accountId,
    'order_id': orderId,
    'receipt_id': receiptId,
    'amount': amount,
    'occurred_at': toIso(occurredAt),
    'method': method.name,
    'note': note.trim(),
    'entry_id': entryId,
    'created_by': createdBy,
    'created_at': toIso(createdAt),
    'updated_at': toIso(updatedAt),
  };
}
