import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/grocery_texts.dart';
import '../../l10n/shared_texts.dart';
import '../../state/grocery_controller.dart';
import '../guide/spot.dart';
import '../shop/shop_widgets.dart' show AmountField, qtyFormatter, readAmount;
import '../widgets/common.dart';
import 'grocery_forms.dart';
import 'grocery_widgets.dart';

/// The starter list: every item can be changed or removed, and the whole of it skipped.
Future<void> openGrocerySetup(BuildContext context) async {
  final g = context.read<GroceryController>();
  final done = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider.value(value: g, child: const GrocerySetupPage()),
    ),
  );
  if (done == true && context.mounted && g.book.toStart != null) await openStartMonth(context, g.book.toStart!);
}

class _Draft {
  String name;
  ShopUnit unit;
  double usual;
  GroceryCategory category;
  double price = 0;

  _Draft(this.name, this.unit, this.usual, this.category);
}

class GrocerySetupPage extends StatefulWidget {
  const GrocerySetupPage({super.key});

  @override
  State<GrocerySetupPage> createState() => _GrocerySetupPageState();
}

class _GrocerySetupPageState extends State<GrocerySetupPage> {
  final _items = [for (final s in groceryStarter) _Draft(s.name, s.unit, s.usual, s.category)];
  bool _saving = false;

  Future<void> _edit(_Draft d) async {
    final name = TextEditingController(text: d.name);
    final usual = TextEditingController(text: qtyText(d.usual));
    final price = TextEditingController(text: d.price > 0 ? qtyText(d.price) : '');
    var unit = d.unit;
    var category = d.category;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => AlertDialog(
          title: Text(groceryWords.itemChange),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: name,
                    decoration: InputDecoration(labelText: texts.name),
                  ),
                  const SizedBox(height: 14),
                  UnitCategoryFields(unit: unit, category: category, onUnit: (u) => set(() => unit = u), onCategory: (x) => set(() => category = x)),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TextField(
                          controller: usual,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [qtyFormatter],
                          decoration: InputDecoration(labelText: groceryWords.usual, suffixText: unit.short),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AmountField(controller: price, label: groceryWords.priceOfOne(unit.short)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(texts.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(texts.save)),
          ],
        ),
      ),
    );
    if (ok == true && name.text.trim().isNotEmpty) {
      setState(() {
        d
          ..name = name.text.trim()
          ..unit = unit
          ..category = category
          ..usual = double.tryParse(usual.text.trim()) ?? d.usual
          ..price = readAmount(price.text) ?? 0;
      });
    }
    name.dispose();
    usual.dispose();
    price.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await context.read<GroceryController>().addItems(
        [for (final d in _items) (name: d.name, unit: d.unit, usual: d.usual, category: d.category, price: d.price)],
        toMonth: false,
        starter: true,
      );
      if (mounted) Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final side = context.isPhone ? 12.0 : 24.0;
    final groups = {
      for (final x in GroceryCategory.values)
        if (_items.any((d) => d.category == x))
          x: [
            for (final d in _items)
              if (d.category == x) d,
          ],
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(groceryWords.setupTitle),
        actions: [
          TextButton(onPressed: _saving ? null : () => Navigator.pop(context, true), child: Text(texts.skip)),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 8, side, 16).clearOfSystemBars(context),
        children: [
          MaxWidth(
            maxWidth: 760,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  groceryWords.setupText,
                  style: t.bodyMedium?.copyWith(color: c.muted),
                ),
                for (final MapEntry(key: cat, value: list) in groups.entries) ...[
                  CategoryHeading(cat, trailing: '${list.length}'),
                  Card(
                    margin: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (final (n, d) in list.indexed) ...[
                          if (n > 0) Divider(height: 1, indent: 16, color: c.hairline),
                          ListTile(
                            onTap: () => _edit(d),
                            title: Text(d.name, style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                            subtitle: Text(
                              d.price > 0 ? groceryWords.perMonthPrice(qtyText(d.usual), d.unit.short, Fmt.money(d.price)) : groceryWords.perMonth(qtyText(d.usual), d.unit.short),
                              style: t.bodySmall?.copyWith(color: c.muted),
                            ),
                            trailing: IconButton(tooltip: texts.remove, icon: const Icon(Icons.close_rounded), onPressed: () => setState(() => _items.remove(d))),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(side, 8, side, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MaxWidth(
                maxWidth: 760,
                child: Spot(
                  'use',
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50), backgroundColor: groceryColors(context).add),
                    onPressed: _saving || _items.isEmpty ? null : _save,
                    icon: const Icon(Icons.check_rounded),
                    label: Text(groceryWords.setupUse(_items.length)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
