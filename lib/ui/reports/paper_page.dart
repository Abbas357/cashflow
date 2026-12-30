import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../services/paper.dart';
import '../../state/app_lock.dart';
import '../../state/settings_controller.dart';
import '../people/send_reminder.dart';
import '../widgets/common.dart';
import '../widgets/part.dart';
import 'pdf_door.dart';

export '../../services/paper.dart';

/// Any paper that is given to someone: drawn once, then sent as a picture or a PDF, printed or saved.
class Paper {
  final String title;

  /// Drawn on white in both themes, each page [width] wide.
  final List<Widget> pages;
  final double width;

  /// Everything written on it. In letters a PDF cannot write, the PDF carries the drawn pages.
  final String words;

  final PdfMaker Function(PaperSize size) pdf;

  /// The first is what Send as PDF and Save use.
  final List<PaperSize> sizes;

  /// The same as a message, for a paper that may go out as one.
  final String? message;
  final Person? to;

  const Paper({
    required this.title,
    required this.pages,
    required this.width,
    required this.words,
    required this.pdf,
    this.sizes = const [PaperSize.a5, PaperSize.roll],
    this.message,
    this.to,
  });
}

Future<void> openPaper(BuildContext context, Paper paper) =>
    openAdaptive<void>(context, PaperPage(paper: paper), width: paper.width > 600 ? 860 : 560, height: 940);

class PaperPage extends StatefulWidget {
  final Paper paper;

  const PaperPage({super.key, required this.paper});

  @override
  State<PaperPage> createState() => _PaperPageState();
}

class _PaperPageState extends State<PaperPage> {
  late final _keys = [for (final _ in widget.paper.pages) GlobalKey()];
  bool _busy = false;

  Paper get _paper => widget.paper;

  String get _file => Pdf.slug(_paper.title);

  Future<ui.Image> _draw(GlobalKey key) =>
      (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 1140 / _paper.width);

  Future<List<Uint8List>> _pictures() async => [
    for (final k in _keys)
      if (await (await _draw(k)).toByteData(format: ui.ImageByteFormat.png) case final data?) data.buffer.asUint8List(),
  ];

  Future<List<DrawnPage>> _pixels() async {
    final out = <DrawnPage>[];
    for (final k in _keys) {
      final image = await _draw(k);
      final data = await image.toByteData();
      if (data != null) out.add((rgba: data.buffer.asUint8List(), width: image.width, height: image.height));
    }
    return out;
  }

  Future<PdfMaker> _maker(PaperSize size) async =>
      Pdf.writes(_paper.words) ? _paper.pdf(size) : Pdf.drawn(_paper.title, await _pixels(), size);

