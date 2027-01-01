import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../l10n/shared_texts.dart';
import '../../l10n/shop_texts.dart';
import '../../services/contact_picker.dart';
import '../../state/debts.dart';
import '../../state/ledger_controller.dart';
import '../../state/settings_controller.dart';
import '../../state/shop_controller.dart';
import '../debt/debt_widgets.dart';
import '../debt/person_pane.dart';
import '../people/person_fields.dart';
import '../people/send_reminder.dart';
import '../widgets/common.dart';
import '../widgets/lazy_rows.dart';
import 'sales_view.dart';
import 'shop_widgets.dart';

enum _Show {
  all,
  owe,
  owed,
  due;

  String get label => switch (this) {
    all => texts.all,
    owe => shopWords.customersOwe,
    owed => shopWords.youOwe,
    due => shopWords.due,
  };
}

class CustomersView extends StatefulWidget {
  final PreferredSizeWidget tabs;

  const CustomersView({super.key, required this.tabs});

  @override
  State<CustomersView> createState() => _CustomersViewState();
}

class _CustomersViewState extends State<CustomersView> {
  final _search = TextEditingController();
  _Show _show = _Show.all;
  String? _selected;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  bool _keep(PersonDebt d, _Show s, DateTime now) => switch (s) {
    _Show.all => true,
    _Show.owe => d.theyOwe,
    _Show.owed => d.iOwe,
    _Show.due => d.status(now).index <= DebtStatus.dueSoon.index && !d.isSettled,
  };

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopController>();
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final now = DateTime.now();
    final q = _search.text.trim().toLowerCase();
    final base = [
      for (final d in shop.credit.people)
        if (q.isEmpty || d.person.name.toLowerCase().contains(q) || d.person.phone.contains(q)) d,
    ];
    final list = [
      for (final d in base)
        if (_keep(d, _show, now)) d,
    ];

    final totals = Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Row(
        children: [
          Expanded(
            child: Kpi(
              label: shopWords.customersOweYou,
              value: veiled(context, Fmt.money(shop.credit.toGet)),
              color: c.inText,
              icon: takeIcon,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Kpi(
              label: shopWords.youOweSuppliers,
              value: veiled(context, Fmt.money(shop.credit.toGive)),
              color: c.outText,
              icon: giveIcon,
            ),
          ),
        ],
      ),
    );

