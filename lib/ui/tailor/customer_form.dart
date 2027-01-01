import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/shared_texts.dart';
import '../../l10n/tailor_texts.dart';
import '../../services/contact_picker.dart';
import '../../state/tailor_controller.dart';
import '../people/id_card_field.dart';
import '../widgets/common.dart';
import 'tailor_widgets.dart';

/// A new customer, or [personId] changed. Returns the person's id.
Future<String?> openCustomerForm(BuildContext context, {String? personId, String name = ''}) {
  final c = context.read<TailorController>();
  return openAdaptive<String>(
    context,
    ChangeNotifierProvider.value(value: c, child: CustomerForm(personId: personId, name: name)),
    width: 560,
    height: 800,
  );
}

class CustomerForm extends StatefulWidget {
  final String? personId;

  /// What was typed in a search that found nobody: a name or a phone number.
  final String name;

  const CustomerForm({super.key, this.personId, this.name = ''});

  @override
  State<CustomerForm> createState() => _CustomerFormState();
}

class _CustomerFormState extends State<CustomerForm> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _card = TextEditingController();
  final _note = TextEditingController();
  final _number = TextEditingController();
  /// The number offered is not a wish: whichever is free when it is saved is given.
  int? _offered;
  TailorFigure _figure = TailorFigure.man;
  String? _nameError, _emailError;
  bool _saving = false;

  ClientState? get _old => widget.personId == null ? null : context.read<TailorController>().book.customer(widget.personId!);

  @override
  void initState() {
    super.initState();
    final old = _old;
    if (old == null) {
      final typed = widget.name.trim();
      (RegExp(r'^[\d\s+()-]+$').hasMatch(typed) ? _phone : _name).text = typed;
      _offered = context.read<TailorController>().book.nextCustomerNumber;
      _number.text = '$_offered';
      return;
    }
    _name.text = old.person.name;
    _phone.text = old.person.phone;
    _email.text = old.person.email;
    _card.text = old.customer?.card ?? '';
    _note.text = old.customer?.note ?? '';
    _number.text = old.number;
    _figure = old.figure;
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _card, _note, _number]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _contacts() async {
    final picked = await ContactPicker.pick();
    if (picked == null || !mounted) return;
    setState(() {
      if (picked.name.isNotEmpty) _name.text = picked.name;
      if (picked.phone.isNotEmpty) _phone.text = picked.phone;
      _nameError = null;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    final email = _email.text.trim().toLowerCase();
    setState(() {
      _nameError = _name.text.trim().isEmpty ? texts.nameMissing : null;
      _emailError = email.isNotEmpty && !looksLikeEmail(email) ? texts.emailWrong : null;
    });
    if (_nameError != null || _emailError != null) return;
    setState(() => _saving = true);
    final c = context.read<TailorController>();
    final number = int.tryParse(_number.text);
    String? id;
    final ok = await tailorTry(
      context,
      () async => id = await c.saveCustomer(
        personId: widget.personId,
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        email: email,
        figure: _figure,
        card: _card.text,
        note: _note.text,
        number: number == _offered ? null : number,
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.pop(context, id);
  }

  static String _known(ClientState c) => [
    c.name,
    if (c.number.isNotEmpty) tailorWords.customerNumberedInside(c.number),
    if (c.person.phone.isNotEmpty) c.person.phone,
  ].join(texts.comma);

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TailorController>();
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final side = context.isPhone ? 16.0 : 24.0;
    final typed = _name.text.trim().toLowerCase();
    final same = c.book.customers.where((x) => x.id != widget.personId && typed.isNotEmpty && x.name.trim().toLowerCase() == typed).firstOrNull;
    return Scaffold(
      appBar: AppBar(title: Text(widget.personId == null ? tailorWords.customerNew : tailorWords.customerEdit)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 12, side, 24),
        children: [
          TextField(
            controller: _name,
            autofocus: widget.personId == null && _name.text.isEmpty,
            maxLength: 100,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() => _nameError = null),
            decoration: InputDecoration(
              labelText: texts.name,
              counterText: '',
              errorText: _nameError,
              prefixIcon: const Icon(Icons.person_outline_rounded),
              suffixIcon: ContactPicker.supported
                  ? IconButton(tooltip: texts.contactPick, icon: const Icon(Icons.contacts_outlined), onPressed: _contacts)
                  : null,
            ),
          ),
          if (same != null) ...[
            const SizedBox(height: 10),
            TailorNotice(
              tailorWords.customerExists(_known(same)),
              action: widget.personId == null
                  ? TextButton(onPressed: () => Navigator.pop(context, same.id), child: Text(tailorWords.customerSame))
                  : null,
            ),
          ],
          const SizedBox(height: 14),
          Text(tailorWords.customerFigure, style: t.labelLarge),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final f in TailorFigure.values) ...[
                if (f != TailorFigure.values.first) const SizedBox(width: 8),
                Expanded(child: _figureCard(f)),
              ],
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            maxLength: 30,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: texts.phoneOptional, counterText: '', prefixIcon: const Icon(Icons.phone_outlined)),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _number,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(7)],
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: tailorWords.customerNumber,
              helperText: tailorWords.customerNumberHelp,
              prefixIcon: const Icon(Icons.tag_rounded),
            ),
          ),
          const SizedBox(height: 14),
          IdCardField(controller: _card, helper: tailorWords.customerCardHelp),
          const SizedBox(height: 14),
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autocorrect: false,
            maxLength: 200,
            onChanged: (_) => _emailError == null ? null : setState(() => _emailError = null),
            decoration: InputDecoration(labelText: texts.emailOptional, counterText: '', errorText: _emailError, prefixIcon: const Icon(Icons.mail_outline_rounded)),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _note,
            minLines: 1,
            maxLines: 4,
            maxLength: 1000,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: tailorWords.noteOptional, counterText: '', prefixIcon: const Icon(Icons.notes_rounded)),
          ),
          const SizedBox(height: 10),
          Text(tailorWords.customerOnlyName, style: t.bodySmall?.copyWith(color: cash.muted)),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 8, side, 12 + MediaQuery.viewInsetsOf(context).bottom),
          child: FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50), backgroundColor: tailorColors(context).add, foregroundColor: Colors.white),
            onPressed: _saving || !c.canEdit ? null : _save,
            child: Text(tailorWords.customerSave),
          ),
        ),
      ),
    );
  }

  Widget _figureCard(TailorFigure f) {
    final on = _figure == f;
    final tone = tailorTone(context);
    return Semantics(
      selected: on,
      button: true,
      child: Material(
        color: on ? tone.withValues(alpha: 0.12) : Colors.transparent,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: on ? tone : context.cash.hairline, width: on ? 1.6 : 1),
          borderRadius: BorderRadius.circular(AppTheme.radius),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => setState(() => _figure = f),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              children: [
                SizedBox(height: 84, child: ExcludeSemantics(child: FigurePicture(f, ''))),
                const SizedBox(height: 4),
                Text(f.label, style: Theme.of(context).textTheme.labelLarge),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
