import '../guide/spot.dart';

List<GuideStep> get savingsGuide => [
  GuideStep.press('add', 'Press here to add your first goal, such as a phone, a trip or a safety fund.'),
  GuideStep.fill('name', 'Type what you are saving for.'),
  GuideStep.fill('target', 'Type how much you need in all.'),
  GuideStep.press('save', 'Press to create the goal. You will see how far you have come.', saves: true),
  GuideStep.look('goal', 'Here is your goal, with what is saved so far. Press it to see every deposit or change it.'),
  GuideStep.look('put', 'Each time you put money aside, press here. The goal fills up as you go.', keys: 'Ctrl+I'),
  GuideStep.help,
];
