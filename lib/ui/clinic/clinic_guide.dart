import '../../l10n/clinic_texts.dart';
import '../guide/spot.dart';

List<GuideStep> get clinicGuide => [
  GuideStep.press('setup', clinicWords.guideSetup),
  GuideStep.fill('doctor', clinicWords.guideDoctor),
  GuideStep.fill('consultation', clinicWords.guideConsultation),
  GuideStep.press('save', clinicWords.guideSave, saves: true),
  GuideStep.look('visit', clinicWords.guideVisit, keys: 'Ctrl+N'),
  GuideStep.look('day', clinicWords.guideDay),
  GuideStep.help,
];
