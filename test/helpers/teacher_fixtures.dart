// Fixtures shared by the teacher / class-register tests: the demo teacher,
// the demo school's names, a one-week timetable, the demo API's own
// timetable and excuse metadata.

import 'package:better_betteruntis/core/interfaces.dart';
import 'package:better_betteruntis/core/models.dart';
import 'package:better_betteruntis/data/name_resolver_impl.dart';
import 'package:better_betteruntis/dev/fake_accounts.dart';
import 'package:better_betteruntis/dev/fake_timetable.dart';

const creds = UntisCredentials.user('teacher', 'JBSWY3DPEHPK3PXP');
const host = 'demo.webuntis.com';

/// The demo teacher. [leadsClasses] are the classes the teacher leads (the
/// user data's klassenIds; non-empty means a class teacher).
Account teacherAccount({
  List<int> leadsClasses = const [],
  Set<String> rights = const {},
}) {
  final d = demoAccount();
  return Account(
    id: 'teacher',
    school: d.school,
    username: 'teacher',
    anonymous: false,
    displayName: 'Demo Teacher',
    elementType: ElementType.teacher,
    elementId: FakeUntisApi.demoTeacherId,
    klassenIds: leadsClasses,
    rights: rights,
  );
}

/// Names and time grid of the demo school (rooms 31–36, units 08:00 + 50').
NameResolver demoSchoolNames() => NameResolverImpl(
  elements: FakeUntisApi.demoMasterData.elements,
  timeGrid: FakeUntisApi.demoMasterData.timeGrid,
);

/// Own timetable straight from the demo API, so room changes and exams the
/// API records show up.
class ApiTimetables implements TimetableRepository {
  ApiTimetables(this.api);
  final FakeUntisApi api;
  final refreshed = <DateTime>[];

  Future<List<Period>> _week(TimetableTarget t, DateTime monday) async =>
      (await api.timetable(
        host: 'h',
        school: 's',
        auth: creds,
        target: t,
        start: monday,
        end: DateTime(monday.year, monday.month, monday.day + 6),
        masterDataTimestamp: 0,
      )).periods;

  @override
  Stream<List<Period>> watchWeek(
    Account account,
    TimetableTarget target,
    DateTime weekStart,
  ) => Stream.fromFuture(_week(target, weekStart));

  @override
  Future<List<Period>> week(Account a, TimetableTarget t, DateTime w) =>
      watchWeek(a, t, w).first;

  @override
  Future<void> refresh(
    Account account,
    TimetableTarget target,
    DateTime weekStart,
  ) async => refreshed.add(weekStart);

  @override
  Stream<NameResolver> watchNames(Account account) =>
      Stream.value(demoSchoolNames());

  @override
  DateTime? lastRefreshed(Account a, TimetableTarget t, DateTime w) => null;

  @override
  Future<void> discoverTeachers(
    Account account,
    DateTime weekStart, {
    void Function(int done, int total)? onProgress,
  }) async {}
}

/// Tue 2026-11-10: unit 1 Physik (room 33), unit 2 Maths (room 31), unit 4
/// Maths — the demo teacher's lessons.
final tuesday = DateTime(2026, 11, 10);

Future<List<Period>> ownDay(FakeUntisApi api, DateTime day) async =>
    (await api.timetable(
      host: 'h',
      school: 's',
      auth: creds,
      target: const TimetableTarget(
        ElementType.teacher,
        FakeUntisApi.demoTeacherId,
      ),
      start: day,
      end: day,
      masterDataTimestamp: 0,
    )).periods;

Future<Period> maths(FakeUntisApi api) async =>
    (await ownDay(api, tuesday)).firstWhere((p) => p.id == 202611102);

/// Wednesday 2026-11-11, 12:00.
final now = DateTime(2026, 11, 11, 12);

Period lesson(int id, DateTime start, {bool cancelled = false}) => Period(
  id: id,
  lessonId: 1,
  start: start,
  end: start.add(const Duration(minutes: 45)),
  elements: const [
    ElementRef(type: ElementType.klasse, id: 1, orgId: 1),
    ElementRef(type: ElementType.subject, id: 21, orgId: 21),
  ],
  flags: {cancelled ? PeriodFlag.cancelled : PeriodFlag.regular},
);

/// Two lessons per weekday at 08:00 and 13:00, ids yyyymmddN.
List<Period> week(TimetableTarget _, DateTime monday) => [
  for (var d = 0; d < 5; d++)
    for (final (n, h) in [(1, 8), (2, 13)])
      lesson(
        (monday.year * 10000 + monday.month * 100 + monday.day + d) * 10 + n,
        DateTime(monday.year, monday.month, monday.day + d, h),
        cancelled: d == 0 && n == 2,
      ),
];

const metaJson = {
  'classes': [
    {'id': 1, 'name': '9b'},
    {'id': 2, 'name': '10a'},
    {'name': 'no id'},
  ],
  'assignmentGroups': [],
  'reasons': [
    {'id': 1, 'name': 'Krankheit', 'automaticNotificationEnabled': false},
  ],
  'excuseStatuses': [
    {'id': 3, 'name': 'offen', 'type': 'OPEN'},
    {'id': 1, 'name': 'entschuldigt', 'type': 'EXCUSED'},
    {'id': 4, 'name': 'Attest', 'type': 'EXCUSED'},
    {'id': 2, 'name': 'nicht entschuldigt', 'type': 'NOT_EXCUSED'},
    {'id': 9, 'name': 'odd', 'type': 'WHATEVER'},
  ],
  'defaultExcuseStatusId': 3,
  'canEditReason': true,
};
