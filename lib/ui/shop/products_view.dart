import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/models.dart';
import '../../data/repositories/shop_repository.dart';
import '../../l10n/shared_texts.dart';
import '../../l10n/shop_texts.dart';
import '../../state/app_lock.dart';
import '../../state/ledger_controller.dart';
import '../../state/shop_controller.dart';
import '../entry/attachments.dart';
import '../guide/spot.dart';
import '../reports/pdf_door.dart';
import '../reports/report_actions.dart';
import '../widgets/common.dart';
import 'customers_view.dart';
import 'scanner.dart';
import 'shop_widgets.dart';

enum _Filter {
  all,
  low,
  out,
  expiring;

  String get label => switch (this) {
    all => texts.all,
    low => shopWords.lowStock,
    out => shopWords.outOfStock,
    expiring => shopWords.expiring,
  };
}

class ProductsView extends StatefulWidget {
  final PreferredSizeWidget tabs;

  final int lowStock;

  const ProductsView({super.key, required this.tabs, this.lowStock = 0});

  @override
  State<ProductsView> createState() => _ProductsViewState();
}

class _ProductsViewState extends State<ProductsView> {
  final _search = TextEditingController();
  _Filter _filter = _Filter.all;
  String? _category;

  @override
  void initState() {
    super.initState();
    if (widget.lowStock > 0) _filter = _Filter.low;
  }

  @override
  void didUpdateWidget(ProductsView old) {
    super.didUpdateWidget(old);
    if (widget.lowStock != old.lowStock) {
      _filter = _Filter.low;
      _category = null;
      _search.clear();
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _scan() => openCameraScanner(
    context,
    onCode: (code) async {
      setState(() => _search.text = code);
      return null;
    },
  );

  Future<void> _menu(String v) async {
    final shop = shopOf(context);
    switch (v) {
      case 'categories':
        await manageCategories(context);
      case 'labels':
        await printLabels(context, shop.products);
      case 'bought':
        await openPurchases(context);
      case 'export':
        await ReportActions.saveCsv(context, productsCsv(shop), shopWords.productsFile(shop.ledger.current?.name ?? shopWords.shop));
      case 'import':
        await _import();
    }
  }

  Future<void> _import() async {
    final shop = shopOf(context);
    AppLock.errand();
    final file = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['csv']);
    if (file == null || !mounted) return;
    try {
      final (added, updated) = await importProducts(shop, await file.xFile.readAsString());
      if (mounted) toast(context, shopWords.productsImported(added, updated));
    } on ViewOnly {
      // The app has said it.
    } catch (e) {
      if (mounted) toast(context, shopWords.productsFileFailed('$e'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopController>();
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final expiring = {for (final e in shop.expiring()) e.productId};
    final base = shop.search(_search.text, categoryId: _category);
    bool keep(ShopProduct p, _Filter f) => switch (f) {
      _Filter.all => true,
      _Filter.low => shop.levelOf(p) == StockLevel.low,
      _Filter.out => shop.levelOf(p) == StockLevel.out,
      _Filter.expiring => expiring.contains(p.id),
    };
    final list = [
      for (final p in base)
        if (keep(p, _filter)) p,
    ];
    if (_filter == _Filter.low || _filter == _Filter.out) {
      list.sort((a, b) => (shop.stockOf(a.id) - a.minStock).compareTo(shop.stockOf(b.id) - b.minStock));
    }
    final value = shop.stockValue;

    final chips = SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        children: [
          for (final f in _Filter.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(
                  '${f.label}  ${[for (final p in base)
                    if (keep(p, f)) p].length}',
                ),
                selected: _filter == f,
                showCheckmark: false,
                visualDensity: VisualDensity.compact,
                onSelected: (_) => setState(() => _filter = f),
              ),
            ),
          if (shop.categories.isNotEmpty) const VerticalDivider(width: 16, indent: 6, endIndent: 6),
          for (final cat in shop.categories)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                avatar: CircleAvatar(backgroundColor: tint(context, cat.color), radius: 5),
                label: Text(cat.name),
                selected: _category == cat.id,
                showCheckmark: false,
                visualDensity: VisualDensity.compact,
                onSelected: (on) => setState(() => _category = on ? cat.id : null),
              ),
            ),
        ],
      ),
    );

    final body = LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 760;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _search,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: shopWords.searchHint,
                        prefixIcon: const Icon(Icons.search_rounded),
                        isDense: true,
                        suffixIcon: IconButton(
                          tooltip: shopWords.scanBarcode,
                          icon: const Icon(Icons.qr_code_scanner_rounded),
                          onPressed: _scan,
                        ),
                      ),
                    ),
                  ),
                  if (wide && shop.canEdit) ...[
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: () => openRestock(context),
                      icon: const Icon(Icons.local_shipping_outlined),
                      label: Text(shopWords.restock),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: () => openProductForm(context),
                      icon: const Icon(Icons.add_rounded),
                      label: Text(shopWords.productAdd),
                    ),
                  ],
                ],
              ),
            ),
            chips,
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
              child: Wrap(
                spacing: 18,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(shopWords.productsCount(list.length), style: t.labelLarge),
                  Text(
                    shopWords.productsWorth(veiled(context, Fmt.money(value.cost)), veiled(context, Fmt.money(value.value))),
                    style: t.bodySmall?.copyWith(color: c.muted),
                  ),
                  if ((_filter == _Filter.low || _filter == _Filter.out) && list.isNotEmpty && shop.canEdit)
                    TextButton.icon(
                      onPressed: () => openRestock(context, products: list),
                      icon: const Icon(Icons.local_shipping_outlined, size: 18),
                      label: Text(shopWords.productsRestock(list.length)),
                    ),
                ],
              ),
            ),
            if (wide && list.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(72, 0, 16, 6),
                child: DefaultTextStyle.merge(
                  style: t.labelMedium?.copyWith(color: c.muted),
                  child: Row(
                    children: [
                      Expanded(child: Text(shopWords.product)),
                      SizedBox(width: 110, child: Text(shopWords.cost, textAlign: TextAlign.right)),
                      SizedBox(width: 120, child: Text(shopWords.price, textAlign: TextAlign.right)),
                      const SizedBox(width: 18),
                      SizedBox(width: 120, child: Text(texts.reportStock)),
                    ],
                  ),
                ),
              ),
            Divider(height: 1, color: c.hairline),
            Expanded(
              child: shop.products.isEmpty
                  ? EmptyState(
                      icon: Icons.inventory_2_outlined,
                      title: shopWords.productsEmpty,
                      message: shopWords.productsEmptyText,
                      action: shop.canEdit
                          ? FilledButton.icon(
                              onPressed: () => openProductForm(context),
                              icon: const Icon(Icons.add_rounded),
                              label: Text(shopWords.productAddFirst),
                            )
                          : null,
                    )
                  : list.isEmpty
                  ? EmptyState(
                      icon: Icons.search_off_rounded,
                      title: shopWords.nothingHere,
                      message: switch (_filter) {
                        _Filter.low => shopWords.productsNoneLow,
                        _Filter.out => shopWords.productsNoneOut,
                        _Filter.expiring => shopWords.productsNoneExpiring,
                        _Filter.all => shopWords.productsNoMatch,
                      },
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 88).clearOfSystemBars(context),
                      itemCount: list.length,
                      separatorBuilder: (_, _) => Divider(height: 1, indent: 72, color: c.hairline),
                      itemBuilder: (_, i) =>
                          Spot(
                            'product',
                            of: list[i].id,
                            child: _ProductRow(product: list[i], wide: wide, expiring: expiring.contains(list[i].id)),
                          ),
                    ),
            ),
          ],
        );
      },
    );

    final phone = MediaQuery.sizeOf(context).width < 760;
    return ShopScaffold(
      tabs: widget.tabs,
      actions: [
        if (phone && shop.canEdit)
          IconButton(
            tooltip: shopWords.restock,
            icon: const Icon(Icons.local_shipping_outlined),
            onPressed: () => openRestock(context),
          ),
        PopupMenuButton<String>(
          tooltip: texts.more,
          onSelected: _menu,
          itemBuilder: (_) => [
            if (shop.canEdit) PopupMenuItem(value: 'categories', child: Text(texts.categories)),
            PopupMenuItem(value: 'labels', child: Text(shopWords.labelsPrint)),
            PopupMenuItem(value: 'bought', child: Text(shopWords.stockBought)),
            PopupMenuItem(value: 'export', child: Text(shopWords.productsExport)),
            if (shop.canEdit) PopupMenuItem(value: 'import', child: Text(shopWords.productsImport)),
          ],
        ),
      ],
      fab: phone && shop.canEdit && shop.products.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () => openProductForm(context),
              icon: const Icon(Icons.add_rounded),
              label: Text(shopWords.product),
            )
          : null,
      body: body,
    );
  }
}

