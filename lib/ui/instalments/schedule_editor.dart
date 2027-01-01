import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../l10n/instalments_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/instalment_controller.dart';
import '../guide/spot.dart';
import 'instalment_widgets.dart';

/// The days and amounts being agreed. Typing the number works out the amount of each, and the other way round.
class Schedule extends ChangeNotifier {
  final count = TextEditingController();
  final each = TextEditingController();
  double _total;
  PlanEvery _every;
  DateTime _first;

  /// The day of the month it goes by, which a shorter month does not lose.
  int _on;
  bool _byEach = false;
  List<DayAmount> lines = const [];

  Schedule({required this._total, required DateTime first, int? on, this._every = PlanEvery.month, int? number, List<DayAmount>? lines})
    : _first = dayOf(first),
      _on = on ?? first.day {
    if (lines != null && lines.isNotEmpty) {
      this.lines = [...lines];
      _first = lines.first.day;
      _on = monthDay([for (final l in lines) l.day], 0);
      count.text = '${lines.length}';
      each.text = plainMoney(lines.first.amount);
    } else if (number != null) {
      count.text = '$number';
      _work();
    }
  }

  double get total => _total;
  PlanEvery get every => _every;
  DateTime get first => lines.firstOrNull?.day ?? _first;

  set total(double v) {
    if (planCents(v) == planCents(_total)) return;
    _total = v;
    _work();
  }

  set every(PlanEvery v) {
    _every = v;
    _work();
  }

  set first(DateTime v) {
    _first = dayOf(v);
    _on = v.day;
    _work();
  }

  void typedCount() {
    _byEach = false;
    _work();
  }

  void typedEach() {
    _byEach = true;
    _work();
  }

  void _work() {
    final split = _byEach ? splitByAmount(_total, typedMoney(each)) : splitPrice(_total, int.tryParse(count.text) ?? 0);
    lines = split == null ? const [] : instalmentDays(split, _first, _every, on: _on);
    if (_byEach) {
      count.text = split == null ? '' : '${split.length}';
    } else {
      each.text = split == null ? '' : plainMoney(split.first);
    }
    notifyListeners();
  }

  void change(int i, DayAmount line) {
    lines = [for (final (j, l) in lines.indexed) j == i ? line : l]..sort((a, b) => a.day.compareTo(b.day));
    count.text = '${lines.length}';
    if (lines.first.day != _first) {
      _first = lines.first.day;
      _on = _first.day;
    }
    notifyListeners();
  }

  /// What the lines miss, or less than nothing when they come to too much.
  double get missing => (planCents(_total) - planCents(amountOf(lines))) / 100;

  bool get canMend => lines.isNotEmpty && planCents(lines.last.amount) + planCents(missing) > 0;

  void mend() => change(lines.length - 1, (day: lines.last.day, amount: (planCents(lines.last.amount) + planCents(missing)) / 100));

  String? get problem {
    if (lines.isEmpty) {
      return (_byEach ? each : count).text.isEmpty
          ? instalmentsWords.scheduleEmpty
          : instalmentsWords.scheduleImpossible(mostInstalments);
    }
    if (missing.abs() < 0.005) return null;
    return missing > 0 ? instalmentsWords.scheduleShort(Fmt.money(missing)) : instalmentsWords.scheduleTooMuch(Fmt.money(-missing));
  }

  @override
  void dispose() {
    count.dispose();
    each.dispose();
    super.dispose();
  }
}

class ScheduleEditor extends StatefulWidget {
  final Schedule schedule;
  final DateTime? earliest;

  /// Said only once saving was tried.
  final bool showProblem;

  const ScheduleEditor(this.schedule, {super.key, this.earliest, this.showProblem = false});

  @override
  State<ScheduleEditor> createState() => _ScheduleEditorState();
}

class _ScheduleEditorState extends State<ScheduleEditor> {
  static const _few = 6;
  bool _all = false;

  Schedule get _s => widget.schedule;

