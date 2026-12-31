import 'gen/help_texts.dart';
import 'gen/help_texts_en.dart';
import 'text_group.dart';

final helpTexts = TextGroup<HelpTexts>(HelpTextsEn());

/// The texts of Help, in the language of the app.
HelpTexts get helpWords => helpTexts.now;
