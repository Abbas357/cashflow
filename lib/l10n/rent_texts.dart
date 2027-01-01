import 'gen/rent_texts.dart';
import 'gen/rent_texts_en.dart';
import 'text_group.dart';

export 'gen/rent_texts.dart' show RentTexts;

final rentTexts = TextGroup<RentTexts>(RentTextsEn());

/// The texts of Rent and Tenants, in the language of the app.
RentTexts get rentWords => rentTexts.now;