  Future<void> _change(int i) async {
    final line = await showDialog<DayAmount>(
      context: context,
      builder: (_) => _LineDialog(i + 1, _s.lines[i], earliest: widget.earliest),
    );
    if (line != null) _s.change(i, line);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _s,
    builder: (context, _) {
      final t = Theme.of(context).textTheme;
      final cash = context.cash;
      final lines = _s.lines;
      final problem = _s.problem;
      final shown = _all || lines.length <= _few + 2 ? lines.length : _few;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final e in PlanEvery.values)
                ChoiceChip(label: Text(e.label), selected: _s.every == e, showCheckmark: false, onSelected: (_) => _s.every = e),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Spot(
                  'count',
                  child: TextField(
                    controller: _s.count,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => _s.typedCount(),
                    decoration: InputDecoration(
                      labelText: instalmentsWords.scheduleCount,
                      suffixText: _s.every.many,
                      errorText: widget.showProblem && lines.isEmpty ? instalmentsWords.scheduleCountMissing : null,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: PlanMoneyField(_s.each, instalmentsWords.scheduleEach, onChanged: (_) => _s.typedEach())),
            ],
          ),
          const SizedBox(height: 14),
          DayField(instalmentsWords.scheduleFirst, _s.first, (d) => _s.first = d, first: widget.earliest),
          if (lines.isNotEmpty) ...[
            const SizedBox(height: 14),
            Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
                    child: Row(
                      children: [
                        Expanded(child: Text(instalmentsText(lines.length), style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700))),
                        Text(Fmt.money(amountOf(lines)), style: moneyStyle(t.titleSmall, weight: FontWeight.w700)),
                      ],
                    ),
                  ),
                  for (var i = 0; i < shown; i++) _line(context, i),
                  if (shown < lines.length) ...[
                    InkWell(
                      onTap: () => setState(() => _all = true),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        child: Center(
                          child: Text(
                            instalmentsWords.scheduleShowMore(lines.length - shown - 1),
                            style: t.labelLarge?.copyWith(color: Theme.of(context).colorScheme.primary),
                          ),
                        ),
                      ),
                    ),
                    _line(context, lines.length - 1),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(instalmentsWords.scheduleHelp, style: t.bodySmall?.copyWith(color: cash.muted)),
          ],
          if (problem != null && (lines.isNotEmpty || widget.showProblem)) ...[
            const SizedBox(height: 10),
            PlanNotice(
              problem,
              icon: Icons.warning_amber_rounded,
              color: warnColor(context),
              action: _s.canMend ? TextButton(onPressed: _s.mend, child: Text(instalmentsWords.scheduleFix)) : null,
            ),
          ],
        ],
      );
    },
  );

  Widget _line(BuildContext context, int i) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final l = _s.lines[i];
    return InkWell(
      onTap: () => _change(i),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 9, 10, 9),
        decoration: BoxDecoration(border: Border(top: BorderSide(color: cash.hairline))),
        child: Row(
          children: [
            SizedBox(width: 34, child: Text('${i + 1}', style: t.bodyMedium?.copyWith(color: cash.muted, fontWeight: FontWeight.w700))),
            Expanded(child: Text(Fmt.day(l.day), style: t.bodyMedium)),
            Text(Fmt.money(l.amount), style: moneyStyle(t.bodyMedium)),
            const SizedBox(width: 8),
            Icon(Icons.edit_outlined, size: 16, color: cash.muted),
          ],
        ),
      ),
    );
  }
}

class _LineDialog extends StatefulWidget {
  final int number;
  final DayAmount line;
  final DateTime? earliest;

  const _LineDialog(this.number, this.line, {this.earliest});

  @override
  State<_LineDialog> createState() => _LineDialogState();
}

class _LineDialogState extends State<_LineDialog> {
  late final _amount = TextEditingController(text: plainMoney(widget.line.amount));
  late DateTime _day = widget.line.day;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _save() {
    final amount = typedMoney(_amount);
    if (amount <= 0) return setState(() => _error = instalmentsWords.scheduleAmountMissing);
    Navigator.pop<DayAmount>(context, (day: _day, amount: amount));
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(instalmentsWords.instalmentNumbered('${widget.number}')),
    content: SizedBox(
      width: 340,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 6),
          PlanMoneyField(_amount, texts.amount, error: _error, onChanged: (_) => setState(() => _error = null)),
          const SizedBox(height: 14),
          DayField(instalmentsWords.dueDay, _day, (d) => setState(() => _day = d), first: widget.earliest),
        ],
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: Text(texts.cancel)),
      FilledButton(onPressed: _save, child: Text(texts.change)),
    ],
  );
}
