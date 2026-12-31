import '../guide/spot.dart';

List<GuideStep> get clinicGuide => [
  GuideStep.press('setup', 'Press here to set up your clinic.'),
  GuideStep.fill('doctor', 'Type the name of the doctor who sees the patients.'),
  GuideStep.fill('consultation', 'Type the fee of a consultation. The other fees can wait.'),
  GuideStep.press('save', 'Press to start your clinic.', saves: true),
  GuideStep.look('visit', 'When a patient comes, press here. They get the next token.', keys: 'Ctrl+N'),
  GuideStep.look('day', 'The day at a glance: the patients, the fees taken and what is still owed.'),
  GuideStep.help,
];
