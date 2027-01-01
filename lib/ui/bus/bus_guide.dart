import '../../l10n/bus_texts.dart';
import '../guide/spot.dart';

List<GuideStep> get busGuide => [
  GuideStep.press('setup', busWords.guideSetup),
  GuideStep.fill('route', busWords.guideRoute),
  GuideStep.fill('bus', busWords.guideBus),
  GuideStep.fill('seats', busWords.guideSeats),
  GuideStep.press('save', busWords.guideSave, saves: true),
  GuideStep.look('sell', busWords.guideSell, keys: 'Ctrl+I'),
  GuideStep.look('day', busWords.guideDay),
  GuideStep.help,
];
