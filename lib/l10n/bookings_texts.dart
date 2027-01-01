import 'gen/bookings_texts.dart';
import 'gen/bookings_texts_en.dart';
import 'text_group.dart';

export 'gen/bookings_texts.dart' show BookingsTexts;

final bookingsTexts = TextGroup<BookingsTexts>(BookingsTextsEn());

/// The texts of Bookings and Rentals, in the language of the app.
BookingsTexts get bookingsWords => bookingsTexts.now;