class _ProductRow extends StatelessWidget {
  final ShopProduct product;
  final bool wide;
  final bool expiring;

  const _ProductRow({required this.product, required this.wide, required this.expiring});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopController>();
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final cat = shop.category(product.categoryId);
    final stock = StockPill(
      stock: shop.stockOf(product.id),
      unit: product.unit,
      level: shop.levelOf(product),
      dense: !wide,
    );
    final sub = [cat?.name ?? shopWords.noCategory, if (product.barcode.isNotEmpty) product.barcode].join('  ·  ');
    return InkWell(
      onTap: () => openProductDetail(context, product),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            ProductThumb(product: product, name: product.name, color: cat?.color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (expiring) ...[
                        const SizedBox(width: 8),
                        Tag(shopWords.expiring, color: warnColor(context), icon: Icons.event_busy_outlined),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.bodySmall?.copyWith(color: c.muted),
                  ),
                ],
              ),
            ),
            if (wide) ...[
              SizedBox(
                width: 110,
                child: Text(
                  veiled(context, Fmt.money(product.cost)),
                  textAlign: TextAlign.right,
                  style: moneyStyle(t.bodyMedium, color: c.muted, weight: FontWeight.w500),
                ),
              ),
              SizedBox(
                width: 120,
                child: Text(veiled(context, Fmt.money(product.price)), textAlign: TextAlign.right, style: moneyStyle(t.bodyLarge)),
              ),
              const SizedBox(width: 18),
              SizedBox(
                width: 120,
                child: Align(alignment: Alignment.centerLeft, child: stock),
              ),
            ] else
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(veiled(context, Fmt.money(product.price)), style: moneyStyle(t.bodyLarge)),
                  const SizedBox(height: 4),
                  stock,
                ],
              ),
          ],
        ),
      ),
    );
  }
}

Future<ShopProduct?> openProductForm(BuildContext context, {String? barcode, ShopProduct? product}) {
  final shop = shopOf(context);
  return openAdaptive<ShopProduct>(
    context,
    ChangeNotifierProvider.value(
      value: shop,
      child: _ProductForm(barcode: barcode, product: product),
    ),
    width: 560,
    height: 820,
  );
}

class _ProductForm extends StatefulWidget {
  final String? barcode;
  final ShopProduct? product;

  const _ProductForm({this.barcode, this.product});

  @override
  State<_ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<_ProductForm> {
  late final ShopProduct? _p = widget.product;
  late final _name = TextEditingController(text: _p?.name ?? '');
  late final _price = TextEditingController(text: _p == null ? '' : qtyText(_p.price));
  late final _cost = TextEditingController(text: _p == null || _p.cost == 0 ? '' : qtyText(_p.cost));
  late final _wholesale = TextEditingController(text: _p == null || _p.wholesale == 0 ? '' : qtyText(_p.wholesale));
  late final _barcode = TextEditingController(text: _p?.barcode ?? widget.barcode ?? '');
  late final _min = TextEditingController(text: _p == null || _p.minStock == 0 ? '' : qtyText(_p.minStock));
  final _opening = TextEditingController();
  late ShopUnit _unit = _p?.unit ?? ShopUnit.piece;
  late String? _category = _p?.categoryId;
  late String? _photo = _p?.photo;
  DateTime? _expiry;
  String? _nameError, _priceError, _costError, _wholesaleError, _barcodeError;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _price, _cost, _wholesale, _barcode, _min, _opening]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _newCategory(ShopController shop) async {
    final name = await promptText(context, title: texts.categoryNew, label: texts.name);
    if (name == null || name.trim().isEmpty) return;
    final cat = await shop.addCategory(name.trim(), categoryColors[shop.categories.length % categoryColors.length]);
    setState(() => _category = cat.id);
  }

