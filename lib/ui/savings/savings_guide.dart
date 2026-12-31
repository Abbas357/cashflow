import '../../l10n/savings_texts.dart';
import '../guide/spot.dart';

List<GuideStep> get savingsGuide => [
  GuideStep.press('add', savingsWords.guideAdd),
  GuideStep.fill('name', savingsWords.guideName),
  GuideStep.fill('target', savingsWords.guideTarget),
  GuideStep.press('save', savingsWords.guideSave, saves: true),
  GuideStep.look('goal', savingsWords.guideGoal),
  GuideStep.look('put', savingsWords.guidePut, keys: 'Ctrl+I'),
  GuideStep.help,
];
