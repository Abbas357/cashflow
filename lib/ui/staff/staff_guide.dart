import '../guide/spot.dart';

List<GuideStep> get staffGuide => [
  GuideStep.press('add', 'Press here to add the first person who works for you.'),
  GuideStep.fill('name', 'Type their name.'),
  GuideStep.fill('salary', 'Choose a monthly salary or a daily wage, and type how much it is.'),
  GuideStep.press('save', 'Press to save. Their pay is worked out for you every month.', saves: true),
  GuideStep.look('employee', 'Here they are, with what is still to be paid. Press to add days absent, a bonus or a deduction.'),
  GuideStep.look('advance', 'If you give some of the salary early, press here. It is taken off on pay day.', keys: 'Ctrl+G'),
  GuideStep.look('pay', 'On pay day, press here. You can give a salary slip too.', keys: 'Ctrl+O'),
  GuideStep.help,
];
