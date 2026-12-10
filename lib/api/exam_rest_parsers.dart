/// Parsers and the request body of the REST exam calls (teachers), as the
/// WebUntis website uses them (read from its code, not yet confirmed with a
/// real teacher account; docs/API.md "Exams (teachers)").
library;

import '../core/exam_grades.dart';
import '../core/teacher_tools.dart';
import 'parsers.dart' show parseRestErrorMessage;
import 'teacher_tools_parsers.dart' show formatRestDateTime;

Map<String, Object?> _map(Object? v) =>
    v is Map ? v.map((k, val) => MapEntry('$k', val)) : const {};

int? _int(Object? v) => switch (v) {
  int i => i,
  num n => n.toInt(),
  String s => int.tryParse(s.trim()),
  _ => null,
};

String _str(Object? v) => switch (v) {
  String s => s.trim(),
  num n => n.toString(),
  _ => '',
};

/// `YYYY-MM-DDTHH:mm:ss` (local) back to a [DateTime].
DateTime? _dateTime(Object? v) => v is String ? DateTime.tryParse(v) : null;

List<ExamRef> _refs(Object? v) {
  final out = <ExamRef>[];
  final seen = <int>{};
  for (final e in v is List ? v : const []) {
    final m = _map(e);
    final id = _int(m['id']);
    if (id == null || !seen.add(id)) continue;
    out.add(
      ExamRef(
        id: id,
        displayName: _str(m['displayName']).isNotEmpty
            ? _str(m['displayName'])
            : (_str(m['shortName']).isNotEmpty
                  ? _str(m['shortName'])
                  : _str(m['name'])),
        raw: m,
      ),
    );
  }
  return out;
}

/// `GET view/v1/exams/wizard-for-period`: `{exam, examTypes, rooms, students,
/// invigilators, selectExaminationRoom, selectExaminationTeacher, …}`.
ExamWizard parseExamWizard(Object? raw) {
  final j = _map(raw);
  return ExamWizard(
    exam: _map(j['exam']),
    examTypes: _refs(j['examTypes']),
    rooms: _refs(j['rooms']),
    students: _refs(j['students']),
    invigilators: _refs(j['invigilators']),
    selectRoom: j['selectExaminationRoom'] == true,
    selectTeacher: j['selectExaminationTeacher'] == true,
  );
}

/// Placeholder of the website for "none" (a reference with id -1).
Map<String, Object?> _none([String name = '']) => {
  'id': -1,
  'displayName': name,
  'shortName': name,
  'longName': name,
};

/// A reference as the website sends rooms and pupils:
/// `{id, displayName, shortName, longName}`.
Map<String, Object?> _simpleRef(Map<String, Object?> m, int id) {
  final name = _str(m['displayName']);
  return {
    'id': id,
    'displayName': name,
    'shortName': _str(m['shortName']).isNotEmpty ? m['shortName'] : name,
    'longName': _str(m['longName']).isNotEmpty ? m['longName'] : name,
  };
}

/// The wizard's refs [chosen] ids, in order; an id the wizard doesn't list
/// is looked up in [fallback] (the prefilled exam's own list), else sent as a
/// bare reference.
List<Map<String, Object?>> _chosen(
  List<int> ids,
  List<ExamRef> offered,
  Object? fallback,
) {
  final known = <int, Map<String, Object?>>{};
  for (final e in fallback is List ? fallback : const []) {
    final id = _int(_map(e)['id']);
    if (id != null) known[id] = _map(e);
  }
  for (final r in offered) {
    known[r.id] = r.raw;
  }
  return [for (final id in ids.toSet()) _simpleRef(known[id] ?? const {}, id)];
}

