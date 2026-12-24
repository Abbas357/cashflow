import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/responsive.dart';
import '../../data/models/models.dart';
import '../../services/ads/ads.dart';
import '../../state/ledger_controller.dart';
import '../../state/open_thing.dart';
import '../../state/todo_controller.dart';
import '../dues/dues_bar.dart';
import '../guide/spot.dart';
import '../home/widgets/account_actions.dart';
import '../home/widgets/account_switcher.dart';
import '../navigation/app_menu.dart';
import '../sharing/invite_widgets.dart';
import '../widgets/common.dart';
import '../widgets/lazy_rows.dart';
import 'afford.dart';
import 'finish_form.dart';
import 'todo_form.dart';
import 'todo_pane.dart';
import 'todo_widgets.dart';

// Its reports come in the same download as the type (lib/ui/parts.dart).
export 'todo_guide.dart' show todoGuide;
export 'todo_reports.dart' show todoReport;

class TodoHome extends StatelessWidget {
  const TodoHome({super.key});

  @override
  Widget build(BuildContext context) {
    final id = context.select<LedgerController, String?>((l) => l.current?.id);
    return ChangeNotifierProvider(
      key: ValueKey(id),
      create: (_) => TodoController(context.read<LedgerController>())..load(),
      child: const _TodoView(),
    );
  }
}

class _TodoView extends StatefulWidget {
  const _TodoView();

  @override
  State<_TodoView> createState() => _TodoViewState();
}

class _TodoViewState extends State<_TodoView> {
  static const _beside = 900.0;

  /// What is beside the list on a wide screen.
  String? _chosen;
  bool _wide = false;
  TodoKind? _kind;
  String? _person;
  bool _done = false;
  final _search = TextEditingController();

  /// The day chosen for "Can I afford it"; the end of this month until there is one, and again once it is past.
  DateTime? _until;
  late final AppLifecycleListener _life;

  TodoController get _c => context.read<TodoController>();

  @override
  void initState() {
    super.initState();
    openThing.addListener(_asked);
    _life = AppLifecycleListener(onResume: () => _c.refreshDay());
  }

  @override
  void dispose() {
    openThing.removeListener(_asked);
    _life.dispose();
    _search.dispose();
    super.dispose();
  }

  void _asked() {
    if (mounted) setState(() {});
  }

  void _clearFilters() {
    _kind = null;
    _person = null;
    _search.clear();
  }

  /// A tapped reminder: shows its thing once the account is read and nothing else is open over it.
  void _openAsked() {
    final c = _c;
    if (!mounted || c.loading || openThing.value?.$1 != c.accountId) return;
    Navigator.of(context).popUntil((r) => r.settings.name != todoPageRoute);
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final id = openThing.value!.$2;
    openThing.value = null;
    final s = c.book.state(id);
    if (s == null) {
      toast(context, 'That is no longer here.');
      return;
    }
    setState(() {
      _clearFilters();
      _done = !s.isOpen;
    });
    _open(id);
  }

  bool _writable() {
    if (_c.canEdit) return true;
    toast(context, 'You can only view this account.');
    return false;
  }

  void _open(String id) => _wide ? setState(() => _chosen = id) : openTodoPage(context, id);

  List<TodoState> get _shown => _c.book.shown(kind: _kind, personId: _person, search: _search.text, closed: _done);

  Future<void> _add() async {
    if (!_writable()) return;
    final id = await openTodoForm(context, kind: _kind ?? TodoKind.buy);
    if (id == null || !mounted) return;
    setState(() {
      _done = false;
      if (!_shown.any((s) => s.id == id)) _clearFilters();
      if (_wide) _chosen = id;
    });
  }

