import 'gen/group_texts.dart';
import 'gen/group_texts_en.dart';
import 'text_group.dart';

final groupTexts = TextGroup<GroupTexts>(GroupTextsEn());

/// The texts of Group Expenses, in the language of the app.
GroupTexts get groupWords => groupTexts.now;
