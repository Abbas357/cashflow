import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../l10n/shared_texts.dart';
import '../../state/entry_memory.dart';
import '../widgets/common.dart';

enum Sure { yes, no, changeAmount }

String briefNote(String note) {
  final line = note.replaceAll(RegExp(r'\s+'), ' ');
  final short = line.characters.take(60).string;
  return short.length < line.length ? '${short.trimRight()}...' : line;
}

/// Asks before a likely mistake, at most one question for one save.
Future<Sure> askIfSure(
  BuildContext context, {
  required EntryType type,
  required double amount,
  required String note,
  required DateTime at,
  required Iterable<Entry> book,
  required EntryMemory memory,
  bool twice = true,
  bool far = true,
}) async {
  final there = twice ? likelyDuplicate(book, type: type, amount: amount, note: note, at: at) : null;
  if (there != null) {
    final save = await confirm(
      context,
      title: texts.entryTwiceTitle,
      message: note.isEmpty
          ? (type.isIn ? texts.entryTwiceIn : texts.entryTwiceOut)(Fmt.money(amount), Fmt.dayShort(there.occurredAt))
          : (type.isIn ? texts.entryTwiceForIn : texts.entryTwiceForOut)(Fmt.money(amount), briefNote(note), Fmt.dayShort(there.occurredAt)),
      confirmLabel: texts.saveAnyway,
      cancelLabel: texts.saveNot,
      destructive: false,
    );
    return save ? Sure.yes : Sure.no;
  }
  final usual = far ? memory.farAbove(type, amount, note) : null;
  if (usual == null) return Sure.yes;
  final save = await confirm(
    context,
    title: texts.entryFarTitle(Fmt.money(amount), briefNote(note)),
    message: texts.entryFarText(Fmt.money(usual)),
    confirmLabel: texts.saveAnyway,
    cancelLabel: texts.entryFarChange,
    destructive: false,
  );
  return save ? Sure.yes : Sure.changeAmount;
}
