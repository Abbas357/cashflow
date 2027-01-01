import 'gen/clinic_texts.dart';
import 'gen/clinic_texts_en.dart';
import 'text_group.dart';

export 'gen/clinic_texts.dart' show ClinicTexts;

final clinicTexts = TextGroup<ClinicTexts>(ClinicTextsEn());

/// The texts of Clinic, in the language of the app.
ClinicTexts get clinicWords => clinicTexts.now;
