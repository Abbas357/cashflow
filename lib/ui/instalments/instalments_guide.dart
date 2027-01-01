import '../../l10n/instalments_texts.dart';
import '../guide/spot.dart';

List<GuideStep> get instalmentsGuide => [
  GuideStep.press('plan', instalmentsWords.guidePlan, keys: 'Ctrl+N'),
  GuideStep.fill('name', instalmentsWords.guideName),
  GuideStep.fill('price', instalmentsWords.guidePrice),
  GuideStep.fill('count', instalmentsWords.guideCount),
  GuideStep.press('save', instalmentsWords.guideSave, saves: true),
  GuideStep.look('receive', instalmentsWords.guideReceive, keys: 'Ctrl+I'),
  GuideStep.look('month', instalmentsWords.guideMonth),
  GuideStep.help,
];
