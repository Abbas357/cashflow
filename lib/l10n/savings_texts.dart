import 'gen/savings_texts.dart';
import 'gen/savings_texts_en.dart';
import 'text_group.dart';

final savingsTexts = TextGroup<SavingsTexts>(SavingsTextsEn());

/// The texts of the Savings Goal, in the language of the app.
SavingsTexts get savingsWords => savingsTexts.now;