  Future<void> _pickPhoto() async {
    final source = Attachments.hasCamera
        ? await showModalBottomSheet<ImageSource>(
            context: context,
            showDragHandle: true,
            builder: (ctx) => SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.photo_camera_outlined),
                    title: Text(texts.photoTake),
                    onTap: () => Navigator.pop(ctx, ImageSource.camera),
                  ),
                  ListTile(
                    leading: const Icon(Icons.photo_library_outlined),
                    title: Text(texts.photoChoose),
                    onTap: () => Navigator.pop(ctx, ImageSource.gallery),
                  ),
                ],
              ),
            ),
          )
        : ImageSource.gallery;
    if (source == null) return;
    final path = await Attachments.pick(source);
    if (path != null) setState(() => _photo = path);
  }

  Future<void> _save(ShopController shop) async {
    final name = _name.text.trim();
    final price = readAmount(_price.text);
    final code = _barcode.text.trim();
    final twin = shop.byBarcode(code);
    final cost = readAmount(_cost.text) ?? 0;
    final wholesale = readAmount(_wholesale.text) ?? 0;
    setState(() {
      _nameError = name.isEmpty ? shopWords.productNameMissing : null;
      _priceError = price == null || price < 0 ? shopWords.productPriceMissing : null;
      _costError = cost < 0 ? shopWords.belowZero : null;
      _wholesaleError = wholesale < 0 ? shopWords.belowZero : null;
      _barcodeError = twin != null && twin.id != _p?.id ? shopWords.productTwin(twin.name) : null;
    });
    if ([_nameError, _priceError, _costError, _wholesaleError, _barcodeError].any((e) => e != null)) return;
    final draft = ShopProduct(
      id: _p?.id ?? '',
      accountId: shop.accountId,
      categoryId: _category,
      name: name,
      barcode: code,
      unit: _unit,
      price: price!,
      cost: cost,
      wholesale: wholesale,
      minStock: readAmount(_min.text) ?? 0,
      photo: _photo,
    );
    setState(() => _saving = true);
    final nav = Navigator.of(context);
    try {
      final ShopProduct saved;
      if (_p == null) {
        saved = await shop.addProduct(draft, opening: readAmount(_opening.text) ?? 0, expiry: _expiry);
      } else {
        await shop.updateProduct(draft);
        saved = draft;
      }
      nav.pop(saved);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete(ShopController shop) async {
    final ok = await confirm(
      context,
      title: shopWords.removeTitle(_p!.name),
      message: shopWords.productRemoveText,
      confirmLabel: texts.remove,
    );
    if (!ok || !mounted) return;
    final nav = Navigator.of(context);
    await shop.deleteProduct(_p);
    nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopController>();
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    const gap = SizedBox(height: 16);
    final price = readAmount(_price.text) ?? 0;
    final cost = readAmount(_cost.text) ?? 0;
    final margin = price > 0 && cost > 0 ? (price - cost) / price * 100 : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(_p == null ? shopWords.productNew : shopWords.productEdit),
        actions: [
          if (_p != null)
            IconButton(
              tooltip: texts.remove,
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () => _delete(shop),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24).clearOfSystemBars(context),
        children: [
          Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: Attachments.supported ? _pickPhoto : null,
                child: Stack(
                  children: [
                    ProductThumb(
                      product: _photo == null
                          ? null
                          : ShopProduct(id: '', accountId: '', name: '', price: 0, photo: _photo),
                      name: _name.text.isEmpty ? '?' : _name.text,
                      color: shop.category(_category)?.color,
                      size: 64,
                      radius: 14,
                    ),
                    if (Attachments.supported)
                      Positioned(
                        right: 2,
                        bottom: 2,
                        child: CircleAvatar(
                          radius: 11,
                          backgroundColor: Theme.of(context).colorScheme.primary,
                          child: Icon(
                            Icons.photo_camera_outlined,
                            size: 13,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Spot(
                  'name',
                  child: TextField(
                    controller: _name,
                    autofocus: _p == null,
                    textCapitalization: TextCapitalization.sentences,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(labelText: texts.name, errorText: _nameError),
                  ),
                ),
              ),
            ],
          ),
          if (_photo != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(onPressed: () => setState(() => _photo = null), child: Text(texts.photoRemove)),
            ),
          gap,
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String?>(
                  initialValue: shop.category(_category)?.id,
                  decoration: InputDecoration(labelText: texts.category),
                  items: [
                    DropdownMenuItem(value: null, child: Text(shopWords.noCategory)),
                    for (final cat in shop.categories)
                      DropdownMenuItem(
                        value: cat.id,
                        child: Row(
                          children: [
                            CircleAvatar(radius: 6, backgroundColor: tint(context, cat.color)),
                            const SizedBox(width: 10),
                            Text(cat.name),
                          ],
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => _category = v),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.outlined(
                tooltip: texts.categoryNew,
                onPressed: () => _newCategory(shop),
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          gap,
          Text(shopWords.productSoldBy, style: t.labelLarge),
          const SizedBox(height: 8),
          SegmentedButton<ShopUnit>(
            segments: [for (final u in ShopUnit.values) ButtonSegment(value: u, label: Text(u.label))],
            selected: {_unit},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _unit = s.first),
          ),
          gap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Spot(
                  'price',
                  child: AmountField(
                    controller: _price,
                    label: _unit == ShopUnit.piece ? shopWords.productPrice : shopWords.productPricePer(_unit.short),
                    error: _priceError,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AmountField(
                  controller: _cost,
                  label: shopWords.productCost,
                  helper: margin == null ? shopWords.productCostHelp : shopWords.margin(margin.toStringAsFixed(0)),
                  error: _costError,
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          gap,
          AmountField(
            controller: _wholesale,
            label: shopWords.productWholesale,
            helper: shopWords.productWholesaleHelp,
            error: _wholesaleError,
          ),
          gap,
          TextField(
            controller: _barcode,
            keyboardType: TextInputType.visiblePassword,
            decoration: InputDecoration(
              labelText: shopWords.barcode,
              errorText: _barcodeError,
              helperText: shopWords.productBarcodeHelp,
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: shopWords.scan,
                    icon: const Icon(Icons.qr_code_scanner_rounded),
                    onPressed: () => openCameraScanner(
                      context,
                      onCode: (code) async {
                        setState(() => _barcode.text = code);
                        return null;
                      },
                    ),
                  ),
                  IconButton(
                    tooltip: shopWords.productBarcodeMake,
                    icon: const Icon(Icons.auto_awesome_outlined),
                    onPressed: () {
                      var code = inStoreBarcode(DateTime.now().microsecondsSinceEpoch ~/ 1000);
                      for (var i = 1; shop.byBarcode(code) != null; i++) {
                        code = inStoreBarcode(DateTime.now().microsecondsSinceEpoch ~/ 1000 + i);
                      }
                      setState(() => _barcode.text = code);
                    },
                  ),
                ],
              ),
            ),
          ),
          gap,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _min,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [qtyFormatter],
                  decoration: InputDecoration(
                    labelText: shopWords.productMinimum,
                    helperText: shopWords.productMinimumHelp,
                    suffixText: _unit.short,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _p == null
                    ? TextField(
                        controller: _opening,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [qtyFormatter],
                        decoration: InputDecoration(labelText: shopWords.productStockNow, suffixText: _unit.short),
                      )
                    : InputDecorator(
                        decoration: InputDecoration(
                          labelText: shopWords.productStockNow,
                          helperText: shopWords.productStockHelp,
                        ),
                        child: Text(stockText(shop.stockOf(_p.id), _p.unit), style: moneyStyle(t.bodyLarge)),
                      ),
              ),
            ],
          ),
          if (_p == null) ...[
            gap,
            OutlinedButton.icon(
              onPressed: () async {
                final d = await showDatePicker(
                  context: context,
                  firstDate: DateTime.now().subtract(const Duration(days: 30)),
                  lastDate: DateTime.now().add(const Duration(days: 3650)),
                  initialDate: _expiry ?? DateTime.now().add(const Duration(days: 90)),
                  helpText: shopWords.expiresOnTitle,
                );
                if (d != null) setState(() => _expiry = d);
              },
              icon: const Icon(Icons.event_outlined),
              label: Text(_expiry == null ? shopWords.productExpiryOptional : shopWords.expires(Fmt.dayShort(_expiry!))),
            ),
          ],
          const SizedBox(height: 28),
          Spot(
            'save',
            child: FilledButton(
              onPressed: _saving ? null : () => _save(shop),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              child: Text(_p == null ? shopWords.productAdd : texts.save),
            ),
          ),
          if (_p == null) ...[
            const SizedBox(height: 10),
            Text(
              shopWords.productStockLater,
              textAlign: TextAlign.center,
              style: t.bodySmall?.copyWith(color: c.muted),
            ),
          ],
        ],
      ),
    );
  }
}

Future<void> openProductDetail(BuildContext context, ShopProduct product) {
  final shop = shopOf(context);
  return openAdaptive<void>(
    context,
    ChangeNotifierProvider.value(
      value: shop,
      child: _ProductDetail(productId: product.id),
    ),
    width: 600,
    height: 820,
  );
}

class _ProductDetail extends StatefulWidget {
  final String productId;

  const _ProductDetail({required this.productId});

  @override
  State<_ProductDetail> createState() => _ProductDetailState();
}

class _ProductDetailState extends State<_ProductDetail> {
  Future<List<StockEvent>>? _history;
  int _loadedAt = -1;

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopController>();
    final p = shop.product(widget.productId);
    if (p == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.inventory_2_outlined,
          title: shopWords.productGone,
          message: shopWords.productGoneText,
        ),
      );
    }
    final revision = context.select<LedgerController, int>((l) => l.revision);
    if (_history == null || revision != _loadedAt) {
      _loadedAt = revision;
      _history = shop.repo.history(p);
    }
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final cat = shop.category(p.categoryId);
    final stock = shop.stockOf(p.id);
    final level = shop.levelOf(p);
    final lots = [
      for (final e in shop.expiring(days: 36500))
        if (e.productId == p.id) e,
    ];

    Widget stat(String label, String value, {Color? color}) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: t.labelMedium?.copyWith(color: c.muted)),
          const SizedBox(height: 4),
          Text(value, style: moneyStyle(t.titleMedium, color: color)),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(p.name),
        actions: [
          if (shop.canEdit)
            IconButton(
              tooltip: texts.edit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => openProductForm(context, product: p),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24).clearOfSystemBars(context),
        children: [
          Row(
            children: [
              ProductThumb(product: p, name: p.name, color: cat?.color, size: 64, radius: 14),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stockText(stock, p.unit),
                      style: moneyStyle(t.headlineSmall, color: levelColor(context, level)),
                    ),
                    const SizedBox(height: 4),
                    Text(switch (level) {
                      StockLevel.out => shopWords.outOfStock,
                      StockLevel.low => shopWords.lowStockMinimum(qtyText(p.minStock)),
                      StockLevel.ok => p.minStock > 0 ? shopWords.inStockMinimum(qtyText(p.minStock)) : shopWords.inStock,
                    }, style: t.bodySmall?.copyWith(color: c.muted)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SectionCard(
            child: Column(
              children: [
                Row(
                  children: [
                    stat(shopWords.price, Fmt.money(p.price)),
                    stat(shopWords.cost, Fmt.money(p.cost), color: c.muted),
                    stat(shopWords.productProfitEach, Fmt.money(p.price - p.cost), color: p.price >= p.cost ? c.inText : c.outText),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    stat(texts.category, cat?.name ?? texts.none),
                    stat(shopWords.barcode, p.barcode.isEmpty ? texts.none : p.barcode),
                    stat(shopWords.wholesale, p.wholesale > 0 ? Fmt.money(p.wholesale) : texts.none),
                  ],
                ),
              ],
            ),
          ),
          if (shop.canEdit) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => openRestock(context, products: [p]),
                  icon: const Icon(Icons.local_shipping_outlined),
                  label: Text(shopWords.restock),
                ),
                OutlinedButton.icon(
                  onPressed: () => countStock(context, p),
                  icon: const Icon(Icons.fact_check_outlined),
                  label: Text(shopWords.countStock),
                ),
                OutlinedButton.icon(
                  onPressed: () => printLabels(context, [p]),
                  icon: const Icon(Icons.qr_code_2_rounded),
                  label: Text(shopWords.labelsPrintButton),
                ),
              ],
            ),
          ],
          if (lots.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(shopWords.productExpiryDates, style: t.titleSmall),
            const SizedBox(height: 6),
            for (final l in lots)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: Icon(Icons.event_outlined, color: expiryColor(context, l.expiry)),
                title: Text(shopWords.productExpiryLine(stockText(l.quantity, p.unit), Fmt.dayShort(l.expiry))),
                subtitle: Text(expiryText(l.expiry)),
              ),
          ],
          const SizedBox(height: 20),
          Text(shopWords.productHistory, style: t.titleSmall),
          const SizedBox(height: 6),
          FutureBuilder<List<StockEvent>>(
            future: _history,
            builder: (context, snap) {
              final events = snap.data;
              if (events == null) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (events.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(shopWords.productHistoryNone, style: t.bodyMedium?.copyWith(color: c.muted)),
                );
              }
              return Column(
                children: [
                  for (final e in events)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: Text(e.label),
                      subtitle: Text(Fmt.stamp(e.at)),
                      trailing: Text(
                        '${e.quantity > 0 ? '+' : ''}${qtyText(e.quantity)}',
                        style: moneyStyle(t.bodyLarge, color: e.quantity >= 0 ? c.inText : c.outText),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

Color expiryColor(BuildContext context, DateTime expiry) {
  final days = expiry.difference(DateTime.now()).inDays;
  if (days < 0) return Theme.of(context).colorScheme.error;
  return days <= 30 ? warnColor(context) : context.cash.muted;
}

String expiryText(DateTime expiry) {
  final now = DateTime.now();
  final days = DateTime(
    expiry.year,
    expiry.month,
    expiry.day,
  ).difference(DateTime(now.year, now.month, now.day)).inDays;
  if (days < 0) return shopWords.expiredAgo(-days);
  if (days == 0) return shopWords.expiresToday;
  return shopWords.expiresIn(days);
}

Future<void> countStock(BuildContext context, ShopProduct p) async {
  final shop = shopOf(context);
  final counted = TextEditingController(text: qtyText(shop.stockOf(p.id)));
  final reasons = [shopWords.reasonCounted, shopWords.reasonDamaged, shopWords.reasonExpired, shopWords.reasonLost, shopWords.reasonUsed];
  var reason = reasons.first;
  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final now = readAmount(counted.text);
        final change = now == null ? 0.0 : now - shop.stockOf(p.id);
        return AlertDialog(
          title: Text(shopWords.countTitle(p.name)),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: counted,
                  autofocus: true,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [qtyFormatter],
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: shopWords.countNow,
                    suffixText: p.unit.short,
                    helperText: change == 0
                        ? shopWords.countNoChange
                        : '${change > 0 ? '+' : ''}${qtyText(change)} ${p.unit.short}',
                  ),
                ),
                const SizedBox(height: 16),
                Text(shopWords.countWhy, style: Theme.of(ctx).textTheme.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final r in reasons)
                      ChoiceChip(
                        label: Text(r),
                        selected: reason == r,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => reason = r),
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(texts.cancel)),
            FilledButton(
              onPressed: now == null || now < 0 || change == 0
                  ? null
                  : () async {
                      Navigator.pop(ctx);
                      await shop.correctStock(p, now, reason);
                    },
              child: Text(texts.save),
            ),
          ],
        );
      },
    ),
  );
}

