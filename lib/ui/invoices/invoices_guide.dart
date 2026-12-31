import '../guide/spot.dart';

List<GuideStep> get invoicesGuide => [
  GuideStep.press('add', 'Press here to make your first invoice.', keys: 'Ctrl+N'),
  GuideStep.fill('customer', 'Type who the invoice is for.'),
  GuideStep.fill('line', 'Type what you sold or did, how many, and the price of one. The total is worked out for you.'),
  GuideStep.press('issue', 'Press to give the invoice its number and save it.', saves: true),
  GuideStep.look('invoice', 'Here is your invoice, with what is owed. Press it to send it as a PDF.'),
  GuideStep.look('receive', 'When the customer pays, press here. It can be a part or all of it.', keys: 'Ctrl+I'),
  GuideStep.help,
];
