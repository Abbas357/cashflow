import 'gen/bus_texts.dart';
import 'gen/bus_texts_en.dart';
import 'text_group.dart';

export 'gen/bus_texts.dart' show BusTexts;

final busTexts = TextGroup<BusTexts>(BusTextsEn());

/// The texts of Bus Fare, in the language of the app.
BusTexts get busWords => busTexts.now;