Future<void> manageCategories(BuildContext context) {
  final shop = shopOf(context);
  return showDialog<void>(
    context: context,
    builder: (ctx) => ChangeNotifierProvider.value(value: shop, child: const _Categories()),
  );
}

class _Categories extends StatelessWidget {
  const _Categories();

  Future<void> _edit(BuildContext context, ShopController shop, ShopCategory? cat) async {
    final name = TextEditingController(text: cat?.name ?? '');
    var color = cat?.color ?? categoryColors[shop.categories.length % categoryColors.length];
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(cat == null ? texts.categoryNew : texts.categoryEdit),
          content: SizedBox(
            width: 360,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: name,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(labelText: texts.name),
                  onSubmitted: (_) => Navigator.pop(ctx, true),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final c in categoryColors)
                      InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => setState(() => color = c),
                        child: CircleAvatar(
                          radius: 16,
                          backgroundColor: tint(ctx, c),
                          child: c == color ? const Icon(Icons.check_rounded, color: Colors.white, size: 18) : null,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(texts.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(texts.save)),
          ],
        ),
      ),
    );
    if (ok != true || name.text.trim().isEmpty) return;
    if (cat == null) {
      await shop.addCategory(name.text.trim(), color);
    } else {
      await shop.updateCategory(cat.copyWith(name: name.text.trim(), color: color));
    }
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopController>();
    final c = context.cash;
    return AlertDialog(
      title: Text(texts.categories),
      contentPadding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
      content: SizedBox(
        width: 400,
        child: shop.categories.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(16),
                child: Text(shopWords.categoriesText),
              )
            : ListView(
                shrinkWrap: true,
                children: [
                  for (final cat in shop.categories)
                    ListTile(
                      leading: CircleAvatar(radius: 8, backgroundColor: tint(context, cat.color)),
                      title: Text(cat.name),
                      subtitle: Text(
                        shopWords.categoryProducts(shop.products.where((p) => p.categoryId == cat.id).length),
                        style: TextStyle(color: c.muted),
                      ),
                      onTap: () => _edit(context, shop, cat),
                      trailing: IconButton(
                        tooltip: texts.remove,
                        icon: const Icon(Icons.delete_outline_rounded),
                        onPressed: () async {
                          final ok = await confirm(
                            context,
                            title: shopWords.removeTitle(cat.name),
                            message: shopWords.categoryRemoveText,
                            confirmLabel: texts.remove,
                          );
                          if (ok) await shop.deleteCategory(cat);
                        },
                      ),
                    ),
                ],
              ),
      ),
      actions: [
        TextButton.icon(
          onPressed: () => _edit(context, shop, null),
          icon: const Icon(Icons.add_rounded),
          label: Text(texts.add),
        ),
        FilledButton(onPressed: () => Navigator.pop(context), child: Text(texts.done)),
      ],
    );
  }
}

