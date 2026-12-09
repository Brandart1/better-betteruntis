// Office hours through the website's own calls: parsers (hhmm int times,
// yyyymmdd dates), body builder, CSRF on POST / DELETE, the JSON-RPC ->
// website fallback rule, and the teacher's "who registered" list.
import 'package:better_betteruntis/api/office_hour_parsers.dart';
import 'package:better_betteruntis/api/untis_api_impl.dart';
import 'package:better_betteruntis/core/info.dart';
import 'package:better_betteruntis/core/interfaces.dart';
import 'package:better_betteruntis/core/models.dart';
import 'package:better_betteruntis/core/office_hour_booking.dart';
import 'package:better_betteruntis/data/office_hour_booking_repository_impl.dart';
import 'package:better_betteruntis/dev/fake_accounts.dart';
import 'package:better_betteruntis/dev/fake_timetable.dart';
import 'package:better_betteruntis/ui/infocenter/office_hour_registrations_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'api/absence_report_api_test.dart' show Adapter, Req, Resp, ok, rpc;

const creds = UntisCredentials.user('parent', 'JBSWY3DPEHPK3PXP');
const host = 'demo.webuntis.com';
const school = 'demo school';

final day = DateTime(2026, 12, 14);
final hour = OfficeHourItem(
  id: 7,
  start: DateTime(2026, 12, 14, 15),
  end: DateTime(2026, 12, 14, 15, 30),
  teacherName: 'Anna Müller',
  teacherId: 3,
  registrationPossible: true,
);

Account teacherAccount() {
  final d = demoAccount();
  return Account(
    id: 'teacher',
    school: d.school,
    username: 'teacher',
    anonymous: false,
    displayName: 'Demo Teacher',
    elementType: ElementType.teacher,
    elementId: FakeUntisApi.demoTeacherId,
  );
}

Map<String, Object?> registrationData() => {
  'data': {
    'teacherId': 3,
    'userId': 9,
    'teacherName': 'Müller Anna',
    'date': 20261214,
    'room': 'R101',
    'startTime': 1500,
    'endTime': 1530,
    'teacherText': ' Be brief ',
    'userText': null,
    'timeSlots': [
      {'startTime': 1510, 'endTime': 1520, 'state': 'SELF'},
      {'startTime': 1500, 'endTime': 1510, 'state': 'FREE'},
      {'startTime': 1520, 'endTime': 1530, 'state': 'OTHER'},
      {'startTime': 1530, 'state': 'FREE'},
    ],
  },
};

Resp rpcError(int code, String message) => ok({
  'id': '1',
  'jsonrpc': '2.0',
  'error': {'code': code, 'message': message},
});

class StubRepo implements OfficeHourBookingRepository {
  StubRepo(this.result);
  final Future<List<OfficeHourRegistration>> Function() result;

