import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/shared_texts.dart';
import '../../l10n/tailor_texts.dart';
import '../../state/settings_controller.dart';
import '../../state/tailor_controller.dart';
import '../widgets/common.dart';
import 'tailor_widgets.dart';

Future<void> openGarments(BuildContext context) => _open(context, const GarmentsPage());

Future<void> openGarment(BuildContext context, String garmentId) => _open(context, GarmentPage(garmentId: garmentId));

Future<void> _open(BuildContext context, Widget page) {
  final c = context.read<TailorController>();
  return openAdaptive<void>(context, ChangeNotifierProvider.value(value: c, child: page), width: 620, height: 860);
}

/// Every garment made here, in the shop's own order.
class GarmentsPage extends StatelessWidget {
  const GarmentsPage({super.key});

  Future<void> _add(BuildContext context) async {
    final c = context.read<TailorController>();
    final typed = await _askGarment(context, title: tailorWords.garmentAdd);
    if (typed == null || !context.mounted) return;
    String? id;
    final ok = await tailorTry(context, () async => id = await c.saveGarment(name: typed.$1, price: typed.$2, styles: const []));
    if (ok && context.mounted) await openGarment(context, id!);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TailorController>();
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final all = c.book.garments;
    final side = context.isPhone ? 16.0 : 24.0;
    return Scaffold(
      appBar: AppBar(title: Text(tailorWords.garmentsTitle)),
      body: ReorderableListView.builder(
        padding: EdgeInsets.fromLTRB(side, 8, side, 24).clearOfSystemBars(context),
        buildDefaultDragHandles: false,
        header: Padding(
          padding: const EdgeInsets.only(bottom: 12, left: 4),
          child: Text(
            tailorWords.garmentsText,
            style: t.bodySmall?.copyWith(color: cash.muted),
          ),
        ),
        footer: c.canEdit
            ? Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(onPressed: () => _add(context), icon: const Icon(Icons.add_rounded), label: Text(tailorWords.garmentAdd)),
              )
            : null,
        itemCount: all.length,
        onReorderItem: (from, to) {
          final ids = [for (final g in all) g.id];
          ids.insert(to, ids.removeAt(from));
          c.orderGarments(ids);
        },
        itemBuilder: (context, i) {
          final g = all[i];
          return Padding(
            key: ValueKey(g.id),
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                contentPadding: const EdgeInsets.fromLTRB(4, 2, 8, 2),
                leading: c.canEdit
                    ? ReorderableDragStartListener(
                        index: i,
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Icon(Icons.drag_indicator_rounded, semanticLabel: tailorWords.dragHandle),
                        ),
                      )
                    : const SizedBox(width: 12),
                title: Text(g.name, style: g.hidden ? t.titleSmall?.copyWith(color: cash.muted) : t.titleSmall),
                subtitle: Text(
                  [g.price >= 0.005 ? Fmt.money(g.price) : tailorWords.garmentNoPrice, tailorWords.garmentMeasurements(g.shown.length)].join('  ·  '),
                  style: t.bodySmall?.copyWith(color: cash.muted),
                ),
                trailing: Switch(
                  value: !g.hidden,
                  onChanged: c.canEdit
                      ? (on) => tailorTry(context, () => c.saveGarment(id: g.id, name: g.name, price: g.price, styles: g.styles, hidden: !on))
                      : null,
                ),
                onTap: () => openGarment(context, g.id),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A name and a usual price.
Future<(String, double)?> _askGarment(BuildContext context, {required String title, TailorGarment? garment}) {
  final name = TextEditingController(text: garment?.name ?? '');
  final price = TextEditingController(text: garment == null || garment.price < 0.005 ? '' : plainMoney(garment.price));
  return showDialog<(String, double)>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              autofocus: true,
              maxLength: 100,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: tailorWords.garment, counterText: ''),
            ),
            const SizedBox(height: 14),
            TailorMoneyField(price, tailorWords.garmentPrice),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(texts.cancel)),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
          onPressed: () {
            if (name.text.trim().isNotEmpty) Navigator.pop(ctx, (name.text.trim(), typedMoney(price)));
          },
          child: Text(texts.save),
        ),
      ],
    ),
  );
}

/// One garment: its price, its measurements in order, and its styles. Each change is kept at once.
class GarmentPage extends StatelessWidget {
  final String garmentId;

  const GarmentPage({super.key, required this.garmentId});

  Future<void> _field(BuildContext context, TailorGarment g, [TailorField? f]) async {
    final c = context.read<TailorController>();
    final typed = await showDialog<(String, String)>(context: context, builder: (_) => _FieldDialog(field: f));
    if (typed == null || !context.mounted) return;
    await tailorTry(context, () => c.saveField(garmentId: g.id, id: f?.id, name: typed.$1, picture: typed.$2, hidden: f?.hidden ?? false));
  }

  Future<void> _styles(BuildContext context, TailorGarment g, List<String> styles) =>
      tailorTry(context, () => context.read<TailorController>().saveGarment(id: g.id, name: g.name, price: g.price, styles: styles, hidden: g.hidden));