/// Invigilator segments covering [start]..[end] without gaps. The wizard's
/// segments stay as they are when they already cover exactly that time;
/// otherwise one segment holds the teachers of the wizard's first segment
/// (else the exam's teachers).
List<Object?> _invigilators(
  Map<String, Object?> exam,
  String start,
  String end,
) {
  final segments = exam['invigilators'];
  if (segments is List && segments.isNotEmpty) {
    final first = _map(segments.first);
    final last = _map(segments.last);
    if (_str(first['start']) == start && _str(last['end']) == end) {
      return segments;
    }
  }
  final teachers = segments is List && segments.isNotEmpty
      ? _map(segments.first)['teachers']
      : exam['teachers'];
  if (teachers is! List || teachers.isEmpty) return const [];
  return [
    {'start': start, 'end': end, 'teachers': teachers},
  ];
}

/// The signed-in user as the website's exam form sends it
/// (`examBookedUser` / `examModifiedUser`): its `configStore` user id, or -1
/// when unknown, and the user name in all three name fields. The server
/// refuses a create without `examBookedUser` ("bookedUser darf nicht null
/// sein", seen 2026-12-10).
Map<String, Object?> examUser(int? id, String name) => {
  'id': id ?? -1,
  'displayName': name,
  'shortName': name,
  'longName': name,
};

/// [body] for the Debug log: the user objects' names replaced (ids kept),
/// so a shared log doesn't carry the user name.
Map<String, Object?> examBodyForLog(Map<String, Object?> body) => {
  ...body,
  for (final k in const [
    'examBookedUser',
    'examModifiedUser',
    'examReturnedUser',
  ])
    if (body[k] case final Map u)
      k: {
        ...u.cast<String, Object?>(),
        for (final n in const ['displayName', 'shortName', 'longName'])
          if (u.containsKey(n)) n: '(hidden)',
      },
};

/// Body of `POST view/v1/exams`: the wizard's exam, verbatim, with the
/// overrides the website's form makes (`formExamToExamDto`), including
/// [user] (see [examUser]) as `examBookedUser` and `examModifiedUser`.
Map<String, Object?> examCreateBody(
  ExamWizard w,
  NewExam e, {
  Map<String, Object?>? user,
}) {
  final me = user ?? examUser(null, '');
  final start = formatRestDateTime(e.start);
  final end = formatRestDateTime(e.end);
  final type = w.examTypes.where((t) => t.id == e.examTypeId).firstOrNull;
  final name = e.name.trim().isNotEmpty
      ? e.name.trim()
      : _str(w.exam['examName']);
  final roomIds = e.roomIds;
  return {
    ...w.exam,
    'examId': -1,
    'examName': name,
    'examText': e.text.trim(),
    'examStart': start,
    'examEnd': end,
    // The full chosen element; "none" (id -1) when the wizard had no types.
    'examType': type?.raw ?? _none(e.examType.trim()),
    'rooms': roomIds == null
        ? (w.exam['rooms'] ?? const [])
        : _chosen(roomIds, w.rooms, w.exam['rooms']),
    'students': e.studentIds.isEmpty
        ? (w.exam['students'] ?? const [])
        : _chosen(e.studentIds, w.students, w.exam['students']),
    'invigilators': _invigilators(w.exam, start, end),
    'exported': false,
    'deleted': false,
    'isUntisExam': false,
    'examBookedUser': me,
    'examModifiedUser': me,
  };
}

/// What to show for a refused REST exam call, or null for an answer that
/// isn't a validation error. HTTP 400 `{errorCode: VALIDATION_ERROR,
/// validationErrors: [{path, errorMessage}]}` → the messages, joined.
String? examValidationMessage(Object? body) {
  final j = _map(body);
  final list = j['validationErrors'];
  if (list is! List) return null;
  final messages = <String>{
    for (final v in list)
      if (_str(_map(v)['errorMessage']).isNotEmpty)
        _str(_map(v)['errorMessage']),
  };
  return messages.isEmpty ? null : messages.join('\n');
}

/// The message of a non-2xx answer of an exam call: validation messages,
/// else `errorMessage`, else null.
String? examErrorMessage(Object? body) =>
    examValidationMessage(body) ?? parseRestErrorMessage(body);