  @override
  bool supports(Account account) => true;
  @override
  bool supportsRegistrations(Account account) => true;
  @override
  Future<List<OfficeHourRegistration>> registrations(Account account) =>
      result();
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  group('parsers', () {
    test('registrationdata: hhmm ints on the answer date, states', () {
      final r = parseOfficeHourWebSlots(registrationData(), DateTime(2000));
      expect(r.slots.length, 3);
      expect(r.slots.first.start, DateTime(2026, 12, 14, 15));
      expect(r.slots.first.end, DateTime(2026, 12, 14, 15, 10));
      expect(r.slots.map((s) => s.state), [
        OfficeHourSlotState.free,
        OfficeHourSlotState.self,
        OfficeHourSlotState.other,
      ]);
      expect(r.teacherText, 'Be brief');
      expect(r.userText, '');
      expect(r.mine!.start.minute, 10);
    });

    test('registrationdata: date missing -> given day; junk is empty', () {
      final r = parseOfficeHourWebSlots({
        'data': {
          'timeSlots': [
            {'startTime': 905, 'endTime': 915, 'state': 'free'},
            {'startTime': 915, 'endTime': 925, 'state': 'WAT'},
          ],
        },
      }, day);
      expect(r.slots.first.start, DateTime(2026, 12, 14, 9, 5));
      expect(r.slots.last.state, OfficeHourSlotState.other);
      expect(parseOfficeHourWebSlots(null, day).slots, isEmpty);
      expect(parseOfficeHourWebSlots({'data': null}, day).slots, isEmpty);
    });

    test('{errors} without data throws the message', () {
      expect(
        () => parseOfficeHourWebSlots({
          'errors': [
            {'message': 'Slot is taken'},
          ],
        }, day),
        throwsA(
          isA<UntisException>().having((e) => e.message, 'm', 'Slot is taken'),
        ),
      );
    });

    test('teacherRegistrations: date, hhmm, who, sorted; null -> empty', () {
      final l = parseOfficeHourRegistrations({
        'data': [
          {
            'date': 20261215,
            'startTime': 1610,
            'endTime': 1620,
            'username': 'huber',
            'students': [
              {'displayName': 'Huber Lea'},
              {'displayName': ' '},
              {'displayName': 'Huber Tim'},
            ],
            'userText': ' Trip ',
          },
          {'date': 20261214, 'startTime': 1500, 'endTime': 1510},
          {'startTime': 1500},
          'junk',
        ],
      });
      expect(l.length, 2);
      expect(l.first.start, DateTime(2026, 12, 14, 15));
      expect(l.first.who, '');
      expect(l.last.end, DateTime(2026, 12, 15, 16, 20));
      expect(l.last.students, ['Huber Lea', 'Huber Tim']);
      expect(l.last.text, 'Trip');
      expect(l.last.who, 'huber (Huber Lea, Huber Tim)');
      expect(parseOfficeHourRegistrations({'data': null}), isEmpty);
      expect(parseOfficeHourRegistrations(null), isEmpty);
    });

    test('grouped by day, days ascending', () {
      final g = groupRegistrationsByDay([
        OfficeHourRegistration(
          start: DateTime(2026, 12, 15, 9),
          end: DateTime(2026, 12, 15, 9, 10),
        ),
        OfficeHourRegistration(
          start: DateTime(2026, 12, 14, 10),
          end: DateTime(2026, 12, 14, 10, 10),
        ),
        OfficeHourRegistration(
          start: DateTime(2026, 12, 14, 8),
          end: DateTime(2026, 12, 14, 8, 10),
        ),
      ]);
      expect(g.keys, [DateTime(2026, 12, 14), DateTime(2026, 12, 15)]);
      expect(g[DateTime(2026, 12, 14)]!.map((r) => r.start.hour), [8, 10]);
    });
  });

  test('POST body: date from the slot day, hhmm times, trimmed note', () {
    final slot = OfficeHourSlot(
      start: DateTime(2026, 12, 14, 9, 5),
      end: DateTime(2026, 12, 14, 9, 15),
      state: OfficeHourSlotState.free,
    );
    expect(bookOfficeHourWebBody(hour, slot, userText: ' hi \n'), {
      'periodId': 7,
      'teacherId': 3,
      'date': 20261214,
      'startTime': 905,
      'endTime': 915,
      'userText': 'hi',
      'teacherText': '',
    });
    expect(officeHourWebSlotsQuery(hour), 'periodId=7&teacherId=3');
    expect(
      cancelOfficeHourWebQuery(hour, userText: ' a b&c '),
      'periodId=7&teacherId=3&userText=a+b%26c',
    );
  });

  group('fallback rule', () {
    test('method missing / not allowed falls back', () {
      for (final e in const [
        UntisException(-32601, 'Method not found'),
        UntisException(-1, 'Unknown method getOfficeHourRegistrations2017'),
        UntisException(UntisException.noRight, 'no right'),
        UntisException(-7, 'This function is not allowed'),
      ]) {
        expect(officeHourNeedsWebFallback(e), isTrue, reason: e.message);
      }
    });

    test('network errors and business refusals do not', () {
      for (final e in const [
        UntisException(0, 'Network error: x'),
        UntisException(UntisException.timeout, 'Timeout'),
        UntisException(-1, 'This time is already taken.'),
        UntisException(-7001, 'Slot taken'),
      ]) {
        expect(officeHourNeedsWebFallback(e), isFalse, reason: e.message);
      }
    });
  });

