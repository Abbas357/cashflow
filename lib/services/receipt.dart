import '../core/utils/formatters.dart';
import '../l10n/shared_texts.dart';
import '../state/how_to_pay.dart';

/// The same on every device, as it comes from the id.
String receiptNumber(String id) => 'R-${id.replaceAll('-', '').substring(0, 8).toUpperCase()}';

class MoneyReceipt {
  /// The language it is written in.
  final SharedTexts texts;

  final String title;
  final String number;
  final DateTime date;

  final String issuer;

  final List<String> issuerLines;

  final String payerLabel;
  final String payer;
  final String payerPhone;

  final String about;

  final List<(String, double)> lines;

  final bool signed;

  final (String, double)? net;
  final String amountLabel;
  final double amount;
  final String outstandingLabel;

  final double outstanding;

  final String outstandingFor;

  final String? paidUpTo;
  final String note;
  final PayDetails? pay;

  MoneyReceipt({
    SharedTexts? texts,
    required this.title,
    required this.number,
    required this.date,
    required this.issuer,
    this.issuerLines = const [],
    String? payerLabel,
    required this.payer,
    this.payerPhone = '',
    this.about = '',
    required this.lines,
    this.signed = false,
    this.net,
    String? amountLabel,
    required this.amount,
    String? outstandingLabel,
    required this.outstanding,
    this.outstandingFor = '',
    this.paidUpTo,
    this.note = '',
    this.pay,
  }) : texts = texts ??= sharedTexts.now,
       payerLabel = payerLabel ?? texts.receivedFrom,
       amountLabel = amountLabel ?? texts.totalReceived,
       outstandingLabel = outstandingLabel ?? texts.stillOutstanding;

  /// Only while something is owed.
  PayDetails? get howToPay => outstanding >= 0.005 ? pay : null;

  String get outstandingText {
    if (outstanding < 0.005) return paidUpTo == null ? texts.receiptNothing : texts.receiptNothingUpTo(paidUpTo!);
    return outstandingFor.isEmpty ? Fmt.money(outstanding) : texts.receiptOwedFor(Fmt.money(outstanding), outstandingFor);
  }

  String money(double v) => Fmt.money(v, signed: signed);

  String get text {
    final b = StringBuffer()
      ..writeln(issuer)
      ..writeln(texts.receiptHead(title, number, Fmt.dayShort(date)))
      ..writeln()
      ..writeln(texts.receiptPayer(payerLabel, payer));
    if (about.isNotEmpty) b.writeln(texts.receiptFor(about));
    b.writeln();
    for (final (label, value) in lines) {
      b.writeln(texts.labelled(label, money(value)));
    }
    if (net case (final label, final value)) b.writeln(texts.labelled(label, Fmt.money(value)));
    b
      ..writeln(texts.labelled(amountLabel, Fmt.money(amount)))
      ..writeln(texts.labelled(outstandingLabel, outstandingText));
    if (note.isNotEmpty) b.writeln(texts.receiptNote(note));
    b
      ..writeln()
      ..write(texts.thankYou);
    return withHowToPay(b.toString(), howToPay, say: texts);
  }
}
