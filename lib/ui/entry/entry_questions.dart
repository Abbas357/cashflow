import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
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
      title: 'Already saved?',
      message: '${type.label} of ${Fmt.money(amount)} ${note.isEmpty ? 'with no note' : 'for ${briefNote(note)}'} '
          'is already there on ${Fmt.dayShort(there.occurredAt)}.',
      confirmLabel: 'Save anyway',
      cancelLabel: 'Do not save',
      destructive: false,
    );
    return save ? Sure.yes : Sure.no;
  }
  final usual = far ? memory.farAbove(type, amount, note) : null;
  if (usual == null) return Sure.yes;
  final save = await confirm(
    context,
    title: '${Fmt.money(amount)} for ${briefNote(note)}?',
    message: 'It is usually about ${Fmt.money(usual)}.',
    confirmLabel: 'Save anyway',
    cancelLabel: 'Change the amount',
    destructive: false,
  );
  return save ? Sure.yes : Sure.changeAmount;
}
