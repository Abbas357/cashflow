import '../../l10n/shop_texts.dart';
import '../guide/spot.dart';

List<GuideStep> get shopGuide => [
  GuideStep.press('add', shopWords.guideAdd),
  GuideStep.fill('name', shopWords.guideName),
  GuideStep.fill('price', shopWords.guidePrice),
  GuideStep.press('save', shopWords.guideSave, saves: true),
  GuideStep.look('product', shopWords.guideProduct),
  GuideStep.look('charge', shopWords.guideCharge, keys: 'F9'),
  GuideStep.help,
];
