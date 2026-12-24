import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../state/tailor_controller.dart';
import '../guide/spot.dart';
import '../widgets/common.dart';
import 'tailor_widgets.dart';

Future<void> openTailorSetup(BuildContext context) => _open(context, const TailorSetupPage(), 860);

Future<void> openShopDetails(BuildContext context) => _open(context, const _DetailsPage(), 640);

Future<void> _open(BuildContext context, Widget page, double height) {
  final c = context.read<TailorController>();
  return openAdaptive<void>(context, ChangeNotifierProvider.value(value: c, child: page), width: 620, height: height);
}

/// The shop at the top of a receipt, and the unit it measures in.
class _Shop {
  final name = TextEditingController();
  final address = TextEditingController();
  final phone = TextEditingController();
  final footer = TextEditingController();
  TailorUnit unit = TailorUnit.inch;

  void fill(TailorController c) {
    final s = c.book.settings;
    name.text = c.shop;
    address.text = s.address;
    phone.text = s.phone;
    footer.text = s.footer;
    unit = s.unit;
  }

  TailorSettings settings(TailorController c) => TailorSettings(
    accountId: c.accountId,
    name: name.text,
    address: address.text,
    phone: phone.text,
    footer: footer.text,
    unit: unit,
    createdAt: c.book.settings.createdAt,
  );

  void dispose() {
    for (final c in [name, address, phone, footer]) {
      c.dispose();
    }
  }
}

class _ShopFields extends StatelessWidget {
  final _Shop shop;
  final ValueChanged<TailorUnit> onUnit;

  const _ShopFields(this.shop, this.onUnit);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Spot(
        'shop',
        child: TextField(
          controller: shop.name,
          maxLength: 100,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(labelText: 'Shop name', counterText: '', prefixIcon: Icon(Icons.storefront_outlined)),
        ),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: shop.address,
        maxLength: 200,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.next,
        decoration: const InputDecoration(labelText: 'Address (optional)', counterText: '', prefixIcon: Icon(Icons.place_outlined)),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: shop.phone,
        maxLength: 60,
        keyboardType: TextInputType.phone,
        textInputAction: TextInputAction.next,
        decoration: const InputDecoration(labelText: 'Phone (optional)', counterText: '', prefixIcon: Icon(Icons.phone_outlined)),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: shop.footer,
        maxLength: 300,
        minLines: 1,
        maxLines: 3,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          labelText: 'Words at the foot of a receipt (optional)',
          hintText: 'Bring this receipt when you collect',
          counterText: '',
          prefixIcon: Icon(Icons.notes_rounded),
        ),
      ),
      const SizedBox(height: 16),
      Text('Measure in', style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [
          for (final u in TailorUnit.values)
            ChoiceChip(label: Text(u.label), selected: shop.unit == u, showCheckmark: false, onSelected: (_) => onUnit(u)),
        ],
      ),
    ],
  );
}

class TailorSetupPage extends StatefulWidget {
  const TailorSetupPage({super.key});

  @override
  State<TailorSetupPage> createState() => _TailorSetupPageState();
}

class _TailorSetupPageState extends State<TailorSetupPage> {
  static const _usual = {'kameez', 'shalwar', 'trousers', 'shirt', 'waistcoat'};

  final _shop = _Shop();
  final _made = {..._usual};
  final _prices = {for (final g in tailorStart) g.code: TextEditingController()};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _shop.fill(context.read<TailorController>());
  }

  @override
  void dispose() {
    _shop.dispose();
    for (final p in _prices.values) {
      p.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final c = context.read<TailorController>();
    final ok = await tailorTry(context, () => c.start(_shop.settings(c), {for (final code in _made) code: typedMoney(_prices[code]!)}));
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final side = context.isPhone ? 16.0 : 24.0;
    Widget section(String title, String under) => Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: t.titleSmall?.copyWith(color: cash.muted)),
          Text(under, style: t.bodySmall?.copyWith(color: cash.muted)),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Set up the shop')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 4, side, 24),
        children: [
          section('Your shop', 'Printed at the top of every receipt.'),
          _ShopFields(_shop, (u) => setState(() => _shop.unit = u)),
          section('What you make', 'Tick them and write your usual price. Every garment, price and measurement can be changed later.'),
          for (final g in tailorStart)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
                child: Row(
                  children: [
                    Checkbox(
                      value: _made.contains(g.code),
                      onChanged: (on) => setState(() => on! ? _made.add(g.code) : _made.remove(g.code)),
                    ),
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => _made.contains(g.code) ? _made.remove(g.code) : _made.add(g.code)),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(g.name, style: t.bodyLarge?.copyWith(fontWeight: _made.contains(g.code) ? FontWeight.w600 : null)),
                              Text('${g.fields.length} measurements', style: t.bodySmall?.copyWith(color: cash.muted)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (_made.contains(g.code))
                      SizedBox(
                        width: 142,
                        child: Spot('price', of: g.code, child: TailorMoneyField(_prices[g.code]!, 'Price', dense: true)),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 8, side, 12 + MediaQuery.viewInsetsOf(context).bottom),
          child: Spot(
            'save',
            child: FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52), backgroundColor: tailorColors(context).add, foregroundColor: Colors.white),
              onPressed: _saving || _made.isEmpty ? null : _save,
              child: const Text('Start'),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailsPage extends StatefulWidget {
  const _DetailsPage();

  @override
  State<_DetailsPage> createState() => _DetailsPageState();
}

class _DetailsPageState extends State<_DetailsPage> {
  final _shop = _Shop();

  @override
  void initState() {
    super.initState();
    _shop.fill(context.read<TailorController>());
  }

  @override
  void dispose() {
    _shop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TailorController>();
    final side = context.isPhone ? 16.0 : 24.0;
    return Scaffold(
      appBar: AppBar(title: const Text('Shop details')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 12, side, 24),
        children: [
          _ShopFields(_shop, (u) => setState(() => _shop.unit = u)),
          const SizedBox(height: 8),
          Text(
            'Changing the unit changes no measurement already written: each is shown in both.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: context.cash.muted),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 8, side, 12 + MediaQuery.viewInsetsOf(context).bottom),
          child: FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50), backgroundColor: tailorColors(context).add, foregroundColor: Colors.white),
            onPressed: c.canEdit
                ? () async {
                    await c.saveSettings(_shop.settings(c));
                    if (context.mounted) Navigator.pop(context);
                  }
                : null,
            child: const Text('Save'),
          ),
        ),
      ),
    );
  }
}
