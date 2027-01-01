import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/bus_texts.dart';
import '../../state/bus_controller.dart';
import '../../state/group.dart' show fromCents, toCents;
import '../widgets/common.dart';
import 'bus_widgets.dart';
import 'ticket_pane.dart';

/// Passengers who have not paid in full, or who have money to get back, whatever day they travel.
Future<void> openOwingPage(BuildContext context) {
  final c = context.read<BusController>();
  return openAdaptive<void>(context, ChangeNotifierProvider.value(value: c, child: const _OwingPage()), width: 640, height: 820);
}

class _OwingPage extends StatefulWidget {
  const _OwingPage();

  @override
  State<_OwingPage> createState() => _OwingPageState();
}

class _OwingPageState extends State<_OwingPage> {
  late final _c = context.read<BusController>();
  List<TicketState>? _owe;
  List<TicketState> _back = const [];

  @override
  void initState() {
    super.initState();
    _c.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    _c.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final book = await _c.repo.owing(_c.accountId);
    if (!mounted) return;
    final all = [for (final t in book.trips) ...t.tickets];
    setState(() {
      _owe = [for (final t in all) if (t.owing) t];
      _back = [for (final t in all) if (t.toGiveBack >= 0.005) t];
    });
  }

  @override
  Widget build(BuildContext context) {
    final owe = _owe;
    final c = context.cash;
    Widget group(String title, List<TicketState> list, double Function(TicketState) of, Color color) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BusSection(title, under: busWords.owingUnder(list.length, Fmt.money(fromCents(list.fold(0, (s, t) => s + toCents(of(t))))))),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (i, t) in list.indexed) ...[
                if (i > 0) const Divider(),
                ListTile(
                  title: Text(t.name),
                  subtitle: Text(
                    '${t.trip.road.title}, ${Fmt.dayShort(t.trip.day)}, ${clock(t.trip.leaves)}\n'
                    '${t.seatsText}${t.ticket.phone.isEmpty ? '' : '  ·  ${t.ticket.phone}'}',
                  ),
                  isThreeLine: true,
                  trailing: Text(Fmt.money(of(t)), style: moneyStyle(Theme.of(context).textTheme.titleMedium, color: color)),
                  onTap: () => openTicketPage(context, t.id),
                ),
              ],
            ],
          ),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(title: Text(busWords.owing)),
      body: owe == null
          ? const Center(child: CircularProgressIndicator())
          : owe.isEmpty && _back.isEmpty
          ? EmptyState(icon: Icons.check_circle_outline_rounded, title: busWords.owingNobody, message: busWords.allPaid)
          : ListView(
              padding: EdgeInsets.fromLTRB(context.isPhone ? 14 : 20, 0, context.isPhone ? 14 : 20, 24),
              children: [
                if (owe.isNotEmpty) group(busWords.stillToPay, owe, (t) => t.owed, c.outText),
                if (_back.isNotEmpty) group(busWords.toGiveBack, _back, (t) => t.toGiveBack, warnColor(context)),
              ],
            ),
    );
  }
}