Future<void> openRestock(BuildContext context, {List<ShopProduct> products = const []}) {
  final shop = shopOf(context);
  return openAdaptive<void>(
    context,
    ChangeNotifierProvider.value(
      value: shop,
      child: _Restock(products: products),
    ),
    width: 640,
    height: 820,
  );
}

class _Item {
  final ShopProduct product;
  final TextEditingController quantity;
  final TextEditingController cost;
  DateTime? expiry;

  _Item(this.product, double quantity)
    : quantity = TextEditingController(text: quantity > 0 ? qtyText(quantity) : ''),
      cost = TextEditingController(text: product.cost > 0 ? qtyText(product.cost) : '');

  double get total {
    final q = readAmount(quantity.text) ?? 0, c = readAmount(cost.text) ?? 0;
    return q > 0 && c > 0 ? q * c : 0;
  }
}

class _Restock extends StatefulWidget {
  final List<ShopProduct> products;

  const _Restock({required this.products});

  @override
  State<_Restock> createState() => _RestockState();
}

class _RestockState extends State<_Restock> {
  late final List<_Item> _items = [for (final p in widget.products) _Item(p, _suggest(p))];
  final _paid = TextEditingController();
  final _note = TextEditingController();
  bool _paidTouched = false;
  Person? _supplier;
  PayMethod _method = PayMethod.cash;
  bool _saving = false;
  String? _error;