  /// The chosen one; on a phone, or with none chosen, the first that is due.
  void _finish() {
    if (!_writable()) return;
    final shown = _done ? const <TodoState>[] : _shown;
    final chosen = _wide ? shown.where((s) => s.id == _chosen).firstOrNull : null;
    final s = chosen ?? shown.firstOrNull;
    if (s == null) {
      toast(context, 'Nothing to finish here.');
      return;
    }
    finishTodo(context, s);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TodoController>();
    final menuButton = MediaQuery.sizeOf(context).width < Breakpoints.desktop;
    final book = c.book;
    // Built again when a page over this one goes.
    ModalRoute.of(context);
    if (!c.loading && openThing.value?.$1 == c.accountId) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openAsked());
    }
    // Someone filtered by may have gone since.
    if (_person != null && !book.named.any((p) => p.id == _person)) _person = null;

    final appBar = AppBar(
      automaticallyImplyLeading: false,
      leading: menuButton ? const MenuButton() : null,
      titleSpacing: menuButton ? 0 : 20,
      title: const AccountTitle(),
      actions: const [AccountActions()],
    );

    final body = c.loading
        ? const Center(child: CircularProgressIndicator())
        : Column(
            children: [
              const InvitationBanner(),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final wide = _wide = box.maxWidth >= _beside;
                    if (book.isEmpty) {
                      return const EmptyState(
                        icon: Icons.checklist_rounded,
                        title: 'What is there to do?',
                        message:
                            'Write what you plan to buy, must collect or have to pay. You are reminded on its day, '
                            'and one tap finishes it and can record the money in your cash book.',
                        help: true,
                      );
                    }
                    final shown = _shown;
                    final chosen = !wide
                        ? null
                        : shown.any((s) => s.id == _chosen)
                        ? _chosen
                        : shown.firstOrNull?.id;
                    final list = _List(
                      shown: shown,
                      selected: chosen,
                      kind: _kind,
                      person: _person,
                      done: _done,
                      search: _search,
                      until: _until?.isBefore(book.today) ?? true ? DateTime(book.today.year, book.today.month + 1, 0) : _until!,
                      onKind: (k) => setState(() => _kind = k),
                      onPerson: (p) => setState(() => _person = p),
                      onDone: (v) => setState(() => _done = v),
                      onSearch: () => setState(() {}),
                      onUntil: (d) => setState(() => _until = d),
                      onOpen: _open,
                    );
                    if (!wide) return list;
                    return Row(
                      children: [
                        SizedBox(width: box.maxWidth >= 1340 ? 480 : 420, child: list),
                        VerticalDivider(width: 1, color: Theme.of(context).dividerTheme.color),
                        Expanded(
                          child: Align(
                            alignment: Alignment.topLeft,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 720),
                              child: chosen != null
                                  ? TodoPane(key: ValueKey(chosen), id: chosen)
                                  : const EmptyState(
                                      icon: Icons.checklist_rounded,
                                      title: 'Nothing chosen',
                                      message: 'Choose one from the list to see its steps and parts here.',
                                    ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              DuesBar(
                canEdit: c.canEdit,
                collect: (
                  spot: 'finish',
                  label: 'Finish',
                  tip: 'Finish the chosen one (Ctrl+I)',
                  icon: finishIcon,
                  color: todoColors(context).finish,
                  onTap: _finish,
                ),
                add: (
                  spot: 'add',
                  label: 'Add',
                  tip: 'Add a thing to do (Ctrl+N)',
                  icon: Icons.add_rounded,
                  color: todoColors(context).add,
                  onTap: _add,
                ),
                labels: null,
                footer: const AdBanner(),
              ),
            ],
          );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyI, control: true): _finish,
        const SingleActivator(LogicalKeyboardKey.keyN, control: true): () => unawaited(_add()),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(appBar: appBar, drawer: menuButton ? const AppMenu() : null, body: body),
      ),
    );
  }
}

/// A heading with what its group comes to, or a thing and its place in the card under that heading.
typedef _Row = ({String head, List<TodoState> group, TodoState? state, int index});

class _List extends StatelessWidget {
  final List<TodoState> shown;
  final String? selected;
  final TodoKind? kind;
  final String? person;
  final bool done;
  final TextEditingController search;
  final DateTime until;
  final ValueChanged<TodoKind?> onKind;
  final ValueChanged<String?> onPerson;
  final ValueChanged<bool> onDone;
  final VoidCallback onSearch;
  final ValueChanged<DateTime> onUntil;
  final ValueChanged<String> onOpen;

  const _List({
    required this.shown,
    required this.selected,
    required this.kind,
    required this.person,
    required this.done,
    required this.search,
    required this.until,
    required this.onKind,
    required this.onPerson,
    required this.onDone,
    required this.onSearch,
    required this.onUntil,
    required this.onOpen,
  });

