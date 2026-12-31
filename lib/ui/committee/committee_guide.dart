import '../../l10n/committee_texts.dart';
import '../guide/spot.dart';

List<GuideStep> get committeeGuide => [
  GuideStep.press('setup', committeeWords.guideSetUp),
  GuideStep.fill('amount', committeeWords.guideAmount),
  GuideStep.fill('members', committeeWords.guideMembers),
  GuideStep.press('save', committeeWords.guideStart, saves: true),
  GuideStep.look('round', committeeWords.guideRound),
  GuideStep.look('collect', committeeWords.guideCollect, keys: 'Ctrl+I'),
  GuideStep.help,
];
