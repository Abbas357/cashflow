import 'gen/fees_texts.dart';
import 'gen/fees_texts_en.dart';
import 'text_group.dart';

export 'gen/fees_texts.dart' show FeesTexts;

final feesTexts = TextGroup<FeesTexts>(FeesTextsEn());

/// The texts of Fee Collection, in the language of the app.
FeesTexts get feesWords => feesTexts.now;
