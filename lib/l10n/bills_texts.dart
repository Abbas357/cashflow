import 'gen/bills_texts.dart';
import 'gen/bills_texts_en.dart';
import 'text_group.dart';

final billsTexts = TextGroup<BillsTexts>(BillsTextsEn());

/// The texts of Bills, To-do and Subscriptions, in the language of the app.
BillsTexts get billsWords => billsTexts.now;
