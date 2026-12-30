import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../state/ledger_controller.dart';
import '../state/settings_controller.dart';
import 'usage_counts.dart';

/// Sends only a random id not tied to the person's account and a few counts, never a name or an entry, and waits for the welcome popup.
class InstallReport {
  final SettingsController settings;
  final LedgerController? ledger;
  final bool Function()? _signedIn;
  final Future<void> Function(Map<String, Object?> params) _send;
  final Future<void> Function(Map<String, Object?> params) _sendCounts;
  AppLifecycleListener? _lifecycle;
  bool _sending = false;
  bool _counting = false;

  InstallReport(
    this.settings, {
    this.ledger,
    this._signedIn,
    Future<void> Function(Map<String, Object?> params)? send,
    Future<void> Function(Map<String, Object?> params)? sendCounts,
  }) : _send = send ?? _toCloud,
       _sendCounts = sendCounts ?? _countsToCloud;

  static Future<void> _toCloud(Map<String, Object?> params) =>
      Supabase.instance.client.rpc('report_install', params: params);

  static Future<void> _countsToCloud(Map<String, Object?> params) =>
      Supabase.instance.client.rpc('report_counts', params: params);

  static Future<void> _deleteFromCloud(String id) =>
      Supabase.instance.client.rpc('delete_install', params: {'p_id': id});

  static String get platform => kIsWeb ? 'web' : defaultTargetPlatform.name.toLowerCase();

  /// The counts go with the record. Also stops this device reporting again, or the next launch would bring it back.
  static Future<void> delete(SettingsController settings, {Future<void> Function(String id)? remove}) async {
    final sent = settings.installReported != null;
    final wasOff = settings.usageOff;
    await settings.setInstallStatsOff(true);
    await settings.setUsageOff(true);
    try {
      if (sent) await (remove ?? _deleteFromCloud)(settings.installId);
    } catch (_) {
      await settings.setInstallStatsOff(false);
      await settings.setUsageOff(wasOff);
      rethrow;
    }
    await settings.clearInstallReported();
  }

  void start() {
    settings.addListener(_check);
    ledger?.addListener(_lookForFirstEntry);
    _lifecycle = AppLifecycleListener(onHide: _report);
    unawaited(_report());
  }

  void stop() {
    settings.removeListener(_check);
    ledger?.removeListener(_lookForFirstEntry);
    _lifecycle?.dispose();
  }

  Future<void> _report() async {
    await _check();
    await _count();
  }

  Future<void> _check() async {
    if (_sending || !settings.onboarded || settings.installStatsOff) return;
    final country = settings.country;
    final currency = settings.currencyInfo.code;
    final what = '$country|$currency|$platform';
    if (what == settings.installReported) return;
    _sending = true;
    try {
      await _send({
        'p_id': settings.installId,
        'p_country': country,
        'p_currency': currency,
        'p_platform': platform,
      });
      await settings.setInstallReported(what);
    } catch (_) {
      // Offline, or the cloud is unavailable: the next try will do.
    } finally {
      _sending = false;
    }
  }

  /// Only once the install record is there, which the counts belong to.
  Future<void> _count() async {
    if (_counting || !settings.mayReport || settings.installReported == null) return;
    _counting = true;
    try {
      final counts = usageCounts(settings, signedIn: _signedIn?.call() ?? false);
      final params = {
        'p_version': counts.version,
        'p_language': ?counts.language,
        'p_signed_in': counts.signedIn,
        'p_first_entry': ?counts.firstEntry,
        'p_types': ?counts.types,
        'p_guides': ?counts.guides,
        'p_backup': counts.backup,
        'p_shortcut': counts.shortcut,
      };
      final what = jsonEncode(params);
      if (what == settings.countsReported) return;
      await _sendCounts({'p_id': settings.installId, ...params});
      // Deleted meanwhile, and the counts with it.
      if (settings.installReported != null) await settings.setCountsReported(what);
    } catch (_) {
      // Offline, or a cloud without this function yet: the next try will do.
    } finally {
      _counting = false;
    }
  }

  /// Something written here in the run in which the app was set up. Books that a sync brought do not count.
  Future<void> _lookForFirstEntry() async {
    final ledger = this.ledger;
    if (ledger == null || !settings.firstRun || settings.firstEntry != false || ledger.writes == 0) return;
    try {
      for (final account in ledger.accounts) {
        if (!await ledger.repo.isEmpty(account.id)) return await settings.setFirstEntry();
      }
    } catch (_) {
      // Asked again at the next change.
    }
  }
}
