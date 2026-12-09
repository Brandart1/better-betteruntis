import 'package:better_betteruntis/core/favourites.dart';
import 'package:better_betteruntis/core/models.dart';
import 'package:better_betteruntis/core/providers.dart';
import 'package:better_betteruntis/core/settings.dart';
import 'package:better_betteruntis/dev/fake_accounts.dart';
import 'package:better_betteruntis/dev/fake_timetable.dart';
import 'package:better_betteruntis/ui/shell/element_picker_screen.dart';
import 'package:better_betteruntis/ui/shell/teacher_timetable_notice.dart';
import 'package:better_betteruntis/ui/timetable/timetable_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class BrowseDateStub extends BrowseDate {
  BrowseDateStub(this.initial);
  final ({DateTime date, bool day}) initial;
  @override
  ({DateTime date, bool day})? build() => initial;
}

void main() {
  late MemorySettingsStore store;

  setUp(
    () => store = MemorySettingsStore({
      // The Teachers tab's one-time notice is already accepted.
      teacherTimetableNoticeKey: '2026-11-19T00:00:00Z',
    }),
  );

  Finder key(String k) => find.byKey(ValueKey(k));

  Future<void> pump(
    WidgetTester tester, {
    ({DateTime date, bool day})? shown,
  }) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const ElementPickerScreen()),
        GoRoute(
          path: '/timetable/:type/:id',
          builder: (_, s) => Scaffold(body: Text('timetable ${s.uri}')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          if (shown != null)
            browseDateProvider.overrideWith(() => BrowseDateStub(shown)),
          settingsStoreProvider.overrideWithValue(store),
          accountRepositoryProvider.overrideWithValue(
            InMemoryAccountRepository(initial: [demoAccount()]),
          ),
          timetableRepositoryProvider.overrideWithValue(
            FakeTimetableRepository(),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  double top(WidgetTester tester, String k) => tester.getTopLeft(key(k)).dy;

  testWidgets('a starred teacher is shown again at the top under '
      '"Favourites" and keeps its place; stored per account', (tester) async {
    await pump(tester);
    await tap(tester, find.widgetWithText(Tab, 'Teachers'));
    expect(find.text('Favourites'), findsNothing);
    final before = top(tester, 'browse-teacher-2');
    expect(top(tester, 'browse-teacher-1'), lessThan(before));

    await tap(tester, key('browse-star-teacher-2'));
    expect(find.text('Favourites'), findsOneWidget);
    expect(find.text('All teachers'), findsOneWidget);
    expect(find.text('Peter Schmidt'), findsNWidgets(2));
    // The copy on top, the original still after Müller; both starred.
    expect(
      top(tester, 'browse-fav-teacher-2'),
      lessThan(top(tester, 'browse-teacher-1')),
    );
    expect(
      top(tester, 'browse-teacher-1'),
      lessThan(top(tester, 'browse-teacher-2')),
    );
    expect(find.byTooltip('Remove from favourites'), findsNWidgets(2));
    expect(store.values[FavouritesNotifier.storeKey], {
      demoAccount().id: ['TEACHER#2'],
    });

    // Unstarred from the copy: the copy and the header go.
    await tap(tester, key('browse-star-fav-teacher-2'));
    expect(find.text('Favourites'), findsNothing);
    expect(find.text('Peter Schmidt'), findsOneWidget);
    expect(top(tester, 'browse-teacher-2'), before);
  });

  testWidgets('classes and rooms can be favourites', (tester) async {
    await pump(tester);
    await tap(tester, key('browse-star-klasse-40'));
    expect(find.text('Favourites'), findsOneWidget);
    expect(find.text('All classes'), findsOneWidget);
    expect(key('browse-fav-klasse-40'), findsOneWidget);
    expect(key('browse-klasse-40'), findsOneWidget);
    await tap(tester, find.widgetWithText(Tab, 'Rooms'));
    await tap(tester, key('browse-star-room-30'));
    expect(key('browse-favourites-${ElementType.room}'), findsOneWidget);
    expect(key('browse-fav-room-30'), findsOneWidget);
    expect(key('browse-room-30'), findsOneWidget);
    expect(store.values[FavouritesNotifier.storeKey], {
      demoAccount().id: [
        favouriteKey(ElementType.klasse, 40),
        favouriteKey(ElementType.room, 30),
      ],
    });
  });

  testWidgets('favourites load from the store; search still filters', (
    tester,
  ) async {
    store.values[FavouritesNotifier.storeKey] = {
      demoAccount().id: [favouriteKey(ElementType.teacher, 2)],
    };
    await pump(tester);
    await tap(tester, find.widgetWithText(Tab, 'Teachers'));
    expect(find.text('Favourites'), findsOneWidget);
    await tester.enterText(key('browse-search'), 'müller');
    await tester.pumpAndSettle();
    expect(find.text('Favourites'), findsNothing);
    expect(key('browse-teacher-1'), findsOneWidget);
    expect(key('browse-teacher-2'), findsNothing);
  });

  testWidgets('browse opens on the date the timetable showed (day view too)', (
    tester,
  ) async {
    await pump(tester, shown: (date: DateTime(2026, 12, 14), day: true));
    await tap(tester, find.widgetWithText(Tab, 'Teachers'));
    await tap(tester, key('browse-teacher-1'));
    expect(
      find.text('timetable /timetable/TEACHER/1?date=2026-12-14&view=day'),
      findsOneWidget,
    );
  });

  testWidgets('browse shows a week without view=day', (tester) async {
    await pump(tester, shown: (date: DateTime(2026, 12, 14), day: false));
    await tap(tester, find.widgetWithText(Tab, 'Teachers'));
    await tap(tester, key('browse-teacher-1'));
    expect(
      find.text('timetable /timetable/TEACHER/1?date=2026-12-14'),
      findsOneWidget,
    );
  });

  testWidgets('browse without a remembered date opens the bare path', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, find.widgetWithText(Tab, 'Teachers'));
    await tap(tester, key('browse-teacher-1'));
    expect(find.text('timetable /timetable/TEACHER/1'), findsOneWidget);
  });
}
