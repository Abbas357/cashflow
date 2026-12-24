import '../guide/spot.dart';

const billsGuide = [
  GuideStep.press('add', 'Press here to add your first bill, such as rent, electricity or the internet.', keys: 'Ctrl+I'),
  GuideStep.fill('name', 'Type what the bill is called.'),
  GuideStep.fill('amount', 'Type how much you pay each time. If that changes, such as for electricity, choose Varies.'),
  GuideStep.look('due', 'This is the day it is first due. Press it to choose another day, or go on.'),
  GuideStep.press('save', 'Press to save the bill. You are reminded before it is due.', saves: true),
  GuideStep.look('bill', 'Here is your bill, with the day it is due. Press it to see its payments or change it.'),
  GuideStep.look('pay', 'When you have paid a bill, press here. The next one is set by itself.', keys: 'Ctrl+O'),
  GuideStep.help,
];
