import '../../l10n/tailor_texts.dart';
import '../guide/spot.dart';

List<GuideStep> get tailorGuide => [
  GuideStep.press('setup', tailorWords.guideSetup),
  GuideStep.fill('shop', tailorWords.guideShop),
  GuideStep.fill('price', tailorWords.guidePrice),
  GuideStep.press('save', tailorWords.guideSave, saves: true),
  GuideStep.look('order', tailorWords.guideOrder, keys: 'Ctrl+N'),
  GuideStep.look('measure', tailorWords.guideMeasure, keys: 'Ctrl+M'),
  GuideStep.look('today', tailorWords.guideToday),
  GuideStep.help,
];
