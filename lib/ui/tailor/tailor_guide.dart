import '../guide/spot.dart';

List<GuideStep> get tailorGuide => [
  GuideStep.press('setup', 'Press here to set up your shop.'),
  GuideStep.fill('shop', 'Type the name of your shop. It is printed on every receipt.'),
  GuideStep.fill('price', 'Tick what you make, and type your usual price for one. The rest can wait.'),
  GuideStep.press('save', 'Press to start.', saves: true),
  GuideStep.look('order', 'When a customer brings cloth, press here: who it is for, what to make and the delivery day.', keys: 'Ctrl+N'),
  GuideStep.look('measure', 'Measurements alone start here. A picture shows where the tape goes for each one.', keys: 'Ctrl+M'),
  GuideStep.look('today', 'What is due today, what is late, and what is ready and waiting. Press one to see its orders.'),
  GuideStep.help,
];
