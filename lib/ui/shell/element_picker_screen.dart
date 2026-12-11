import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/favourites.dart';
import '../../core/interfaces.dart';
import '../../core/models.dart';
import '../../core/providers.dart';
import '../../l10n/l10n.dart';
import '../common/search_field.dart';
import '../timetable/open_element.dart';
import '../timetable/timetable_providers.dart';
import '../common/large_text.dart';
import 'teacher_timetable_notice.dart';

/// Search + tabs over master data; tapping opens that element's timetable.
class ElementPickerScreen extends ConsumerStatefulWidget {
  const ElementPickerScreen({super.key});

  @override
  ConsumerState<ElementPickerScreen> createState() =>
      _ElementPickerScreenState();
}

class _ElementPickerScreenState extends ConsumerState<ElementPickerScreen> {
  static const _types = [
    (ElementType.klasse, Icons.groups_outlined),
    (ElementType.teacher, Icons.school_outlined),
    (ElementType.room, Icons.meeting_room_outlined),
  ];
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // (type, tab label, icon, heading of the full list)
    final tabs = [
      for (final (type, icon) in _types)
        switch (type) {
          ElementType.teacher => (
            type,
            l.shellBrowseTeachers,
            icon,
            l.shellBrowseAllTeachers,
          ),
          ElementType.room => (
            type,
            l.shellBrowseRooms,
            icon,
            l.shellBrowseAllRooms,
          ),
          _ => (type, l.shellBrowseClasses, icon, l.shellBrowseAllClasses),
        },
    ];
    final names = ref.watch(nameResolverProvider).value;
    final account = ref.watch(activeAccountProvider).value;
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: Padding(
            padding: const EdgeInsets.only(right: 16),
            child: AppSearchField(
              fieldKey: const ValueKey('browse-search'),
              hintText: l.shellBrowseSearchHint,
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          // Large text: text-only tabs that scroll, instead of clipped
          // labels and an overflowing icon + text column.
          bottom: isLargeText(context)
              ? TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  tabs: [for (final t in tabs) Tab(text: t.$2)],
                )
              : TabBar(
                  tabs: [
                    for (final t in tabs) Tab(icon: Icon(t.$3), text: t.$2),
                  ],
                ),
        ),
        body: names == null
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  for (final t in tabs)
                    _gated(
                      t.$1,
                      _ElementList(
                        type: t.$1,
                        account: account,
                        allLabel: t.$4,
                        header: _header(t.$1, _browsable(names, t.$1), account),
                        elements: _browsable(names, t.$1)
                            .where(
                              (e) =>
                                  _query.isEmpty ||
                                  e.name.toLowerCase().contains(_query) ||
                                  e.longName.toLowerCase().contains(_query),
                            )
                            .toList(),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  /// The Teachers tab asks once per device not to use teacher timetables
  /// to contact teachers in their free periods (teacher_timetable_notice);
  /// cancelling goes back to the first tab.
  Widget _gated(ElementType type, Widget list) {
    if (type != ElementType.teacher) return list;
    return Builder(
      builder: (context) => TeacherTimetableNoticeGate(
        onCancel: () => DefaultTabController.of(context).animateTo(0),
        child: list,
      ),
    );
  }

  /// Teacher/room timetables are rebuilt from class timetables when the
  /// account may not view them directly.
  static bool _builtFromClasses(ElementType type, Account? account) {
    if (type != ElementType.teacher && type != ElementType.room) return false;
    final rights = account?.rights ?? const <String>{};
    return !rights.any((r) => r.startsWith('TT_VIEW:R:${type.code}:'));
  }

  List<Widget> _header(
    ElementType type,
    List<MasterElement> all,
    Account? account,
  ) {
    final onlyDiscovered = all.every((e) => e.id < 0);
    return [
      if (type == ElementType.teacher && onlyDiscovered && account != null)
        _DiscoverCard(
          scanning: _scanning,
          progress: _progress,
          error: _scanError,
          found: all.length,
          onScan: () => _discover(account),
        ),
      if (_builtFromClasses(type, account))
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(
            children: [
              const Icon(Icons.info_outline, size: 16),
              const SizedBox(width: 8),
              Expanded(child: Text(context.l10n.shellBrowseBuiltFromClasses)),
            ],
          ),
        ),
    ];
  }

  bool _scanning = false;
  (int, int)? _progress;

  /// The failed scan's error (shown translated by [_DiscoverCard]).
  UntisException? _scanError;

  Future<void> _discover(Account account) async {
    if (_scanning) return;
    setState(() {
      _scanning = true;
      _progress = null;
      _scanError = null;
    });
    try {
      await ref
          .read(timetableRepositoryProvider)
          .discoverTeachers(
            account,
            DateTime.now(),
            onProgress: (done, total) {
              if (mounted) setState(() => _progress = (done, total));
            },
          );
    } on UntisException catch (e) {
      if (mounted) setState(() => _scanError = e);
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }
}

class _DiscoverCard extends StatelessWidget {
  const _DiscoverCard({
    required this.scanning,
    required this.progress,
    required this.error,
    required this.found,
    required this.onScan,
  });

  final bool scanning;
  final (int, int)? progress;
  final UntisException? error;
  final int found;
  final VoidCallback onScan;

  @override
  Widget build(BuildContext context) {
    final p = progress;
    final l = context.l10n;
    final e = error;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.shellBrowseDiscoverHint),
            const SizedBox(height: 12),
            if (scanning) ...[
              LinearProgressIndicator(
                value: p == null || p.$2 == 0 ? null : p.$1 / p.$2,
              ),
              const SizedBox(height: 8),
              Text(
                p == null
                    ? l.shellBrowseScanning
                    : l.shellBrowseScanningProgress(p.$1, p.$2),
              ),
            ] else ...[
              if (e != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    e.isNetwork || e.isTimeout
                        ? l.shellBrowseNoConnection
                        : l.shellBrowseScanFailed(e.message),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              FilledButton.icon(
                onPressed: onScan,
                icon: const Icon(Icons.manage_search),
                label: Text(
                  found == 0 ? l.shellBrowseScan : l.shellBrowseScanAgain,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One tab's list. Classes and teachers have a star to make them
/// favourites, which are shown again at the top under "Favourites" (they
/// keep their place in the full list, under [allLabel]).
class _ElementList extends ConsumerWidget {
  const _ElementList({
    required this.type,
    required this.account,
    required this.allLabel,
    required this.elements,
    this.header = const [],
  });
  final ElementType type;
  final Account? account;
  final String allLabel;
  final List<MasterElement> elements;
  final List<Widget> header;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    if (elements.isEmpty && header.isEmpty) {
      return Center(child: Text(l.shellBrowseListEmpty));
    }
    final a = account;
    final starrable = a != null && canBeFavourite(type);
    final mine = starrable
        ? ref.watch(favouritesProvider.select((f) => f[a.id])) ??
              const <String>{}
        : const <String>{};
    bool fav(MasterElement e) => mine.contains(favouriteKey(e.type, e.id));
    // Favourites are a copy at the top; they keep their place in the list.
    final favourites = elements.where(fav).toList();
    final rest = elements;
    final rows = <Widget>[
      ...header,
      if (favourites.isNotEmpty) ...[
        _SectionHeader(
          l.shellBrowseFavourites,
          key: ValueKey('browse-favourites-$type'),
        ),
        for (final e in favourites)
          _tile(context, ref, e, true, starrable, copy: true),
        if (rest.isNotEmpty) _SectionHeader(allLabel),
      ],
      if (elements.isEmpty)
        Padding(
          padding: const EdgeInsets.all(24),
          child: Center(child: Text(l.shellBrowseNothingYet)),
        ),
      for (final e in rest) _tile(context, ref, e, fav(e), starrable),
    ];
    return ListView.builder(
      itemCount: rows.length,
      itemBuilder: (context, i) => rows[i],
    );
  }

  Widget _tile(
    BuildContext context,
    WidgetRef ref,
    MasterElement e,
    bool favourite,
    bool starrable, {
    bool copy = false,
  }) => ListTile(
    key: ValueKey('browse-${copy ? 'fav-' : ''}${e.type.name}-${e.id}'),
    title: Text(e.longName),
    subtitle: e.longName == e.name ? null : Text(e.name),
    // Starts on the date the timetable showed when Browse was opened.
    onTap: () {
      final shown = ref.read(browseDateProvider);
      openElementAt(
        context,
        TimetableTarget(e.type, e.id),
        date: shown?.date,
        day: shown?.day ?? false,
      );
    },
    trailing: starrable
        ? IconButton(
            key: ValueKey(
              'browse-star-${copy ? 'fav-' : ''}${e.type.name}-${e.id}',
            ),
            tooltip: favourite
                ? context.l10n.shellBrowseRemoveFavourite
                : context.l10n.shellBrowseAddFavourite,
            isSelected: favourite,
            icon: const Icon(Icons.star_border),
            selectedIcon: const Icon(Icons.star),
            onPressed: () => ref
                .read(favouritesProvider.notifier)
                .toggle(account!.id, e.type, e.id),
          )
        : null,
  );
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(
          text,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

/// Elements offered in the picker. Schools often flag teachers and rooms as
/// not displayable for students (`displayAllowed: false`); their timetables are
/// rebuilt from class timetables, so list every active one anyway.
List<MasterElement> _browsable(NameResolver names, ElementType type) =>
    type == ElementType.teacher || type == ElementType.room
    ? names.elementsOf(type, onlyActive: false).where((e) => e.active).toList()
    : names.elementsOf(type);
