import 'dart:io';
import 'dart:typed_data';

/// `dart run tool/compare_pictures.dart <before> <after>`: names the pictures that are not the same in two folders that `test/screenshots_test.dart` drew. Both sets have to be drawn with the same flags on the same day: a picture that shows today's date is another one tomorrow.
void main(List<String> args) {
  final [before, after] = args;
  final (old, now) = (_pictures(before), _pictures(after));
  final changed = [
    for (final name in {...old.keys, ...now.keys}.toList()..sort())
      if (old[name] == null)
        '$name: only in $after'
      else if (now[name] == null)
        '$name: only in $before'
      else if (!_same(old[name]!.readAsBytesSync(), now[name]!.readAsBytesSync()))
        name,
  ];
  changed.forEach(stdout.writeln);
  stdout.writeln('${old.length} pictures before, ${now.length} after, ${changed.length} not the same');
  exitCode = changed.isEmpty && old.isNotEmpty ? 0 : 1;
}

Map<String, File> _pictures(String folder) => {
  for (final f in Directory(folder).listSync(recursive: true).whereType<File>())
    if (f.path.endsWith('.png')) f.path.substring(folder.length).replaceAll('\\', '/').replaceFirst(RegExp('^/'), ''): f,
};

bool _same(Uint8List a, Uint8List b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
