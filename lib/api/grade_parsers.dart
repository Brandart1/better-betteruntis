/// Parsers and payloads for the lesson grades (lib/core/grades.dart): the
/// WebUntis website's legacy `gradesmatrix` and `grade` calls. Field names
/// from the website's code and a pupil account's `gradesmatrix/meta`; tolerant
/// because no real teacher answer has been seen yet.
library;

import '../core/grades.dart';
import '../core/interfaces.dart';

Map<String, Object?> _map(Object? v) =>
    v is Map ? v.map((k, val) => MapEntry('$k', val)) : const {};

Iterable<Map<String, Object?>> _maps(Object? v) =>
    (v is List ? v : const []).whereType<Map>().map(_map);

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

bool _bool(Object? v) => switch (v) {
  bool b => b,
  String s => s.toLowerCase() == 'true',
  _ => false,
};

/// The `data` object of a legacy answer, else the root.
Map<String, Object?> _data(Object? raw) {
  final j = _map(raw);
  final d = j['data'];
  return d is Map ? _map(d) : j;
}

/// A date as `yyyymmdd` (number or text) or ISO text; null when none.
DateTime? parseGradeDate(Object? v) {
  final n = v is String && RegExp(r'^\d{8}$').hasMatch(v.trim())
      ? int.parse(v.trim())
      : (v is num ? v.toInt() : null);
  if (n != null) {
    if (n < 19000101 || n > 99991231) return null;
    return DateTime(n ~/ 10000, n ~/ 100 % 100, n % 100);
  }
  if (v is String) {
    final d = DateTime.tryParse(v.trim());
    if (d != null) return DateTime(d.year, d.month, d.day);
  }
  return null;
}

