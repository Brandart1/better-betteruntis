import 'dart:convert';

import 'package:better_betteruntis/api/grade_parsers.dart';
import 'package:better_betteruntis/api/untis_api_impl.dart';
import 'package:better_betteruntis/core/grades.dart';
import 'package:better_betteruntis/core/interfaces.dart';
import 'package:better_betteruntis/data/grades_repository_impl.dart';
import 'package:better_betteruntis/dev/fake_accounts.dart';
import 'package:better_betteruntis/ui/classreg/grades_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../api/absence_report_api_test.dart' show Adapter, Req, Resp, ok, rpc;
import 'class_register_test.dart' show teacherAccount;

const creds = UntisCredentials.user('teacher', 'JBSWY3DPEHPK3PXP');
const host = 'demo.webuntis.com';
const school = 'demo school';

const metaJson = {
  'data': {
    'schoolyear': {
      'id': 9,
      'name': '2026/27',
      'semesters': [
        {'id': 91, 'name': '1. Semester'},
        {'id': 92, 'name': '2. Semester'},
      ],
    },
    'lesson': {'id': 789, 'text': '9b - M'},
    'hasGradingModel': true,
    'canCreateGrade': true,
    'canWriteGrade': false,
    'canDeleteGrade': true,
  },
};

const dataJson = {
  'data': {
    'rows': [
      {
        'student': {'id': 502, 'name': 'Fischer Jonas'},
        'grades': {
          '0_2_1_0': {
            'id': 31,
            'mark': {'name': '2'},
          },
          '0_2_1_1': {'mark': {}},
        },
      },
      {
        'student': {'id': 501, 'name': 'Bauer Lena'},
        'grades': <String, Object?>{},
      },
      {'student': {}},
    ],
    'gradeColumns': [
      {
        'gradeKey': '0_2_1_0',
        'groupIndex': 0,
        'gradeDate': 20261105,
        'notYetPersisted': false,
        'examType': {'id': 2, 'longname': 'Test'},
        'markSchema': {'id': 1},
      },
      {
        'gradeKey': '0_2_1_1',
        'examType': {'id': 2, 'longname': 'Test'},
        'markSchema': {'id': 1},
        'exam': {'id': 55, 'name': 'Schularbeit 1', 'date': 20261110},
        'notYetPersisted': true,
      },
      {'examType': {}},
    ],
  },
};

const editorJson = {
  'data': {
    'studentName': 'Fischer Jonas',
    'examTypes': [
      {'id': 2, 'name': 'Test', 'markSchemaId': 1},
      {'id': 3, 'name': 'Mitarbeit', 'markSchemaId': -1},
      {'name': 'no id'},
    ],
    'markSchemata': [
      {
        'id': 1,
        'name': 'Noten',
        'marks': [
          {'id': 11, 'name': '1'},
          {'id': 12, 'name': '2'},
        ],
      },
    ],
    'defaultMarkSchemaId': 1,
    'grade': {
      'id': 31,
      'markSchemaId': 1,
      'examTypeId': 2,
      'mark': {'id': 12},
      'text': 'gut',
      'date': 20261105,
    },
  },
};

