import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../l10n/shared_texts.dart';
import '../../state/ledger_controller.dart';
import '../parts.dart';
import '../widgets/common.dart';
import '../widgets/part.dart';

/// "How to pay me" in the three dot menu of a type that asks customers for money.
PopupMenuItem<T> payMenuItem<T>(BuildContext context) => PopupMenuItem<T>(
  height: menuRowHeight,
  onTap: () => openHowToPay(context),
  child: MoreRow(leading: const Icon(Icons.qr_code_2_rounded), title: Text(texts.howToPayMe)),
);

/// The three dot menu of a type with nothing else to put in one.
class PayMenu extends StatelessWidget {
  const PayMenu({super.key});

  @override
  Widget build(BuildContext context) =>
      PopupMenuButton<void>(tooltip: texts.more, itemBuilder: (_) => [payMenuItem(context)]);
}

Future<void> openHowToPay(BuildContext context) async {
  final account = context.read<LedgerController>().current;
  if (account == null || !await loadPart(context, payPart) || !context.mounted) return;
  await openAdaptive<void>(context, howToPayPage(account), height: 780);
}
