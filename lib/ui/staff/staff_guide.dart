import '../../l10n/staff_texts.dart';
import '../guide/spot.dart';

List<GuideStep> get staffGuide => [
  GuideStep.press('add', staffWords.guideAdd),
  GuideStep.fill('name', staffWords.guideName),
  GuideStep.fill('salary', staffWords.guideSalary),
  GuideStep.press('save', staffWords.guideSave, saves: true),
  GuideStep.look('employee', staffWords.guideEmployee),
  GuideStep.look('advance', staffWords.guideAdvance, keys: 'Ctrl+G'),
  GuideStep.look('pay', staffWords.guidePay, keys: 'Ctrl+O'),
  GuideStep.help,
];
