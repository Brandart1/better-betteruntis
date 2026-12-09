/// Parsers and the request body of the REST exam calls (teachers), as the
/// WebUntis website uses them (read from its code, not yet confirmed with a
/// real teacher account; docs/API.md "Exams (teachers)").
library;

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

/// Body of `POST view/v1/exams`: the wizard's exam, verbatim, with the
/// overrides the website's form makes (`formExamToExamDto`). `examBookedUser`
/// and `examModifiedUser` stay as the wizard sent them.
Map<String, Object?> examCreateBody(ExamWizard w, NewExam e) {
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
