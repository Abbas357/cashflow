import '../guide/spot.dart';

List<GuideStep> get instalmentsGuide => [
  GuideStep.press('plan', 'Press here to write your first plan: one you collect, or one you pay.', keys: 'Ctrl+N'),
  GuideStep.fill('name', 'Type the name of the other person. The rest about them can wait.'),
  GuideStep.fill('price', 'Type the whole price by instalments.'),
  GuideStep.fill('count', 'Type how many instalments. Every due day and its amount is shown below, and any of them can be changed.'),
  GuideStep.press('save', 'Press to save the plan.', saves: true),
  GuideStep.look('receive', 'When money comes, press here. What is due is already filled in, and a receipt is made.', keys: 'Ctrl+I'),
  GuideStep.look('month', 'What is due this month, what has come in and who is late. From here you can remind them one after another.'),
  GuideStep.help,
];