    return ShopScaffold(
      tabs: widget.tabs,
      fab: shop.canEdit
          ? FloatingActionButton.extended(
              onPressed: () async {
                final p = await addShopPerson(context);
                if (p != null && context.mounted) _open(context, p.id);
              },
              icon: const Icon(Icons.person_add_alt_1_outlined),
              label: Text(texts.add),
            )
          : null,
      body: LayoutBuilder(
        builder: (context, box) {
          final beside = box.maxWidth >= 900;
          final chosen = beside ? (list.where((d) => d.person.id == _selected).firstOrNull ?? list.firstOrNull) : null;
          final column = Column(
            children: [
              totals,
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: shopWords.customersSearchHint,
                    prefixIcon: const Icon(Icons.search_rounded),
                    isDense: true,
                  ),
                ),
              ),
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  children: [
                    for (final s in _Show.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            '${s.label}  ${[for (final d in base)
                              if (_keep(d, s, now)) d].length}',
                          ),
                          selected: _show == s,
                          showCheckmark: false,
                          visualDensity: VisualDensity.compact,
                          onSelected: (_) => setState(() => _show = s),
                        ),
                      ),
                  ],
                ),
              ),
              Divider(height: 1, color: c.hairline),
              Expanded(
                child: list.isEmpty
                    ? EmptyState(
                        icon: Icons.people_alt_outlined,
                        title: shop.people.isEmpty ? shopWords.customersEmpty : shopWords.customersNobody,
                        message: shop.people.isEmpty
                            ? shopWords.customersEmptyText
                            : shopWords.customersNoMatch,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 88).clearOfSystemBars(context),
                        itemCount: list.length,
                        separatorBuilder: (_, _) => Divider(height: 1, indent: 72, color: c.hairline),
                        itemBuilder: (context, i) {
                          final d = list[i];
                          return Material(
                            color: d.person.id == chosen?.person.id
                                ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.08)
                                : Colors.transparent,
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              leading: DebtAvatar(d),
                              title: Text(d.person.name, style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Align(alignment: Alignment.centerLeft, child: DueChip(d)),
                              ),
                              trailing: OwedAmount(d),
                              onTap: () =>
                                  beside ? setState(() => _selected = d.person.id) : _open(context, d.person.id),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
          if (!beside) return column;
          return Row(
            children: [
              SizedBox(width: box.maxWidth >= 1200 ? 440 : 380, child: column),
              VerticalDivider(width: 1, color: c.hairline),
              Expanded(
                child: chosen == null
                    ? EmptyState(
                        icon: Icons.person_outline_rounded,
                        title: shopWords.customersPick,
                        message: shopWords.customersPickText,
                      )
                    : BesideList(
                        id: chosen.person.id,
                        picked: _selected == chosen.person.id,
                        child: _PersonPane(key: ValueKey(chosen.person.id), personId: chosen.person.id),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _open(BuildContext context, String personId) {
    final shop = shopOf(context);
    if (MediaQuery.sizeOf(context).width >= 900) {
      setState(() => _selected = personId);
      return;
    }
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ChangeNotifierProvider.value(
            value: shop,
            child: Scaffold(
              appBar: AppBar(title: Text(shop.person(personId)?.name ?? shopWords.customer)),
              body: _PersonPane(personId: personId, onGone: () => Navigator.maybePop(context)),
            ),
          ),
        ),
      ),
    );
  }
}

class _PersonPane extends StatefulWidget {
  final String personId;
  final VoidCallback? onGone;

  const _PersonPane({super.key, required this.personId, this.onGone});

  @override
  State<_PersonPane> createState() => _PersonPaneState();
}

class _PersonPaneState extends State<_PersonPane> {
  Future<List<ShopSale>>? _sales;
  int _loadedAt = -1;

  Future<void> _pay(ShopController shop, Person person, EntryType type, double suggest) async {
    final amount = TextEditingController(text: suggest > 0 ? qtyText((suggest * 100).roundToDouble() / 100) : '');
    var method = PayMethod.cash;
    final theyPay = type == EntryType.cashIn;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(theyPay ? shopWords.customerPaidYou(person.name) : shopWords.customerYouPaid(person.name)),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AmountField(controller: amount, label: texts.amount, autofocus: true),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final m in PayMethod.values)
                      ChoiceChip(
                        avatar: Icon(payIcon(m), size: 18),
                        label: Text(m.label),
                        selected: method == m,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => method = m),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  theyPay ? shopWords.customerLineIn : shopWords.customerLineOut,
                  style: Theme.of(ctx).textTheme.bodySmall?.copyWith(color: ctx.cash.muted),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(texts.cancel)),
            FilledButton(
              onPressed: () async {
                final v = readAmount(amount.text);
                if (v == null || v <= 0) return;
                Navigator.pop(ctx);
                await shop.pay(person, type, v, method: method);
              },
              child: Text(texts.save),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _remove(ShopController shop, PersonDebt d) async {
    if (!d.isSettled) {
      toast(context, shopWords.customerSettleFirst);
      return;
    }
    final ok = await confirm(
      context,
      title: shopWords.removeTitle(d.person.name),
      message: shopWords.customerRemoveText,
      confirmLabel: texts.remove,
    );
    if (!ok) return;
    await shop.deletePerson(d.person);
    widget.onGone?.call();
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopController>();
    final d = shop.credit.person(widget.personId);
    if (d == null) {
      return EmptyState(
        icon: Icons.person_off_outlined,
        title: texts.notHereNow,
        message: shopWords.customerGoneText,
      );
    }
    final revision = context.select<LedgerController, int>((l) => l.revision);
    if (_sales == null || revision != _loadedAt) {
      _loadedAt = revision;
      _sales = shop.sales(customerId: d.person.id);
    }
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final colors = debtColors(context);
    final person = d.person;
    final payments = {for (final p in shop.paymentsOf(person.id)) p.id: p};
    final entries = d.entries.reversed.toList();

    return LazyList(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32).clearOfSystemBars(context),
      head: [
        Row(
          children: [
            PersonAvatar(person, radius: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(person.name, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                  if (person.phone.isNotEmpty) Text(person.phone, style: t.bodyMedium?.copyWith(color: c.muted)),
                ],
              ),
            ),
            if (shop.canEdit)
              PopupMenuButton<String>(
                tooltip: texts.more,
                onSelected: (v) async {
                  if (v == 'edit') {
                    final changed = await editPerson(context, person);
                    if (changed != null) await shop.updatePerson(changed);
                  }
                  if (v == 'remove') await _remove(shop, d);
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'edit', child: Text(texts.edit)),
                  PopupMenuItem(value: 'remove', child: Text(texts.remove)),
                ],
              ),
          ],
        ),
        const SizedBox(height: 18),
        SectionCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      d.theyOwe ? shopWords.owesYou : (d.iOwe ? shopWords.youOwe : shopWords.customerSettled),
                      style: t.labelLarge?.copyWith(color: c.muted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      veiled(context, Fmt.money(d.balance.abs())),
                      style: moneyStyle(t.headlineSmall, color: d.theyOwe ? c.inText : (d.iOwe ? c.outText : null)),
                    ),
                  ],
                ),
              ),
              DueChip(d),
            ],
          ),
        ),
        if (shop.canEdit) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: DebtButton(
                  label: shopWords.customerGotPaid,
                  icon: takeIcon,
                  color: colors.take,
                  onTap: () => _pay(shop, person, EntryType.cashIn, d.theyOwe ? d.balance : 0),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DebtButton(
                  label: shopWords.customerPaidThem,
                  icon: giveIcon,
                  color: colors.give,
                  onTap: () => _pay(shop, person, EntryType.cashOut, d.iOwe ? -d.balance : 0),
                ),
              ),
            ],
          ),
        ],
        if (d.theyOwe) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () {
              final settings = context.read<SettingsController>();
              showSendReminder(
                context,
                person: person,
                message: debtReminderMessage(
                  d,
                  shop.ledger.current?.name ?? settings.displayName,
                  pay: shop.ledger.payOf(shop.accountId),
                ),
              );
            },
            style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(46)),
            icon: const Icon(Icons.send_outlined),
            label: Text(texts.reminderSend),
          ),
        ],
        const SizedBox(height: 22),
        if (entries.isNotEmpty) ...[
          Text(shopWords.credit, style: t.titleSmall),
          const SizedBox(height: 4),
        ],
      ],
      count: entries.length,
      row: (_, i) {
        final e = entries[i];
        return ListTile(
          contentPadding: EdgeInsets.zero,
          dense: true,
          leading: CircleAvatar(
            radius: 16,
            backgroundColor: e.type == EntryType.cashIn ? c.inSoft : c.outSoft,
            child: Icon(
              switch (e.kind) {
                DebtKind.give => giveIcon,
                DebtKind.take => takeIcon,
                DebtKind.settle => settleIcon,
              },
              size: 16,
              color: e.type == EntryType.cashIn ? c.inText : c.outText,
            ),
          ),
          title: Text(switch (e.kind) {
            DebtKind.give => shopWords.customerOnCredit(e.note),
            DebtKind.take => shopWords.customerStockOnCredit,
            DebtKind.settle when !payments.containsKey(e.id) => shopWords.customerReturned,
            DebtKind.settle =>
              e.type == EntryType.cashIn
                  ? shopWords.customerPaidYouBy(payments[e.id]!.method.name)
                  : shopWords.customerYouPaidBy(payments[e.id]!.method.name),
          }),
          subtitle: Text(
            [Fmt.stamp(e.occurredAt), if (e.dueOn != null) shopWords.dueOn(Fmt.dayShort(e.dueOn!))].join('  ·  '),
          ),
          trailing: Text(Fmt.money(e.amount), style: moneyStyle(t.bodyLarge)),
          onTap: e.kind == DebtKind.give
              ? () async {
                  final s = await shop.repo.sale(e.id);
                  if (s != null && context.mounted) await openReceipt(context, s);
                }
              : payments.containsKey(e.id) && shop.canEdit
              ? () async {
                  final ok = await confirm(
                    context,
                    title: shopWords.customerPaymentRemove,
                    message: shopWords.customerPaymentRemoveText,
                    confirmLabel: texts.remove,
                  );
                  if (ok) await shop.deletePayment(payments[e.id]!);
                }
              : null,
        );
      },
      tail: [
        if (entries.isNotEmpty) const SizedBox(height: 18),
        FutureBuilder<List<ShopSale>>(
          future: _sales,
          builder: (context, snap) {
            final sales = snap.data ?? const <ShopSale>[];
            if (sales.isEmpty) return const SizedBox.shrink();
            final spent = sales.fold(0.0, (s, x) => s + x.total - x.refunded);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(shopWords.sales, style: t.titleSmall),
                    const Spacer(),
                    Text(shopWords.customerSales(sales.length, Fmt.money(spent)), style: t.bodySmall?.copyWith(color: c.muted)),
                  ],
                ),
                const SizedBox(height: 4),
                for (final s in sales.take(50))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    leading: Icon(payIcon(s.onCredit && s.paid < 0.005 ? null : s.method), color: c.muted),
                    title: Text(shopWords.saleNumber(s.number)),
                    subtitle: Text('${Fmt.stamp(s.occurredAt)}  ·  ${s.payLabel}'),
                    trailing: Text(Fmt.money(s.total), style: moneyStyle(t.bodyLarge)),
                    onTap: () => openReceipt(context, s),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

Future<Person?> pickPerson(BuildContext context, {required String title}) {
  final shop = shopOf(context);
  final query = TextEditingController();
  return showDialog<Person>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final q = query.text.trim().toLowerCase();
        final list = [
          for (final d in shop.credit.people)
            if (q.isEmpty || d.person.name.toLowerCase().contains(q) || d.person.phone.contains(q)) d,
        ];
        return AlertDialog(
          title: Text(title),
          contentPadding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
          content: SizedBox(
            width: 420,
            height: 440,
            child: Column(
              children: [
                TextField(
                  controller: query,
                  autofocus: true,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search_rounded),
                    hintText: texts.nameOrPhone,
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                if (shop.canEdit)
                  ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person_add_alt_1_outlined)),
                    title: Text(q.isEmpty ? shopWords.customerAdd : shopWords.customerAddNamed(query.text.trim())),
                    onTap: () async {
                      final nav = Navigator.of(ctx);
                      final p = await addShopPerson(ctx, name: query.text.trim(), shop: shop);
                      if (p != null) nav.pop(p);
                    },
                  ),
                Expanded(
                  child: ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final d = list[i];
                      return ListTile(
                        leading: DebtAvatar(d),
                        title: Text(d.person.name),
                        subtitle: d.person.phone.isEmpty ? null : Text(d.person.phone),
                        trailing: d.isSettled ? null : OwedAmount(d),
                        onTap: () => Navigator.pop(ctx, d.person),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: Text(texts.cancel))],
        );
      },
    ),
  );
}

