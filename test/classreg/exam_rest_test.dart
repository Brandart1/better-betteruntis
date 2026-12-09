// The REST exam calls of teachers (wizard, create, list, delete): parsers,
// request body and requests. The wizard answer below is written from the
// shapes in docs/API.md "Exams (teachers)", not captured from a server.
import 'dart:convert';

import 'package:better_betteruntis/api/exam_rest_parsers.dart';
import 'package:better_betteruntis/api/untis_api_impl.dart';
import 'package:better_betteruntis/core/interfaces.dart';
import 'package:better_betteruntis/core/teacher_tools.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../api/absence_report_api_test.dart' show Adapter, Req, Resp, ok, rpc;

const creds = UntisCredentials.user('teacher', 'JBSWY3DPEHPK3PXP');

Map<String, Object?> ref(int id, String name) => {
  'id': id,
  'displayName': name,
  'shortName': name,
  'longName': name,
};

Map<String, Object?> wizardJson() => {
  'exam': {
    'examId': -1,
    'examName': 'Maths',
    'examText': '',
    'examStart': '2026-12-14T08:00:00',
    'examEnd': '2026-12-14T08:50:00',
    'examType': {'id': -1, 'displayName': ''},
    'subject': ref(21, 'M'),
    'classes': [ref(1, '9b')],
    'teachers': [ref(11, 'ABC')],
    'rooms': [ref(33, 'R1')],
    'students': [
      {...ref(345, 'Doe J'), 'gradeProtection': false},
      ref(346, 'Roe R'),
    ],
    'invigilators': [
      {
        'start': '2026-12-14T08:00:00',
        'end': '2026-12-14T08:50:00',
        'teachers': [ref(11, 'ABC')],
      },
    ],
    'examBookedUser': ref(99, 'user'),
    'examModifiedUser': ref(99, 'user'),
    'someFutureField': {'keep': 'me'},
  },
  'examTypes': [
    {'id': 3, 'displayName': 'Test', 'gradingScaleId': 1},
    {'id': 4, 'displayName': 'Schularbeit', 'gradingScaleId': 2},
  ],
  'rooms': [
    {
      ...ref(33, 'R1'),
      'building': {'displayName': 'Main'},
    },
    ref(34, 'R2'),
  ],
  'students': [
    {...ref(345, 'Doe J'), 'imageUrl': 'x', 'gender': 'MALE'},
    {...ref(346, 'Roe R'), 'gender': 'FEMALE'},
  ],
  'invigilators': [ref(11, 'ABC'), ref(12, 'DEF')],
  'selectExaminationRoom': true,
  'selectExaminationTeacher': false,
  'hasGrades': false,
  'destroysIndividualAssignments': false,
};

NewExam draft({
  int? typeId = 3,
  DateTime? end,
  List<int>? roomIds,
  List<int> studentIds = const [],
  String name = ' Fractions ',
}) => NewExam(
  periodId: 202612141,
  examTypeId: typeId,
  examType: 'Test',
  name: name,
  text: ' Chapter 3 ',
  start: DateTime(2026, 12, 14, 8),
  end: end ?? DateTime(2026, 12, 14, 8, 50),
  roomIds: roomIds,
  studentIds: studentIds,
);

