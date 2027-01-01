import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/pay_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/ledger_controller.dart';
import '../reports/pdf_door.dart';
import '../shop/scanner.dart';
import '../widgets/common.dart';
import '../widgets/pay_block.dart';

// Its texts come in the same download as the page (lib/ui/parts.dart).
export '../../l10n/pay_texts.dart' show payTexts;

/// Their papers are written with the font of a PDF.
const _latinPapers = {
  AccountType.shop,
  AccountType.rent,
  AccountType.fees,
  AccountType.invoices,
  AccountType.bookings,
  AccountType.clinic,
  AccountType.tailor,
};

const _papers = {..._latinPapers, AccountType.instalments};

/// Where the owner of an account writes once how customers pay them. The others only read it.
class HowToPayPage extends StatefulWidget {
  final Account account;

  const HowToPayPage({super.key, required this.account});

  @override
  State<HowToPayPage> createState() => _HowToPayPageState();
}

class _HowToPayPageState extends State<HowToPayPage> {
  late final _details = TextEditingController(text: widget.account.pay?.details);
  late String _code = widget.account.pay?.code ?? '';
  bool _saving = false;

  bool get _owner => widget.account.role.canManage;
  bool get _prints => _papers.contains(widget.account.type);

  String get _written => _details.text.split('\n').map((l) => l.trimRight()).join('\n').trim();
  bool get _tooMany => _written.split('\n').length > PayDetails.maxLines;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  /// What is wrong with it, or null once it is taken.
  String? _take(String code) {
    // Postgres keeps no text with a zero in it.
    if (code.length > PayDetails.maxCode || code.contains('\u0000') || !PayCode.draws(code)) return payWords.codeTooLong;
    setState(() => _code = code);
    return null;
  }

  Future<void> _scan() => openCameraScanner(
    context,
    onCode: (code) async => _take(code),
    title: payWords.code,
    hint: payWords.codeScanHint,
    exactQr: true,
    noCamera: payWords.codeNoCamera,
  );

  Future<void> _paste() => showDialog<void>(context: context, builder: (_) => _PasteDialog(take: _take));

  Future<void> _save() async {
    if (_saving || _tooMany) return;
    setState(() => _saving = true);
    try {
      await context.read<LedgerController>().setPay(widget.account, PayDetails(details: _written, code: _code));
      if (!mounted) return;
      toast(context, texts.saved);
      Navigator.pop(context);
    } on ViewOnly {
      // The app has said why.
      if (mounted) setState(() => _saving = false);
    }
  }

