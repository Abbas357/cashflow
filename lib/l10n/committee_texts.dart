import 'gen/committee_texts.dart';
import 'gen/committee_texts_en.dart';
import 'text_group.dart';

final committeeTexts = TextGroup<CommitteeTexts>(CommitteeTextsEn());

/// The texts of the Committee, in the language of the app.
CommitteeTexts get committeeWords => committeeTexts.now;
