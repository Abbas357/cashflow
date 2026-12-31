import 'dart:io';

import 'package:cash_flow/data/models/models.dart';
import 'package:cash_flow/l10n/language.dart';
import 'package:cash_flow/l10n/shared_texts.dart';
import 'package:cash_flow/state/settings_controller.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../tool/texts.dart';

void main() {
  test('lib/l10n/gen is what the generator makes of the texts', () async {
    // The generator writes the name of the folder into the files.
    final fresh = Directory('build/texts_check/gen');
    if (fresh.existsSync()) fresh.deleteSync(recursive: true);
    fresh.createSync(recursive: true);
    addTearDown(() => fresh.parent.deleteSync(recursive: true));
    for (final group in textGroups()) {
      expect(await writeTexts(group, fresh.path), isNull);
      if (missingTexts(group).isNotEmpty) debugPrint('Not translated yet in $group, so shown in English: ${missingTexts(group)}');
    }
    Map<String, String> files(Directory d) => {
      for (final f in d.listSync().whereType<File>()) f.uri.pathSegments.last: f.readAsStringSync().replaceAll('\r\n', '\n'),
    };
    final (made, kept) = (files(fresh), files(Directory(genFolder)));
    expect(kept.keys.toSet(), made.keys.toSet(), reason: 'Run: dart run tool/texts.dart');
    for (final name in made.keys) {
      expect(kept[name] == made[name], isTrue, reason: '$name is old. Run: dart run tool/texts.dart');
    }
  });

  test('no language has a text or a value that English lacks, or a plural without its last form', () {
    expect([for (final group in textGroups()) ...wrongTexts(group)], isEmpty);

    const english = {'due': '{name} owes {amount}', 'seats': '{count, plural, =1{1 seat} other{{count} seats}}'};
    expect(compareTexts(english, {'due': '{amount}: {name}', 'seats': '{count, plural, =1{1} few{{count} f} other{{count}}}'}), isEmpty);
    expect(compareTexts(english, {'due': '{who} {amount}', 'seats': '{count, plural, =1{1}}', 'more': 'More'}), hasLength(3));
  });

  test('an install with no language saved, or one this version does not know, is in English', () async {
    for (final saved in [<String, Object>{}, <String, Object>{'language': 'xx'}]) {
      SharedPreferences.setMockInitialValues(saved);
      final settings = SettingsController(await SharedPreferences.getInstance());
      await Language.start(settings.language);
      expect((settings.language, Language.current, texts.cashIn), (Language.english, Language.english, 'Cash In'));
    }
  });

  test('what is saved in the books stays as it is', () {
    final at = DateTime(2026, 12, 5);
    final entry = Entry(
      id: 'e',
      accountId: 'a',
      type: EntryType.cashOut,
      amount: 30000,
      note: 'Salary: Ali, December 2026',
      occurredAt: at,
      createdAt: at,
      updatedAt: at,
      createdBy: 'u',
      updatedBy: 'u',
    );
    expect(entry.title, 'Salary: Ali, December 2026');
    final member = AccountMember(id: 'm', accountId: 'a', userId: 'u', displayName: 'You', role: AccountRole.owner, joinedAt: at);
    expect(member.label, texts.you);
    // Two members who start at the same time make one list, so the ids cannot follow the language.
    for (final (key, name, _) in CashCategory.starters) {
      expect(CashCategory.keyOf(name), key);
    }
  });
}
