import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../state/app_lock.dart';

typedef OutFile = (String name, Uint8List bytes, String mime);

/// A large file may be ready only after the app was left and has locked: it then waits for the PIN too.
Future<bool> _open(BuildContext context) async {
  await context.read<AppLock?>()?.whenOpen;
  return context.mounted;
}

/// Through the save dialog. False when none was saved.
Future<bool> saveFiles(BuildContext context, List<OutFile> files) async {
  if (!await _open(context)) return false;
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

enum SentFiles { sent, saved, no }

/// Through the share sheet of the phone, or saved where files cannot be shared.
Future<SentFiles> sendFiles(BuildContext context, List<OutFile> files, {required String subject}) async {
  if (!await _open(context) || !context.mounted) return SentFiles.no;
  final box = context.findRenderObject()! as RenderBox;
  try {
    AppLock.errand();
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [for (final (name, bytes, mime) in files) XFile.fromData(bytes, name: name, mimeType: mime)],
        fileNameOverrides: [for (final (name, _, _) in files) name],
        subject: subject,
        downloadFallbackEnabled: false,
        sharePositionOrigin: box.localToGlobal(Offset.zero) & Size(box.size.width, box.size.height / 2),
      ),
    );
    return result.status == ShareResultStatus.dismissed ? SentFiles.no : SentFiles.sent;
  } on Object {
    // Not every browser or computer can pass a file on.
    if (!context.mounted) return SentFiles.no;
    return await saveFiles(context, files) ? SentFiles.saved : SentFiles.no;
  }
}
