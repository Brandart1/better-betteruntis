import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// A router that shows [home] at `/` and a placeholder page reading
/// `page <path>` (path without the leading slash) for each of [stubs], so a
/// test can check where a tap navigated. [routes] are added as they are.
/// Disposed when the test ends.
GoRouter stubRouter({
  required Widget home,
  Iterable<String> stubs = const [],
  List<RouteBase> routes = const [],
  String initialLocation = '/',
}) {
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(path: '/', builder: (_, _) => home),
      for (final s in stubs)
        GoRoute(
          path: '/$s',
          builder: (_, _) => Scaffold(body: Text('page $s')),
        ),
      ...routes,
    ],
  );
  addTearDown(router.dispose);
  return router;
}
