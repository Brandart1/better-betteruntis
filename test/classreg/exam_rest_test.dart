// The REST exam calls of teachers (wizard, create, list, delete): parsers,
// request body and requests. The wizard answer below is written from the
// shapes in docs/API.md "Exams (teachers)", not captured from a server.
import 'dart:convert';

import 'package:better_betteruntis/api/exam_rest_parsers.dart';
import 'package:better_betteruntis/api/untis_api_impl.dart';
import 'package:better_betteruntis/core/exam_grades.dart';
import 'package:better_betteruntis/core/interfaces.dart';
import 'package:better_betteruntis/core/teacher_tools.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_untis_server.dart' show Adapter, Req, Resp, ok, rpc;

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

Map<String, Object?> formJson() {
  final w = wizardJson();
  return {
    ...w,
    'exam': {
      ...(w['exam']! as Map<String, Object?>),
      'examId': 77,
      'examType': {'id': 3, 'displayName': 'Test', 'gradingScaleId': 1},
      'exported': true,
      'isUntisExam': false,
      'examReturned': '2026-12-20T10:00:00',
      'examReturnedUser': ref(5, 'Teach'),
      'gradingScale': ref(1, 'Noten'),
    },
    'users': [ref(5, 'Teach'), ref(6, 'Other')],
    'gradingScales': [ref(1, 'Noten'), ref(2, 'Punkte')],
  };
}