  Future<void> _run(Future<void> Function() work) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await work();
    } on Object catch (e) {
      if (mounted) toast(context, 'That did not work: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<List<(String, Uint8List, String)>> _asPicture() async {
    final all = await _pictures();
    return [for (final (i, b) in all.indexed) ('$_file${all.length == 1 ? '' : '_${i + 1}'}.png', b, 'image/png')];
  }

  Future<List<(String, Uint8List, String)>> _asPdf() async {
    if (!await loadPart(context, Pdf.part)) return const [];
    return [('$_file.pdf', await (await _maker(_paper.sizes.first))(), 'application/pdf')];
  }

  Future<bool> _save(List<(String, Uint8List, String)> files) async {
    var saved = false;
    for (final (name, bytes, mime) in files) {
      AppLock.errand();
      final uri = await FilePicker.saveFile(
        fileName: name,
        bytes: bytes,
        mimeType: mime,
        type: FileType.custom,
        allowedExtensions: [name.split('.').last],
      );
      // A browser downloads it and gives no address back.
      saved = saved || kIsWeb || uri != null;
    }
    return saved;
  }

  Future<void> _send(Future<List<(String, Uint8List, String)>> Function() make) => _run(() async {
    final files = await make();
    if (files.isEmpty || !mounted) return;
    final box = context.findRenderObject()! as RenderBox;
    try {
      AppLock.errand();
      await SharePlus.instance.share(
        ShareParams(
          files: [for (final (name, bytes, mime) in files) XFile.fromData(bytes, name: name, mimeType: mime)],
          fileNameOverrides: [for (final (name, _, _) in files) name],
          subject: _paper.title,
          downloadFallbackEnabled: false,
          sharePositionOrigin: box.localToGlobal(Offset.zero) & Size(box.size.width, box.size.height / 2),
        ),
      );
    } on Object {
      // Not every browser or computer can pass a file on.
      final saved = await _save(files);
      if (saved && mounted) {
        toast(context, 'Files cannot be shared from here, so it was ${files.length == 1 ? 'downloaded' : 'downloaded, ${files.length} pictures'}. Attach it in the chat.');
      }
    }
  });

  Future<void> _keep(Future<List<(String, Uint8List, String)>> Function() make) => _run(() async {
    final files = await make();
    if (files.isNotEmpty && await _save(files) && mounted) toast(context, 'Saved');
  });

  Future<void> _print(PaperSize size) => _run(() async {
    if (!await loadPart(context, Pdf.part)) return;
    final make = await _maker(size);
    if (mounted) await Pdf.print(context, _paper.title, make);
  });

  static String _sizeText(PaperSize s) => switch (s) {
    PaperSize.a4 => 'On A4 paper',
    PaperSize.a5 => 'On A5 paper',
    PaperSize.roll => 'On an 80 mm roll',
  };

  Widget _menu<T>(IconData icon, String label, List<(T, IconData, String)> items, ValueChanged<T> onPick) => MenuAnchor(
    menuChildren: [
      for (final (v, i, text) in items) MenuItemButton(leadingIcon: Icon(i, size: 20), onPressed: () => onPick(v), child: Text(text)),
    ],
    builder: (_, menu, _) => _button(icon, label, () => items.length == 1 ? onPick(items.first.$1) : (menu.isOpen ? menu.close() : menu.open())),
  );

  Widget _button(IconData icon, String label, VoidCallback onTap) => OutlinedButton.icon(
    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46), padding: const EdgeInsets.symmetric(horizontal: 8)),
    onPressed: _busy ? null : onTap,
    icon: Icon(icon, size: 18),
    label: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
  );

  @override
  Widget build(BuildContext context) {
    final p = _paper;
    final c = context.cash;
    final side = context.isPhone ? 14.0 : 20.0;
    return Scaffold(
      appBar: AppBar(title: Text(p.title)),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(side, 8, side, 20),
        child: Center(
          child: Column(
            children: [
              for (final (i, page) in p.pages.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: DecoratedBox(
                    position: DecorationPosition.foreground,
                    decoration: BoxDecoration(border: Border.all(color: c.hairline)),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: RepaintBoundary(
                        key: _keys[i],
                        child: MediaQuery.withNoTextScaling(
                          child: Theme(
                            data: AppTheme.lightTheme,
                            child: Material(color: Colors.white, child: SizedBox(width: p.width, child: page)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Material(
        color: Theme.of(context).colorScheme.surface,
        child: Container(
          decoration: BoxDecoration(border: Border(top: BorderSide(color: c.hairline))),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(side, 10, side, 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_busy) const LinearProgressIndicator(minHeight: 2) else const SizedBox(height: 2),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48), padding: const EdgeInsets.symmetric(horizontal: 8)),
                          onPressed: _busy ? null : () => _send(_asPicture),
                          icon: const Icon(Icons.image_outlined, size: 18),
                          label: const FittedBox(fit: BoxFit.scaleDown, child: Text('Send as picture')),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48), padding: const EdgeInsets.symmetric(horizontal: 8)),
                          onPressed: _busy ? null : () => _send(_asPdf),
                          icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                          label: const FittedBox(fit: BoxFit.scaleDown, child: Text('Send as PDF')),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _menu(Icons.print_outlined, 'Print', [for (final s in p.sizes) (s, Icons.print_outlined, _sizeText(s))], _print),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _menu(Icons.save_alt_rounded, 'Save', [
                          (_asPicture, Icons.image_outlined, 'As a picture'),
                          (_asPdf, Icons.picture_as_pdf_outlined, 'As a PDF'),
                        ], _keep),
                      ),
                      if (p.message case final message?) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: _button(
                            Icons.chat_outlined,
                            'Text',
                            () => showSendReminder(
                              context,
                              person: p.to,
                              message: message,
                              subject: p.title,
                              title: 'Send as a message',
                              country: context.read<SettingsController>().country,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