void main() {
  group('parsers', () {
    test('meta: permissions and terms', () {
      final m = parseGradesMeta(metaJson, lessonId: 1);
      expect(m.lessonId, 789);
      expect(m.lessonText, '9b - M');
      expect(m.canCreate, isTrue);
      expect(m.canWrite, isFalse);
      expect(m.canDelete, isTrue);
      expect(m.terms.map((t) => t.id), [9, 91, 92]);
      final none = parseGradesMeta('junk', lessonId: 5);
      expect(none.lessonId, 5);
      expect(none.canCreate, isFalse);
      expect(none.terms, isEmpty);
    });

    test('matrix: columns, pupils, empty cells dropped', () {
      final b = parseGradeBook(dataJson);
      expect(b.columns.map((c) => c.key), ['0_2_1_0', '0_2_1_1']);
      expect(b.columns[0].date, DateTime(2026, 11, 5));
      expect(b.columns[0].title, 'Test');
      expect(b.columns[1].title, 'Schularbeit 1');
      expect(b.columns[1].examId, 55);
      expect(b.columns[1].date, DateTime(2026, 11, 10));
      expect(b.columns[1].notYetPersisted, isTrue);
      expect(b.rows.map((r) => r.studentId), [502, 501]);
      final jonas = b.rows.first;
      expect(jonas.grades.keys, ['0_2_1_0']);
      expect(jonas.grades['0_2_1_0']!.gradeId, 31);
      expect(jonas.grades['0_2_1_0']!.markName, '2');
      expect(parseGradeBook(null).rows, isEmpty);
    });

    test('editor meta: choices and the grade', () {
      final e = parseGradeEditorMeta(editorJson);
      expect(e.examTypes.map((t) => t.id), [2, 3]);
      expect(e.schema(1)!.marks.map((m) => m.name), ['1', '2']);
      expect(e.grade!.id, 31);
      expect(e.grade!.markId, 12);
      expect(e.grade!.text, 'gut');
      expect(e.grade!.date, DateTime(2026, 11, 5));
      // A new grade: no grade, or id -1.
      expect(parseGradeEditorMeta({'data': {}}).grade, isNull);
      expect(
        parseGradeEditorMeta({
          'data': {
            'grade': {'id': -1},
          },
        }).grade,
        isNull,
      );
    });

    test('dates: number, text, ISO, junk', () {
      expect(parseGradeDate(20261109), DateTime(2026, 11, 9));
      expect(parseGradeDate('20261109'), DateTime(2026, 11, 9));
      expect(parseGradeDate('2026-11-09T08:00:00'), DateTime(2026, 11, 9));
      expect(parseGradeDate(5), isNull);
      expect(parseGradeDate(null), isNull);
    });

    test('request bodies as the website sends them', () {
      final d = GradeDraft(
        studentId: 123,
        lessonId: 789,
        examTypeId: 4,
        markSchemaId: 1,
        markId: 12,
        text: ' ok ',
        date: DateTime(2026, 12, 9),
      );
      expect(gradeSavePayload(d), {
        'gradeId': -1,
        'studentId': 123,
        'lessonId': 789,
        'examId': -1,
        'examTypeId': 4,
        'markSchemaId': 1,
        'markId': 12,
        'text': 'ok',
        'date': 20261209,
      });
      final withPeriod = GradeDraft(
        gradeId: 5,
        studentId: 1,
        lessonId: 2,
        periodId: 456,
        examTypeId: 4,
        markSchemaId: 1,
        markId: 12,
        date: DateTime(2026, 1, 2),
      );
      expect(gradeSavePayload(withPeriod)['periodId'], 456);
      expect(gradeSavePayload(withPeriod)['gradeId'], 5);
      expect(gradeDeletePayload(555), {'gradeId': 555});
      expect(
        gradeEditorQuery(lessonId: 7, studentId: 8),
        'lessonId=7&studentId=8&examId=-1&examTypeId=-1&gradeId=-1'
        '&periodId=-1',
      );
    });

    test('legacy errors are shown', () {
      expect(
        classicErrorMessage({
          'errors': [
            {'title': 'Not allowed'},
          ],
        }),
        'Not allowed',
      );
      expect(classicErrorMessage({'data': {}}), isNull);
      expect(
        () => checkGradeWriteResult({
          'errors': [
            {'message': 'Nope'},
          ],
        }, 'x'),
        throwsA(
          isA<UntisException>().having((e) => e.message, 'message', 'Nope'),
        ),
      );
      expect(
        () => checkGradeWriteResult({'data': null}, 'x'),
        throwsA(isA<UntisException>()),
      );
      checkGradeWriteResult({
        'data': {'id': 1},
      }, 'x');
    });
  });

  group('requests', () {
    late Adapter adapter;
    late UntisApiImpl api;
    late Resp Function(Req r) handler;

    setUp(() {
      handler = (_) => (status: 500, body: '', headers: const {});
      adapter = Adapter((r) => handler(r));
      api = UntisApiImpl(
        dio: Dio()..httpClientAdapter = adapter,
        now: () => DateTime(2026, 12, 9, 12),
      );
    });

    bool isToken(Req r) => r.json?['method'] == 'getAuthToken';
    bool isSession(Req r) => r.json?['method'] == 'getUserData2017';

    Resp session() => (
      status: 200,
      body: {'id': '1', 'jsonrpc': '2.0', 'result': {}},
      headers: {
        'set-cookie': ['JSESSIONID=SESSION-SECRET; Path=/WebUntis; HttpOnly'],
      },
    );

    Resp Function(Req) answering(Resp Function(Req) inner) => (r) {
      if (isToken(r)) return rpc({'token': 't'});
      if (isSession(r)) return session();
      if (r.uri.path == '/WebUntis/api/app/config') {
        return ok({
          'data': {
            'tenantId': 4711,
            'csrfHeader': 'X-CSRF-TOKEN',
            'csrfToken': 'CSRF-SECRET',
          },
        });
      }
      return inner(r);
    };

    test('reads: URLs, session cookie, debug log labels', () async {
      handler = answering(
        (r) => r.uri.path.endsWith('gradesmatrix/meta')
            ? ok(metaJson)
            : r.uri.path.endsWith('gradesmatrix/data')
            ? ok(dataJson)
            : ok(editorJson),
      );
      final meta = await api.gradesMeta(
        host: host,
        school: school,
        auth: creds,
        lessonId: 789,
      );
      expect(meta.canCreate, isTrue);
      final book = await api.gradesData(
        host: host,
        school: school,
        auth: creds,
        lessonId: 789,
        termId: 9,
      );
      expect(book.rows, hasLength(2));
      final editor = await api.gradeEditorMeta(
        host: host,
        school: school,
        auth: creds,
        lessonId: 789,
        studentId: 502,
        gradeId: 31,
        examTypeId: 2,
      );
      expect(editor.grade!.id, 31);

      final gets = adapter.requests
          .where((r) => r.uri.path.contains('/classreg/'))
          .toList();
      expect(gets.map((r) => '${r.method} ${r.uri.path}?${r.uri.query}'), [
        'GET /WebUntis/api/classreg/gradesmatrix/meta?lessonId=789',
        'GET /WebUntis/api/classreg/gradesmatrix/data'
            '?lsId=789&schoolyearOrSemesterId=9',
        'GET /WebUntis/api/classreg/grade/gradeEditor/meta?lessonId=789'
            '&studentId=502&examId=-1&examTypeId=2&gradeId=31&periodId=-1',
      ]);
      expect(
        gets.first.headers['Cookie'],
        contains('JSESSIONID=SESSION-SECRET'),
      );
      expect(gets.first.headers['Authorization'], isNull);
      final labels = api.debugLog.map((e) => e.method).join('\n');
      expect(labels, contains('REST grades meta'));
      expect(labels, contains('REST grades data'));
      expect(labels, contains('REST grades editor'));
    });

    test('POST and DELETE carry the CSRF header; bodies logged without '
        'credentials', () async {
      handler = answering(
        (r) => ok({
          'data': {'id': 1},
        }),
      );
      await api.saveGrade(
        host: host,
        school: school,
        auth: creds,
        draft: GradeDraft(
          studentId: 123,
          lessonId: 789,
          examTypeId: 4,
          markSchemaId: 1,
          markId: 12,
          date: DateTime(2026, 12, 9),
        ),
      );
      await api.deleteGrade(
        host: host,
        school: school,
        auth: creds,
        gradeId: 555,
      );
      final post = adapter.requests.firstWhere(
        (r) => r.method == 'POST' && r.uri.path.endsWith('/grade/grade'),
      );
      final del = adapter.requests.firstWhere((r) => r.method == 'DELETE');
      for (final r in [post, del]) {
        expect(r.uri.path, '/WebUntis/api/classreg/grade/grade');
        expect(r.headers['X-CSRF-TOKEN'], 'CSRF-SECRET');
        expect(r.headers['Tenant-Id'], '4711');
        expect(r.headers['Authorization'], isNull);
      }
      expect(post.json, {
        'gradeId': -1,
        'studentId': 123,
        'lessonId': 789,
        'examId': -1,
        'examTypeId': 4,
        'markSchemaId': 1,
        'markId': 12,
        'text': '',
        'date': 20261209,
      });
      expect(del.json, {'gradeId': 555});
      final log = api.debugLog.map((e) => '${e.method} ${e.json}').join('\n');
      expect(log, contains('REST grades save'));
      expect(log, contains('REST grades delete'));
      expect(log, isNot(contains('CSRF-SECRET')));
      expect(log, isNot(contains('SESSION-SECRET')));
      expect(log, isNot(contains('JBSWY3DPEHPK3PXP')));
    });

    test('403 and 404 on meta say grades are unavailable', () async {
      for (final status in [403, 404]) {
        handler = answering(
          (r) => (status: status, body: '', headers: const {}),
        );
        await expectLater(
          api.gradesMeta(host: host, school: school, auth: creds, lessonId: 1),
          throwsA(
            isA<UntisException>()
                .having((e) => e.code, 'code', UntisException.noRight)
                .having(
                  (e) => e.message,
                  'message',
                  "Grades aren't available for this lesson.",
                ),
          ),
          reason: '$status',
        );
      }
    });

    test('an errors answer on save is thrown with its title', () async {
      handler = answering(
        (r) => ok({
          'errors': [
            {'title': 'Grade is locked'},
          ],
        }),
      );
      await expectLater(
        api.deleteGrade(host: host, school: school, auth: creds, gradeId: 1),
        throwsA(
          isA<UntisException>().having(
            (e) => e.message,
            'message',
            'Grade is locked',
          ),
        ),
      );
    });

    test('an errors answer with HTTP 400 is shown too', () async {
      handler = answering(
        (r) => (
          status: 400,
          body: jsonEncode({
            'errors': [
              {'title': 'Bad mark'},
            ],
          }),
          headers: const {},
        ),
      );
      await expectLater(
        api.deleteGrade(host: host, school: school, auth: creds, gradeId: 1),
        throwsA(
          isA<UntisException>().having((e) => e.message, 'message', 'Bad mark'),
        ),
      );
    });
  });

  group('demo and screen', () {
    late FakeUntisApi api;
    late InMemoryAccountRepository accounts;
    late GradesRepositoryImpl repo;

    setUp(() {
      api = FakeUntisApi(latency: Duration.zero);
      accounts = InMemoryAccountRepository(initial: [teacherAccount()]);
      accounts.secrets['teacher'] = 'S';
      repo = GradesRepositoryImpl(api: api, accounts: accounts);
    });

    test('the demo book lists the pupils; save and delete change it', () async {
      final a = teacherAccount();
      final meta = await repo.meta(a, 1);
      var book = await repo.book(a, 1, meta.schoolyear!.id);
      expect(book.rows.map((r) => r.name).first, 'Bauer Lena');
      final lena = book.rows.first;
      expect(lena.grades, isNotEmpty);
      await repo.save(
        a,
        GradeDraft(
          studentId: lena.studentId,
          lessonId: 1,
          examTypeId: 3,
          markSchemaId: 1,
          markId: 12,
          date: DateTime(2026, 12, 9),
        ),
      );
      book = await repo.book(a, 1, meta.schoolyear!.id);
      expect(book.rows.first.grades.length, lena.grades.length + 1);
      await repo.delete(a, book.rows.first.grades.values.first.gradeId);
      book = await repo.book(a, 1, meta.schoolyear!.id);
      expect(book.rows.first.grades.length, lena.grades.length);
      await expectLater(
        repo.save(
          a,
          GradeDraft(
            studentId: 1,
            lessonId: 1,
            examTypeId: 3,
            markSchemaId: 1,
            markId: -1,
            date: DateTime(2026),
          ),
        ),
        throwsA(isA<UntisException>()),
      );
    });

    Widget app() => ProviderScope(
      overrides: [gradesRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(
        home: GradesScreen(
          account: teacherAccount(),
          lessonId: 1,
          title: '9b Mathematik',
          date: DateTime(2026, 12, 9),
        ),
      ),
    );

    testWidgets('add a grade, then delete one', (t) async {
      await t.pumpWidget(app());
      await t.pumpAndSettle();
      expect(find.text('Bauer Lena'), findsOneWidget);
      // Lena's two demo grades show as chips.
      expect(find.textContaining('Schularbeit'), findsWidgets);

      await t.tap(find.byKey(const ValueKey('grade-add-503')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('grade-type-3')));
      await t.pump();
      await t.tap(find.byKey(const ValueKey('grade-mark-13')));
      await t.pump();
      await t.enterText(find.byKey(const ValueKey('grade-text')), 'Referat');
      await t.tap(find.byKey(const ValueKey('grade-save')));
      await t.pumpAndSettle();

      final saved = api.saveGradeCalls.single;
      expect(saved.studentId, 503);
      expect(saved.lessonId, 1);
      expect(saved.examTypeId, 3);
      expect(saved.markId, 13);
      expect(saved.text, 'Referat');
      expect(saved.gradeId, -1);
      expect(saved.date, DateTime(2026, 12, 9));
      expect(find.text('Grade saved.'), findsOneWidget);

      // Delete Lena's first grade (a chip), with a confirmation.
      final chip = find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key as ValueKey<String>).value.startsWith('grade-70'),
      );
      await t.tap(chip.first);
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('grade-action-delete')));
      await t.pumpAndSettle();
      expect(api.deleteGradeCalls, isEmpty);
      await t.tap(find.byKey(const ValueKey('grade-delete-confirm')));
      await t.pumpAndSettle();
      expect(api.deleteGradeCalls, hasLength(1));
    });

    testWidgets('no create / write / delete right hides the actions', (
      t,
    ) async {
      api
        ..gradesCanCreate = false
        ..gradesCanWrite = false
        ..gradesCanDelete = false;
      await t.pumpWidget(app());
      await t.pumpAndSettle();
      expect(find.text('Bauer Lena'), findsOneWidget);
      expect(find.byKey(const ValueKey('grade-add-501')), findsNothing);
      expect(find.textContaining("can't change the grades"), findsOneWidget);
    });

    testWidgets('grades unavailable shows the message', (t) async {
      api.gradesError = const UntisException(
        UntisException.noRight,
        "Grades aren't available for this lesson.",
      );
      await t.pumpWidget(app());
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('grades-error')), findsOneWidget);
      expect(find.textContaining("Grades aren't available"), findsOneWidget);
    });
  });
}