Map<String, Object?> gradesJson() => {
  'studentGrades': [
    {'student': ref(345, 'Doe J'), 'grade': ref(2, '2'), 'note': 'good'},
    {
      'student': {'id': 346},
    },
  ],
  'examStatistics': {
    'grades': [
      {'id': 1, 'displayName': '1', 'weight': 1},
      {'id': 2, 'displayName': '2', 'weight': 2},
      {'id': 3, 'displayName': '3', 'weight': 3},
    ],
    'numParticipants': 2,
    'someStat': 'kept',
  },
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
      // Untouched fields stay as the wizard gave them.
      expect(b['someFutureField'], {'keep': 'me'});
      expect(b['subject'], ref(21, 'M'));
      // The users are the signed-in user, like the website; without one
      // the website's "nobody" (id -1), never null (the server refuses a
      // null examBookedUser).
      expect(b['examBookedUser'], examUser(null, ''));
      expect(b['examModifiedUser'], examUser(null, ''));
      expect(b['rooms'], wizard.exam['rooms']);
      expect(b['students'], wizard.exam['students']);
      expect(b['invigilators'], wizard.exam['invigilators']);
      expect(jsonEncode(b), isNot(contains('null')));
    });

    test('the signed-in user is booked and modified by', () {
      final me = examUser(42, 'mrs.x');
      final b = examCreateBody(wizard, draft(), user: me);
      expect(b['examBookedUser'], {
        'id': 42,
        'displayName': 'mrs.x',
        'shortName': 'mrs.x',
        'longName': 'mrs.x',
      });
      expect(b['examModifiedUser'], me);
      final logged = examBodyForLog(b);
      expect(jsonEncode(logged), isNot(contains('mrs.x')));
      expect((logged['examBookedUser']! as Map)['id'], 42);
      expect(logged['examName'], b['examName']);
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

  group('edit body', () {
    final form = parseExamEditForm(formJson());

    ExamEdit edit({
      int? typeId,
      String name = ' Fractions 2 ',
      DateTime? end,
      List<int>? roomIds,
    }) => ExamEdit(
      examTypeId: typeId,
      name: name,
      text: ' New text ',
      start: DateTime(2026, 12, 14, 8),
      end: end ?? DateTime(2026, 12, 14, 8, 50),
      roomIds: roomIds,
    );

    test('the form: users, scales, exam id, raw exam', () {
      expect(form.examId, 77);
      expect([for (final u in form.users) u.id], [5, 6]);
      expect([for (final s in form.gradingScales) s.id], [1, 2]);
      expect(form.wizard.examTypes, hasLength(2));
      expect(parseExamEditForm(null).examId, isNull);
    });

    test('real id and untouched fields stay as received', () {
      final b = examUpdateBody(form, edit());
      expect(b['examId'], 77);
      expect(b['examName'], 'Fractions 2');
      expect(b['examText'], 'New text');
      expect(b['examStart'], '2026-12-14T08:00:00');
      expect(b['examEnd'], '2026-12-14T08:50:00');
      expect(b['exported'], true);
      expect(b['examReturned'], '2026-12-20T10:00:00');
      expect(b['examReturnedUser'], ref(5, 'Teach'));
      expect(b['gradingScale'], ref(1, 'Noten'));
      expect(b['someFutureField'], {'keep': 'me'});
      expect(b['students'], form.exam['students']);
      // No type chosen / no rooms chosen / same time: as received.
      expect(b['examType'], form.exam['examType']);
      expect(b['rooms'], form.exam['rooms']);
      expect(b['invigilators'], form.exam['invigilators']);
      expect(b['isUntisExam'], form.exam['isUntisExam']);
      expect(jsonEncode(b), isNot(contains('null')));
      // Booked by stays; modified by is the signed-in user.
      expect(b['examBookedUser'], form.exam['examBookedUser']);
      final mine = examUpdateBody(form, edit(), user: examUser(42, 'mrs.x'));
      expect(mine['examModifiedUser'], examUser(42, 'mrs.x'));
      expect(mine['examBookedUser'], form.exam['examBookedUser']);
    });

    test('type, rooms and a changed time', () {
      final b = examUpdateBody(
        form,
        edit(
          typeId: 4,
          roomIds: const [34],
          end: DateTime(2026, 12, 14, 9, 40),
        ),
      );
      expect((b['examType'] as Map)['gradingScaleId'], 2);
      expect(b['rooms'], [ref(34, 'R2')]);
      expect(b['invigilators'], [
        {
          'start': '2026-12-14T08:00:00',
          'end': '2026-12-14T09:40:00',
          'teachers': [ref(11, 'ABC')],
        },
      ]);
      // The form's exam itself is not changed.
      expect(form.exam['examName'], 'Maths');
      expect(examUpdateBody(form, edit(name: ''))['examName'], 'Maths');
    });
  });

  group('exam grades', () {
    final grades = parseExamGrades(gradesJson());

    test('parser: pupils, grades, notes; names from the exam', () {
      expect([for (final o in grades.options) o.displayName], ['1', '2', '3']);
      expect(grades.options.last.weight, 3);
      expect([for (final e in grades.entries) e.studentId], [345, 346]);
      expect(grades.entries.first.gradeId, 2);
      expect(grades.entries.first.note, 'good');
      expect(grades.entries.last.gradeId, isNull);
      expect(grades.entries.first.name, 'Doe J');
      // The second pupil has no name in the answer: from the exam's list.
      expect(grades.entries.last.name, '');
      final named = parseExamGrades(
        gradesJson(),
        examStudents: [ref(346, 'Roe R'), ref(347, 'Poe P')],
      );
      expect(
        [for (final e in named.entries) e.name],
        ['Doe J', 'Roe R', 'Poe P'],
      );
      // A pupil the answer lacks is listed without a grade.
      expect(named.entries.last.gradeId, isNull);
      expect(named.entries.last.student['id'], 347);
      expect(grades.statistics['numParticipants'], 2);
      expect(grades.hasScale, isTrue);
      expect(parseExamGrades(null).hasScale, isFalse);
      expect(parseExamGrades({'studentGrades': 'x'}).entries, isEmpty);
    });

    test('body: every pupil, placeholder, statistics recomputed', () {
      final entries = [
        grades.entries.first.withGrade(1).withNote('very good'),
        grades.entries.last.withGrade(3),
        const ExamGradeEntry(studentId: 348, name: 'No P'),
      ];
      final b = examGradesBody(grades, entries);
      final rows = b['studentGrades'] as List;
      expect(rows, hasLength(3));
      expect(rows[0], {
        'student': ref(345, 'Doe J'),
        'grade': ref(1, '1'),
        'note': 'very good',
      });
      expect((rows[1] as Map)['grade'], ref(3, '3'));
      expect((rows[2] as Map)['grade'], {
        'id': -1,
        'displayName': '',
        'shortName': '',
        'longName': '',
      });
      expect((rows[2] as Map)['student'], {'id': 348, 'displayName': 'No P'});
      final s = b['examStatistics'] as Map;
      // (1 + 3) / 2
      expect(s['averageGrade'], 2.0);
      expect(s['numParticipantsWithGrade'], 2);
      expect(s['numParticipants'], 2);
      expect(s['someStat'], 'kept');
      expect(s['countPerGrade'], [
        {'count': 1, 'grade': ref(1, '1')},
        {'count': 1, 'grade': ref(3, '3')},
      ]);
    });

    test('statistics: rounded to 2 decimals, none without grades', () {
      final three = examGradesBody(grades, [
        grades.entries.first.withGrade(1),
        grades.entries.first.withGrade(1),
        grades.entries.last.withGrade(2),
      ]);
      expect((three['examStatistics'] as Map)['averageGrade'], 1.33);
      final none = examGradesBody(grades, [
        grades.entries.first.withGrade(null),
      ]);
      final s = none['examStatistics'] as Map;
      expect(s.containsKey('averageGrade'), isFalse);
      expect(s['numParticipantsWithGrade'], 0);
      expect(s['countPerGrade'], isEmpty);
    });

    test('list: rights and grading scale', () {
      final list = parseTeacherExams({
        'exams': [
          {
            'examId': 1,
            'canReadGrades': true,
            'canWriteGrades': true,
            'gradingScale': {'id': 2},
          },
          {
            'examId': 2,
            'gradingScale': {'id': -1},
          },
          {'examId': 3},
        ],
      });
      expect(list[0].canReadGrades, isTrue);
      expect(list[0].canWriteGrades, isTrue);
      expect(list[0].hasGradingScale, isTrue);
      expect(list[1].hasGradingScale, isFalse);
      expect(list[2].canReadGrades, isFalse);
      expect(list[2].gradingScaleId, isNull);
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

    test('create: user id and name come from the token claims', () async {
      String b64(Object o) =>
          base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
      final jwt =
          '${b64({'alg': 'none'})}.'
          '${b64({'user_id': 42, 'username': 'mrs.x', 'person_id': 7})}.sig';
      handler = (r) => r.json?['method'] == 'getAuthToken'
          ? rpc({'token': jwt})
          : ok({'examId': 7});
      await api.createExam(
        host: 'h',
        school: 's',
        auth: creds,
        wizard: parseExamWizard(wizardJson()),
        exam: draft(),
      );
      expect(last().json!['examBookedUser'], examUser(42, 'mrs.x'));
      expect(last().json!['examModifiedUser'], examUser(42, 'mrs.x'));
      expect(api.debugLog.map((e) => e.json).join(), isNot(contains('mrs.x')));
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
      // The token isn't a readable JWT here: id -1 and the login name.
      final sent = examCreateBody(
        wizard,
        exam,
        user: examUser(null, creds.username),
      );
      expect(last().json, sent);
      final logged = api.debugLog.firstWhere(
        (e) => e.method == 'REST exams request body',
      );
      expect(jsonDecode(logged.json), examBodyForLog(sent));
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

    test('form: GET exams/{id}/form, logged', () async {
      handler = (r) => withToken(r, () => ok(formJson()));
      final f = await api.examForm(
        host: 'h',
        school: 's',
        auth: creds,
        examId: 77,
      );
      expect(f.examId, 77);
      expect(f.gradingScales, hasLength(2));
      expect(last().method, 'GET');
      expect(last().uri.path, '/WebUntis/api/rest/view/v1/exams/77/form');
      expect(
        api.debugLog.map((e) => e.method),
        contains('REST exams form [HTTP 200]'),
      );
    });

    test('update: PUT the body with the real id; 400 messages shown', () async {
      handler = (r) =>
          withToken(r, () => (status: 204, body: '', headers: const {}));
      final form = parseExamEditForm(formJson());
      final edit = ExamEdit(
        name: 'Fractions 2',
        start: DateTime(2026, 12, 14, 8),
        end: DateTime(2026, 12, 14, 9, 40),
        roomIds: const [34],
      );
      await api.updateExam(
        host: 'h',
        school: 's',
        auth: creds,
        form: form,
        edit: edit,
      );
      expect(last().method, 'PUT');
      expect(last().uri.path, '/WebUntis/api/rest/view/v1/exams');
      expect(
        last().json,
        examUpdateBody(form, edit, user: examUser(null, creds.username)),
      );
      expect(last().json!['examId'], 77);
      expect(
        api.debugLog.map((e) => e.method),
        containsAll([
          'REST exams update request body',
          'REST exams update [HTTP 204]',
        ]),
      );
      expect(api.debugLog.map((e) => e.json).join(), isNot(contains('jwt')));
      handler = (r) => withToken(
        r,
        () => (
          status: 400,
          body: {
            'validationErrors': [
              {'path': 'exam', 'errorMessage': 'Room is taken'},
            ],
          },
          headers: const <String, List<String>>{},
        ),
      );
      await expectLater(
        api.updateExam(
          host: 'h',
          school: 's',
          auth: creds,
          form: form,
          edit: edit,
        ),
        throwsA(
          isA<UntisException>().having(
            (e) => e.message,
            'message',
            'Room is taken',
          ),
        ),
      );
    });

    test('grades: GET exam-grades, names from the exam', () async {
      handler = (r) => withToken(r, () {
        if (r.uri.path.endsWith('/exams/77')) {
          return ok({
            'students': [ref(345, 'Doe J'), ref(346, 'Roe R')],
          });
        }
        return ok(gradesJson());
      });
      final g = await api.examGrades(
        host: 'h',
        school: 's',
        auth: creds,
        examId: 77,
      );
      expect([for (final e in g.entries) e.name], ['Doe J', 'Roe R']);
      final grades = adapter.requests.firstWhere(
        (r) => r.uri.path.endsWith('/exam-grades'),
      );
      expect(grades.method, 'GET');
      expect(grades.uri.queryParameters, {'exam': '77'});
      expect(
        api.debugLog.map((e) => e.method),
        contains('REST exam grades [HTTP 200]'),
      );
    });

    test('grades: PATCH exam-grades with the statistics', () async {
      handler = (r) =>
          withToken(r, () => (status: 204, body: '', headers: const {}));
      final g = parseExamGrades(gradesJson());
      final entries = [g.entries.first.withGrade(1), g.entries.last];
      await api.saveExamGrades(
        host: 'h',
        school: 's',
        auth: creds,
        examId: 77,
        grades: g,
        entries: entries,
      );
      expect(last().method, 'PATCH');
      expect(last().uri.path, '/WebUntis/api/rest/view/v1/exam-grades');
      expect(last().uri.queryParameters, {'exam': '77'});
      expect(last().json, examGradesBody(g, entries));
      expect(
        api.debugLog.map((e) => e.method),
        containsAll([
          'REST exam grades save request body',
          'REST exam grades save [HTTP 204]',
        ]),
      );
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
