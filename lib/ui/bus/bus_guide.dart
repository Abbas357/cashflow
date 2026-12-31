import '../guide/spot.dart';

List<GuideStep> get busGuide => [
  GuideStep.press('setup', 'Press here to set up your buses.'),
  GuideStep.fill('route', 'Type where the bus goes from and to, and the usual fare for one seat.'),
  GuideStep.fill('bus', 'Type a name or number for the bus.'),
  GuideStep.fill('seats', 'Type how many seats it has. They are drawn below by themselves.'),
  GuideStep.press('save', 'Press to save the bus and its route.', saves: true),
  GuideStep.look('sell', 'Press here to sell seats: add a trip, tap its green seats, and give the passenger a ticket.', keys: 'Ctrl+I'),
  GuideStep.look('day', 'The day at a glance: seats booked, money collected and what is left after costs.'),
  GuideStep.help,
];