/// `GET view/v1/exams` → `{exams: [ExamDto]}`.
List<TeacherExam> parseTeacherExams(Object? raw) {
  final j = _map(raw);
  final list = raw is List ? raw : j['exams'];
  final out = <TeacherExam>[];
  for (final e in list is List ? list : const []) {
    final m = _map(e);
    final id = _int(m['examId'] ?? m['id']);
    if (id == null || id <= 0 || m['deleted'] == true) continue;
    out.add(
      TeacherExam(
        examId: id,
        name: _str(m['examName']),
        typeName: _str(_map(m['examType'])['displayName']),
        subjectName: _str(_map(m['subject'])['displayName']),
        classNames: [
          for (final k
              in m['classes'] is List ? m['classes'] as List : const [])
            if (_str(_map(k)['displayName']).isNotEmpty)
              _str(_map(k)['displayName']),
        ],
        start: _dateTime(m['examStart']),
        end: _dateTime(m['examEnd']),
        canEdit: m['canEdit'] == true,
        canDelete: m['canDelete'] == true,
        canReadGrades: m['canReadGrades'] == true,
        canWriteGrades: m['canWriteGrades'] == true,
        gradingScaleId: _int(_map(m['gradingScale'])['id']),
      ),
    );
  }
  out.sort((a, b) {
    final x = a.start, y = b.start;
    if (x == null || y == null) return 0;
    return x.compareTo(y);
  });
  return out;
}

/// `GET view/v1/exams/{id}/form`: the wizard's keys plus `users` and
/// `gradingScales`.
ExamEditForm parseExamEditForm(Object? raw) {
  final j = _map(raw);
  return ExamEditForm(
    wizard: parseExamWizard(raw),
    users: _refs(j['users']),
    gradingScales: _refs(j['gradingScales']),
  );
}

/// Body of `PUT view/v1/exams`: the form's exam, verbatim, with the
/// overrides of the website's form for what the editor changes (name, text,
/// time, type, rooms). `examId` stays the real id; `exported`, `examReturned`,
/// `examReturnedUser`, `gradingScale`, the pupils and every other field stay
/// as received. The invigilator segments are only rebuilt when the time
/// changed. Like the website, `examModifiedUser` is [user] (see [examUser])
/// and a missing `examBookedUser` becomes the "nobody" placeholder (id -1).
Map<String, Object?> examUpdateBody(
  ExamEditForm form,
  ExamEdit e, {
  Map<String, Object?>? user,
}) {
  final w = form.wizard;
  final start = formatRestDateTime(e.start);
  final end = formatRestDateTime(e.end);
  final type = w.examTypes.where((t) => t.id == e.examTypeId).firstOrNull;
  final name = e.name.trim().isNotEmpty
      ? e.name.trim()
      : _str(w.exam['examName']);
  final roomIds = e.roomIds;
  final timeChanged =
      _str(w.exam['examStart']) != start || _str(w.exam['examEnd']) != end;
  return {
    ...w.exam,
    'examName': name,
    'examText': e.text.trim(),
    'examStart': start,
    'examEnd': end,
    'examType': ?type?.raw,
    if (roomIds != null) 'rooms': _chosen(roomIds, w.rooms, w.exam['rooms']),
    if (timeChanged) 'invigilators': _invigilators(w.exam, start, end),
    'examBookedUser': w.exam['examBookedUser'] ?? examUser(null, ''),
    'examModifiedUser': user ?? examUser(null, ''),
  };
}

Map<String, Object?> _gradeRef(ExamGradeOption o) => {
  'id': o.id,
  'displayName': o.displayName,
  'shortName': _str(o.raw['shortName']).isNotEmpty
      ? o.raw['shortName']
      : o.displayName,
  'longName': _str(o.raw['longName']).isNotEmpty
      ? o.raw['longName']
      : o.displayName,
};

String _refName(Map<String, Object?> m) => _str(m['displayName']).isNotEmpty
    ? _str(m['displayName'])
    : (_str(m['longName']).isNotEmpty
          ? _str(m['longName'])
          : _str(m['shortName']));

