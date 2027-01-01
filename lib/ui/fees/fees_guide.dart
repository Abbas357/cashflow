import '../../l10n/fees_texts.dart';
import '../guide/spot.dart';

List<GuideStep> get feesGuide => [
  GuideStep.press('add', feesWords.guideAdd, keys: 'Ctrl+M'),
  GuideStep.fill('group', feesWords.guideGroup),
  GuideStep.fill('fee', feesWords.guideFee),
  GuideStep.fill('name', feesWords.guideName),
  GuideStep.press('save', feesWords.guideSave, saves: true),
  GuideStep.look('month', feesWords.guideMonth),
  GuideStep.look('collect', feesWords.guideCollect, keys: 'Ctrl+I'),
  GuideStep.help,
];