  group('API', () {
    late Adapter adapter;
    late UntisApiImpl api;
    late Resp Function(Req r) handler;
    var rpcRefusal = const UntisException(-32601, 'Method not found');

    bool isRpc(Req r, String m) => r.json?['method'] == m;
    bool isOfficeRpc(Req r) =>
        (r.json?['method'] as String? ?? '').contains('OfficeHour');

    setUp(() {
      rpcRefusal = const UntisException(-32601, 'Method not found');
      handler = (_) => (status: 500, body: '', headers: const {});
      adapter = Adapter((r) {
        if (isRpc(r, 'getAuthToken')) return rpc({'token': 't'});
        if (isRpc(r, 'getUserData2017')) {
          return (
            status: 200,
            body: {'id': '1', 'jsonrpc': '2.0', 'result': {}},
            headers: {
              'set-cookie': ['JSESSIONID=S1; Path=/WebUntis; Secure'],
            },
          );
        }
        if (r.uri.path == '/WebUntis/api/app/config') {
          return ok({
            'data': {'csrfHeader': 'X-CSRF-TOKEN', 'csrfToken': 'CSRF-1'},
          });
        }
        if (isOfficeRpc(r)) {
          return rpcError(rpcRefusal.code, rpcRefusal.message);
        }
        return handler(r);
      });
      api = UntisApiImpl(
        dio: Dio()..httpClientAdapter = adapter,
        now: () => DateTime(2026, 12, 9, 12),
      );
    });

    Iterable<Req> web(String method) => adapter.requests.where(
      (r) =>
          r.method == method &&
          r.uri.path.startsWith('/WebUntis/api/public/officehours'),
    );

    test(
      'slots: falls back to registrationdata, then stays on the site',
      () async {
        handler = (r) => ok(registrationData());
        final s = await api.officeHourSlots(
          host: host,
          school: school,
          auth: creds,
          officeHour: hour,
        );
        expect(s.slots.length, 3);
        final get = web('GET').single;
        expect(get.uri.path, endsWith('/officehours/registrationdata'));
        expect(get.uri.queryParameters, {'periodId': '7', 'teacherId': '3'});
        expect(get.headers['Cookie'], contains('JSESSIONID=S1'));
        expect(
          api.debugLog.map((e) => e.method),
          contains('office hours: JSON-RPC refused, using the website calls'),
        );
        // Remembered: the second call does not try JSON-RPC again.
        final rpcCalls = adapter.requests.where(isOfficeRpc).length;
        await api.officeHourSlots(
          host: host,
          school: school,
          auth: creds,
          officeHour: hour,
        );
        expect(adapter.requests.where(isOfficeRpc).length, rpcCalls);
        expect(web('GET').length, 2);
      },
    );

    test('book: POST with CSRF header and body, then re-reads slots', () async {
      handler = (r) =>
          r.method == 'POST' ? ok({'data': true}) : ok(registrationData());
      final slot = OfficeHourSlot(
        start: DateTime(2026, 12, 14, 15),
        end: DateTime(2026, 12, 14, 15, 10),
        state: OfficeHourSlotState.free,
      );
      final r = await api.bookOfficeHour(
        host: host,
        school: school,
        auth: creds,
        officeHour: hour,
        slot: slot,
        userText: ' hello ',
      );
      expect(r.slots, isNotEmpty);
      final post = web('POST').single;
      expect(post.uri.path, endsWith('/officehours/registrations'));
      expect(post.headers['X-CSRF-TOKEN'], 'CSRF-1');
      expect(post.headers['Authorization'], isNull);
      expect(post.json, {
        'periodId': 7,
        'teacherId': 3,
        'date': 20261214,
        'startTime': 1500,
        'endTime': 1510,
        'userText': 'hello',
        'teacherText': '',
      });
      expect(adapter.requests.last.method, 'GET'); // slots re-read
      final all = api.debugLog.map((e) => '${e.method} ${e.json}').join();
      expect(all, isNot(contains('CSRF-1')));
    });

    test('cancel: DELETE with CSRF header and query', () async {
      handler = (r) => ok({'data': true});
      await api.cancelOfficeHour(
        host: host,
        school: school,
        auth: creds,
        officeHour: hour,
        userText: 'x',
      );
      final del = web('DELETE').single;
      expect(del.headers['X-CSRF-TOKEN'], 'CSRF-1');
      expect(del.uri.queryParameters, {
        'periodId': '7',
        'teacherId': '3',
        'userText': 'x',
      });
    });

    test('a real refusal does not fall back', () async {
      rpcRefusal = const UntisException(-7001, 'Slot taken');
      await expectLater(
        api.officeHourSlots(
          host: host,
          school: school,
          auth: creds,
          officeHour: hour,
        ),
        throwsA(
          isA<UntisException>().having((e) => e.message, 'm', 'Slot taken'),
        ),
      );
      expect(web('GET'), isEmpty);
    });

    test('{errors} from the site becomes an exception', () async {
      handler = (r) => r.method == 'POST'
          ? ok({
              'errors': [
                {'message': 'Already registered'},
              ],
            })
          : ok(registrationData());
      await expectLater(
        api.bookOfficeHour(
          host: host,
          school: school,
          auth: creds,
          officeHour: hour,
          slot: OfficeHourSlot(
            start: DateTime(2026, 12, 14, 15),
            end: DateTime(2026, 12, 14, 15, 10),
            state: OfficeHourSlotState.free,
          ),
          userText: '',
        ),
        throwsA(
          isA<UntisException>().having(
            (e) => e.message,
            'm',
            'Already registered',
          ),
        ),
      );
    });

    test('teacher list: parsed; 403, 404 and data null are empty', () async {
      handler = (r) => ok({
        'data': [
          {
            'date': 20261214,
            'startTime': 1500,
            'endTime': 1510,
            'username': 'huber',
            'students': [
              {'displayName': 'Huber Lea'},
            ],
            'userText': 'Hi',
          },
        ],
      });
      final l = await api.officeHourRegistrations(
        host: host,
        school: school,
        auth: creds,
      );
      expect(l.single.who, 'huber (Huber Lea)');
      expect(web('GET').single.uri.path, endsWith('/teacherRegistrations'));
      for (final r in <Resp>[
        (status: 403, body: '', headers: const {}),
        (status: 404, body: '', headers: const {}),
        ok({'data': null}),
      ]) {
        handler = (_) => r;
        expect(
          await api.officeHourRegistrations(
            host: host,
            school: school,
            auth: creds,
          ),
          isEmpty,
        );
      }
      handler = (_) => (status: 500, body: '', headers: const {});
      await expectLater(
        api.officeHourRegistrations(host: host, school: school, auth: creds),
        throwsA(isA<UntisException>()),
      );
    });
  });