  /// Enough to come back to twice the minimum.
  double _suggest(ShopProduct p) {
    if (p.minStock <= 0) return 0;
    final need = p.minStock * 2 - shopOf(context).stockOf(p.id);
    return need > 0 ? need.ceilToDouble() : 0;
  }

  double get _total => _items.fold(0.0, (s, i) => s + i.total);

  @override
  void dispose() {
    for (final i in _items) {
      i.quantity.dispose();
      i.cost.dispose();
    }
    _paid.dispose();
    _note.dispose();
    super.dispose();
  }

  void _add(ShopProduct p) {
    if (_items.any((i) => i.product.id == p.id)) return;
    setState(() => _items.add(_Item(p, _suggest(p))));
  }

  Future<void> _pickProduct(ShopController shop) async {
    final p = await pickProduct(context);
    if (p != null) _add(p);
  }

  Future<void> _scan(ShopController shop) => openCameraScanner(
    context,
    onCode: (code) async {
      final p = shop.byBarcode(code);
      if (p == null) return shopWords.restockNoProduct(code);
      _add(p);
      return shopWords.restockAdded(p.name);
    },
  );

  Future<void> _save(ShopController shop) async {
    final items = [
      for (final i in _items)
        if ((readAmount(i.quantity.text) ?? 0) > 0)
          (
            product: i.product,
            quantity: readAmount(i.quantity.text)!,
            cost: readAmount(i.cost.text) ?? 0,
            expiry: i.expiry,
          ),
    ];
    if (items.isEmpty) {
      setState(() => _error = shopWords.restockCountMissing);
      return;
    }
    if (items.any((i) => i.cost < 0)) {
      setState(() => _error = shopWords.restockCostWrong);
      return;
    }
    final paid = _paidTouched ? (readAmount(_paid.text) ?? 0) : _total;
    if (paid < _total - 0.005 && _supplier == null) {
      setState(() => _error = shopWords.restockSupplierMissing);
      return;
    }
    setState(() => _saving = true);
    final nav = Navigator.of(context);
    try {
      await shop.purchase(
        items: items,
        supplier: _supplier,
        paid: paid.clamp(0, _total),
        method: _method,
        note: _note.text,
      );
      nav.pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopController>();
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    final total = _total;
    if (!_paidTouched) _paid.text = total == 0 ? '' : qtyText((total * 100).roundToDouble() / 100);
    final paid = _paidTouched ? (readAmount(_paid.text) ?? 0) : total;
    final owed = total - paid;

    return Scaffold(
      appBar: AppBar(title: Text(shopWords.restock)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24).clearOfSystemBars(context),
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.storefront_outlined),
            title: Text(_supplier?.name ?? shopWords.restockSupplier),
            subtitle: _supplier == null ? Text(shopWords.restockSupplierText) : null,
            trailing: _supplier == null
                ? const Icon(Icons.chevron_right_rounded)
                : IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => setState(() => _supplier = null)),
            onTap: () async {
              final p = await pickPerson(context, title: shopWords.supplier);
              if (p != null) setState(() => _supplier = p);
            },
          ),
          const Divider(),
          for (final i in _items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ProductThumb(
                        product: i.product,
                        name: i.product.name,
                        color: shop.category(i.product.categoryId)?.color,
                        size: 36,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(i.product.name, style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                            Text(
                              shopWords.restockInStock(stockText(shop.stockOf(i.product.id), i.product.unit)),
                              style: t.bodySmall?.copyWith(color: c.muted),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: shopWords.restockTakeOut,
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => setState(() => _items.remove(i)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: i.quantity,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [qtyFormatter],
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: shopWords.restockCameIn,
                            suffixText: i.product.unit.short,
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: i.cost,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [amountFormatter],
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(labelText: shopWords.restockCostEach, isDense: true),
                        ),
                      ),
                      const SizedBox(width: 6),
                      IconButton(
                        tooltip: i.expiry == null ? shopWords.restockExpiry : shopWords.expires(Fmt.dayShort(i.expiry!)),
                        color: i.expiry == null ? null : Theme.of(context).colorScheme.primary,
                        icon: Icon(i.expiry == null ? Icons.event_outlined : Icons.event_available_outlined),
                        onPressed: () async {
                          final d = await showDatePicker(
                            context: context,
                            firstDate: DateTime.now().subtract(const Duration(days: 30)),
                            lastDate: DateTime.now().add(const Duration(days: 3650)),
                            initialDate: i.expiry ?? DateTime.now().add(const Duration(days: 90)),
                            helpText: shopWords.expiresOnTitle,
                          );
                          setState(() => i.expiry = d);
                        },
                      ),
                    ],
                  ),
                  if (i.expiry != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(shopWords.expires(Fmt.dayShort(i.expiry!)), style: t.bodySmall?.copyWith(color: c.muted)),
                    ),
                ],
              ),
            ),
          Wrap(
            spacing: 10,
            children: [
              TextButton.icon(
                onPressed: () => _pickProduct(shop),
                icon: const Icon(Icons.add_rounded),
                label: Text(shopWords.productAddFirst),
              ),
              TextButton.icon(
                onPressed: () => _scan(shop),
                icon: const Icon(Icons.qr_code_scanner_rounded),
                label: Text(shopWords.scan),
              ),
            ],
          ),
          const Divider(height: 28),
          Row(
            children: [
              Text(shopWords.restockTotal, style: t.titleMedium),
              const Spacer(),
              Text(Fmt.money(total), style: moneyStyle(t.titleLarge)),
            ],
          ),
          const SizedBox(height: 16),
          AmountField(
            controller: _paid,
            label: shopWords.restockPaidNow,
            helper: owed > 0.005 ? shopWords.restockOwed(Fmt.money(owed)) : shopWords.restockLineOut,
            onChanged: (_) => setState(() => _paidTouched = true),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in PayMethod.values)
                ChoiceChip(
                  avatar: Icon(payIcon(m), size: 18),
                  label: Text(m.label),
                  selected: _method == m,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _method = m),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            decoration: InputDecoration(labelText: shopWords.noteOptional, hintText: shopWords.restockNoteHint),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: t.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.error)),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving || _items.isEmpty ? null : () => _save(shop),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            child: Text(shopWords.restockSave),
          ),
        ],
      ),
    );
  }
}

