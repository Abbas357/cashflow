import '../../l10n/rent_texts.dart';
import '../guide/spot.dart';

List<GuideStep> get rentGuide => [
  GuideStep.press('add', rentWords.guideAdd, keys: 'Ctrl+T'),
  GuideStep.fill('unit', rentWords.guideUnit),
  GuideStep.fill('name', rentWords.guideName),
  GuideStep.fill('rent', rentWords.guideRent),
  GuideStep.press('save', rentWords.guideSave, saves: true),
  GuideStep.look('month', rentWords.guideMonth),
  GuideStep.look('collect', rentWords.guideCollect, keys: 'Ctrl+I'),
  GuideStep.help,
];
