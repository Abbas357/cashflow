import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';
import '../../l10n/shared_texts.dart';
import '../../services/notifier.dart';
import '../../services/reminders.dart';
import '../../state/settings_controller.dart';
import '../widgets/common.dart';

Future<int?> _pick(BuildContext context, int minutes) async {
  final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60));
  return t == null ? null : t.hour * 60 + t.minute;
}

/// Under Reminders in Settings, while they are on: their times, and the two notes of the app itself. A browser says things only while the page is
/// open, so there it has no times to set and no use for the second note.
class ReminderTiles extends StatelessWidget {
  final SettingsController settings;

  const ReminderTiles({super.key, required this.settings});

  Future<void> _allow(BuildContext context) async {
    if (!await Notifier.requestPermission() && context.mounted) toast(context, texts.notificationsAllow);
  }

  @override
  Widget build(BuildContext context) {
    final times = settings.reminderTimes;
    return Column(
      children: [
        if (Notifier.canSchedule)
          ListTile(
            leading: const Icon(Icons.schedule_rounded),
            title: Text(texts.reminderTimes),
            subtitle: Text(
              texts.reminderTimesText([times.morning, ?times.midday, ?times.evening].map(Fmt.timeOf).join(texts.comma), Fmt.timeOf(times.other)),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => showDialog<void>(context: context, builder: (_) => _TimesDialog(settings)),
          ),
        _NoteTile(
          icon: Icons.nights_stay_outlined,
          title: texts.dayNote,
          text: kIsWeb ? texts.dayNoteTextBrowser : texts.dayNoteText,
          at: settings.dayNoteAt,
          onChanged: (v) async {
            await settings.setDayNote(v);
            if (v && context.mounted) await _allow(context);
          },
          onTime: settings.setDayNoteAt,
        ),
        if (Notifier.canSchedule)
          _NoteTile(
            icon: Icons.edit_note_rounded,
            title: texts.trackNoteAsk,
            text: texts.trackNoteText(Reminders.trackAfter),
            at: settings.trackNoteAt,
            onChanged: (v) async {
              await settings.setTrackNote(v);
              if (v && context.mounted) await _allow(context);
            },
            onTime: settings.setTrackNoteAt,
          ),
      ],
    );
  }
}

class _NoteTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;

  /// Null while it is off.
  final int? at;
  final ValueChanged<bool> onChanged;
  final ValueChanged<int> onTime;

  const _NoteTile({
    required this.icon,
    required this.title,
    required this.text,
    required this.at,
    required this.onChanged,
    required this.onTime,
  });

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SwitchListTile(secondary: Icon(icon), title: Text(title), subtitle: Text(text), value: at != null, onChanged: onChanged),
      if (at case final minutes?)
        ListTile(
          dense: true,
          leading: const SizedBox(width: 24),
          title: Text(texts.reminderAt(Fmt.timeOf(minutes))),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () async {
            final chosen = await _pick(context, minutes);
            if (chosen != null) onTime(chosen);
          },
        ),
    ],
  );
}

class _TimesDialog extends StatelessWidget {
  final SettingsController settings;

  const _TimesDialog(this.settings);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    Widget row(ReminderTime time, String label, int? at, {String? text, bool canBeOff = false}) => ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: at == null && text == null
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (at != null) Text(Fmt.timeOf(at), style: t.titleSmall?.copyWith(color: Theme.of(context).colorScheme.primary)),
                if (text != null) Text(text),
              ],
            ),
      trailing: canBeOff
          ? Switch(value: at != null, onChanged: (on) => settings.setReminderOff(time, !on))
          : const Icon(Icons.chevron_right_rounded),
      onTap: at == null
          ? null
          : () async {
              final chosen = await _pick(context, at);
              if (chosen != null) await settings.setReminderTime(time, chosen);
            },
    );
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final times = settings.reminderTimes;
        return AlertDialog(
          title: Text(texts.reminderTimes),
          scrollable: true,
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(texts.reminderTimesDay, style: t.titleSmall),
                row(ReminderTime.morning, texts.reminderMorning, times.morning),
                row(ReminderTime.midday, texts.reminderMidday, times.midday, canBeOff: true),
                row(ReminderTime.evening, texts.reminderEvening, times.evening, canBeOff: true),
                const SizedBox(height: 8),
                row(ReminderTime.other, texts.reminderOther, times.other, text: texts.reminderOtherText),
                const SizedBox(height: 8),
                Text(texts.reminderTimesTodo, style: t.bodySmall),
              ],
            ),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(texts.close))],
        );
      },
    );
  }
}
