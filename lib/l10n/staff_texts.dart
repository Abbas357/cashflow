import 'gen/staff_texts.dart';
import 'gen/staff_texts_en.dart';
import 'text_group.dart';

export 'gen/staff_texts.dart' show StaffTexts;

final staffTexts = TextGroup<StaffTexts>(StaffTextsEn());

/// The texts of Staff and Salary, in the language of the app.
StaffTexts get staffWords => staffTexts.now;
