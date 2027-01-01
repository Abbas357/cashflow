import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/models.dart';
import '../../l10n/shared_texts.dart';
import '../../l10n/today_texts.dart';
import '../../services/notifier.dart';
import '../../state/ledger_controller.dart';
import '../../state/settings_controller.dart';
import '../../state/todo.dart' show todoMorning, todoTime;
import '../bus/trip_form.dart' show pickClock;
import '../widgets/common.dart';

export '../../l10n/today_texts.dart' show todayTexts;

/// In Settings, under Reminders: when they come, and the note at the end of the day.
class ReminderTimes extends StatelessWidget {
  const ReminderTimes({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsController>();
    final h = s.reminderHours;
    return Column(
      children: [
        // A browser says what is due as soon as the page is open, at no hour of its own.
        if (Notifier.canSchedule && s.remindMe)
          ListTile(
            leading: const Icon(Icons.more_time_rounded),
            title: Text(todayWords.times),
            subtitle: Text([for (final m in [h.morning, ?h.midday, ?h.evening]) todoTime(m)].join(texts.comma)),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => showDialog<void>(context: context, builder: (_) => const _TimesDialog()),
          ),
        SwitchListTile(
          secondary: const Icon(Icons.nightlight_outlined),
          title: Text(todayWords.note),
          subtitle: Text(kIsWeb ? todayWords.noteTextWeb : todayWords.noteText),
          value: s.dayNote,
          onChanged: (v) async {
            await s.setDayNote(v);
            if (v && !await Notifier.requestPermission() && context.mounted) toast(context, texts.notificationsAllow);
          },
        ),
        if (s.dayNote)
          ListTile(
            leading: const SizedBox(width: 24),
            title: Text(todayWords.noteTime),
            trailing: Text(todoTime(s.dayNoteAt), style: Theme.of(context).textTheme.titleSmall),
            onTap: () async {
              final at = await pickClock(context, s.dayNoteAt);
              if (at != null) await s.setDayNoteAt(at);
            },
          ),
      ],
    );
  }
}

class _TimesDialog extends StatelessWidget {
  const _TimesDialog();

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsController>();
    final h = s.reminderHours;
    final t = Theme.of(context).textTheme;
    final muted = t.bodySmall?.copyWith(color: context.cash.muted);

    /// [usual] is where a time that was off starts again; without it the time cannot be off.
    Widget row(String label, int? at, ReminderHours Function(int? at) put, {int? usual, String? under}) {
      Future<void> pick() async {
        final picked = await pickClock(context, at ?? usual!);
        if (picked != null) await s.setReminderHours(put(picked));
      }

      return ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 24),
        title: Text(label),
        subtitle: under == null ? null : Text(under),
        onTap: pick,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (at != null) Text(todoTime(at), style: t.titleSmall),
            if (usual != null) ...[
              const SizedBox(width: 10),
              Switch(value: at != null, onChanged: (on) => s.setReminderHours(put(on ? usual : null))),
            ],
          ],
        ),
      );
    }

    return AlertDialog(
      title: Text(todayWords.times),
      contentPadding: const EdgeInsets.only(top: 12, bottom: 8),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(todayWords.timesDay, style: muted),
              ),
              row(todayWords.timesMorning, h.morning, (at) => (morning: at!, midday: h.midday, evening: h.evening, rest: h.rest)),
              row(
                todayWords.timesMidday,
                h.midday,
                (at) => (morning: h.morning, midday: at, evening: h.evening, rest: h.rest),
                usual: usualHours.midday,
              ),
              row(
                todayWords.timesEvening,
                h.evening,
                (at) => (morning: h.morning, midday: h.midday, evening: at, rest: h.rest),
                usual: usualHours.evening,
              ),
              const Divider(height: 17),
              row(
                todayWords.timesRest,
                h.rest,
                (at) => (morning: h.morning, midday: h.midday, evening: h.evening, rest: at!),
                under: todayWords.timesRestText,
              ),
              if (context.read<LedgerController>().accounts.any((a) => a.type == AccountType.bills))
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 6, 24, 4),
                  child: Text(todayWords.timesTodo(todoTime(todoMorning)), style: muted),
                ),
            ],
          ),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(texts.close))],
    );
  }
}
