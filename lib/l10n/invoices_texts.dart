import 'gen/invoices_texts.dart';
import 'gen/invoices_texts_en.dart';
import 'text_group.dart';

export 'gen/invoices_texts.dart' show InvoicesTexts;

final invoicesTexts = TextGroup<InvoicesTexts>(InvoicesTextsEn());

/// The texts of Invoices, in the language of the app.
InvoicesTexts get invoicesWords => invoicesTexts.now;
