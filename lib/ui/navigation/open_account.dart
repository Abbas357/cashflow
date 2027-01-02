import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_router.dart';
import '../../state/ledger_controller.dart';
import '../../state/open_thing.dart';

/// The main screen of an account, and with [thing] that thing on it. [over] is the navigator of a page that covers the main screen: a page of the
/// last account left open between the two goes as well.
Future<void> openAccount(LedgerController ledger, GoRouter router, String id, {String? thing, NavigatorState? over}) async {
  final account = ledger.accounts.where((a) => a.id == id).firstOrNull;
  if (account != null) await ledger.selectAccount(account);
  if (over != null && router.state.uri.path != Routes.account(id)) {
    void arrived() {
      router.routerDelegate.removeListener(arrived);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (over.mounted) over.popUntil((r) => r.settings is Page);
      });
    }

    router.routerDelegate.addListener(arrived);
  }
  router.go(Routes.account(id));
  if (thing != null) openThing.value = (id, thing);
}
