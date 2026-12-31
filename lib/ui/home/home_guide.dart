import '../../l10n/shared_texts.dart';
import '../guide/spot.dart';

List<GuideStep> get expenseGuide => [
  GuideStep.press('in', texts.homeGuideIn, keys: 'Ctrl+I'),
  GuideStep.fill('amount', texts.homeGuideAmount),
  GuideStep.fill('note', texts.homeGuideNote, optional: true),
  GuideStep.press('save', texts.homeGuideSave, saves: true),
  GuideStep.look('entry', texts.homeGuideEntry),
  GuideStep.look('out', texts.homeGuideOut, keys: 'Ctrl+O'),
  GuideStep.help,
];
