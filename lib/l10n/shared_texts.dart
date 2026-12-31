import 'gen/shared_texts.dart';
import 'gen/shared_texts_en.dart';
import 'text_group.dart';

export 'gen/shared_texts.dart' show SharedTexts;

final sharedTexts = TextGroup<SharedTexts>(SharedTextsEn());

/// The texts of the first screen and of what all account types share, in the language of the app.
SharedTexts get texts => sharedTexts.now;
