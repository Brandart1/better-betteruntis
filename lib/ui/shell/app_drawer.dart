import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_update.dart';
import '../../core/build_channel.dart';
import '../../core/drawer_menu.dart';
import '../../core/providers.dart';
import '../../l10n/l10n.dart';
import '../accounts/account_switcher.dart';
import '../accounts/child_switcher.dart';
import 'drawer_items.dart';

export 'drawer_items.dart' show isWebProvider;

/// The side menu: account switcher, the entries of [drawerItems] the
/// account offers — the ones the user chose directly, the others under
/// "More" — and, behind the pencil next to "More", an edit mode to choose
/// and reorder them.
class AppDrawer extends ConsumerStatefulWidget {
  const AppDrawer({super.key, this.onHome = true});

  /// False on browsed (class/teacher/room) timetables: "My timetable" then
  /// goes back to the home timetable instead of just closing the drawer.
  final bool onHome;

  @override
  ConsumerState<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends ConsumerState<AppDrawer> {
  bool _editing = false;
  bool _moreOpen = false;

  /// Available entries in the user's order.
  List<DrawerItem> _arranged(DrawerMenuPrefs prefs) {
    final account = ref.watch(activeAccountProvider).value;
    final byId = {for (final i in drawerItems) i.id: i};
    return [
      for (final id in prefs.arrange([for (final i in drawerItems) i.id]))
        if (byId[id]!.available(ref, account)) byId[id]!,
    ];
  }

  bool _shown(DrawerMenuPrefs prefs, DrawerItem i) =>
      prefs.isVisible(i.id, byDefault: i.visibleByDefault);

  /// Moves the available entry at [from] to [to] (ReorderableListView
  /// `onReorderItem` indices) and stores the order of all entries.
  void _reorder(
    DrawerMenuPrefs prefs,
    List<DrawerItem> items,
    int from,
    int to,
  ) {
    final ids = [for (final i in items) i.id];
    final moved = ids.removeAt(from);
    ids.insert(to, moved);
    final available = ids.toSet();
    final full = prefs.arrange([for (final i in drawerItems) i.id]);
    var next = 0;
    ref.read(drawerMenuProvider.notifier).setOrder([
      for (final id in full) available.contains(id) ? ids[next++] : id,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(drawerMenuProvider);
    final items = _arranged(prefs);

    const header = Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: AccountSwitcher(),
    );

    return Drawer(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            header,
            Expanded(
              child: Material(
                type: MaterialType.transparency,
                child: _editing
                    ? _editList(context, prefs, items)
                    : _menu(context, prefs, items),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menu(
    BuildContext context,
    DrawerMenuPrefs prefs,
    List<DrawerItem> items,
  ) {
    final c = DrawerTapContext(context, ref, onHome: widget.onHome);
    final shown = [
      for (final i in items)
        if (_shown(prefs, i)) i,
    ];
    final more = [
      for (final i in items)
        if (!_shown(prefs, i)) i,
    ];
    final scheme = Theme.of(context).colorScheme;
    final l = context.l10n;

    Widget tile(DrawerItem item) {
      final subtitle = item.subtitleOf?.call(ref) ?? item.subtitle?.call(l);
      return ListTile(
        key: ValueKey('drawer-${item.id}'),
        leading: Icon(item.icon),
        title: Text(item.title(l)),
        subtitle: subtitle == null ? null : Text(subtitle),
        selected: item.selectedOf?.call(c) ?? false,
        trailing: item.trailing == null ? null : Icon(item.trailing, size: 18),
        onTap: () => item.tap(c),
      );
    }

    return ListView(
      children: [
        ChildSwitcher(onSelected: () => Navigator.of(context).pop()),
        const Divider(indent: 28, endIndent: 28),
        for (final i in shown) tile(i),
        if (more.isEmpty)
          ListTile(
            key: const ValueKey('drawer-edit'),
            leading: const Icon(Icons.edit_outlined),
            title: Text(l.shellEditMenu),
            onTap: () => setState(() => _editing = true),
          )
        else ...[
          // "More" and, as a button of its own beside it, the pencil.
          Row(
            children: [
              Expanded(
                child: Semantics(
                  expanded: _moreOpen,
                  child: ListTile(
                    key: const ValueKey('drawer-more'),
                    leading: const Icon(Icons.more_horiz),
                    title: Text(l.shellMore),
                    trailing: AnimatedRotation(
                      turns: _moreOpen ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: const Icon(Icons.expand_more),
                    ),
                    onTap: () => setState(() => _moreOpen = !_moreOpen),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                key: const ValueKey('drawer-edit'),
                tooltip: l.shellEditMenu,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => setState(() => _editing = true),
              ),
              const SizedBox(width: 8),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: !_moreOpen
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Material(
                      key: const ValueKey('drawer-more-items'),
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(16),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [for (final i in more) tile(i)],
                      ),
                    ),
                  ),
          ),
        ],
        if (debugToolsEnabled) ...[
          const Divider(indent: 28, endIndent: 28),
          ListTile(
            leading: const Icon(Icons.bug_report_outlined),
            title: Text(l.shellDebugRawApi),
            onTap: () => c.go('/debug'),
          ),
        ],
        const _VersionFooter(),
      ],
    );
  }

  Widget _editList(
    BuildContext context,
    DrawerMenuPrefs prefs,
    List<DrawerItem> items,
  ) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final menu = ref.read(drawerMenuProvider.notifier);
    return ReorderableListView.builder(
      key: const ValueKey('drawer-edit-list'),
      buildDefaultDragHandles: false,
      header: Padding(
        padding: const EdgeInsets.fromLTRB(28, 4, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.shellEditMenuHint,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              children: [
                TextButton(
                  key: const ValueKey('drawer-edit-reset'),
                  onPressed: menu.reset,
                  child: Text(l.commonReset),
                ),
                FilledButton.tonalIcon(
                  key: const ValueKey('drawer-edit-done'),
                  onPressed: () => setState(() => _editing = false),
                  icon: const Icon(Icons.check),
                  label: Text(l.commonDone),
                ),
              ],
            ),
          ],
        ),
      ),
      itemCount: items.length,
      onReorderItem: (from, to) => _reorder(prefs, items, from, to),
      itemBuilder: (context, index) {
        final item = items[index];
        final shown = _shown(prefs, item);
        void toggle() => menu.setVisible(item.id, !shown);
        return Row(
          key: ValueKey('drawer-edit-${item.id}'),
          children: [
            Expanded(
              child: MergeSemantics(
                child: ListTile(
                  contentPadding: const EdgeInsets.only(left: 16, right: 4),
                  leading: Icon(item.icon),
                  title: Text(item.title(l)),
                  subtitle: shown ? null : Text(l.shellUnderMore),
                  trailing: Switch(
                    key: ValueKey('drawer-toggle-${item.id}'),
                    value: shown,
                    onChanged: (_) => toggle(),
                  ),
                  onTap: toggle,
                ),
              ),
            ),
            ReorderableDragStartListener(
              index: index,
              child: Semantics(
                label: l.shellDragToMove(item.title(l)),
                child: const SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(Icons.drag_handle),
                ),
              ),
            ),
            const SizedBox(width: 4),
          ],
        );
      },
    );
  }
}

/// "Version 0.4.4 (19) · beta" at the bottom of the drawer.
class _VersionFooter extends ConsumerWidget {
  const _VersionFooter();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final v = ref.watch(appVersionProvider).value;
    if (v == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 16, 28, 16),
      child: Text(
        context.l10n.shellVersionFooter('$v', channelLabel()),
        key: const ValueKey('app-version'),
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