  Future<void> _style(BuildContext context, TailorGarment g, [String? old]) async {
    final typed = await promptText(
      context,
      title: old == null ? tailorWords.styleAdd : tailorWords.styleChange,
      initial: old ?? '',
      label: tailorWords.styleLabel,
    );
    if (typed == null || !context.mounted) return;
    final clean = typed.split('/').map((s) => s.trim()).where((s) => s.isNotEmpty).join('/');
    if (clean.isEmpty || (clean != old && g.styles.contains(clean))) return;
    await _styles(context, g, old == null ? [...g.styles, clean] : [for (final s in g.styles) s == old ? clean : s]);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TailorController>();
    final country = context.select<SettingsController, String?>((s) => s.country) ?? '';
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final g = c.book.garment(garmentId);
    if (g == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(icon: Icons.checkroom_rounded, title: tailorWords.notHere, message: tailorWords.garmentGone),
      );
    }
    final side = context.isPhone ? 16.0 : 24.0;
    Widget section(String title, String under) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: t.titleSmall?.copyWith(color: cash.muted)),
          Text(under, style: t.bodySmall?.copyWith(color: cash.muted)),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(g.name)),
      body: ReorderableListView.builder(
        padding: EdgeInsets.fromLTRB(side, 8, side, 24).clearOfSystemBars(context),
        buildDefaultDragHandles: false,
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: const Icon(Icons.checkroom_rounded),
                title: Text(g.name),
                subtitle: Text(g.price >= 0.005 ? tailorWords.garmentUsual(Fmt.money(g.price)) : tailorWords.garmentNoPrice),
                trailing: c.canEdit ? const Icon(Icons.edit_outlined) : null,
                onTap: !c.canEdit
                    ? null
                    : () async {
                        final typed = await _askGarment(context, title: tailorWords.garmentChange, garment: g);
                        if (typed == null || !context.mounted) return;
                        await tailorTry(context, () => c.saveGarment(id: g.id, name: typed.$1, price: typed.$2, styles: g.styles, hidden: g.hidden));
                      },
              ),
            ),
            section(tailorWords.styles, tailorWords.stylesText),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in g.styles)
                  InputChip(
                    label: Text(s),
                    onPressed: c.canEdit ? () => _style(context, g, s) : null,
                    onDeleted: c.canEdit ? () => _styles(context, g, [for (final x in g.styles) if (x != s) x]) : null,
                    deleteButtonTooltipMessage: texts.remove,
                  ),
                if (c.canEdit) ActionChip(avatar: const Icon(Icons.add_rounded, size: 18), label: Text(tailorWords.styleAdd), onPressed: () => _style(context, g)),
              ],
            ),
            section(tailorWords.measurements, tailorWords.fieldsText),
          ],
        ),
        footer: c.canEdit
            ? Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(onPressed: () => _field(context, g), icon: const Icon(Icons.add_rounded), label: Text(tailorWords.fieldAdd)),
              )
            : null,
        itemCount: g.fields.length,
        onReorderItem: (from, to) {
          final ids = [for (final f in g.fields) f.id];
          ids.insert(to, ids.removeAt(from));
          c.orderFields(ids);
        },
        itemBuilder: (context, i) {
          final f = g.fields[i];
          final local = localWord(f.name, country);
          return Padding(
            key: ValueKey(f.id),
            padding: const EdgeInsets.only(bottom: 6),
            child: Card(
              margin: EdgeInsets.zero,
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                contentPadding: const EdgeInsets.fromLTRB(4, 0, 8, 0),
                leading: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (c.canEdit)
                      ReorderableDragStartListener(
                        index: i,
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Icon(Icons.drag_indicator_rounded, semanticLabel: tailorWords.dragHandle),
                        ),
                      )
                    else
                      const SizedBox(width: 12),
                    FigureThumb(TailorFigure.man, f.picture, side: 42),
                  ],
                ),
                title: Text(f.name, style: f.hidden ? t.titleSmall?.copyWith(color: cash.muted) : t.titleSmall),
                subtitle: local.isEmpty ? null : Text(local, style: t.bodySmall?.copyWith(color: cash.muted)),
                trailing: Switch(
                  value: !f.hidden,
                  onChanged: c.canEdit
                      ? (on) => tailorTry(context, () => c.saveField(garmentId: g.id, id: f.id, name: f.name, picture: f.picture, hidden: !on))
                      : null,
                ),
                onTap: c.canEdit ? () => _field(context, g, f) : null,
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The name of a measurement, and which picture shows it.
class _FieldDialog extends StatefulWidget {
  final TailorField? field;

  const _FieldDialog({this.field});

  @override
  State<_FieldDialog> createState() => _FieldDialogState();
}

class _FieldDialogState extends State<_FieldDialog> {
  late final _name = TextEditingController(text: widget.field?.name ?? '');
  late String _picture = widget.field?.picture ?? '';

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final tone = tailorTone(context);
    Widget choice(String code, String label) => Tooltip(
      message: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => setState(() => _picture = code),
        child: Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            border: Border.all(color: _picture == code ? tone : Colors.transparent, width: 2),
            borderRadius: BorderRadius.circular(14),
          ),
          child: code.isEmpty
              ? SizedBox(width: 56, height: 56, child: Center(child: Text(tailorWords.none)))
              : FigureThumb(TailorFigure.man, code, side: 56),
        ),
      ),
    );
    return AlertDialog(
      title: Text(widget.field == null ? tailorWords.fieldAdd : tailorWords.fieldChange),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _name,
                autofocus: widget.field == null,
                maxLength: 100,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: tailorWords.field, counterText: ''),
              ),
              const SizedBox(height: 14),
              Text(switch (tailorPictures[_picture]) { final p? => tailorWords.fieldPicture(p.label), null => tailorWords.fieldPictureNone }, style: t.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: [choice('', tailorWords.pictureNone), for (final MapEntry(:key, :value) in tailorPictures.entries) choice(key, value.label)],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(texts.cancel)),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
          onPressed: () {
            if (_name.text.trim().isNotEmpty) Navigator.pop(context, (_name.text.trim(), _picture));
          },
          child: Text(texts.save),
        ),
      ],
    );
  }
}
