import 'package:better_betteruntis/core/models.dart';
import 'package:better_betteruntis/core/providers.dart';
import 'package:better_betteruntis/dev/fake_timetable.dart';
import 'package:better_betteruntis/ui/shell/app_drawer.dart' show isWebProvider;
import 'package:better_betteruntis/ui/timetable/open_element.dart';
import 'package:better_betteruntis/ui/timetable/timetable_screen.dart';
import 'package:better_betteruntis/ui/timetable/timetable_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  const target = TimetableTarget(ElementType.teacher, 1);
  final ahead = addDays(mondayOf(DateTime.now()), 28);
  late GoRouter router;
  late WidgetTester tester0;

  Finder label() => find.byKey(const ValueKey('week-label'));
  String labelText() => tester0.widget<Text>(label()).data!;

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const TimetableScreen()),
        GoRoute(
          path: '/timetable/:type/:id',
          builder: (_, s) => TimetableScreen(
            target: target,
            initialDate: parseElementDate(s.uri.queryParameters['date']),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          timetableRepositoryProvider.overrideWithValue(
            FakeTimetableRepository(),
          ),
          activeAccountProvider.overrideWith(
            (ref) => Stream.value(demoAccount()),
          ),
          isWebProvider.overrideWithValue(true),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    tester0 = tester;
  }

  Future<void> openBrowsed(WidgetTester tester) async {
    router.push(elementLocation(target, date: ahead));
    await tester.pumpAndSettle();
  }

  testWidgets('back from a browsed timetable moves home to its week', (
    tester,
  ) async {
    await pump(tester);
    final home = labelText();
    await openBrowsed(tester);
    final browsed = labelText();
    expect(browsed, isNot(home));

    router.pop();
    await tester.pumpAndSettle();
    expect(labelText(), browsed);
  });

  testWidgets('weeks stepped on the browsed screen carry over on back', (
    tester,
  ) async {
    await pump(tester);
    await openBrowsed(tester);
    await tester.tap(find.byKey(const ValueKey('timetable-next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('timetable-next')));
    await tester.pumpAndSettle();
    final stepped = labelText();

    router.pop();
    await tester.pumpAndSettle();
    expect(labelText(), stepped);
  });

  testWidgets('swiping the week pager carries over on back', (tester) async {
    await pump(tester);
    await openBrowsed(tester);
    await tester.drag(
      find.byKey(const ValueKey('week-pager')),
      const Offset(-900, 0),
    );
    await tester.pumpAndSettle();
    final swiped = labelText();

    router.pop();
    await tester.pumpAndSettle();
    expect(labelText(), swiped);
  });

  testWidgets('"My timetable" (go /) moves home to the browsed week', (
    tester,
  ) async {
    await pump(tester);
    await openBrowsed(tester);
    await tester.tap(find.byKey(const ValueKey('timetable-next')));
    await tester.pumpAndSettle();
    final stepped = labelText();

    router.go('/');
    await tester.pumpAndSettle();
    expect(labelText(), stepped);
  });
}
