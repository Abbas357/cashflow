import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../l10n/instalments_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/instalment_controller.dart';
import '../debt/debt_widgets.dart' show DebtButton;
import '../widgets/common.dart';
import 'instalment_widgets.dart';
import 'schedule_editor.dart';

/// The instalments not yet paid, on later days or spread over more of them.
Future<void> openMoveDays(BuildContext context, String planId) {
  final c = context.read<InstalmentController>();
  return openAdaptive<void>(
    context,
    ChangeNotifierProvider.value(value: c, child: _MoveForm(planId: planId)),
    height: 860,
  );
}

class _MoveForm extends StatefulWidget {
  final String planId;

  const _MoveForm({required this.planId});

  @override
  State<_MoveForm> createState() => _MoveFormState();
}

class _MoveFormState extends State<_MoveForm> {
  late final PlanState _plan = context.read<InstalmentController>().book.plan(widget.planId)!;
  late final List<PlanLine> _open = [for (final l in _plan.instalments) if (!l.settled) l];
  late final Schedule _schedule = Schedule(
    total: _plan.money.instalmentsLeft,
    first: _firstDay(),
    on: _on,
    every: _plan.plan.every,
    number: _open.length,
  );
  final _note = TextEditingController();
  bool _tried = false;
  bool _saving = false;

  late final int _on = monthDay([for (final l in _plan.instalments) l.day], _plan.instalments.indexOf(_open.first));

  /// The next of its own days after the first one still open.
  DateTime _firstDay() {
    final from = _open.first.day;
    var n = 1;
    while (n < mostInstalments && instalmentDay(from, _plan.plan.every, n, on: _on).isBefore(_plan.today)) {
      n++;
    }
    return instalmentDay(from, _plan.plan.every, n, on: _on);
  }

  @override
  void dispose() {
    _schedule.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _tried = true);
    if (_schedule.problem case final problem?) {
      toast(context, problem);
      return;
    }
    setState(() => _saving = true);
    final lines = _schedule.lines;
    final ok = await planTry(
      context,
      () => context.read<InstalmentController>().move(
        _plan.id,
        lines,
        every: _schedule.every,
        what: [
          instalmentsWords.moveSaved(lines.length, Fmt.money(_schedule.total), Fmt.dayShort(lines.first.day), Fmt.dayShort(lines.last.day)),
          instalmentsWords.moveBefore(_open.length, Fmt.dayShort(_open.first.day), Fmt.dayShort(_open.last.day)),
        ].join(' '),
        note: _note.text,
      ),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (!ok) return;
    toast(context, instalmentsWords.moveDone);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final side = context.isPhone ? 16.0 : 24.0;
    final kept = _plan.money.kept;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text(instalmentsWords.moveDays), Text([_plan.name, _plan.title].join(texts.comma), style: t.labelSmall)],
        ),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 12, side, 24),
        children: [
          PlanSum(instalmentsWords.leftInInstalments, Fmt.money(_plan.money.instalmentsLeft), strong: true),
          PlanSum(instalmentsWords.moveNow, instalmentsWords.instalmentsSpan(_open.length, Fmt.dayShort(_open.first.day), Fmt.dayShort(_open.last.day))),
          const SizedBox(height: 18),
          ScheduleEditor(_schedule, earliest: kept.isEmpty ? _plan.plan.startOn : kept.last.day, showProblem: _tried),
          const SizedBox(height: 16),
          TextField(
            controller: _note,
            minLines: 1,
            maxLines: 3,
            maxLength: 300,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: instalmentsWords.whyOptional, counterText: '', prefixIcon: const Icon(Icons.notes_rounded)),
          ),
          const SizedBox(height: 14),
          Text(instalmentsWords.moveText, style: t.bodySmall?.copyWith(color: context.cash.muted)),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 8, side, 12 + MediaQuery.viewInsetsOf(context).bottom),
          child: DebtButton(label: instalmentsWords.moveDays, icon: Icons.event_repeat_rounded, color: planColors(context).add, onTap: _saving ? null : _save),
        ),
      ),
    );
  }
}
