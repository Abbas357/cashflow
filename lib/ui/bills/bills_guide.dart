import '../../l10n/bills_texts.dart';
import '../guide/spot.dart';

List<GuideStep> get billsGuide => [
  GuideStep.press('add', billsWords.guideAdd, keys: 'Ctrl+I'),
  GuideStep.press('add-bill', billsWords.guideBill),
  GuideStep.fill('name', billsWords.guideName),
  GuideStep.fill('amount', billsWords.guideAmount),
  GuideStep.look('due', billsWords.guideDue),
  GuideStep.press('save', billsWords.guideSave, saves: true),
  GuideStep.look('bill', billsWords.guideHere),
  GuideStep.press('add', billsWords.guideAddThing, keys: 'Ctrl+I'),
  GuideStep.press('add-thing', billsWords.guideThing),
  GuideStep.fill('title', billsWords.guideTitle),
  GuideStep.fill('amount', billsWords.guideThingAmount, optional: true),
  GuideStep.press('save', billsWords.guideKeep, saves: true),
  GuideStep.look('totals', billsWords.guideTotals),
  GuideStep.look('afford', billsWords.guideAfford),
  GuideStep.look('done', billsWords.guideDone, keys: 'Ctrl+O'),
  GuideStep.help,
];
