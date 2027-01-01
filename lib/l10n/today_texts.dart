import 'gen/today_texts.dart';
import 'gen/today_texts_en.dart';
import 'text_group.dart';

final todayTexts = TextGroup<TodayTexts>(TodayTextsEn());

/// The texts of Today, the reminder times and the note at the end of the day, in the language of the app.
TodayTexts get todayWords => todayTexts.now;
