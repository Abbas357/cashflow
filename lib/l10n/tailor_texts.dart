import 'gen/tailor_texts.dart';
import 'gen/tailor_texts_en.dart';
import 'text_group.dart';

export 'gen/tailor_texts.dart' show TailorTexts;

final tailorTexts = TextGroup<TailorTexts>(TailorTextsEn());

/// The texts of Tailor, in the language of the app.
TailorTexts get tailorWords => tailorTexts.now;
