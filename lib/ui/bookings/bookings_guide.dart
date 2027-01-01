import '../../l10n/bookings_texts.dart';
import '../guide/spot.dart';

List<GuideStep> get bookingsGuide => [
  GuideStep.press('add', bookingsWords.guideAdd),
  GuideStep.fill('name', bookingsWords.guideName),
  GuideStep.fill('rate', bookingsWords.guideRate),
  GuideStep.press('save', bookingsWords.guideSave, saves: true),
  GuideStep.look('book', bookingsWords.guideBook, keys: 'Ctrl+N'),
  GuideStep.look('calendar', bookingsWords.guideCalendar),
  GuideStep.help,
];
