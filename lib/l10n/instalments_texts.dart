import 'gen/instalments_texts.dart';
import 'gen/instalments_texts_en.dart';
import 'text_group.dart';

export 'gen/instalments_texts.dart' show InstalmentsTexts;

final instalmentsTexts = TextGroup<InstalmentsTexts>(InstalmentsTextsEn());

/// The texts of Instalment Plans, in the language of the app.
InstalmentsTexts get instalmentsWords => instalmentsTexts.now;
