import '../../l10n/debt_texts.dart';
import '../guide/spot.dart';

List<GuideStep> get debtGuide => [
  GuideStep.press('give', debtWords.guideGive, keys: 'Ctrl+G'),
  GuideStep.fill('name', debtWords.guideName),
  GuideStep.fill('amount', debtWords.guideAmount),
  GuideStep.press('save', debtWords.guideSave, saves: true),
  GuideStep.look('person', debtWords.guidePerson),
  GuideStep.look('settle', debtWords.guideSettle),
  GuideStep.help,
];
