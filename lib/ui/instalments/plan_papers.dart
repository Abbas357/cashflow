import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../state/instalment_controller.dart';
import '../../state/instalment_paper.dart';
import '../../state/settings_controller.dart';
import '../debt/debt_widgets.dart' show DebtButton;
import '../people/id_card_field.dart';
import '../people/send_reminder.dart';
import '../reports/drawn_sheet.dart';
import '../reports/paper_page.dart';
import '../widgets/common.dart';
import 'instalment_widgets.dart';

Future<void> _show(BuildContext context, String title, List<Sheet> sheets, {String? message, Person? to}) async {
  final paper = await sheetPaper(title, sheets, by: context.read<InstalmentController>().shop, message: message, to: to);
  if (context.mounted) await openPaper(context, paper);
}

Future<void> showReceiptPaper(BuildContext context, PlanReceipt r) {
  final c = context.read<InstalmentController>();
  return _show(
    context,
    '${receiptKind(r)}, ${r.plan.name}',
    [planReceipt(r, c.book.settings, shop: c.shop)],
    message: receiptText(r, c.book.settings, shop: c.shop),
    to: r.plan.other.person,
  );
}

Future<void> showStatement(BuildContext context, PlanState p) {
  final c = context.read<InstalmentController>();
  return _show(context, 'Statement, ${p.name}', statementPapers(p, c.book.settings, shop: c.shop), to: p.other.person);
}

/// Both people are named on it, so mine are asked for the first time.
Future<void> showAgreement(BuildContext context, PlanState p) async {
  final c = context.read<InstalmentController>();
  final country = context.read<SettingsController>().country;
  if (c.canEdit && c.book.settings.name.trim().isEmpty) {
    final saved = await openPaperDetails(context, first: true);
    if (saved != true || !context.mounted) return;
  }
  await _show(context, 'Agreement, ${p.name}', agreementPapers(p, c.book.settings, shop: c.shop, country: country), to: p.other.person);
}

void remindPlan(BuildContext context, PlanState p) => showSendReminder(
  context,
  person: p.other.person,
  message: instalmentAskText(p, context.read<InstalmentController>().shop),
  subject: p.title,
  country: context.read<SettingsController>().country,
);

/// One after another, as in Fee Collection.
void remindAll(BuildContext context, List<PlanState> plans) {
  final shop = context.read<InstalmentController>().shop;
  if (plans.isEmpty) return;
  showSendReminders(
    context,
    to: [for (final p in plans) (person: p.other.person, name: p.name, message: instalmentAskText(p, shop))],
    subject: 'Instalment reminder',
    country: context.read<SettingsController>().country,
  );
}

void remindGuarantors(BuildContext context, PlanState p) {
  final shop = context.read<InstalmentController>().shop;
  showSendReminders(
    context,
    to: [for (final g in p.guarantors) (person: g.person, name: g.name, message: guarantorAskText(p, g, shop))],
    subject: 'Instalment reminder',
    country: context.read<SettingsController>().country,
  );
}

/// Who gives the papers. True once saved.
Future<bool?> openPaperDetails(BuildContext context, {bool first = false}) {
  final c = context.read<InstalmentController>();
  return openAdaptive<bool>(context, ChangeNotifierProvider.value(value: c, child: _PaperDetails(first: first)), height: 680);
}

class _PaperDetails extends StatefulWidget {
  final bool first;

  const _PaperDetails({required this.first});

  @override
  State<_PaperDetails> createState() => _PaperDetailsState();
}

class _PaperDetailsState extends State<_PaperDetails> {
  late final InstalmentSettings _old = context.read<InstalmentController>().book.settings;
  late final _name = TextEditingController(text: context.read<InstalmentController>().shop);
  late final _phone = TextEditingController(text: _old.phone);
  late final _address = TextEditingController(text: _old.address);
  late final _card = TextEditingController(text: _old.card);
  late final _footer = TextEditingController(text: _old.footer);
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _address, _card, _footer]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final c = context.read<InstalmentController>();
    if (_name.text.trim().isEmpty) return setState(() => _error = 'Enter your name or your shop');
    setState(() => _saving = true);
    final ok = await planTry(
      context,
      () => c.saveSettings(
        InstalmentSettings(
          accountId: c.accountId,
          name: _name.text,
          address: _address.text,
          phone: _phone.text,
          footer: _footer.text,
          card: _card.text,
          createdAt: _old.createdAt,
        ),
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<InstalmentController>();
    final side = context.isPhone ? 16.0 : 24.0;
    const gap = SizedBox(height: 14);
    return Scaffold(
      appBar: AppBar(title: const Text('My details for papers')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 12, side, 24),
        children: [
          if (widget.first) ...[
            const PlanNotice('The agreement names both of you. Write yours once: the same details go on every paper.'),
            const SizedBox(height: 16),
          ],
          TextField(
            controller: _name,
            maxLength: 100,
            autofocus: _name.text.isEmpty,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            onChanged: (_) => _error == null ? null : setState(() => _error = null),
            decoration: InputDecoration(labelText: 'My name or shop', counterText: '', errorText: _error, prefixIcon: const Icon(Icons.storefront_outlined)),
          ),
          gap,
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            maxLength: 60,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Phone (optional)', counterText: '', prefixIcon: Icon(Icons.phone_outlined)),
          ),
          gap,
          TextField(
            controller: _address,
            maxLength: 200,
            minLines: 1,
            maxLines: 3,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Address (optional)', counterText: '', prefixIcon: Icon(Icons.place_outlined)),
          ),
          gap,
          IdCardField(controller: _card, helper: 'Printed only on the agreement.'),
          gap,
          TextField(
            controller: _footer,
            maxLength: 200,
            minLines: 1,
            maxLines: 3,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Last line of every paper (optional)',
              hintText: 'Thank you for paying on time',
              counterText: '',
              prefixIcon: Icon(Icons.short_text_rounded),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 8, side, 12 + MediaQuery.viewInsetsOf(context).bottom),
          child: DebtButton(
            label: widget.first ? 'Save and make the agreement' : 'Save',
            icon: Icons.check_rounded,
            color: planColors(context).add,
            onTap: c.canEdit && !_saving ? _save : null,
          ),
        ),
      ),
    );
  }
}
