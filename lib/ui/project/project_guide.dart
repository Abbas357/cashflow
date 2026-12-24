import '../guide/spot.dart';

const projectGuide = [
  GuideStep.press('setup', 'Press here to set up the job.'),
  GuideStep.fill('client', 'Type who the job is for. It can stay empty for now.', optional: true),
  GuideStep.fill('price', 'Type the price you agreed for the whole job.'),
  GuideStep.press('save', 'Press to start the project.', saves: true),
  GuideStep.look('job', 'The job at a glance: the price, and what the client has still to pay.'),
  GuideStep.look('cost', 'Each time you buy something for the job or pay a worker, press here.', keys: 'Ctrl+O'),
  GuideStep.look('receive', 'When the client pays you, press here.', keys: 'Ctrl+I'),
  GuideStep.help,
];
