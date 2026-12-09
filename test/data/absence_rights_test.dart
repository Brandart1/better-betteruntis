import 'package:better_betteruntis/core/absence_details.dart';
import 'package:better_betteruntis/core/info.dart';
import 'package:better_betteruntis/core/interfaces.dart';
import 'package:better_betteruntis/core/models.dart';
import 'package:better_betteruntis/data/account_repository_impl.dart';
import 'package:better_betteruntis/data/db/database.dart';
import 'package:better_betteruntis/data/info_center_repository_impl.dart';
import 'package:better_betteruntis/data/secret_store.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'fixtures.dart';

class MockApi extends Mock implements FullUntisApi {}

void main() {
  late AppDatabase db;
  late MockApi api;
  late AccountRepositoryImpl accounts;
  late InfoCenterRepositoryImpl repo;

  setUpAll(() {
    registerFallbackValue(const UntisCredentials.anonymous());
    registerFallbackValue(DateTime(2000));
  });

  setUp(() {
    db = memoryDb();
    api = MockApi();
    accounts = AccountRepositoryImpl(db, MemorySecretStore());
    repo = InfoCenterRepositoryImpl(
      api: api,
      db: db,
      accounts: accounts,
      clock: () => DateTime(2026, 12, 9, 12),
    );
  });
  tearDown(() => db.close());

  Future<Account> add(
    String id, {
    ElementType type = ElementType.student,
    int elementId = 7,
    List<AccountChild> children = const [],
  }) => accounts.add(
    Account(
      id: id,
      school: school,
      username: id,
      anonymous: false,
      displayName: id,
      elementType: type,
      elementId: elementId,
      children: children,
    ),
    's',
    masterData(),
  );

  When<Future<AbsenceRights>> whenRights() => when(
    () => api.absenceRights(
      host: any(named: 'host'),
      school: any(named: 'school'),
      auth: any(named: 'auth'),
    ),
  );

  // mocktail counts only calls not yet verified: each call gives the new ones.
  int rightsCalls() => verify(
    () => api.absenceRights(
      host: any(named: 'host'),
      school: any(named: 'school'),
      auth: any(named: 'auth'),
    ),
  ).callCount;

  test('pupil: allowed, asked once per session', () async {
    final p = await add('pupil');
    whenRights().thenAnswer(
      (_) async => const AbsenceRights(canReport: true, canDelete: true),
    );
    expect(
      await repo.absenceRights(p),
      const AbsenceRights(canReport: true, canDelete: true),
    );
    await repo.absenceRights(p);
    expect(rightsCalls(), 1);
  });

  test('rights: reused within 24 h, re-asked after, force asks', () async {
    final p = await add('pupil');
    var answer = const AbsenceRights(canReport: true);
    whenRights().thenAnswer((_) async => answer);
    final t0 = DateTime(2026, 12, 9, 12);
    await withClock(Clock.fixed(t0), () => repo.absenceRights(p));
    await withClock(
      Clock.fixed(t0.add(const Duration(hours: 23))),
      () => repo.absenceRights(p),
    );
    expect(rightsCalls(), 1);
    // The pupil turned 18 meanwhile.
    answer = const AbsenceRights(canReport: true, canDelete: true);
    final later = await withClock(
      Clock.fixed(t0.add(const Duration(hours: 25))),
      () => repo.absenceRights(p),
    );
    expect(later.canDelete, isTrue);
    expect(rightsCalls(), 1);
    await withClock(
      Clock.fixed(t0.add(const Duration(hours: 26))),
      () => repo.absenceRights(p, force: true),
    );
    expect(rightsCalls(), 1);
  });

  test(
    'rights: a failed re-ask keeps a young answer, drops an old one',
    () async {
      final p = await add('pupil');
      whenRights().thenAnswer(
        (_) async => const AbsenceRights(canReport: true),
      );
      final t0 = DateTime(2026, 12, 9, 12);
      await withClock(Clock.fixed(t0), () => repo.absenceRights(p));
      whenRights().thenThrow(const UntisException(0, 'offline'));
      final kept = await withClock(
        Clock.fixed(t0.add(const Duration(hours: 1))),
        () => repo.absenceRights(p, force: true),
      );
      expect(kept.canReport, isTrue);
      final dropped = await withClock(
        Clock.fixed(t0.add(const Duration(hours: 30))),
        () => repo.absenceRights(p),
      );
      expect(dropped, AbsenceRights.none);
    },
  );

  test('pupil: the school says no', () async {
    final p = await add('pupil');
    whenRights().thenAnswer((_) async => AbsenceRights.none);
    final r = await repo.absenceRights(p);
    expect(r.canReport, isFalse);
    expect(r.canDelete, isFalse);
  });

  test('pupil: an error counts as no and is not cached', () async {
    final p = await add('pupil');
    whenRights().thenThrow(const UntisException(0, 'offline'));
    expect(await repo.absenceRights(p), AbsenceRights.none);
    whenRights().thenAnswer((_) async => const AbsenceRights(canReport: true));
    expect((await repo.absenceRights(p)).canReport, isTrue);
  });

  test('teacher and anonymous accounts: no rights, no request', () async {
    final t = await add('teacher', type: ElementType.teacher);
    final anon = await accounts.add(
      account('anon', anonymous: true),
      '',
      masterData(),
    );
    expect(await repo.absenceRights(t), AbsenceRights.none);
    expect(await repo.absenceRights(anon), AbsenceRights.none);
    verifyNever(
      () => api.absenceRights(
        host: any(named: 'host'),
        school: any(named: 'school'),
        auth: any(named: 'auth'),
      ),
    );
  });

  test('parent: delete right comes from the same cached call', () async {
    final p = await add(
      'parent',
      type: ElementType.unknown,
      elementId: 900,
      children: const [AccountChild(id: 11, displayName: 'Child A')],
    );
    whenRights().thenAnswer((_) async => const AbsenceRights(canDelete: true));
    expect((await repo.absenceRights(p)).canDelete, isTrue);
    expect(rightsCalls(), 1);
  });

  group('record of a pupil', () {
    final item = AbsenceItem(
      id: 5,
      start: DateTime(2026, 12, 8, 8),
      end: DateTime(2026, 12, 8, 9),
      excused: false,
    );

    void records({bool canEdit = true}) =>
        when(
          () => api.absenceRecords(
            host: any(named: 'host'),
            school: any(named: 'school'),
            auth: any(named: 'auth'),
            studentId: any(named: 'studentId'),
            start: any(named: 'start'),
            end: any(named: 'end'),
          ),
        ).thenAnswer(
          (_) async => [
            AbsenceRecord(
              id: 5,
              start: item.start,
              end: item.end,
              canEdit: canEdit,
            ),
          ],
        );

    test('asks with the own element id; delete needs canDelete', () async {
      final p = await add('pupil', elementId: 1001);
      records();
      whenRights().thenAnswer(
        (_) async => const AbsenceRights(canReport: true, canDelete: true),
      );
      final r = await repo.absenceRecord(p, item);
      expect(r!.canEdit && r.canDelete, isTrue);
      verify(
        () => api.absenceRecords(
          host: any(named: 'host'),
          school: any(named: 'school'),
          auth: any(named: 'auth'),
          studentId: 1001,
          start: any(named: 'start'),
          end: any(named: 'end'),
        ),
      ).called(1);
    });

    test('canDelete false: record has no delete right', () async {
      final p = await add('pupil', elementId: 1001);
      records();
      whenRights().thenAnswer(
        (_) async => const AbsenceRights(canReport: true),
      );
      final r = await repo.absenceRecord(p, item);
      expect(r!.canDelete, isFalse);
    });

    test('canEdit false: no delete right either', () async {
      final p = await add('pupil', elementId: 1001);
      records(canEdit: false);
      whenRights().thenAnswer(
        (_) async => const AbsenceRights(canReport: true, canDelete: true),
      );
      final r = await repo.absenceRecord(p, item);
      expect(r!.canEdit, isFalse);
      expect(r.canDelete, isFalse);
    });
  });
}
