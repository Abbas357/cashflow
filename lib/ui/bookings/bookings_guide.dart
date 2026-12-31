import '../guide/spot.dart';

List<GuideStep> get bookingsGuide => [
  GuideStep.press('add', 'Press here to add the first thing you hire out, such as a hall, a car or chairs.'),
  GuideStep.fill('name', 'Type what it is called.'),
  GuideStep.fill('rate', 'Choose how you charge for it, and type the rate.'),
  GuideStep.press('save', 'Press to add it.', saves: true),
  GuideStep.look('book', 'When someone wants it, press here to book it for their dates.', keys: 'Ctrl+N'),
  GuideStep.look('calendar', 'The calendar shows what is booked on each day.'),
  GuideStep.help,
];
