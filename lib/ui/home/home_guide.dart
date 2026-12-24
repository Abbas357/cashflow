import '../guide/spot.dart';

const expenseGuide = [
  GuideStep.press('in', 'Press here when money comes in, such as pay or a sale. A form opens to write it down.', keys: 'Ctrl+I'),
  GuideStep.fill('amount', 'Type how much came in.'),
  GuideStep.fill('note', 'Write what it was for, so you still know next month. It can stay empty.', optional: true),
  GuideStep.press('save', 'Press to save it and go back to your cash book.', saves: true),
  GuideStep.look('entry', 'Here is your entry, with the balance after it. Press it to change or delete it.'),
  GuideStep.look('out', 'Press here when you spend. The balance goes down by itself.', keys: 'Ctrl+O'),
  GuideStep.help,
];
