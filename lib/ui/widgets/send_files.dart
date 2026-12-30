import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:share_plus/share_plus.dart';

typedef OutFile = (String name, Uint8List bytes, String mime);

/// Through the save dialog. False when none was saved.
Future<bool> saveFiles(List<OutFile> files) async {
  var saved = false;
  for (final (name, bytes, mime) in files) {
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
  final box = context.findRenderObject()! as RenderBox;
  try {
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
    return await saveFiles(files) ? SentFiles.saved : SentFiles.no;
  }
}
