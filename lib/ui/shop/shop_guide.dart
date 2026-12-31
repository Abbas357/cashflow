import '../guide/spot.dart';

List<GuideStep> get shopGuide => [
  GuideStep.press('add', 'Press here to add the first thing you sell.'),
  GuideStep.fill('name', 'Type what it is called.'),
  GuideStep.fill('price', 'Type the price you sell it for.'),
  GuideStep.press('save', 'Press to save the product.', saves: true),
  GuideStep.look('product', 'Here is your product. To sell one, press it and it goes on the ticket.'),
  GuideStep.look('charge', 'Then press here to take the money. The sale is saved, and the stock goes down by itself.', keys: 'F9'),
  GuideStep.help,
];
