import '../guide/spot.dart';

List<GuideStep> get committeeGuide => [
  GuideStep.press('setup', 'Press here to set up your committee.'),
  GuideStep.fill('amount', 'Type what each share pays every round.'),
  GuideStep.fill('members', 'Type a name and press Add, once for each member. You need two or more.'),
  GuideStep.press('save', 'Press to start the committee.', saves: true),
  GuideStep.look('round', 'This round at a glance: who has paid, and who takes the pot.'),
  GuideStep.look('collect', 'When a member pays, press here.', keys: 'Ctrl+I'),
  GuideStep.help,
];
