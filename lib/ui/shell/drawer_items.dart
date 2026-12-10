/// The side menu's entries. Each one has a stable [DrawerItem.id] (the key
/// for the user's choice of shown / "More" and order, see
/// `core/drawer_menu.dart`), and is only listed — in the menu and in its
/// edit mode — where [DrawerItem.isAvailable] says the account, school and
/// platform offer it. New entries are added to [drawerItems]; their place
/// there is where they show up for users who reordered the menu before.
library;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/class_lead.dart';
import '../../core/class_register.dart';
import '../../core/models.dart';
import '../../core/providers.dart';
import '../../core/substitution_planning.dart';
import '../../sync/sync_client.dart' show kSyncDisabled;
import '../../sync/sync_controller.dart' show kLatestReleaseUrl;
import '../infocenter/info_providers.dart';
import '../infocenter/info_screen.dart';

/// Whether this is the web version (overridable in tests).
final isWebProvider = Provider<bool>((ref) => kIsWeb);

/// What an entry's tap needs: the drawer's context and ref, and whether
/// the drawer belongs to the home timetable.
class DrawerTapContext {
  const DrawerTapContext(this.context, this.ref, {required this.onHome});

  final BuildContext context;
  final WidgetRef ref;
  final bool onHome;

  /// Closes the drawer and pushes [route].
  void go(String route) {
    final router = GoRouter.of(context);
    Navigator.of(context).pop();
    router.push(route);
  }

  /// Closes the drawer.
  void close() => Navigator.of(context).pop();
}

/// One side-menu entry.
class DrawerItem {
  const DrawerItem({
    required this.id,
    required this.icon,
    required this.title,
    this.subtitle,
    this.route,
    this.onTap,
    this.isAvailable,
    this.visibleByDefault = true,
    this.subtitleOf,
    this.selectedOf,
    this.trailing,
  }) : assert(route != null || onTap != null);

  /// Stable id: stored in the user's menu choice, `drawer-<id>` is the key
  /// of its tile.
  final String id;
  final IconData icon;
  final String title;
  final String? subtitle;

  /// Pushed on tap (after closing the drawer) unless [onTap] is given.
  final String? route;
  final void Function(DrawerTapContext c)? onTap;

  /// Whether the active account ([account], null while loading or without
  /// one), its school and this platform offer the entry. May watch
  /// providers. Null: always.
  final bool Function(WidgetRef ref, Account? account)? isAvailable;

  /// Shown directly (true) or under "More" until the user chooses.
  final bool visibleByDefault;

  /// A subtitle that depends on state (replaces [subtitle] when non-null).
  final String? Function(WidgetRef ref)? subtitleOf;

  /// Whether the entry is highlighted as the current place.
  final bool Function(DrawerTapContext c)? selectedOf;

  /// E.g. an "opens outside the app" icon.
  final IconData? trailing;

  bool available(WidgetRef ref, Account? account) =>
      isAvailable?.call(ref, account) ?? true;

  void tap(DrawerTapContext c) => onTap != null ? onTap!(c) : c.go(route!);
}

/// Whether the info screen [tab] is offered to [a] (see [visibleInfoTabs];
/// office hours additionally need [officeHoursOfferedProvider]). Without an
/// account (yet) only the messages.
bool infoTabOffered(WidgetRef ref, Account? a, InfoTab tab) {
  if (a == null) return tab == InfoTab.messages;
  if (!visibleInfoTabs(a).contains(tab)) return false;
  if (tab == InfoTab.officeHours) {
    return ref.watch(officeHoursOfferedProvider(a));
  }
  return true;
}

DrawerItem _info(InfoTab tab) => DrawerItem(
  id: 'info-${tab.slug}',
  icon: tab.icon,
  title: tab.label,
  route: tab.route,
  isAvailable: (ref, a) => infoTabOffered(ref, a, tab),
);

/// Whether [a] is a teacher with class register access (teacher entries).
bool _teacher(Account? a) => a != null && hasClassRegister(a);

/// What the school offers the teacher for substitution planning.
SubstitutionAvailability _substitutionOffer(WidgetRef ref) =>
    ref.watch(substitutionAvailabilityProvider).value ??
    SubstitutionAvailability.none;

