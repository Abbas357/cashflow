import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/models.dart';

/// An account type's icon: a tile in the type's colour with a white glyph.
/// A type this version does not know gets a grey tile with a question mark.
class TypeIcon extends StatelessWidget {
  final AccountType? type;
  final double size;

  const TypeIcon(this.type, {super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    final t = type;
    if (t == null) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: context.cash.muted, borderRadius: BorderRadius.circular(size / 4)),
        child: Icon(Icons.question_mark_rounded, size: size * 0.55, color: Colors.white),
      );
    }
    return SvgPicture.asset(
      t.icon,
      width: size,
      height: size,
      theme: SvgTheme(currentColor: t.color),
      excludeFromSemantics: true,
    );
  }
}

/// What a list says an account is, for any type but the Expense Tracker.
String typeLabel(Account a) => a.type?.label ?? 'Needs a newer app';
