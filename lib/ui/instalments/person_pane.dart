import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../l10n/instalments_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/instalment_controller.dart';
import '../../state/open_thing.dart';
import '../debt/debt_widgets.dart' show DebtButton;
import '../people/person_fields.dart' show PersonAvatar;
import '../widgets/common.dart';
import '../widgets/lazy_rows.dart';
import 'instalment_widgets.dart';
import 'plan_form.dart';
import 'plan_pane.dart';

void openPersonPlans(BuildContext context, String personId) {
  final c = context.read<InstalmentController>();
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: thingPageRoute),
      builder: (_) => ChangeNotifierProvider.value(value: c, child: _PersonPage(personId: personId)),
    ),
  );
}

class _PersonPage extends StatelessWidget {
  final String personId;

  const _PersonPage({required this.personId});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(context.watch<InstalmentController>().book.person(personId)?.person.name ?? texts.person)),
    body: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 780), child: PersonPane(personId: personId)),
    ),
  );
}

/// One person: every plan of theirs together, and those they stand for.
class PersonPane extends StatelessWidget {
  final String personId;

  /// Opens a plan beside the list; a page of it when not given.
  final ValueChanged<String>? onPlan;

  const PersonPane({super.key, required this.personId, this.onPlan});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<InstalmentController>();
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final x = c.book.person(personId);
    if (x == null) {
      return EmptyState(icon: Icons.person_off_outlined, title: instalmentsWords.notHere, message: instalmentsWords.personGone);
    }
    final p = x.person;
    final details = c.book.lastDetails(personId);
    void open(String id) => onPlan == null ? openPlanPage(context, id) : onPlan!(id);

    Widget fact(IconData icon, String text) => Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Icon(icon, size: 18, color: cash.muted), const SizedBox(width: 8), Expanded(child: Text(text, style: t.bodyMedium))],
      ),
    );

    List<Widget> tiles(List<PlanState> plans, {required bool named}) => [
      for (final (i, plan) in plans.indexed)
        CardRow(
          index: i,
          count: plans.length,
          divider: Divider(height: 1, indent: named ? 64 : 14, color: cash.hairline),
          child: PlanTile(plan, named: named, sided: true, onTap: () => open(plan.id)),
        ),
    ];

    Widget owed(PlanSide side, String word) => Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(Fmt.money(x.left(side)), style: moneyStyle(t.titleLarge, weight: FontWeight.w800, color: side.collecting ? cash.inText : cash.outText)),
        Text(word, style: t.bodySmall?.copyWith(color: cash.muted)),
      ],
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32).clearOfSystemBars(context),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (p.person != null) ...[PersonAvatar(p.person!, radius: 25), const SizedBox(width: 14)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                  Text(
                    [
                      if (x.plans.isNotEmpty) instalmentsWords.personPlans(x.plans.length),
                      if (x.guaranteed.isNotEmpty) instalmentsWords.personGuarantorOf(x.guaranteed.length),
                    ].join(texts.comma),
                    style: t.bodySmall?.copyWith(color: cash.muted),
                  ),
                ],
              ),
            ),
            if (x.left(PlanSide.collect) >= 0.005) owed(PlanSide.collect, instalmentsWords.leftToReceive),
            if (x.left(PlanSide.pay) >= 0.005) ...[const SizedBox(width: 16), owed(PlanSide.pay, instalmentsWords.leftToPayInside)],
          ],
        ),
        const SizedBox(height: 6),
        if (p.phone.isNotEmpty) fact(Icons.phone_outlined, p.phone),
        if (p.email.isNotEmpty) fact(Icons.mail_outline_rounded, p.email),
        if (details?.card.isNotEmpty ?? false) fact(Icons.badge_outlined, details!.card),
        if (details?.address.isNotEmpty ?? false) fact(Icons.place_outlined, details!.address),
        if (c.canEdit && p.person != null) ...[
          const SizedBox(height: 14),
          DebtButton(
            label: x.plans.isEmpty ? instalmentsWords.newPlan : instalmentsWords.personAnotherPlan,
            icon: newPlanIcon,
            color: planColors(context).add,
            height: 46,
            onTap: () async {
              final id = await openPlanForm(context, person: p.person);
              if (id != null && context.mounted) open(id);
            },
          ),
        ],
        if (x.plans.isNotEmpty) ...[PlanHeading(instalmentsWords.personTheirPlans), ...tiles(x.plans, named: false)],
        if (x.guaranteed.isNotEmpty) ...[PlanHeading(instalmentsWords.personGuarantees), ...tiles(x.guaranteed, named: true)],
      ],
    );
  }
}
