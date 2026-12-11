import 'package:better_betteruntis/core/models.dart';

/// A lesson for tests. Defaults: a regular 50-minute lesson at 08:00 on
/// Monday 2026-11-09 without elements; [lessonId] defaults to [id].
Period testPeriod({
  int id = 1,
  int? lessonId,
  DateTime? start,
  Duration length = const Duration(minutes: 50),
  List<ElementRef> elements = const [],
  Set<PeriodFlag> flags = const {PeriodFlag.regular},
}) {
  final s = start ?? DateTime(2026, 11, 9, 8);
  return Period(
    id: id,
    lessonId: lessonId ?? id,
    start: s,
    end: s.add(length),
    elements: elements,
    flags: flags,
  );
}
