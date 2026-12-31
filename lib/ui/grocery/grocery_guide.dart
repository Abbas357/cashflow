import '../../l10n/grocery_texts.dart';
import '../guide/spot.dart';

List<GuideStep> get groceryGuide => [
  GuideStep.press('setup', groceryWords.guideSetUp),
  GuideStep.press('use', groceryWords.guideUse),
  GuideStep.fill('budget', groceryWords.guideBudget, optional: true),
  GuideStep.press('start', groceryWords.guideStart, saves: true),
  GuideStep.look('left', groceryWords.guideLeft),
  GuideStep.look('buy', groceryWords.guideBuy, keys: 'Ctrl+O'),
  GuideStep.help,
];