/// All entries in their default order.
final List<DrawerItem> drawerItems = [
  DrawerItem(
    id: 'timetable',
    icon: Icons.person_outline,
    title: 'My timetable',
    // Parent accounts: whose timetable "My timetable" is.
    subtitleOf: (ref) => ref
        .watch(activeAccountProvider.select((a) => a.value?.activeChild))
        ?.displayName,
    selectedOf: (c) => c.onHome,
    onTap: (c) {
      c.close();
      if (!c.onHome) c.context.go('/');
    },
  ),
  // Teachers (class register access) only.
  DrawerItem(
    id: 'classreg',
    icon: Icons.menu_book_outlined,
    title: 'Class register',
    subtitle: "Today's and past lessons",
    route: '/classreg',
    isAvailable: (_, a) => _teacher(a),
  ),
  DrawerItem(
    id: 'exams',
    icon: Icons.assignment_outlined,
    title: 'Exams',
    subtitle: 'Your exams, create new ones',
    route: '/exams',
    isAvailable: (_, a) => _teacher(a),
  ),
  DrawerItem(
    id: 'class-lead',
    icon: Icons.groups_outlined,
    title: 'My class',
    subtitle: 'Class teacher overview',
    route: '/classlead',
    isAvailable: (_, a) => _teacher(a) && leadsClass(a!),
  ),
  DrawerItem(
    id: 'excuses',
    icon: Icons.fact_check_outlined,
    title: 'Excuses',
    subtitle: "Excuse your class's absences",
    route: '/excuses',
    isAvailable: (_, a) => _teacher(a),
  ),
  DrawerItem(
    id: 'substitution-requests',
    icon: Icons.swap_horiz,
    title: 'Substitution requests',
    subtitle: 'Accept or decline covering a lesson',
    route: '/substitution-requests',
    isAvailable: (ref, a) =>
        _teacher(a) && _substitutionOffer(ref).substitutionRequests,
  ),
  DrawerItem(
    id: 'teacher-absences',
    icon: Icons.event_busy_outlined,
    title: 'My absences',
    subtitle: 'Report yourself absent',
    route: '/teacher-absences',
    isAvailable: (ref, a) =>
        _teacher(a) && _substitutionOffer(ref).teacherAbsences,
  ),
  DrawerItem(
    id: 'book-room',
    icon: Icons.meeting_room_outlined,
    title: 'Book a room',
    subtitle: 'A free room without a lesson',
    route: '/rooms/book',
    isAvailable: (_, a) => _teacher(a),
  ),
  _info(InfoTab.messages),
  _info(InfoTab.homework),
  // Teachers have their own "Exams" entry (/exams) instead.
  DrawerItem(
    id: 'info-${InfoTab.exams.slug}',
    icon: InfoTab.exams.icon,
    title: InfoTab.exams.label,
    route: InfoTab.exams.route,
    isAvailable: (ref, a) =>
        !_teacher(a) && infoTabOffered(ref, a, InfoTab.exams),
  ),
  _info(InfoTab.absences),
  _info(InfoTab.officeHours),
  const DrawerItem(
    id: 'browse',
    icon: Icons.search,
    title: 'Browse timetables',
    subtitle: 'Classes, teachers, rooms',
    route: '/browse',
  ),
  DrawerItem(
    id: 'calendar',
    icon: Icons.event_repeat,
    title: 'Calendar sync',
    route: '/calendar',
    isAvailable: (ref, _) => !ref.watch(isWebProvider),
  ),
  // Also on the web: the web version syncs too (not in builds without
  // sync, e.g. the teacher web alpha).
  DrawerItem(
    id: 'sync',
    icon: Icons.cloud_sync_outlined,
    title: 'Sync',
    subtitle: 'Notes on all your devices',
    route: '/sync',
    isAvailable: (_, _) => !kSyncDisabled,
  ),
  const DrawerItem(
    id: 'accounts',
    icon: Icons.manage_accounts_outlined,
    title: 'Manage accounts',
    route: '/accounts',
  ),
  const DrawerItem(
    id: 'settings',
    icon: Icons.settings_outlined,
    title: 'Settings',
    route: '/settings',
  ),
  const DrawerItem(
    id: 'accessibility',
    icon: Icons.accessibility_new,
    title: 'Accessibility',
    route: '/accessibility',
    visibleByDefault: false,
  ),
  const DrawerItem(
    id: 'whats-new',
    icon: Icons.new_releases_outlined,
    title: "What's new",
    subtitle: 'Release notes',
    route: '/whats-new',
    visibleByDefault: false,
  ),
  // Web version only: point to the Android/iOS apps.
  DrawerItem(
    id: 'get-app',
    icon: Icons.install_mobile_outlined,
    title: 'Get the app',
    subtitle: 'Android and iOS',
    trailing: Icons.open_in_new,
    isAvailable: (ref, _) => ref.watch(isWebProvider),
    onTap: (c) {
      c.close();
      c.ref.read(urlOpenerProvider)(Uri.parse(kLatestReleaseUrl));
    },
  ),
];
