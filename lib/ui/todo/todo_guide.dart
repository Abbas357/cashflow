import '../guide/spot.dart';

const todoGuide = [
  GuideStep.press('add', 'Press here to write the first thing to buy, collect or pay.'),
  GuideStep.fill('title', 'Type what it is, such as school shoes. Above it, choose Buy, Collect, Pay or Other.'),
  GuideStep.fill('amount', 'Type what you think it will be. You can leave this out, and choose a day under it.', optional: true),
  GuideStep.press('save', 'Press to keep it.', saves: true),
  GuideStep.look('totals', 'What there is to buy, to collect and to pay, all together. Press one to see only those.'),
  GuideStep.look('afford', 'Choose a cash book here, and see what is left after all of it.'),
  GuideStep.look('finish', 'When it is done, press its circle or this button. It can record the money in your cash book too.', keys: 'Ctrl+I'),
  GuideStep.help,
];
