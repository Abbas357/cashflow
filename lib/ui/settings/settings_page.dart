import 'package:flutter/foundation.dart' show kIsWasm, kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/config/brand.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../l10n/language.dart';
import '../../l10n/shared_texts.dart';
import '../../services/ads/ads.dart';
import '../../services/backups.dart';
import '../../services/cloud_sync.dart';
import '../../services/install_report.dart';
import '../../services/notifier.dart';
import '../../services/update_check.dart';
import '../../services/usage_counts.dart';
import '../../state/ledger_controller.dart';
import '../../state/settings_controller.dart';
import '../parts.dart';
import '../widgets/common.dart';
import '../widgets/currency_picker.dart';
import '../widgets/part.dart';
import '../widgets/phone_country_picker.dart';
import 'app_lock_tiles.dart';
import 'profile_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _currency(BuildContext context, SettingsController s) async {
    final v = await promptText(
      context,
      title: texts.currencySymbol,
      initial: s.currency,
      label: texts.currencySymbolText,
    );
    if (v != null) await s.setCurrency(v);
  }

  Future<void> _wipe(BuildContext context) async {
    final ledger = context.read<LedgerController>();
    final synced = context.read<CloudSync?>()?.signedIn ?? false;
    final ok = await confirm(
      context,
      title: texts.deleteDataTitle,
      message:
          synced ? texts.deleteDataSynced : texts.deleteDataHere,
      confirmLabel: texts.deleteDataConfirm,
    );
    if (!ok) return;
    await Backups.instance.forget(ledger.settings, () async {
      if (synced) {
        // Marked deleted rather than erased, so the deletion syncs to the cloud and every other device signed in.
        for (final a in ledger.accounts.where((a) => a.role.canManage)) {
          await ledger.repo.deleteAccount(a.id);
        }
      } else {
        await ledger.repo.wipe();
      }
    });
    await ledger.reload();
    if (context.mounted) toast(context, texts.deleteDataDone);
  }

  Future<void> _speak(BuildContext context, SettingsController s, Language language) async {
    try {
      await s.setLanguage(language);
    } catch (_) {
      if (context.mounted) toast(context, texts.languageFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsController>();
    final t = Theme.of(context).textTheme;
    final signedIn = context.watch<CloudSync?>()?.signedIn ?? false;

    return Scaffold(
      appBar: AppBar(title: Text(texts.settings)),
      body: PageBody(
        maxWidth: 680,
        children: [
          _Group(
            title: texts.settingsProfile,
            children: [
              ListTile(
                leading: const Icon(Icons.badge_outlined),
                title: Text(texts.profile),
                subtitle: Text(s.name.isEmpty ? texts.notSet : s.name),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () =>
                    openAdaptive(context, const ProfilePage(), height: 560),
              ),
            ],
          ),
          _Group(
            title: texts.appearance,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: SegmentedButton<ThemeMode>(
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.light,
                      icon: const Icon(Icons.light_mode_outlined),
                      label: Text(texts.themeLight),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      icon: const Icon(Icons.dark_mode_outlined),
                      label: Text(texts.themeDark),
                    ),
                    ButtonSegment(
                      value: ThemeMode.system,
                      icon: const Icon(Icons.brightness_auto_outlined),
                      label: Text(texts.themeSystem),
                    ),
                  ],
                  selected: {s.themeMode},
                  onSelectionChanged: (v) => s.setThemeMode(v.first),
                ),
              ),
              if (Language.offered.length > 1)
                ListTile(
                  leading: const Icon(Icons.translate_rounded),
                  title: Text(texts.language),
                  trailing: DropdownButton<Language>(
                    value: Language.current,
                    underline: const SizedBox.shrink(),
                    items: [
                      for (final l in Language.offered) DropdownMenuItem(value: l, child: Text(l.name)),
                    ],
                    onChanged: (v) => v == null ? null : _speak(context, s, v),
                  ),
                ),
            ],
          ),
          _Group(
            title: texts.numbers,
            children: [
              ListTile(
                leading: const Icon(Icons.payments_outlined),
                title: Text(texts.currency),
                subtitle: Text(texts.settingsCurrencyText),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: CurrencyPicker(value: s.currencyInfo, onPicked: (c) => s.setCurrencyCode(c.code)),
              ),
              ListTile(
                leading: const Icon(Icons.sell_outlined),
                title: Text(texts.currencySymbolShown),
                subtitle: Text(
                  s.currency.isEmpty ? texts.none : texts.example(Fmt.money(478940, symbol: s.currency)),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _currency(context, s),
              ),
              ListTile(
                leading: const Icon(Icons.swap_horiz_rounded),
                title: Text(texts.currencySymbolSide),
                trailing: DropdownButton<bool>(
                  value: s.symbolAfter,
                  underline: const SizedBox.shrink(),
                  items: [
                    DropdownMenuItem(value: false, child: Text(texts.currencySymbolBefore)),
                    DropdownMenuItem(value: true, child: Text(texts.currencySymbolAfter)),
                  ],
                  onChanged: (v) => v == null ? null : s.setSymbolAfter(v),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.format_list_numbered_rounded),
                title: Text(texts.numberGrouping),
                subtitle: Text(
                  texts.numberGroupingText,
                ),
                trailing: DropdownButton<NumberGrouping>(
                  value: s.grouping,
                  underline: const SizedBox.shrink(),
                  items: [
                    for (final g in NumberGrouping.values)
                      DropdownMenuItem(
                        value: g,
                        child: Text(
                          g.example,
                          style: const TextStyle(
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                  ],
                  onChanged: (v) => v == null ? null : s.setGrouping(v),
                ),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.exposure_outlined),
                title: Text(texts.decimalsShow),
                subtitle: Text(texts.example(Fmt.money(1250.5, symbol: s.currency))),
                value: s.decimals == 2,
                onChanged: (v) => s.setDecimals(v ? 2 : 0),
              ),
              ListTile(
                leading: const Icon(Icons.calendar_view_week_outlined),
                title: Text(texts.weekStart),
                trailing: DropdownButton<int>(
                  value: s.weekStart,
                  underline: const SizedBox.shrink(),
                  items: [
                    for (final d in const [DateTime.monday, DateTime.saturday, DateTime.sunday])
                      DropdownMenuItem(value: d, child: Text(Fmt.weekday(d))),
                  ],
                  onChanged: (v) => v == null ? null : s.setWeekStart(v),
                ),
              ),
              SwitchListTile(
                secondary: const Icon(Icons.schedule_rounded),
                title: Text(texts.clock24),
                subtitle: Text(texts.example(Fmt.time(DateTime(2026, 1, 1, 15, 5)))),
                value: s.clock24,
                onChanged: s.setClock24,
              ),
              ListTile(
                leading: const Icon(Icons.calendar_month_outlined),
                title: Text(texts.yearStart),
                subtitle: Text(texts.yearStartText),
                trailing: DropdownButton<int>(
                  value: s.yearStart,
                  underline: const SizedBox.shrink(),
                  items: [
                    for (var m = DateTime.january; m <= DateTime.december; m++)
                      DropdownMenuItem(value: m, child: Text(Fmt.monthName(DateTime(2026, m)))),
                  ],
                  onChanged: (v) => v == null ? null : s.setYearStart(v),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.phone_outlined),
                title: Text(texts.phoneCountry),
                subtitle: Text(texts.phoneCountryText),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: PhoneCountryPicker(settings: s),
              ),
            ],
          ),
          if (Notifier.supported || signedIn)
            _Group(
              title: texts.notifications,
              children: [
                if (Notifier.supported)
                  SwitchListTile(
                    secondary: const Icon(Icons.alarm_outlined),
                    title: Text(texts.reminders),
                    subtitle: Text(
                      texts.remindersText,
                    ),
                    value: s.remindMe,
                    onChanged: (v) async {
                      await s.setRemindMe(v);
                      if (v &&
                          !await Notifier.requestPermission() &&
                          context.mounted) {
                        toast(
                          context,
                          texts.notificationsAllow,
                        );
                      }
                    },
                  ),
                if (Notifier.supported) PartView(reminderTimesPart, reminderTimes),
                if (signedIn)
                  SwitchListTile(
                    secondary: const Icon(Icons.forward_to_inbox_outlined),
                    title: Text(texts.debtTell),
                    subtitle: Text(
                      texts.debtTellText,
                    ),
                    value: s.tellOthers,
                    onChanged: s.setTellOthers,
                  ),
                if (Notifier.supported && signedIn)
                  SwitchListTile(
                    secondary: const Icon(Icons.notifications_outlined),
                    title: Text(texts.changesNotify),
                    subtitle: Text(
                      texts.changesNotifyText,
                    ),
                    value: s.notifyChanges,
                    onChanged: (v) async {
                      final cloud = context.read<CloudSync?>();
                      await s.setNotifyChanges(v);
                      await cloud?.updatePush();
                      if (v &&
                          !await Notifier.requestPermission() &&
                          context.mounted) {
                        toast(
                          context,
                          texts.notificationsAllow,
                        );
                      }
                    },
                  ),
              ],
            ),
          _Group(
            title: texts.usageStatistics,
            children: [
              _UsageStats(settings: s),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: Text(texts.privacyPolicy),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push(Routes.privacyPolicy),
              ),
              // Only where Google had to ask for ad consent (Europe, the UK).
              ValueListenableBuilder<bool>(
                valueListenable: Ads.privacyOptionsRequired,
                builder: (context, required, _) => !required
                    ? const SizedBox.shrink()
                    : ListTile(
                        leading: const Icon(Icons.ads_click_outlined),
                        title: Text(texts.adChoices),
                        subtitle: Text(
                          texts.adChoicesText,
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: Ads.showPrivacyOptions,
                      ),
              ),
            ],
          ),
          _Group(title: texts.appLock, children: const [AppLockTiles()]),
          _Group(
            title: texts.settingsData,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.delete_forever_outlined,
                  color: AppTheme.errorColor,
                ),
                title: Text(
                  texts.deleteData,
                  style: const TextStyle(color: AppTheme.errorColor),
                ),
                subtitle: Text(texts.deleteDataText),
                onTap: () => _wipe(context),
              ),
            ],
          ),
          if (context.watch<CloudSync?>()?.signedIn ?? false)
            _Group(
              title: texts.account,
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.person_remove_outlined,
                    color: AppTheme.errorColor,
                  ),
                  title: Text(
                    texts.deleteAccount,
                    style: const TextStyle(color: AppTheme.errorColor),
                  ),
                  subtitle: Text(
                    texts.deleteAccountShort,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(Routes.deleteAccount),
                ),
              ],
            ),
          const SizedBox(height: 8),
          Text(
            [
              'Cash Flow $appVersion',
              if (UpdateCheck.enabled) UpdateCheck.buildId.characters.take(7).string,
              if (kIsWeb) kIsWasm ? 'WebAssembly' : 'JavaScript',
            ].join('  ·  '),
            style: t.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _UsageStats extends StatefulWidget {
  final SettingsController settings;

  const _UsageStats({required this.settings});

  @override
  State<_UsageStats> createState() => _UsageStatsState();
}

class _UsageStatsState extends State<_UsageStats> {
  bool _deleting = false;

  Future<void> _delete() async {
    final ok = await confirm(
      context,
      title: texts.usageDeleteTitle,
      message:
          texts.usageDeleteText,
    );
    if (!ok || !mounted) return;
    setState(() => _deleting = true);
    var deleted = false;
    try {
      await InstallReport.delete(widget.settings);
      deleted = true;
    } catch (_) {
      // Told below.
    }
    if (!mounted) return;
    setState(() => _deleting = false);
    toast(
      context,
      deleted
          ? texts.deleted
          : texts.usageDeleteFailed,
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.settings;
    final t = Theme.of(context).textTheme;
    final deleted = s.installStatsOff;
    final counts = usageCounts(s, signedIn: context.watch<CloudSync?>()?.signedIn ?? false);
    String yes(bool v) => v ? texts.yes : texts.no;
    Widget rows(List<(String, String)> values) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        children: [
          for (final (key, value) in values)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 104, child: Text(key, style: t.bodySmall)),
                  Expanded(child: SelectableText(value, style: t.bodyMedium)),
                ],
              ),
            ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (deleted)
          ListTile(
            leading: const Icon(Icons.bar_chart_rounded),
            title: Text(texts.deleted),
            subtitle: Text(texts.usageDeletedText),
          )
        else ...[
          ListTile(
            leading: const Icon(Icons.bar_chart_rounded),
            title: Text(texts.usageCounting),
            subtitle: Text(
              s.installReported != null ? texts.usageSent : texts.usageNotSent,
            ),
          ),
          rows([
            (texts.usageRandomId, s.installId),
            (texts.country, s.country ?? texts.usageNotDetected),
            (texts.currency, s.currencyInfo.code),
            (texts.usageDevice, InstallReport.platform),
          ]),
        ],
        SwitchListTile(
          secondary: const Icon(Icons.troubleshoot_rounded),
          title: Text(texts.usageSwitch),
          subtitle: Text(
            deleted
                ? texts.usageSwitchDeleted
                : texts.usageSwitchText,
          ),
          value: !s.usageOff,
          onChanged: _deleting ? null : s.chooseUsage,
        ),
        rows([
          (texts.version, counts.version),
          (texts.language, counts.language ?? texts.usageNotKnown),
          (texts.usageSignedIn, yes(counts.signedIn)),
          (
            texts.usageFirstRun,
            switch (counts.firstEntry) {
              null => texts.usageNotCounted,
              true => texts.usageSomethingWritten,
              false => texts.usageNothingWritten,
            },
          ),
          (texts.usageTypesOpened, counts.types?.replaceAll(',', ', ') ?? texts.usageNoneYet),
          (texts.usageWalkthroughs, counts.guides?.replaceAll(',', ', ').replaceAll(':', ' ') ?? texts.usageNoneYet),
          (texts.usageBackupSaved, yes(counts.backup)),
          (texts.usageIconShortcut, counts.shortcut ? texts.usageUsed : texts.usageNotUsed),
        ]),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          child: Text(
            texts.usageCrashText,
            style: t.bodySmall,
          ),
        ),
        if (!deleted)
          ListTile(
            enabled: !_deleting,
            leading: const Icon(Icons.delete_outline_rounded, color: AppTheme.errorColor),
            title: Text(texts.usageDelete, style: const TextStyle(color: AppTheme.errorColor)),
            subtitle: Text(texts.usageDeleteHint),
            onTap: _delete,
          ),
      ],
    );
  }
}

class _Group extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _Group({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Text(
              title.toUpperCase(),
              style: t.labelSmall?.copyWith(letterSpacing: 1.1),
            ),
          ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}
