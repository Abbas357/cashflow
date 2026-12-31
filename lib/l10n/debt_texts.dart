import 'gen/debt_texts.dart';
import 'gen/debt_texts_en.dart';
import 'text_group.dart';

final debtTexts = TextGroup<DebtTexts>(DebtTextsEn());

/// The texts of the Debt Tracker, in the language of the app.
DebtTexts get debtWords => debtTexts.now;