/// `GET view/v1/exam-grades?exam=`: `{studentGrades: [{student, grade?, note}],
/// examStatistics: {grades: [{id, displayName, weight}], …}}`. A pupil without
/// a name there is named from [examStudents] (the exam's own `students`), and
/// pupils of [examStudents] the answer lacks are added without a grade, so
/// every pupil of the exam is listed.
ExamGrades parseExamGrades(Object? raw, {Object? examStudents}) {
  final j = _map(raw);
  final stats = _map(j['examStatistics']);
  final options = <ExamGradeOption>[];
  final gradeList = stats['grades'];
  for (final g in gradeList is List ? gradeList : const []) {
    final m = _map(g);
    final id = _int(m['id']);
    if (id == null || id < 1) continue;
    final w = m['weight'];
    options.add(
      ExamGradeOption(
        id: id,
        displayName: _str(m['displayName']).isNotEmpty
            ? _str(m['displayName'])
            : _str(m['shortName']),
        weight: w is num ? w.toDouble() : double.tryParse(_str(w)),
        raw: m,
      ),
    );
  }
  final names = <int, Map<String, Object?>>{};
  for (final s in examStudents is List ? examStudents : const []) {
    final m = _map(s);
    final id = _int(m['id']);
    if (id != null) names[id] = m;
  }
  final known = {for (final o in options) o.id};
  final entries = <ExamGradeEntry>[];
  final seen = <int>{};
  final rows = j['studentGrades'];
  for (final e in rows is List ? rows : const []) {
    final m = _map(e);
    final student = _map(m['student']);
    final id = _int(student['id']);
    if (id == null || !seen.add(id)) continue;
    final grade = _int(_map(m['grade'])['id']);
    final name = _refName(student).isNotEmpty
        ? _refName(student)
        : _refName(names[id] ?? const {});
    entries.add(
      ExamGradeEntry(
        studentId: id,
        name: name,
        gradeId: grade != null && known.contains(grade) ? grade : null,
        note: _str(m['note']),
        student: student,
      ),
    );
  }
  for (final e in names.entries) {
    if (!seen.add(e.key)) continue;
    entries.add(
      ExamGradeEntry(
        studentId: e.key,
        name: _refName(e.value),
        student: _simpleRef(e.value, e.key),
      ),
    );
  }
  return ExamGrades(entries: entries, options: options, statistics: stats);
}

/// Body of `PATCH view/v1/exam-grades?exam=`: every pupil of [entries] with
/// grade ("no grade": the placeholder with id -1) and note, and the GET's
/// `examStatistics` with `averageGrade` (sum of count x weight / pupils with a
/// grade, 2 decimals), `numParticipantsWithGrade` and `countPerGrade`
/// recomputed. With no grade at all `averageGrade` is left out.
Map<String, Object?> examGradesBody(
  ExamGrades base,
  List<ExamGradeEntry> entries,
) {
  final byId = {for (final o in base.options) o.id: o};
  final counts = <int, int>{};
  final rows = <Object?>[];
  for (final e in entries) {
    final grade = byId[e.gradeId];
    if (grade != null) counts[grade.id] = (counts[grade.id] ?? 0) + 1;
    rows.add({
      'student': e.student.isNotEmpty
          ? e.student
          : {'id': e.studentId, 'displayName': e.name},
      'grade': grade == null ? _none() : _gradeRef(grade),
      'note': e.note,
    });
  }
  final graded = counts.values.fold(0, (a, b) => a + b);
  var sum = 0.0;
  final perGrade = <Object?>[];
  for (final o in base.options) {
    final c = counts[o.id];
    if (c == null) continue;
    sum += c * (o.weight ?? 0);
    perGrade.add({'count': c, 'grade': _gradeRef(o)});
  }
  final stats = {...base.statistics};
  if (graded > 0) {
    stats['averageGrade'] = (sum / graded * 100).round() / 100;
  } else {
    stats.remove('averageGrade');
  }
  stats['numParticipantsWithGrade'] = graded;
  stats['countPerGrade'] = perGrade;
  return {'studentGrades': rows, 'examStatistics': stats};
}