void main() {
  group('wizard parser', () {
    test('types, rooms, pupils, invigilators, flags; raw kept', () {
      final w = parseExamWizard(wizardJson());
      expect(
        [for (final t in w.examTypes) t.displayName],
        ['Test', 'Schularbeit'],
      );
      expect(w.examTypes.first.raw['gradingScaleId'], 1);
      expect([for (final r in w.rooms) r.id], [33, 34]);
      expect(w.rooms.first.raw['building'], {'displayName': 'Main'});
      expect([for (final s in w.students) s.displayName], ['Doe J', 'Roe R']);
      expect([for (final i in w.invigilators) i.id], [11, 12]);
      expect(w.selectRoom, isTrue);
      expect(w.selectTeacher, isFalse);
      expect(w.exam['someFutureField'], {'keep': 'me'});
      expect(w.exam['examName'], 'Maths');
    });

    test('an empty or odd answer gives an empty wizard', () {
      final w = parseExamWizard(<String, Object?>{});
      expect(w.exam, isEmpty);
      expect(w.examTypes, isEmpty);
      expect(w.selectRoom, isFalse);
      expect(parseExamWizard('x').rooms, isEmpty);
    });
  });

  group('create body', () {
    final wizard = parseExamWizard(wizardJson());

    test('wizard exam kept, overrides applied', () {
      final b = examCreateBody(wizard, draft());
      expect(b['examId'], -1);
      expect(b['examName'], 'Fractions');
      expect(b['examText'], 'Chapter 3');
      expect(b['examStart'], '2026-12-14T08:00:00');
      expect(b['examEnd'], '2026-12-14T08:50:00');
      // The full chosen element, as received.
      expect(b['examType'], {
        'id': 3,
        'displayName': 'Test',
        'gradingScaleId': 1,
      });
      expect(b['exported'], false);
      expect(b['deleted'], false);
      expect(b['isUntisExam'], false);
      // Untouched fields stay as the wizard gave them (no invented users).
      expect(b['someFutureField'], {'keep': 'me'});
      expect(b['subject'], ref(21, 'M'));
      expect(b['examBookedUser'], ref(99, 'user'));
      expect(b['examModifiedUser'], ref(99, 'user'));
      expect(b['rooms'], wizard.exam['rooms']);
      expect(b['students'], wizard.exam['students']);
      expect(b['invigilators'], wizard.exam['invigilators']);
      expect(jsonEncode(b), isNot(contains('null')));
    });

    test('the wizard exam itself is not changed', () {
      examCreateBody(wizard, draft());
      expect(wizard.exam['examId'], -1);
      expect(wizard.exam['examName'], 'Maths');
    });

    test('no name: the wizard name (the subject)', () {
      expect(examCreateBody(wizard, draft(name: ''))['examName'], 'Maths');
    });

    test('rooms and pupils chosen: wizard elements, in the website shape', () {
      final b = examCreateBody(
        wizard,
        draft(roomIds: const [34], studentIds: const [346]),
      );
      expect(b['rooms'], [ref(34, 'R2')]);
      expect(b['students'], [ref(346, 'Roe R')]);
      // A room the wizard doesn't list: a bare reference with the id.
      final other = examCreateBody(wizard, draft(roomIds: const [99]));
      expect((other['rooms'] as List).single['id'], 99);
      // No room at all.
      expect(
        examCreateBody(wizard, draft(roomIds: const []))['rooms'],
        isEmpty,
      );
    });

    test('invigilators cover a changed time without gaps', () {
      final b = examCreateBody(
        wizard,
        draft(end: DateTime(2026, 12, 14, 9, 40)),
      );
      expect(b['invigilators'], [
        {
          'start': '2026-12-14T08:00:00',
          'end': '2026-12-14T09:40:00',
          'teachers': [ref(11, 'ABC')],
        },
      ]);
    });

    test('no types in the wizard: the "none" element with the typed name', () {
      final b = examCreateBody(
        parseExamWizard({'exam': wizard.exam}),
        draft(typeId: null),
      );
      expect((b['examType'] as Map)['id'], -1);
      expect((b['examType'] as Map)['displayName'], 'Test');
    });
  });

  group('errors', () {
    test('validation errors: the messages, joined, no duplicates', () {
      expect(
        examErrorMessage({
          'errorCode': 'VALIDATION_ERROR',
          'validationErrors': [
            {'path': 'exam.students', 'errorMessage': 'Pupil has an exam'},
            {'path': 'exam', 'errorMessage': 'Room is taken'},
            {'path': 'exam', 'errorMessage': 'Room is taken'},
          ],
        }),
        'Pupil has an exam\nRoom is taken',
      );
    });

    test('other errors: errorMessage', () {
      expect(
        examErrorMessage({'errorCode': 'X', 'errorMessage': 'Nope'}),
        'Nope',
      );
      expect(examErrorMessage(null), isNull);
    });
  });

  group('list', () {
    test('exams with their rights, in time order, deleted left out', () {
      final list = parseTeacherExams({
        'exams': [
          {
            'examId': 2,
            'examName': 'B',
            'examType': {'displayName': 'Test'},
            'subject': {'displayName': 'Maths'},
            'classes': [
              {'displayName': '9b'},
            ],
            'examStart': '2026-12-15T08:00:00',
            'examEnd': '2026-12-15T08:50:00',
            'canDelete': true,
          },
          {'examId': 1, 'examStart': '2026-12-14T08:00:00', 'canEdit': true},
          {'examId': 3, 'deleted': true},
          {'examName': 'no id'},
        ],
      });
      expect([for (final e in list) e.examId], [1, 2]);
      expect(list.last.typeName, 'Test');
      expect(list.last.classNames, ['9b']);
      expect(list.last.start, DateTime(2026, 12, 15, 8));
      expect(list.last.canDelete, isTrue);
      expect(list.first.canDelete, isFalse);
      expect(parseTeacherExams(null), isEmpty);
    });
  });

  group('requests', () {
    late Adapter adapter;
    late UntisApiImpl api;
    late Resp Function(Req r) handler;

    setUp(() {
      handler = (_) => rpc({});
      adapter = Adapter((r) => handler(r));
      api = UntisApiImpl(dio: Dio()..httpClientAdapter = adapter);
    });

    Resp withToken(Req r, Resp Function() answer) =>
        r.json?['method'] == 'getAuthToken' ? rpc({'token': 'jwt'}) : answer();

    Req last() => adapter.requests.last;

    test('wizard: GET with period, start and end, bearer token', () async {
      handler = (r) => withToken(r, () => ok(wizardJson()));
      final w = await api.examWizard(
        host: 'h',
        school: 's',
        auth: creds,
        periodId: 202612141,
        start: DateTime(2026, 12, 14, 8),
        end: DateTime(2026, 12, 14, 8, 50),
      );
      expect(w.examTypes, hasLength(2));
      expect(last().method, 'GET');
      expect(
        last().uri.path,
        '/WebUntis/api/rest/view/v1/exams/wizard-for-period',
      );
      expect(last().uri.queryParameters, {
        'period': '202612141',
        'start': '2026-12-14T08:00:00',
        'end': '2026-12-14T08:50:00',
      });
      expect(last().headers['Authorization'], 'Bearer jwt');
      final log = api.debugLog.map((e) => e.method).toList();
      expect(log, contains('REST exams wizard [HTTP 200]'));
    });

    test('create: POST the body, logged without the token', () async {
      handler = (r) => withToken(r, () => ok({'examId': 7}));
      final wizard = parseExamWizard(wizardJson());
      final exam = draft(roomIds: const [34]);
      await api.createExam(
        host: 'h',
        school: 's',
        auth: creds,
        wizard: wizard,
        exam: exam,
      );
      expect(last().method, 'POST');
      expect(last().uri.path, '/WebUntis/api/rest/view/v1/exams');
      expect(last().json, examCreateBody(wizard, exam));
      final logged = api.debugLog.firstWhere(
        (e) => e.method == 'REST exams request body',
      );
      expect(jsonDecode(logged.json), examCreateBody(wizard, exam));
      expect(api.debugLog.map((e) => e.json).join(), isNot(contains('jwt')));
      // The old guessed endpoints are gone.
      expect(
        adapter.requests.where(
          (r) =>
              r.uri.path == '/WebUntis/api/exams' ||
              r.uri.path.contains('classreg/exams'),
        ),
        isEmpty,
      );
    });

    test('create: HTTP 400 validation errors are shown, joined', () async {
      handler = (r) => withToken(
        r,
        () => (
          status: 400,
          body: {
            'errorCode': 'VALIDATION_ERROR',
            'validationErrors': [
              {'path': 'exam.students[0]', 'errorMessage': 'Doe J has a test'},
              {'path': 'exam', 'errorMessage': 'Too many exams'},
            ],
          },
          headers: const <String, List<String>>{},
        ),
      );
      await expectLater(
        api.createExam(
          host: 'h',
          school: 's',
          auth: creds,
          wizard: parseExamWizard(wizardJson()),
          exam: draft(),
        ),
        throwsA(
          isA<UntisException>().having(
            (e) => e.message,
            'message',
            'Doe J has a test\nToo many exams',
          ),
        ),
      );
    });

    test(
      'create: HTTP 403 is "not allowed"; other errors their message',
      () async {
        handler = (r) =>
            withToken(r, () => (status: 403, body: '', headers: const {}));
        await expectLater(
          api.createExam(
            host: 'h',
            school: 's',
            auth: creds,
            wizard: parseExamWizard(wizardJson()),
            exam: draft(),
          ),
          throwsA(
            isA<UntisException>()
                .having((e) => e.code, 'code', UntisException.noRight)
                .having((e) => e.message, 'message', contains("doesn't allow")),
          ),
        );
        handler = (r) => withToken(
          r,
          () => (
            status: 500,
            body: {'errorCode': 'ERR', 'errorMessage': 'Boom'},
            headers: const <String, List<String>>{},
          ),
        );
        await expectLater(
          api.createExam(
            host: 'h',
            school: 's',
            auth: creds,
            wizard: parseExamWizard(wizardJson()),
            exam: draft(),
          ),
          throwsA(
            isA<UntisException>().having((e) => e.message, 'message', 'Boom'),
          ),
        );
      },
    );

    test('list: GET with start, end and teacher', () async {
      handler = (r) => withToken(
        r,
        () => ok({
          'exams': [
            {'examId': 5, 'examName': 'A', 'canDelete': true},
          ],
        }),
      );
      final list = await api.teacherExams(
        host: 'h',
        school: 's',
        auth: creds,
        start: DateTime(2026, 12, 1),
        end: DateTime(2027, 1, 31),
        teacherId: 11,
      );
      expect(list.single.examId, 5);
      expect(last().uri.path, '/WebUntis/api/rest/view/v1/exams');
      expect(last().uri.queryParameters, {
        'start': '2026-12-01',
        'end': '2027-01-31',
        'teacher': '11',
      });
    });

    test('delete: DELETE view/v1/exams/{id}', () async {
      handler = (r) =>
          withToken(r, () => (status: 204, body: '', headers: const {}));
      await api.deleteExam(host: 'h', school: 's', auth: creds, examId: 5);
      expect(last().method, 'DELETE');
      expect(last().uri.path, '/WebUntis/api/rest/view/v1/exams/5');
      handler = (r) =>
          withToken(r, () => (status: 403, body: '', headers: const {}));
      await expectLater(
        api.deleteExam(host: 'h', school: 's', auth: creds, examId: 5),
        throwsA(isA<UntisException>()),
      );
    });
  });
}
