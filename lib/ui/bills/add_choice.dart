import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../guide/spot.dart';
import 'bills_widgets.dart';

enum AddKind {
  bill(
    'add-bill',
    Icons.event_repeat_rounded,
    'A bill or subscription',
    'Comes again and again, with what it costs a year',
  ),
  thing('add-thing', Icons.checklist_rounded, 'A thing to do', 'Buy, collect or pay, once or now and then');

  final String spot;
  final IconData icon;
  final String title;
  final String text;
  const AddKind(this.spot, this.icon, this.title, this.text);
}

/// Null when neither was chosen.
Future<AddKind?> chooseAdd(BuildContext context) => context.isPhone
    ? showModalBottomSheet<AddKind>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (_) => const SafeArea(
          child: SingleChildScrollView(padding: EdgeInsets.fromLTRB(16, 0, 16, 16), child: _Choice()),
        ),
      )
    : showDialog<AddKind>(
        context: context,
        builder: (_) => const Dialog(
          child: SizedBox(
            width: 440,
            child: SingleChildScrollView(padding: EdgeInsets.all(20), child: _Choice()),
          ),
        ),
      );

class _Choice extends StatelessWidget {
  const _Choice();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final color = billColors(context).add;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('What do you want to add?', style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        for (final k in AddKind.values) ...[
          if (k != AddKind.values.first) const SizedBox(height: 10),
          Spot(
            k.spot,
            child: Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                autofocus: k == AddKind.values.first,
                onTap: () => Navigator.pop(context, k),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(13)),
                        child: Icon(k.icon, color: Colors.white),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(k.title, style: t.titleMedium),
                            const SizedBox(height: 2),
                            Text(k.text, style: t.bodySmall?.copyWith(color: context.cash.muted)),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: context.cash.muted),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
