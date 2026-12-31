import '../guide/spot.dart';

List<GuideStep> get rentGuide => [
  GuideStep.press('add', 'Press here to add your first tenant, with the house, flat or shop they rent.', keys: 'Ctrl+T'),
  GuideStep.fill('unit', 'Type what you call the place, such as Flat 2 or Shop 5.'),
  GuideStep.fill('name', 'Type the name of the tenant.'),
  GuideStep.fill('rent', 'Type the rent for one month.'),
  GuideStep.press('save', 'Press to save the tenant.', saves: true),
  GuideStep.look('month', 'This month at a glance: what is due, what came in and what is late.'),
  GuideStep.look('collect', 'When a tenant pays, press here. You can give them a receipt.', keys: 'Ctrl+I'),
  GuideStep.help,
];
