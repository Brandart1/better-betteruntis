/// Which side-menu entries are shown directly and in which order (app-wide;
/// the optional sync carries it along, lib/sync/synced_settings.dart). The entries themselves live in `lib/ui/shell/drawer_items.dart`;
/// this only knows their stable ids.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'settings.dart';

/// The user's choices: an order of ids and, for the ids the user toggled,
/// whether they are shown directly (true) or under "More" (false). Ids not
/// mentioned use the entry's default and its place in the registry, so
/// entries added later show up sensibly.
class DrawerMenuPrefs {
  const DrawerMenuPrefs({this.order = const [], this.visible = const {}});

  final List<String> order;
  final Map<String, bool> visible;

  factory DrawerMenuPrefs.fromJson(Object? json) {
    if (json is! Map) return const DrawerMenuPrefs();
    final order = json['order'];
    final visible = json['visible'];
    return DrawerMenuPrefs(
      order: [
        if (order is List)
          for (final o in order)
            if (o is String) o,
      ],
      visible: {
        if (visible is Map)
          for (final e in visible.entries)
            if (e.key is String && e.value is bool)
              e.key as String: e.value as bool,
      },
    );
  }

  Map<String, Object?> toJson() => {'order': order, 'visible': visible};

  /// Whether [id] is shown directly ([byDefault] unless the user chose).
  bool isVisible(String id, {required bool byDefault}) =>
      visible[id] ?? byDefault;

  /// [ids] (registry order) in the user's order. Ids the stored order
  /// doesn't know go right after their registry predecessor (or first).
  List<String> arrange(List<String> ids) {
    final known = ids.toSet();
    final result = [
      for (final id in order)
        if (known.contains(id)) id,
    ];
    final placed = result.toSet();
    for (var i = 0; i < ids.length; i++) {
      final id = ids[i];
      if (placed.contains(id)) continue;
      final at = i == 0 ? -1 : result.indexOf(ids[i - 1]);
      result.insert(at + 1, id);
      placed.add(id);
    }
    return result;
  }

  DrawerMenuPrefs copyWith({List<String>? order, Map<String, bool>? visible}) =>
      DrawerMenuPrefs(
        order: order ?? this.order,
        visible: visible ?? this.visible,
      );
}

final drawerMenuProvider =
    NotifierProvider<DrawerMenuNotifier, DrawerMenuPrefs>(
      DrawerMenuNotifier.new,
    );

class DrawerMenuNotifier extends Notifier<DrawerMenuPrefs> {
  static const storeKey = 'drawerMenu';
  bool _changed = false;
  Future<void> _loading = Future.value();

  @override
  DrawerMenuPrefs build() {
    final store = ref.watch(settingsStoreProvider);
    final cached = store.peek(storeKey);
    if (cached != null) {
      _loading = Future.value();
      return DrawerMenuPrefs.fromJson(cached);
    }
    _loading = _load(store);
    return const DrawerMenuPrefs();
  }

  /// Completes once the stored choice is loaded (or found missing).
  Future<void> get ready => _loading;

  Future<void> _load(SettingsStore store) async {
    try {
      final raw = await store.read(storeKey);
      if (!ref.mounted || _changed || raw == null) return;
      state = DrawerMenuPrefs.fromJson(raw);
    } catch (_) {
      // Unreadable: keep defaults.
    }
  }

  void _set(DrawerMenuPrefs value) {
    _changed = true;
    state = value;
    unawaited(
      ref
          .read(settingsStoreProvider)
          .write(storeKey, value.toJson())
          .catchError((_) {}),
    );
  }

  /// Shows [id] directly ([visible]) or under "More".
  void setVisible(String id, bool visible) =>
      _set(state.copyWith(visible: {...state.visible, id: visible}));

  /// Stores [ids] as the new order (all entries, shown and hidden).
  void setOrder(List<String> ids) => _set(state.copyWith(order: [...ids]));

  /// Back to the defaults.
  void reset() => _set(const DrawerMenuPrefs());

  /// Takes [prefs] as they are (from sync).
  void replace(DrawerMenuPrefs prefs) => _set(prefs);
}
