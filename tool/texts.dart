import 'dart:convert';
import 'dart:io';

/// `dart run tool/texts.dart`: writes the Dart files in lib/l10n/gen/ from the texts in lib/l10n/. Run it after every change to an .arb file, and commit what it wrote: a build does not run it.
Future<void> main() async {
  for (final group in textGroups()) {
    final said = await writeTexts(group, genFolder);
    if (said != null) {
      stderr.writeln('$group: $said');
      exit(1);
    }
    stdout.writeln('$group: ${File('$textsFolder/$group/${group}_en.arb').readAsStringSync().split('\n').where((l) => RegExp(r'^  "[^@]').hasMatch(l)).length} texts');
  }
}

const textsFolder = 'lib/l10n';
const genFolder = '$textsFolder/gen';

/// The sets of texts: a folder each, with one file for each language.
List<String> textGroups() => [
  for (final folder in Directory(textsFolder).listSync().whereType<Directory>())
    if (folder.listSync().any((f) => f.path.endsWith('.arb'))) folder.uri.pathSegments.lastWhere((s) => s.isNotEmpty),
]..sort();

/// What went wrong, or null. Flutter's generator writes one set at a time, so it is run once for each.
Future<String?> writeTexts(String group, String into) async {
  // Set by `flutter test`; from a shell, `flutter` is on the path.
  final root = Platform.environment['FLUTTER_ROOT'];
  final result = await Process.run(root == null ? 'flutter' : '$root/bin/flutter', [
    'gen-l10n',
    '--arb-dir=$textsFolder/$group',
    '--template-arb-file=${group}_en.arb',
    '--output-dir=$into',
    '--output-localization-file=${group}_texts.dart',
    '--output-class=${group[0].toUpperCase()}${group.substring(1)}Texts',
    '--no-nullable-getter',
    '--untranslated-messages-file=$into/${group}_missing.json',
  ], runInShell: true);
  final missing = File('$into/${group}_missing.json');
  if (missing.existsSync()) {
    _missing[group] = (jsonDecode(missing.readAsStringSync()) as Map).cast();
    missing.deleteSync();
  }
  return result.exitCode == 0 ? null : '${result.stdout}\n${result.stderr}';
}

final _missing = <String, Map<String, Object?>>{};

/// The texts a language has not got yet, by its code, once the set was written. The app shows them in English.
Map<String, Object?> missingTexts(String group) => _missing[group] ?? const {};

/// What is wrong with a set in the languages it has: a text or a value that English lacks, a plural or a choice without its last form, a value without a note for whoever translates it.
List<String> wrongTexts(String group) {
  Map<String, Object?> read(String path) => (jsonDecode(File(path).readAsStringSync()) as Map).cast();
  final english = read('$textsFolder/$group/${group}_en.arb');
  final files = [
    for (final f in Directory('$textsFolder/$group').listSync())
      if (f.path.endsWith('.arb')) f.path,
  ]..sort();
  return [
    for (final MapEntry(key: name, :value) in english.entries)
      if (value is String && !name.startsWith('@') && valuesOf(value).$1.isNotEmpty && (english['@$name'] as Map?)?['description'] == null)
        '$name: no note',
    for (final path in files) ...compareTexts(english, read(path)).map((w) => '$path, $w'),
  ];
}

List<String> compareTexts(Map<String, Object?> english, Map<String, Object?> other) => [
  for (final MapEntry(key: name, :value) in other.entries)
    if (value is String && !name.startsWith('@'))
      if (english[name] case final String own)
        ...() {
          final (values, whole) = valuesOf(value);
          return [
            for (final v in values.difference(valuesOf(own).$1)) '$name: English has no value $v',
            if (!whole) '$name: no form "other"',
          ];
        }()
      else
        '$name: English has no such text',
];

/// The values in a text, and whether each plural and choice in it ends with `other`.
(Set<String>, bool) valuesOf(String text) {
  final values = <String>{};
  var (at, whole) = (0, true);
  void words() {
    while (at < text.length && text[at] != '}') {
      if (text[at++] != '{') continue;
      final name = RegExp(r'\s*(\w+)\s*').matchAsPrefix(text, at)!;
      values.add(name[1]!);
      at = name.end;
      if (text[at] == ',') {
        at = text.indexOf(',', at + 1) + 1;
        final forms = <String>[];
        while (text[at] != '}') {
          final open = text.indexOf('{', at);
          forms.add(text.substring(at, open).trim());
          at = open + 1;
          words();
          at = RegExp(r'\}\s*').matchAsPrefix(text, at)!.end;
        }
        whole = whole && forms.lastOrNull == 'other';
      }
      at++;
    }
  }

  words();
  return (values, whole);
}
