import '../../l10n/invoices_texts.dart';
import '../guide/spot.dart';

List<GuideStep> get invoicesGuide => [
  GuideStep.press('add', invoicesWords.guideAdd, keys: 'Ctrl+N'),
  GuideStep.fill('customer', invoicesWords.guideCustomer),
  GuideStep.fill('line', invoicesWords.guideLine),
  GuideStep.press('issue', invoicesWords.guideIssue, saves: true),
  GuideStep.look('invoice', invoicesWords.guideInvoice),
  GuideStep.look('receive', invoicesWords.guideReceive, keys: 'Ctrl+I'),
  GuideStep.help,
];