Future<ShopProduct?> pickProduct(BuildContext context) {
  final shop = shopOf(context);
  final query = TextEditingController();
  return showDialog<ShopProduct>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        final list = shop.search(query.text).take(60).toList();
        return AlertDialog(
          title: Text(shopWords.restockChoose),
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
                    hintText: shopWords.nameOrBarcode,
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView(
                    children: [
                      for (final p in list)
                        ListTile(
                          leading: ProductThumb(
                            product: p,
                            name: p.name,
                            color: shop.category(p.categoryId)?.color,
                            size: 36,
                          ),
                          title: Text(p.name),
                          subtitle: Text(stockText(shop.stockOf(p.id), p.unit)),
                          onTap: () => Navigator.pop(ctx, p),
                        ),
                    ],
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

Future<void> printLabels(BuildContext context, List<ShopProduct> products) async {
  final withCode = [
    for (final p in products)
      if (p.barcode.isNotEmpty) p,
  ];
  if (withCode.isEmpty) {
    toast(context, products.length == 1 ? shopWords.labelsNoBarcode : shopWords.labelsNoneHas);
    return;
  }
  final copies = {for (final p in withCode) p.id: 1};
  final go = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) => AlertDialog(
        title: Text(shopWords.labelsPrintButton),
        content: SizedBox(
          width: 400,
          height: withCode.length > 5 ? 380 : null,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: withCode.length,
            itemBuilder: (_, i) {
              final p = withCode[i];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(p.name),
                subtitle: Text(p.barcode),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: copies[p.id]! == 0 ? null : () => setState(() => copies[p.id] = copies[p.id]! - 1),
                      icon: const Icon(Icons.remove_circle_outline_rounded),
                    ),
                    SizedBox(width: 28, child: Text('${copies[p.id]}', textAlign: TextAlign.center)),
                    IconButton(
                      onPressed: () => setState(() => copies[p.id] = copies[p.id]! + 1),
                      icon: const Icon(Icons.add_circle_outline_rounded),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(texts.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(shopWords.labelsMake)),
        ],
      ),
    ),
  );
  if (go != true || !context.mounted) return;
  final items = [
    for (final p in withCode)
      if (copies[p.id]! > 0) (product: p, copies: copies[p.id]!),
  ];
  if (items.isEmpty) return;
  try {
    await Pdf.preview(context, shopWords.labelsTitle, Pdf.shopLabels(items));
  } catch (_) {
    if (context.mounted) toast(context, shopWords.labelsFailed);
  }
}

Future<void> openPurchases(BuildContext context) {
  final shop = shopOf(context);
  return openAdaptive<void>(context, ChangeNotifierProvider.value(value: shop, child: const _Purchases()), width: 560);
}

class _Purchases extends StatefulWidget {
  const _Purchases();

  @override
  State<_Purchases> createState() => _PurchasesState();
}

class _PurchasesState extends State<_Purchases> {
  Future<List<ShopPurchase>>? _list;
  int _loadedAt = -1;

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopController>();
    final revision = context.select<LedgerController, int>((l) => l.revision);
    if (_list == null || revision != _loadedAt) {
      _loadedAt = revision;
      _list = shop.repo.purchases(shop.accountId);
    }
    final t = Theme.of(context).textTheme;
    final c = context.cash;
    return Scaffold(
      appBar: AppBar(title: Text(shopWords.stockBought)),
      body: FutureBuilder<List<ShopPurchase>>(
        future: _list,
        builder: (context, snap) {
          final list = snap.data;
          if (list == null) return const Center(child: CircularProgressIndicator());
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.local_shipping_outlined,
              title: shopWords.boughtEmpty,
              message: shopWords.boughtEmptyText,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 8).clearOfSystemBars(context),
            itemCount: list.length,
            separatorBuilder: (_, _) => Divider(height: 1, color: c.hairline),
            itemBuilder: (context, i) {
              final p = list[i];
              final supplier = shop.person(p.supplierId);
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: c.outSoft,
                  child: Icon(Icons.local_shipping_outlined, color: c.outText),
                ),
                title: Text(supplier?.name ?? shopWords.stockBought),
                subtitle: Text(
                  [
                    Fmt.stamp(p.occurredAt),
                    if (p.note.isNotEmpty) p.note,
                    if (p.owed > 0.005) shopWords.owedAmount(Fmt.money(p.owed)),
                  ].join('  ·  '),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(Fmt.money(p.total), style: moneyStyle(t.bodyLarge, color: c.outText)),
                    if (shop.canEdit)
                      IconButton(
                        tooltip: texts.undo,
                        icon: const Icon(Icons.undo_rounded),
                        onPressed: () async {
                          final ok = await confirm(
                            context,
                            title: shopWords.boughtUndoTitle,
                            message: shopWords.boughtUndoText,
                            confirmLabel: texts.undo,
                          );
                          if (ok) await shop.undoPurchase(p.id);
                        },
                      ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

const _csvHeader = ['name', 'category', 'barcode', 'unit', 'price', 'cost', 'wholesale', 'min_stock', 'stock'];

String _csvCell(String v) => RegExp(r'[",;\n\r]').hasMatch(v) ? '"${v.replaceAll('"', '""')}"' : v;

String productsCsv(ShopController shop) {
  final rows = [
    _csvHeader.join(','),
    for (final p in shop.products)
      [
        p.name,
        shop.category(p.categoryId)?.name ?? '',
        p.barcode,
        p.unit.name,
        qtyText(p.price),
        qtyText(p.cost),
        qtyText(p.wholesale),
        qtyText(p.minStock),
        qtyText(shop.stockOf(p.id)),
      ].map(_csvCell).join(','),
  ];
  return '${rows.join('\n')}\n';
}

/// Cells are split by commas, or by semicolons when the first line has more of those (some spreadsheets).
List<List<String>> parseCsv(String text) {
  final first = text.split('\n').first;
  final sep = ';'.allMatches(first).length > ','.allMatches(first).length ? ';' : ',';
  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var quoted = false;
  for (var i = 0; i < text.length; i++) {
    final ch = text[i];
    if (quoted) {
      if (ch == '"' && i + 1 < text.length && text[i + 1] == '"') {
        cell.write('"');
        i++;
      } else if (ch == '"') {
        quoted = false;
      } else {
        cell.write(ch);
      }
    } else if (ch == '"') {
      quoted = true;
    } else if (ch == sep) {
      row.add(cell.toString());
      cell.clear();
    } else if (ch == '\n' || ch == '\r') {
      if (ch == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
      row.add(cell.toString());
      cell.clear();
      if (row.any((c) => c.trim().isNotEmpty)) rows.add(row);
      row = <String>[];
    } else {
      cell.write(ch);
    }
  }
  row.add(cell.toString());
  if (row.any((c) => c.trim().isNotEmpty)) rows.add(row);
  return rows;
}

/// Updates the product with the same barcode (or name). Stock in the file is set by a count.
Future<(int, int)> importProducts(ShopController shop, String text) async {
  final rows = parseCsv(text.replaceFirst('\uFEFF', ''));
  if (rows.isEmpty) throw FormatException(shopWords.importEmpty);
  final head = [for (final h in rows.first) h.trim().toLowerCase().replaceAll(' ', '_')];
  final at = {for (final h in _csvHeader) h: head.indexOf(h)};
  if (at['name']! < 0 || at['price']! < 0) throw FormatException(shopWords.importColumns);
  String cell(List<String> r, String h) => at[h]! >= 0 && at[h]! < r.length ? r[at[h]!].trim() : '';
  double? number(List<String> r, String h) => double.tryParse(cell(r, h).replaceAll(RegExp(r'[^0-9.\-]'), ''));

  var added = 0, updated = 0;
  for (final r in rows.skip(1)) {
    final name = cell(r, 'name');
    if (name.isEmpty) continue;
    final catName = cell(r, 'category');
    String? categoryId;
    if (catName.isNotEmpty) {
      final found = shop.categories.where((c) => c.name.toLowerCase() == catName.toLowerCase()).firstOrNull;
      categoryId =
          found?.id ??
          (await shop.addCategory(catName, categoryColors[shop.categories.length % categoryColors.length])).id;
    }
    final code = cell(r, 'barcode');
    final old =
        (code.isEmpty ? null : shop.byBarcode(code)) ??
        shop.products.where((p) => p.name.toLowerCase() == name.toLowerCase()).firstOrNull;
    final unit = ShopUnit.values.where((u) => u.name == cell(r, 'unit').toLowerCase()).firstOrNull;
    final stock = number(r, 'stock');
    if (old == null) {
      await shop.addProduct(
        ShopProduct(
          id: '',
          accountId: shop.accountId,
          categoryId: categoryId,
          name: name,
          barcode: code,
          unit: unit ?? ShopUnit.piece,
          price: number(r, 'price') ?? 0,
          cost: number(r, 'cost') ?? 0,
          wholesale: number(r, 'wholesale') ?? 0,
          minStock: number(r, 'min_stock') ?? 0,
        ),
        opening: stock ?? 0,
      );
      added++;
    } else {
      final p = old.copyWith(
        categoryId: categoryId,
        name: name,
        barcode: code.isEmpty ? null : code,
        unit: unit,
        price: number(r, 'price'),
        cost: number(r, 'cost'),
        wholesale: number(r, 'wholesale'),
        minStock: number(r, 'min_stock'),
      );
      await shop.updateProduct(p);
      if (stock != null && (stock - shop.stockOf(p.id)).abs() > 0.0005) {
        await shop.correctStock(p, stock, shopWords.reasonImported);
      }
      updated++;
    }
  }
  return (added, updated);
}
