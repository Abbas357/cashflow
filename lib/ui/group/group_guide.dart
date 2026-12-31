import '../guide/spot.dart';

List<GuideStep> get groupGuide => [
  GuideStep.press('setup', 'Press here to add the people who share the costs.'),
  GuideStep.fill('people', 'Type a name and press Add, once for each person. You are in the group already.'),
  GuideStep.press('save', 'Press to start the group.', saves: true),
  GuideStep.look('expense', 'When someone pays for the group, press here. It is shared between everyone.', keys: 'Ctrl+O'),
  GuideStep.look('owes', 'Who owes whom shows here, in as few payments as possible.'),
  GuideStep.help,
];
