import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/ledger_controller.dart';
import '../../state/shop_controller.dart';
import '../home/home_page.dart';
import 'customers_view.dart';
import 'overview_view.dart';
import 'products_view.dart';
import 'sales_view.dart';
import 'sell_view.dart';
import 'shop_widgets.dart';

/// A Shop's screen: Sell, Products, Sales, Customers, Overview and its
/// cash book, as tabs under the account's name.
class ShopHome extends StatelessWidget {
  const ShopHome({super.key});

  @override
  Widget build(BuildContext context) {
    final id = context.select<LedgerController, String?>((l) => l.current?.id);
    return ChangeNotifierProvider(
      key: ValueKey(id),
      create: (_) => ShopController(context.read<LedgerController>())..load(),
      child: _ShopTabs(key: ValueKey('tabs-$id'), accountId: id ?? ''),
    );
  }
}

class _ShopTabs extends StatefulWidget {
  final String accountId;

  const _ShopTabs({super.key, required this.accountId});

  @override
  State<_ShopTabs> createState() => _ShopTabsState();
}

class _ShopTabsState extends State<_ShopTabs> with SingleTickerProviderStateMixin {
  /// The tab last open in each shop, while the app runs.
  static final _last = <String, int>{};

  late final TabController _tabs = TabController(
    length: ShopTab.values.length,
    initialIndex: _last[widget.accountId] ?? 0,
    vsync: this,
  )..addListener(_changed);

  int _lowStock = 0;

  void _changed() {
    _last[widget.accountId] = _tabs.index;
    setState(() {});
  }

  void _showLowStock() {
    setState(() => _lowStock++);
    _tabs.animateTo(ShopTab.products.index);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bar = ShopTabBar(controller: _tabs);
    return switch (ShopTab.values[_tabs.index]) {
      ShopTab.sell => SellView(tabs: bar, onLowStock: _showLowStock),
      ShopTab.products => ProductsView(tabs: bar, lowStock: _lowStock),
      ShopTab.sales => SalesView(tabs: bar),
      ShopTab.customers => CustomersView(tabs: bar),
      ShopTab.overview => OverviewView(tabs: bar, onLowStock: _showLowStock),
      ShopTab.cashBook => HomePage(bottom: bar),
    };
  }
}