Future<Person?> addShopPerson(BuildContext context, {String name = '', ShopController? shop}) async {
  shop ??= shopOf(context);
  final nameField = TextEditingController(text: name);
  final phone = TextEditingController();
  String? error;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(shopWords.customerNew),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameField,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: texts.name,
                  errorText: error,
                  suffixIcon: ContactPicker.supported
                      ? IconButton(
                          tooltip: shopWords.customerFromContacts,
                          icon: const Icon(Icons.contacts_outlined),
                          onPressed: () async {
                            final picked = await ContactPicker.pick();
                            if (picked == null) return;
                            setState(() {
                              if (picked.name.isNotEmpty) nameField.text = picked.name;
                              if (picked.phone.isNotEmpty) phone.text = picked.phone;
                            });
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: phone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: texts.phoneOptional,
                  helperText: shopWords.customerPhoneHelp,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(texts.cancel)),
          FilledButton(
            onPressed: () {
              if (nameField.text.trim().isEmpty) {
                setState(() => error = shopWords.customerNameMissing);
                return;
              }
              Navigator.pop(ctx, true);
            },
            child: Text(texts.add),
          ),
        ],
      ),
    ),
  );
  if (ok != true) return null;
  return shop.addPerson(name: nameField.text.trim(), phone: phone.text.trim());
}