  test('repository: registrations only for teachers', () {
    final repo = OfficeHourBookingRepositoryImpl(
      api: FakeUntisApi(latency: Duration.zero),
      accounts: _NoAccounts(),
    );
    expect(repo.supportsRegistrations(demoAccount()), isFalse);
    expect(repo.supportsRegistrations(teacherAccount()), isTrue);
    expect(
      const NoOfficeHourBooking().supportsRegistrations(teacherAccount()),
      isFalse,
    );
  });

  group('teacher list screen', () {
    Future<void> pump(WidgetTester tester, StubRepo repo) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            officeHourBookingRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp(
            home: OfficeHourRegistrationsScreen(account: teacherAccount()),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('grouped by date with who and text', (tester) async {
      final t = DateTime.now().add(const Duration(days: 3));
      DateTime at(int h) => DateTime(t.year, t.month, t.day, h);
      await pump(
        tester,
        StubRepo(
          () async => [
            OfficeHourRegistration(
              start: at(15),
              end: at(15).add(const Duration(minutes: 10)),
              username: 'berger',
              students: const ['Berger Max'],
              text: 'Maths grade',
            ),
            OfficeHourRegistration(
              start: at(16),
              end: at(16).add(const Duration(minutes: 10)),
              username: 'huber',
              students: const ['Huber Lea', 'Huber Tim'],
            ),
          ],
        ),
      );
      expect(find.text('berger (Berger Max)'), findsOneWidget);
      expect(find.text('huber (Huber Lea, Huber Tim)'), findsOneWidget);
      expect(find.textContaining('Maths grade'), findsOneWidget);
      expect(find.text('No registrations'), findsNothing);
    });

    testWidgets('empty state', (tester) async {
      await pump(tester, StubRepo(() async => const []));
      expect(find.text('No registrations'), findsOneWidget);
    });

    testWidgets('error state with retry', (tester) async {
      var calls = 0;
      await pump(
        tester,
        StubRepo(() async {
          calls++;
          if (calls == 1) throw const UntisException(0, 'Network error');
          return const [];
        }),
      );
      expect(find.text('Could not load registrations'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('No registrations'), findsOneWidget);
    });
  });
}

class _NoAccounts implements AccountRepository {
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}
