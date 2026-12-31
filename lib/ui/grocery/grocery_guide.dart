import '../guide/spot.dart';

List<GuideStep> get groceryGuide => [
  GuideStep.press('setup', 'Press here to begin: first the list of what your home buys, then the month.'),
  GuideStep.press('use', 'This is a list to start from. Press here to use it. You can change it at any time.'),
  GuideStep.fill('budget', 'Type what you want to spend this month. It can stay empty.', optional: true),
  GuideStep.press('start', 'Press to start the month.', saves: true),
  GuideStep.look('left', 'What you have spent and what is left of the budget show here.'),
  GuideStep.look('buy', 'At the shop, press here and tick things off as you buy them.', keys: 'Ctrl+O'),
  GuideStep.help,
];
