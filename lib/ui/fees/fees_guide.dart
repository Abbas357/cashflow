import '../guide/spot.dart';

List<GuideStep> get feesGuide => [
  GuideStep.press('add', 'Press here to add your first member or student.', keys: 'Ctrl+M'),
  GuideStep.fill('group', 'Type the class, batch or plan they are in, such as Class 5 or Morning.'),
  GuideStep.fill('fee', 'Type what each member of it pays a month.'),
  GuideStep.fill('name', 'Type the name of the member.'),
  GuideStep.press('save', 'Press to save the member.', saves: true),
  GuideStep.look('month', 'This month at a glance: how much came in, and who has not paid yet.'),
  GuideStep.look('collect', 'When someone pays, press here. You can take one month or several.', keys: 'Ctrl+I'),
  GuideStep.help,
];