  List<Widget> _detailsPart(TextTheme t, CashColors c) => [
    TextField(
      controller: _details,
      minLines: 3,
      maxLines: 8,
      maxLength: PayDetails.maxDetails,
      // [TextField.maxLength] counts an emoji as one; the cloud counts what it is made of.
      inputFormatters: [
        TextInputFormatter.withFunction((was, now) => now.text.length > PayDetails.maxDetails ? was : now),
      ],
      keyboardType: TextInputType.multiline,
      autocorrect: false,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        labelText: payWords.details,
        hintText: payWords.detailsHint,
        hintMaxLines: 4,
        alignLabelWithHint: true,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        helperText: payWords.detailsLines(PayDetails.maxLines),
        helperMaxLines: 3,
        errorText: _tooMany ? payWords.detailsTooMany(PayDetails.maxLines) : null,
      ),
    ),
    if (_latinPapers.contains(widget.account.type) && !Pdf.writes(_details.text)) ...[
      const SizedBox(height: 10),
      _Notice(Icons.translate_rounded, payWords.detailsLatin, color: c.outText),
    ],
    const SizedBox(height: 10),
    Text(_prints ? payWords.goesPapers : payWords.goesMessages, style: t.bodySmall?.copyWith(color: c.muted)),
  ];

  List<Widget> _codePart(TextTheme t, CashColors c) => [
    if (_code.isEmpty) ...[
      Text(payWords.codeFrom, style: t.bodyMedium),
      const SizedBox(height: 12),
    ] else ...[
      Center(
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: c.hairline),
            borderRadius: BorderRadius.circular(AppTheme.radius),
          ),
          child: PayCode(_code, size: 240),
        ),
      ),
      const SizedBox(height: 12),
      if (_owner) ...[
        Text(payWords.codeCheck, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
      ],
      _Notice(Icons.warning_amber_rounded, payWords.codeWarning, color: c.outText),
      const SizedBox(height: 10),
      Text(_prints ? payWords.codeOnPapers : payWords.codeOnScreen, style: t.bodySmall?.copyWith(color: c.muted)),
      const SizedBox(height: 12),
    ],
    if (_owner)
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          OutlinedButton.icon(
            onPressed: _scan,
            icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
            label: Text(_code.isEmpty ? payWords.codeScan : payWords.codeScanAgain),
          ),
          OutlinedButton.icon(
            onPressed: _paste,
            icon: const Icon(Icons.content_paste_rounded, size: 18),
            label: Text(payWords.codePaste),
          ),
          if (_code.isNotEmpty)
            TextButton.icon(
              onPressed: () => setState(() => _code = ''),
              icon: const Icon(Icons.delete_outline_rounded, size: 18),
              label: Text(payWords.codeRemove),
            ),
        ],
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final side = context.isPhone ? 16.0 : 24.0;
    final pay = widget.account.pay;
    return Scaffold(
      appBar: AppBar(title: Text(texts.howToPayMe)),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 12, side, 24),
        children: [
          _Notice(Icons.info_outline_rounded, payWords.never),
          const SizedBox(height: 18),
          if (_owner) ...[
            ..._detailsPart(t, c),
            const SizedBox(height: 24),
            Text(payWords.code, style: t.titleMedium),
            const SizedBox(height: 8),
            ..._codePart(t, c),
          ] else ...[
            if (pay == null)
              Text(payWords.nothingYet, style: t.bodyLarge)
            else ...[
              if (pay.details.isNotEmpty) ...[
                Text(texts.howToPay, style: t.titleMedium),
                const SizedBox(height: 6),
                SelectableText(pay.details, style: t.bodyLarge),
                const SizedBox(height: 20),
              ],
              if (_code.isNotEmpty) ..._codePart(t, c),
            ],
            const SizedBox(height: 16),
            Text(payWords.changeOwner, style: t.bodySmall?.copyWith(color: c.muted)),
          ],
        ],
      ),
      bottomNavigationBar: _owner
          ? SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(side, 8, side, 12 + MediaQuery.viewInsetsOf(context).bottom),
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                  onPressed: _saving || _tooMany ? null : _save,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(texts.save),
                ),
              ),
            )
          : null,
    );
  }
}

class _Notice extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? color;

  const _Notice(this.icon, this.text, {this.color});

  @override
  Widget build(BuildContext context) {
    final tone = color ?? Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: tone.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(AppTheme.radius)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: tone),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

class _PasteDialog extends StatefulWidget {
  final String? Function(String code) take;

  const _PasteDialog({required this.take});

  @override
  State<_PasteDialog> createState() => _PasteDialogState();
}

class _PasteDialogState extends State<_PasteDialog> {
  final _text = TextEditingController();
  String? _wrong;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _use() {
    // Not trimmed: a space may belong to the code.
    final wrong = widget.take(_text.text);
    wrong == null ? Navigator.pop(context) : setState(() => _wrong = wrong);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(payWords.codePaste),
    content: SizedBox(
      width: 420,
      child: TextField(
        controller: _text,
        autofocus: true,
        minLines: 3,
        maxLines: 8,
        autocorrect: false,
        enableSuggestions: false,
        smartDashesType: SmartDashesType.disabled,
        smartQuotesType: SmartQuotesType.disabled,
        onChanged: (_) => setState(() => _wrong = null),
        decoration: InputDecoration(helperText: payWords.codePasteText, helperMaxLines: 3, errorText: _wrong),
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: Text(texts.cancel)),
      FilledButton(onPressed: _text.text.trim().isEmpty ? null : _use, child: Text(payWords.codeUse)),
    ],
  );
}
