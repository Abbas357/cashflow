import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../l10n/shared_texts.dart';
import '../../services/report.dart';
import '../../state/app_lock.dart';
import '../../state/ledger_controller.dart';
import '../../state/settings_controller.dart';
import '../navigation/app_menu.dart';
import '../widgets/common.dart';
import 'pdf_door.dart';

class ReportActions {
  ReportActions._();

  static Uint8List? _logo;

  static Future<ReportProfile> profileOf(BuildContext context) async {
    final s = context.read<SettingsController>();
    _logo ??= (await rootBundle.load(BrandMark.png)).buffer.asUint8List();
    return ReportProfile(name: s.name, address: s.address, phone: s.phone, logo: _logo);
  }

  static Future<PdfMaker> _accountPdf(BuildContext context) async {
    final ledger = context.read<LedgerController>();
    final profile = await profileOf(context);
    return Pdf.report(
      title: ledger.current?.name ?? texts.account,
      periodLabel: [ledger.period.label, ?ledger.typeFilterLabel, ?ledger.amountFilterLabel].join('  |  '),
      profile: profile,
      sections: [
        ReportSection(
          ledger.current?.name ?? '',
          ledger.visible,
          opening: ledger.search.isEmpty && !ledger.filtered ? ledger.openingBalance : 0,
          currency: ledger.openCurrency,
          categories: ledger.filed,
        ),
      ],
    );
  }

  static Future<void> accountReport(BuildContext context) async {
    final ledger = context.read<LedgerController>();
    final make = await _accountPdf(context);
    if (!context.mounted) return;
    await Pdf.preview(context, texts.accountReport(ledger.current?.name ?? texts.account), make);
  }

  static Future<void> printAccount(BuildContext context) async {
    final ledger = context.read<LedgerController>();
    final make = await _accountPdf(context);
    if (!context.mounted) return;
    await Pdf.print(context, ledger.current?.name ?? 'Cash Flow', make);
  }

  static Future<void> saveCsv(BuildContext context, String csv, String name) async {
    try {
      AppLock.errand();
      final uri = await FilePicker.saveFile(
        fileName: '${Pdf.slug(name)}.csv',
        bytes: Uint8List.fromList(utf8.encode(csv)),
        mimeType: 'text/csv',
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );
      if (uri != null && context.mounted) toast(context, texts.csvSaved);
    } catch (e) {
      if (context.mounted) toast(context, texts.fileNotSaved('$e'));
    }
  }
}
