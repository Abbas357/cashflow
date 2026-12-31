import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../l10n/shared_texts.dart';
import '../../state/ledger_controller.dart';
import '../widgets/category_icons.dart';
import '../widgets/common.dart';

/// The category of an entry on its form. It is never asked for: with none it is one quiet line.
class CategoryRow extends StatelessWidget {
  final CashCategory? category;

  /// The note had it before, and the person has not chosen one.
  final bool asLastTime;
  final VoidCallback onTap;
  final VoidCallback onClear;

  const CategoryRow(this.category, {super.key, required this.asLastTime, required this.onTap, required this.onClear});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final muted = context.cash.muted;
    final c = category;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppTheme.radius),
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Row(
                  children: [
                    Icon(
                      categoryIcon(c?.icon ?? 'tag'),
                      size: 22,
                      color: c == null ? muted : Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: c == null
                          ? Text(texts.categoryOptional, style: t.bodyLarge?.copyWith(color: muted))
                          : Text.rich(
                              asLastTime
                                  ? TextSpan(
                                      children: marked(
                                        texts.categoryAsLastTime(mark(c.name)),
                                        const TextStyle(),
                                        others: TextStyle(color: muted),
                                      ),
                                    )
                                  : TextSpan(text: c.name),
                              style: t.bodyLarge,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (c != null)
          IconButton(tooltip: texts.categoryClear, icon: const Icon(Icons.close_rounded), onPressed: onClear),
      ],
    );
  }
}

/// Null when it is closed without a choice.
Future<CashCategory?> pickCategory(BuildContext context, {required String account, String? chosen}) {
  final sheet = _CategorySheet(account: account, chosen: chosen);
  return context.isPhone
      ? showModalBottomSheet<CashCategory>(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          useSafeArea: true,
          builder: (_) => sheet,
        )
      : showDialog<CashCategory>(
          context: context,
          builder: (_) => Dialog(
            clipBehavior: Clip.antiAlias,
            child: SizedBox(width: 440, child: Padding(padding: const EdgeInsets.only(top: 20), child: sheet)),
          ),
        );
}

class _CategorySheet extends StatelessWidget {
  final String account;
  final String? chosen;

  const _CategorySheet({required this.account, required this.chosen});

  @override
  Widget build(BuildContext context) {
    final list = context.watch<LedgerController>().categories;
    final t = Theme.of(context).textTheme;
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Text(texts.category, style: t.titleMedium)),
          const SizedBox(height: 8),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: list.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(texts.categoryNone, style: t.bodyMedium),
                    )
                  : LayoutBuilder(
                      builder: (_, box) => Wrap(
                        children: [
                          for (final c in list)
                            SizedBox(
                              width: box.maxWidth / (box.maxWidth ~/ 92).clamp(3, 5),
                              child: _Tile(c, on: c.id == chosen, onTap: () => Navigator.pop(context, c)),
                            ),
                        ],
                      ),
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: () async {
                    final made = await _editCategory(context, account);
                    if (made != null && context.mounted) Navigator.pop(context, made);
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: Text(texts.categoryNew),
                ),
                if (list.isNotEmpty)
                  TextButton.icon(
                    onPressed: () => showDialog<void>(context: context, builder: (_) => _CategoryList(account)),
                    icon: const Icon(Icons.edit_outlined),
                    label: Text(texts.categoriesEdit),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  final CashCategory category;
  final bool on;
  final VoidCallback onTap;

  const _Tile(this.category, {required this.on, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: on,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radius),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        child: Column(
          children: [
            _Picture(category.icon, on: on),
            const SizedBox(height: 6),
            Text(
              category.name,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    ),
  );
}

class _Picture extends StatelessWidget {
  final String icon;
  final bool on;

  const _Picture(this.icon, {required this.on});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: 23,
      backgroundColor: on ? scheme.primary : scheme.primary.withValues(alpha: 0.1),
      child: Icon(categoryIcon(icon), size: 22, color: on ? scheme.onPrimary : scheme.primary),
    );
  }
}

class _CategoryList extends StatelessWidget {
  final String account;

  const _CategoryList(this.account);

  @override
  Widget build(BuildContext context) {
    final ledger = context.watch<LedgerController>();
    return AlertDialog(
      title: Text(texts.categories),
      contentPadding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
      content: SizedBox(
        width: 400,
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final c in ledger.categories)
              ListTile(
                leading: Icon(categoryIcon(c.icon), color: Theme.of(context).colorScheme.primary),
                title: Text(c.name),
                onTap: () => _editCategory(context, account, c),
                trailing: IconButton(
                  tooltip: texts.remove,
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () async {
                    final ok = await confirm(
                      context,
                      title: texts.categoryRemoveTitle(c.name),
                      message: texts.categoryRemoveText,
                      confirmLabel: texts.remove,
                    );
                    if (ok) await ledger.removeCategory(c);
                  },
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton.icon(
          onPressed: () => _editCategory(context, account),
          icon: const Icon(Icons.add_rounded),
          label: Text(texts.add),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
          onPressed: () => Navigator.pop(context),
          child: Text(texts.done),
        ),
      ],
    );
  }
}

/// A new one without [category], which is returned once it is saved.
Future<CashCategory?> _editCategory(BuildContext context, String account, [CashCategory? category]) =>
    showDialog<CashCategory>(context: context, builder: (_) => _CategoryDialog(account, category));

class _CategoryDialog extends StatefulWidget {
  final String account;
  final CashCategory? category;

  const _CategoryDialog(this.account, this.category);

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  late final _name = TextEditingController(text: widget.category?.name ?? '');
  late String _icon = widget.category?.icon ?? 'tag';
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final ledger = context.read<LedgerController>();
    final name = _name.text.trim();
    final old = widget.category;
    final same = ledger.categories.where((c) => c.id != old?.id && c.key == CashCategory.keyOf(name)).firstOrNull;
    setState(() => _error = name.isEmpty ? texts.nameMissing : (same == null ? null : texts.categoryTwice(same.name)));
    if (_error != null) return;
    _saving = true;
    CashCategory? made;
    try {
      if (old == null) {
        made = await ledger.addCategory(widget.account, name: name, icon: _icon);
      } else if (name != old.name || _icon != old.icon) {
        await ledger.changeCategory(old, name: name, icon: _icon);
      }
    } on ViewOnly {
      // Said by the app.
    }
    if (mounted) closeDialog(context, made);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.category == null ? texts.categoryNew : texts.categoryEdit),
    scrollable: true,
    content: SizedBox(
      width: 360,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            inputFormatters: [LengthLimitingTextInputFormatter(40)],
            decoration: InputDecoration(labelText: texts.name, errorText: _error),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final word in categoryIcons.keys)
                Semantics(
                  button: true,
                  selected: word == _icon,
                  label: texts.categoryPicture(word),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => setState(() => _icon = word),
                    child: _Picture(word, on: word == _icon),
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: Text(texts.cancel)),
      FilledButton(
        style: FilledButton.styleFrom(minimumSize: const Size(88, 44)),
        onPressed: _save,
        child: Text(texts.save),
      ),
    ],
  );
}
