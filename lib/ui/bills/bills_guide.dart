import '../guide/spot.dart';

List<GuideStep> get billsGuide => [
  GuideStep.press('add', 'Press here to add your first bill, such as rent, electricity or the internet.', keys: 'Ctrl+I'),
  GuideStep.press('add-bill', 'A bill comes again and again. Press it.'),
  GuideStep.fill('name', 'Type what the bill is called.'),
  GuideStep.fill('amount', 'Type how much you pay each time. If that changes, such as for electricity, choose Varies.'),
  GuideStep.look('due', 'This is the day it is first due. Press it to choose another day, or go on.'),
  GuideStep.press('save', 'Press to save the bill. You are reminded before it is due.', saves: true),
  GuideStep.look('bill', 'Here is your bill, with the day it is due. Press it to see its payments or change it.'),
  GuideStep.press('add', 'Now a thing to do: something to buy, collect or pay. Press Add again.', keys: 'Ctrl+I'),
  GuideStep.press('add-thing', 'This time choose a thing to do.'),
  GuideStep.fill('title', 'Type what it is, such as school shoes. Above it, choose Buy, Collect, Pay or Other.'),
  GuideStep.fill('amount', 'Type what you think it will be. You can leave this out, and choose a day under it.', optional: true),
  GuideStep.press('save', 'Press to keep it.', saves: true),
  GuideStep.look('totals', 'What there is to pay, to buy and to collect, all together. Press one to see only those.'),
  GuideStep.look('afford', 'Choose a cash book here, and see what is left after all of it.'),
  GuideStep.look('done', 'When a bill is paid or a thing is done, press here. It can record the money in your cash book too.', keys: 'Ctrl+O'),
  GuideStep.help,
];