  List<_Row> get _rows {
    final groups = <String, List<TodoState>>{};
    for (final s in shown) {
      final head = s.isOpen ? s.group.label : Fmt.month(s.item.finishedOn ?? s.item.droppedOn!);
      (groups[head] ??= []).add(s);
    }
    return [
      for (final MapEntry(key: head, value: group) in groups.entries) ...[
        (head: head, group: group, state: null, index: 0),
        for (final (i, s) in group.indexed) (head: head, group: group, state: s, index: i),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<TodoController>();
    final book = c.book;
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final side = context.isPhone ? 12.0 : 16.0;
    final rows = _rows;
    final people = book.named;
    final typed = search.text.trim();

    return LazyList(
      padding: EdgeInsets.fromLTRB(side, 10, side, 16).clearOfSystemBars(context),
      head: [
        Spot('totals', child: _Totals(book: book, kind: kind, onKind: onKind)),
        const SizedBox(height: 10),
        Spot('afford', child: AffordRow(until: until, onUntil: onUntil)),
        const SizedBox(height: 10),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: TextField(
                controller: search,
                onChanged: (_) => onSearch(),
                decoration: InputDecoration(
                  hintText: 'Search',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: typed.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            search.clear();
                            onSearch();
                          },
                        ),
                  isDense: true,
                ),
              ),
            ),
            FilterChip(
              avatar: done ? null : const Icon(Icons.done_all_rounded, size: 16),
              label: const Text('Done'),
              selected: done,
              onSelected: onDone,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final k in TodoKind.values)
              FilterChip(label: Text(k.label), selected: kind == k, showCheckmark: false, onSelected: (on) => onKind(on ? k : null)),
            if (people.isNotEmpty) _PersonFilter(people: people, person: person, onPerson: onPerson),
          ],
        ),
        if (shown.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 28),
            child: Text(
              typed.isNotEmpty || kind != null || person != null
                  ? 'Nothing found here.'
                  : done
                  ? 'Nothing is finished yet.'
                  : 'Everything is done.',
              style: t.bodyMedium?.copyWith(color: cash.muted),
              textAlign: TextAlign.center,
            ),
          ),
      ],
      count: rows.length,
      row: (context, i) {
        final (:head, :group, :state, :index) = rows[i];
        if (state == null) return _Heading(head, group);
        final late = state.isOpen && (state.group == TodoGroup.late || state.group == TodoGroup.today);
        return CardRow(
          index: index,
          count: group.length,
          divider: Divider(height: 1, indent: 56, color: cash.hairline),
          child: TodoTile(
            state,
            selected: state.id == selected,
            onTap: () => onOpen(state.id),
            onFinish: c.canEdit ? () => finishTodo(context, state) : null,
            onLater: late && c.canEdit ? () => showLater(context, state) : null,
          ),
        );
      },
    );
  }
}

class _PersonFilter extends StatelessWidget {
  final List<Person> people;
  final String? person;
  final ValueChanged<String?> onPerson;

  const _PersonFilter({required this.people, required this.person, required this.onPerson});

  @override
  Widget build(BuildContext context) => MenuAnchor(
    menuChildren: [
      MenuItemButton(onPressed: () => onPerson(null), child: const Text('Everyone')),
      for (final p in people) MenuItemButton(onPressed: () => onPerson(p.id), child: Text(p.name)),
    ],
    builder: (context, menu, _) => FilterChip(
      avatar: const Icon(Icons.person_outline_rounded, size: 16),
      showCheckmark: false,
      label: Text(people.where((p) => p.id == person).firstOrNull?.name ?? 'Person'),
      selected: person != null,
      onSelected: (_) => menu.isOpen ? menu.close() : menu.open(),
    ),
  );
}

/// The name of a group, how many are in it and what they come to.
class _Heading extends StatelessWidget {
  final String text;
  final List<TodoState> group;

  const _Heading(this.text, this.group);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final sums = TodoBook.sumsOf(group);
    final late = group.first.isLate;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Text('$text  ${group.length}', style: t.titleSmall?.copyWith(color: late ? cash.outText : cash.muted)),
          ),
          if (sums.collect > 0) Text('+${Fmt.money(sums.collect)}', style: moneyStyle(t.labelLarge, color: cash.inText)),
          if (sums.collect > 0 && sums.buy + sums.pay > 0) const SizedBox(width: 10),
          if (sums.buy + sums.pay > 0) Text('-${Fmt.money(sums.buy + sums.pay)}', style: moneyStyle(t.labelLarge, color: cash.outText)),
        ],
      ),
    );
  }
}

/// To buy, to collect and to pay. A tap on one shows only those.
class _Totals extends StatelessWidget {
  final TodoBook book;
  final TodoKind? kind;
  final ValueChanged<TodoKind?> onKind;

  const _Totals({required this.book, required this.kind, required this.onKind});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cash = context.cash;
    final sums = book.totals;

    Widget total(TodoKind k, String label, double amount) => Expanded(
      child: Material(
        color: kind == k ? kindColor(context, k).withValues(alpha: 0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => onKind(kind == k ? null : k),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(kindIcon(k), size: 15, color: kindColor(context, k)),
                    const SizedBox(width: 5),
                    Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: t.labelMedium?.copyWith(color: cash.muted))),
                  ],
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    Fmt.money(amount),
                    style: moneyStyle(t.titleMedium, weight: FontWeight.w800, color: amount > 0 ? kindColor(context, k) : cash.muted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Row(
          children: [
            total(TodoKind.buy, 'To buy', sums.buy),
            total(TodoKind.collect, 'To collect', sums.collect),
            total(TodoKind.pay, 'To pay', sums.pay),
          ],
        ),
      ),
    );
  }
}
