import '../../l10n/group_texts.dart';
import '../guide/spot.dart';

List<GuideStep> get groupGuide => [
  GuideStep.press('setup', groupWords.guidePeople),
  GuideStep.fill('people', groupWords.guideName),
  GuideStep.press('save', groupWords.guideStart, saves: true),
  GuideStep.look('expense', groupWords.guideExpense, keys: 'Ctrl+O'),
  GuideStep.look('owes', groupWords.guideOwes),
  GuideStep.help,
];
