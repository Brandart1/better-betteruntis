import 'package:better_betteruntis/api/parsers.dart';
import 'package:better_betteruntis/api/untis_api_impl.dart';
import 'package:better_betteruntis/core/info.dart';
import 'package:better_betteruntis/core/interfaces.dart';
import 'package:better_betteruntis/core/models.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_untis_rpc_server.dart';

const host = 'demo.webuntis.com';
const schoolName = 'demo school';
const creds = UntisCredentials.user('max', 'JBSWY3DPEHPK3PXP');

const school = School(
  schoolId: 1,
  loginName: schoolName,
  displayName: 'Demo',
  address: '',
  host: host,
);

void main() {
  late Adapter adapter;
  late UntisApiImpl api;
  late Resp Function(Req r) handler;

  setUp(() {
    handler = (_) => (status: 500, body: '');
    adapter = Adapter((r) => handler(r));
    api = UntisApiImpl(dio: Dio()..httpClientAdapter = adapter);
  });

  List<String?> rpcCalls() => [for (final r in adapter.requests) r.rpcMethod];

  test('homework sends id/type/range/auth and joins lessons', () async {
    handler = (r) => rpc({
      'homeWorks': [
        {
          'id': 1,
          'lessonId': 55,
          'startDate': '2026-11-09',
          'endDate': '2026-11-11',
          'text': 'Exercise 3',
        },
      ],
      'lessonsById': {
        '55': {
          'id': 55,
          'subjectId': 21,
          'klassenIds': [1],
          'teacherIds': [11],
        },
      },
    });
    final items = await api.homework(
      host: host,
      school: schoolName,
      auth: creds,
      target: const TimetableTarget(ElementType.student, 7),
      start: DateTime(2026, 11, 9),
      end: DateTime(2026, 11, 22),
    );
    final p = adapter.requests.single.params!;
    expect(adapter.requests.single.rpcMethod, 'getHomeWork2017');
    expect(p['id'], 7);
    expect(p['type'], 'STUDENT');
    expect(p['startDate'], '2026-11-09');
    expect(p['endDate'], '2026-11-22');
    expect((p['auth'] as Map)['user'], 'max');
    expect(items.single.subjectId, 21);
    expect(items.single.teacherIds, [11]);
  });

  test('exams + office hours params', () async {
    handler = (r) => rpc(
      r.rpcMethod == 'getExams2017'
          ? {
              'exams': [
                {'id': 1, 'startDateTime': '2026-11-20T08:00'},
              ],
            }
          : {
              'officeHours': [
                {
                  'id': 2,
                  'startDateTime': '2026-11-11T10:00',
                  'endDateTime': '2026-11-11T10:45',
                  'displayNameTeacher': 'Erika Beispiel',
                },
              ],
            },
    );
    final exams = await api.exams(
      host: host,
      school: schoolName,
      auth: creds,
      target: const TimetableTarget(ElementType.klasse, 3),
      start: DateTime(2026, 11, 1),
      end: DateTime(2026, 11, 30),
    );
    final oh = await api.officeHours(
      host: host,
      school: schoolName,
      auth: creds,
      klasseId: 3,
      start: DateTime(2026, 11, 9),
    );
    expect(exams.single.id, 1);
    expect(oh.single.teacherName, 'Erika Beispiel');
    expect(adapter.requests[0].params!['type'], 'CLASS');
    expect(adapter.requests[1].rpcMethod, 'getOfficeHours2017');
    expect(adapter.requests[1].params!['klasseId'], 3);
    expect(adapter.requests[1].params!['startDate'], '2026-11-09');
  });

  group('exams from the website list', () {
    Map<String, Object?> restExam(int id, String start, {Object? grade}) => {
      'exam': {
        'examId': id,
        'examType': {'id': 3, 'displayName': 'Schularbeit'},
        'examName': 'SA 1',
        'examText': 'Kapitel 3',
        'examStart': start,
        'examEnd': start.replaceFirst('08:00', '08:50'),
        'subject': {'id': 21, 'displayName': 'M', 'longName': 'Mathematik'},
        'classes': [
          {'id': 3, 'displayName': '3A'},
        ],
        'teachers': [
          {'id': 11, 'displayName': 'Muster', 'shortName': 'MU'},
        ],
        'rooms': [
          {'id': 5, 'displayName': 'R5'},
        ],
      },
      'grade': grade,
      'stateByDate': 'FUTURE',
      'student': 'x',
    };

    test('parseRestExams: fields, grade object, three lists', () {
      final items = parseRestExams({
        'examsDone': [
          restExam(1, '2026-11-02T08:00:00', grade: {'displayName': 'Gut'}),
        ],
        'examsUpcoming': <Object?>[],
        'examsFuture': [restExam(2, '2026-12-20T08:00:00')],
      });
      expect(items.map((e) => e.id), [1, 2]);
      final e = items.first;
      expect(e.examType, 'Schularbeit');
      expect(e.text, 'Kapitel 3');
      expect(e.subjectName, 'Mathematik');
      expect(e.subjectId, 21);
      expect(e.roomNames, ['R5']);
      expect(e.teacherNames, ['Muster']);
      expect(e.klassenNames, ['3A']);
      expect(e.start, DateTime(2026, 11, 2, 8));
      expect(e.end, DateTime(2026, 11, 2, 8, 50));
      expect(e.grade, 'Gut');
      expect(items.last.grade, '');
      expect(parseRestExams('nonsense'), isEmpty);
      expect(parseRestExams({'examsDone': 'x'}), isEmpty);
    });

    test('mergeExams: by id, else start + subject; old extras stay', () {
      final rest = parseRestExams({
        'examsFuture': [
          restExam(1, '2026-11-20T08:00:00'),
          restExam(9, '2026-11-25T08:00:00'),
        ],
      });
      final old = [
        ExamItem(
          id: 1,
          start: DateTime(2026, 11, 20, 8),
          end: DateTime(2026, 11, 20, 9),
          name: 'old name',
          roomIds: const [77],
        ),
        ExamItem(
          id: 500,
          start: DateTime(2026, 11, 25, 8),
          end: DateTime(2026, 11, 25, 9),
          subjectId: 21,
          klassenIds: const [8],
        ),
        ExamItem(
          id: 600,
          start: DateTime(2026, 12, 1, 8),
          end: DateTime(2026, 12, 1, 9),
        ),
      ];
      final m = mergeExams(old, rest);
      expect(m.map((e) => e.id), [1, 9, 600]);
      expect(m[0].name, 'SA 1');
      expect(m[0].roomIds, [5]);
      expect(m[1].examType, 'Schularbeit');
      expect(m[2].id, 600);
      expect(mergeExams(old, const []), same(old));
    });

    test(
      'exams: merged for a pupil, REST failure keeps the old list',
      () async {
        var restStatus = 200;
        handler = (r) {
          if (r.rpcMethod == 'getExams2017') {
            return rpc({
              'exams': [
                {'id': 1, 'startDateTime': '2026-11-20T08:00'},
              ],
            });
          }
          if (r.uri.path.contains('/exams/')) {
            return (
              status: restStatus,
              body: restStatus == 200
                  ? {
                      'examsFuture': [restExam(1, '2026-11-20T08:00:00')],
                    }
                  : {'errors': 'no'},
            );
          }
          return rpc({'token': 't'});
        };
        Future<List<ExamItem>> load() => api.exams(
          host: host,
          school: schoolName,
          auth: creds,
          target: const TimetableTarget(ElementType.student, 7),
          start: DateTime(2026, 11, 1),
          end: DateTime(2026, 11, 30),
        );
        final ok = await load();
        expect(ok.single.examType, 'Schularbeit');
        final q = adapter.requests
            .firstWhere((r) => r.uri.path.endsWith('/exams/for-student'))
            .uri
            .queryParameters;
        expect(q, {'start': '2026-11-01', 'end': '2026-11-30'});

        restStatus = 403;
        final api2 = UntisApiImpl(dio: Dio()..httpClientAdapter = adapter);
        api = api2;
        final failed = await load();
        expect(failed.single.examType, '');
        expect(failed.single.id, 1);
      },
    );

    test('a working REST exam endpoint survives one failed call; '
        'one that never worked is retried later', () async {
      var restStatus = 200;
      handler = (r) {
        if (r.rpcMethod == 'getExams2017') {
          return rpc({
            'exams': [
              {'id': 1, 'startDateTime': '2026-11-20T08:00'},
            ],
          });
        }
        if (r.uri.path.contains('/exams/')) {
          return (
            status: restStatus,
            body: restStatus == 200
                ? {
                    'examsFuture': [restExam(1, '2026-11-20T08:00:00')],
                  }
                : {'errors': 'no'},
          );
        }
        return rpc({'token': 't'});
      };
      Future<List<ExamItem>> load() => api.exams(
        host: host,
        school: schoolName,
        auth: creds,
        target: const TimetableTarget(ElementType.student, 7),
        start: DateTime(2026, 11, 1),
        end: DateTime(2026, 11, 30),
      );
      int restCalls() =>
          adapter.requests.where((r) => r.uri.path.contains('/exams/')).length;

      expect((await load()).single.examType, 'Schularbeit');
      restStatus = 500;
      expect((await load()).single.examType, '');
      restStatus = 200;
      expect((await load()).single.examType, 'Schularbeit');

      // A fresh session where both endpoints fail: not asked again at once.
      api = UntisApiImpl(dio: Dio()..httpClientAdapter = adapter);
      restStatus = 500;
      await load();
      final calls = restCalls();
      restStatus = 200;
      expect((await load()).single.examType, '');
      expect(restCalls(), calls);
    });
  });

  group('absences', () {
    final absencesResult = {
      'absences': [
        {
          'id': 1,
          'startDateTime': '2026-10-01T08:00',
          'endDateTime': '2026-10-01T13:00',
          'excused': true,
          'absenceReasonId': 1,
          'absenceReason': '',
          'excuse': {'excuseStatusId': 5},
        },
      ],
    };
    final masterData = {
      'timeStamp': 1,
      'absenceReasons': [
        {'id': 1, 'name': 'K', 'longName': 'Illness', 'active': false},
      ],
      'excuseStatuses': [
        {'id': 5, 'name': 'e', 'longName': 'excused', 'excused': true},
      ],
    };

    test('params and names resolved from login master data', () async {
      handler = (r) => switch (r.rpcMethod) {
        'getAppSharedSecret' => rpc('SECRET'),
        'getUserData2017' => rpc({
          'masterData': masterData,
          'userData': {'elemType': 'STUDENT', 'elemId': 7},
        }),
        _ => rpc(absencesResult),
      };
      await api.login(school: school, username: 'max', passwordOrKey: 'pw');
      final items = await api.absences(
        host: host,
        school: schoolName,
        auth: creds,
        start: DateTime(2026, 9, 1),
        end: DateTime(2026, 11, 10),
      );
      final p = adapter.requests.last.params!;
      expect(adapter.requests.last.rpcMethod, 'getStudentAbsences2017');
      expect(p['startDate'], '2026-09-01');
      expect(p['endDate'], '2026-11-10');
      expect(p['includeExcused'], isTrue);
      expect(p['includeUnExcused'], isTrue);
      expect(items.single.reason, 'Illness');
      expect(items.single.excuseStatus, 'excused');
      expect(rpcCalls().where((m) => m == 'getUserData2017'), hasLength(1));
    });

    test('loads lookups once when not seen this session', () async {
      handler = (r) => switch (r.rpcMethod) {
        'getUserData2017' => rpc({'masterData': masterData}),
        _ => rpc(absencesResult),
      };
      for (var i = 0; i < 2; i++) {
        final items = await api.absences(
          host: host,
          school: schoolName,
          auth: creds,
          start: DateTime(2026, 9, 1),
          end: DateTime(2026, 11, 10),
        );
        expect(items.single.reason, 'Illness');
      }
      expect(rpcCalls(), [
        'getStudentAbsences2017',
        'getUserData2017',
        'getStudentAbsences2017',
      ]);
      final lookups = await api.absenceLookups(
        host: host,
        school: schoolName,
        auth: creds,
      );
      expect(lookups.statuses, {5: 'excused'});
    });
  });

  group('REST inbox', () {
    Resp token(Req r) => rpc({'token': 'jwt-1'});

    test('bearer token, merged lists, debug log', () async {
      handler = (r) => r.rpcMethod == 'getAuthToken'
          ? token(r)
          : (
              status: 200,
              body: {
                'incomingMessages': [
                  {
                    'id': 1,
                    'subject': 'Old',
                    'sentDateTime': '2026-11-01T08:00:00',
                  },
                ],
                'readConfirmationMessages': [
                  {
                    'id': 2,
                    'subject': 'New',
                    'sentDateTime': '2026-11-08T08:00:00',
                  },
                ],
              },
            );
      final items = await api.inbox(
        host: host,
        school: schoolName,
        auth: creds,
      );
      expect(items.map((m) => m.subject), ['New', 'Old']);
      final get = adapter.requests.last;
      expect(get.httpMethod, 'GET');
      expect(
        get.uri.toString(),
        'https://$host/WebUntis/api/rest/view/v1/messages',
      );
      expect(get.headers['Authorization'], 'Bearer jwt-1');
      expect(
        api.debugLog.last.method,
        allOf(contains('REST messages'), contains('HTTP 200')),
      );
      expect(api.debugLog.last.json, contains('incomingMessages'));

      // Token is cached for the detail call.
      handler = (r) => (
        status: 200,
        body: {'id': 2, 'subject': 'New', 'content': '<p>Hi</p>'},
      );
      final d = await api.inboxMessage(
        host: host,
        school: schoolName,
        auth: creds,
        id: 2,
      );
      expect(d.bodyHtml, '<p>Hi</p>');
      expect(
        adapter.requests.last.uri.path,
        '/WebUntis/api/rest/view/v1/messages/2',
      );
      expect(rpcCalls().where((m) => m == 'getAuthToken'), hasLength(1));
    });

    test('403 maps to noRight with the server message', () async {
      handler = (r) => r.rpcMethod == 'getAuthToken'
          ? token(r)
          : (
              status: 403,
              body: {'errorCode': 'FORBIDDEN', 'errorMessage': 'Not allowed'},
            );
      await expectLater(
        api.inbox(host: host, school: schoolName, auth: creds),
        throwsA(
          isA<UntisException>()
              .having((e) => e.code, 'code', UntisException.noRight)
              .having((e) => e.message, 'message', 'Not allowed'),
        ),
      );
    });

    test('404 maps to -1 (not a network error)', () async {
      handler = (r) => r.rpcMethod == 'getAuthToken'
          ? token(r)
          : (
              status: 404,
              body: {
                'errorCode': 'NOT_FOUND',
                'requestId': 'abc',
                'validationErrors': [],
              },
            );
      await expectLater(
        api.inboxMessage(host: host, school: schoolName, auth: creds, id: 5),
        throwsA(
          isA<UntisException>()
              .having((e) => e.code, 'code', -1)
              .having((e) => e.message, 'message', 'NOT_FOUND'),
        ),
      );
    });

    test('401 refreshes the token and retries once', () async {
      var tokens = 0;
      handler = (r) {
        if (r.rpcMethod == 'getAuthToken') {
          return rpc({'token': 'jwt-${++tokens}'});
        }
        return r.headers['Authorization'] == 'Bearer jwt-1'
            ? (status: 401, body: '')
            : (status: 200, body: {'incomingMessages': []});
      };
      expect(
        await api.inbox(host: host, school: schoolName, auth: creds),
        isEmpty,
      );
      expect(tokens, 2);
    });
  });
}
