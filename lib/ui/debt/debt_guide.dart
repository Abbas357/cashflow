import '../guide/spot.dart';

List<GuideStep> get debtGuide => [
  GuideStep.press('give', 'Press here when you lend someone money.', keys: 'Ctrl+G'),
  GuideStep.fill('name', 'Type the name of the person.'),
  GuideStep.fill('amount', 'Type how much you gave.'),
  GuideStep.press('save', 'Press to save it. Now you will not forget who owes you.', saves: true),
  GuideStep.look('person', 'Here is the person, with what they owe. Press to see every line or remind them.'),
  GuideStep.look('settle', 'When money is paid back, all of it or a part, press here.'),
  GuideStep.help,
];
