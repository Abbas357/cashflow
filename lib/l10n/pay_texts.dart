import 'gen/pay_texts.dart';
import 'gen/pay_texts_en.dart';
import 'text_group.dart';

final payTexts = TextGroup<PayTexts>(PayTextsEn());

/// The texts of the page "How to pay me", in the language of the app.
PayTexts get payWords => payTexts.now;
