import '../core/utils/formatters.dart';
import '../l10n/bookings_texts.dart';
import '../l10n/shared_texts.dart';

/// Everything a booking slip or a final bill prints, worked out once for the screen, the text and the PDF.
class BookingPaper {
  final String issuer;
  final List<String> issuerLines;

  /// After the return: the late and damage charges and the deposit given back.
  final bool finalBill;

  final String number;
  final DateTime date;
  final String customer;
  final List<String> customerLines;
  final String when;
  final String length;
  final String place;

  /// What, how it is charged, amount.
  final List<(String, String, double)> lines;

  final List<(String, double)> charges;
  final double discount;
  final double total;
  final double paid;
  final double balance;

  /// Deposit taken, given back and kept; all zero when there was none.
  final double depositTaken;
  final double depositBack;
  final double depositKept;
  final double depositDue;

  final String note;
  final String status;

  /// The language it is written in. It goes along, since a PDF is drawn apart from the app.
  final BookingsTexts texts;
  final SharedTexts say;

  BookingPaper({
    required this.issuer,
    required this.issuerLines,
    required this.finalBill,
    required this.number,
    required this.date,
    required this.customer,
    required this.customerLines,
    required this.when,
    required this.length,
    required this.place,
    required this.lines,
    required this.charges,
    required this.discount,
    required this.total,
    required this.paid,
    required this.balance,
    required this.depositTaken,
    required this.depositBack,
    required this.depositKept,
    required this.depositDue,
    required this.note,
    required this.status,
    BookingsTexts? texts,
    SharedTexts? say,
  }) : texts = texts ?? bookingsWords,
       say = say ?? sharedTexts.now;

  String get title => finalBill ? texts.finalBill : texts.slip;
  String get heading => finalBill ? texts.finalBillNumber(number) : texts.slipNumber(number);

  String get text {
    final b = StringBuffer()
      ..writeln(issuer)
      ..writeln(heading);
    void line(String label, String value) => b.writeln(say.labelled(label, value));
    line(texts.paperFor, customer);
    line(texts.formWhen, texts.paperWhen(when, length));
    if (place.trim().isNotEmpty) line(texts.paperPlace, place.trim());
    b.writeln();
    for (final (what, how, amount) in lines) {
      line('$what${say.comma}$how', Fmt.money(amount));
    }
    for (final (what, amount) in charges) {
      line(what, Fmt.money(amount));
    }
    if (discount >= 0.005) line(texts.discount, '-${Fmt.money(discount)}');
    line(say.total, Fmt.money(total));
    line(say.paid, Fmt.money(paid));
    line(say.balance, Fmt.money(balance));
    if (depositTaken >= 0.005) {
      line(texts.deposit, Fmt.money(depositTaken));
      if (finalBill) {
        line(texts.depositBack, Fmt.money(depositBack));
        if (depositKept >= 0.005) line(texts.paperDepositKept, Fmt.money(depositKept));
      }
    } else if (depositDue >= 0.005) {
      line(texts.paperDepositToPay, Fmt.money(depositDue));
    }
    if (note.trim().isNotEmpty) {
      b
        ..writeln()
        ..writeln(note.trim());
    }
    b
      ..writeln()
      ..write(say.thankYou);
    return b.toString();
  }
}