/// `yyyymmdd` as a number, as the website sends it.
int gradeDateNumber(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

GradeTerm? _term(Object? v) {
  final j = _map(v);
  final id = _int(j['id']);
  if (id == null) return null;
  final name = _str(j['name']);
  return GradeTerm(id: id, name: name.isEmpty ? '#$id' : name);
}

/// `gradesmatrix/meta`.
GradesMeta parseGradesMeta(Object? raw, {required int lessonId}) {
  final j = _data(raw);
  final year = _map(j['schoolyear']);
  return GradesMeta(
    lessonId: _int(_map(j['lesson'])['id']) ?? lessonId,
    lessonText: _str(_map(j['lesson'])['text']),
    schoolyear: _term(year),
    semesters: [for (final s in _maps(year['semesters'])) ?_term(s)],
    canCreate: _bool(j['canCreateGrade']),
    canWrite: _bool(j['canWriteGrade']),
    canDelete: _bool(j['canDeleteGrade']),
    hasGradingModel: j['hasGradingModel'] == null
        ? true
        : _bool(j['hasGradingModel']),
  );
}

/// `gradesmatrix/data`: `{rows:[{student:{id,name}, grades:{key:{id,
/// mark:{name}}}}], gradeColumns:[{gradeKey, gradeDate, notYetPersisted,
/// exam?:{id,name,date}, examType:{id,longname}, markSchema:{id}}]}`.
GradeBook parseGradeBook(Object? raw) {
  final j = _data(raw);
  final columns = <GradeColumn>[];
  for (final c in _maps(j['gradeColumns'])) {
    final key = _str(c['gradeKey']);
    if (key.isEmpty) continue;
    final exam = _map(c['exam']);
    final type = _map(c['examType']);
    columns.add(
      GradeColumn(
        key: key,
        examTypeId: _int(type['id']) ?? -1,
        examTypeName: _str(type['longname']).isNotEmpty
            ? _str(type['longname'])
            : _str(type['name']),
        markSchemaId: _int(_map(c['markSchema'])['id']) ?? -1,
        examId: _int(exam['id']) ?? -1,
        examName: _str(exam['name']),
        date: parseGradeDate(c['gradeDate']) ?? parseGradeDate(exam['date']),
        notYetPersisted: _bool(c['notYetPersisted']),
      ),
    );
  }
  final rows = <GradeRow>[];
  for (final r in _maps(j['rows'])) {
    final student = _map(r['student']);
    final id = _int(student['id']);
    if (id == null) continue;
    final grades = <String, GradeCell>{};
    for (final e in _map(r['grades']).entries) {
      final g = _map(e.value);
      final gradeId = _int(g['id']);
      final mark = _map(g['mark']);
      final name = _str(mark['name']).isNotEmpty
          ? _str(mark['name'])
          : _str(mark['markDisplayValue']);
      // An empty cell has neither a grade id nor a mark.
      if (gradeId == null || gradeId <= 0 || name.isEmpty) continue;
      grades[e.key] = GradeCell(gradeId: gradeId, markName: name);
    }
    final name = _str(student['name']);
    rows.add(
      GradeRow(
        studentId: id,
        name: name.isEmpty ? '#$id' : name,
        grades: grades,
      ),
    );
  }
  return GradeBook(columns: columns, rows: rows);
}

/// `gradeEditor/meta`.
GradeEditorMeta parseGradeEditorMeta(Object? raw) {
  final j = _data(raw);
  final g = _map(j['grade']);
  final gradeId = _int(g['id']);
  return GradeEditorMeta(
    studentName: _str(j['studentName']),
    lessonName: _str(j['lessonName']),
    examName: _str(j['examName']),
    examTypes: [
      for (final t in _maps(j['examTypes']))
        if (_int(t['id']) case final id?)
          GradeExamType(
            id: id,
            name: _str(t['name']).isEmpty ? '#$id' : _str(t['name']),
            markSchemaId: _int(t['markSchemaId']) ?? -1,
          ),
    ],
    markSchemata: [
      for (final s in _maps(j['markSchemata']))
        if (_int(s['id']) case final id?)
          GradeMarkSchema(
            id: id,
            name: _str(s['name']),
            marks: [
              for (final m in _maps(s['marks']))
                if (_int(m['id']) case final mid?)
                  GradeMark(
                    id: mid,
                    name: _str(m['name']).isEmpty ? '#$mid' : _str(m['name']),
                  ),
            ],
          ),
    ],
    defaultMarkSchemaId: _int(j['defaultMarkSchemaId']) ?? -1,
    grade: gradeId == null || gradeId <= 0
        ? null
        : GradeDetail(
            id: gradeId,
            markSchemaId: _int(g['markSchemaId']) ?? -1,
            examTypeId: _int(g['examTypeId']) ?? -1,
            markId: _int(_map(g['mark'])['id']) ?? _int(g['markId']) ?? -1,
            text: _str(g['text']),
            date: parseGradeDate(g['date']),
          ),
  );
}

/// Query of `gradeEditor/meta` (-1 for unknown ids).
String gradeEditorQuery({
  required int lessonId,
  required int studentId,
  int examId = -1,
  int examTypeId = -1,
  int gradeId = -1,
  int periodId = -1,
}) =>
    'lessonId=$lessonId&studentId=$studentId&examId=$examId'
    '&examTypeId=$examTypeId&gradeId=$gradeId&periodId=$periodId';

/// Body of `POST grade/grade` (create with `gradeId` -1, else change).
Map<String, Object?> gradeSavePayload(GradeDraft d) => {
  'periodId': ?d.periodId,
  'gradeId': d.gradeId,
  'studentId': d.studentId,
  'lessonId': d.lessonId,
  'examId': d.examId,
  'examTypeId': d.examTypeId,
  'markSchemaId': d.markSchemaId,
  'markId': d.markId,
  'text': d.text.trim(),
  'date': gradeDateNumber(d.date),
};

/// Body of `DELETE grade/grade`.
Map<String, Object?> gradeDeletePayload(int gradeId) => {'gradeId': gradeId};

/// The first message of a legacy `{errors:[{title|message|detail|code}]}`
/// answer, or null.
String? classicErrorMessage(Object? raw) {
  final errors = _map(raw)['errors'];
  if (errors is! List || errors.isEmpty) return null;
  final first = _map(errors.first);
  for (final k in const ['title', 'message', 'detail', 'code']) {
    final s = _str(first[k]);
    if (s.isNotEmpty) return s;
  }
  return errors.first is String && _str(errors.first).isNotEmpty
      ? _str(errors.first)
      : 'The server rejected the request.';
}

/// Throws the legacy error of a 2xx write answer, or when the server sent no
/// `data` at all (the website treats that as failure).
void checkGradeWriteResult(Object? raw, String fallback) {
  final msg = classicErrorMessage(raw);
  if (msg != null) throw UntisException(-1, msg);
  final j = _map(raw);
  if (raw == null || (j.containsKey('data') && j['data'] == null)) {
    throw UntisException(-1, fallback);
  }
  if (j['data'] == false || _map(j['data'])['success'] == false) {
    throw UntisException(-1, fallback);
  }
}

/// The `data` of a read answer; throws a legacy error as [UntisException].
Object? gradeReadData(Object? raw) {
  final msg = classicErrorMessage(raw);
  if (msg != null) throw UntisException(-1, msg);
  return raw;
}
