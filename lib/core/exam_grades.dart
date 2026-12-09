/// Editing an existing exam and entering its grades (teachers). Models only;
/// the calls are in teacher_tools.dart, the bodies and parsers in
/// api/exam_rest_parsers.dart. Read from the WebUntis website's code, not yet
/// confirmed with a real teacher account (docs/API.md "Exams (teachers)").
library;

import 'teacher_tools.dart';

/// `GET view/v1/exams/{id}/form`: the wizard's keys for an existing exam plus
/// the users and grading scales the website offers.
class ExamEditForm {
  const ExamEditForm({
    this.wizard = const ExamWizard(),
    this.users = const [],
    this.gradingScales = const [],
  });

  /// `exam` (the full ExamDto, verbatim), types, rooms, pupils, flags.
  final ExamWizard wizard;

  /// `users[]`: the people who can be "in charge" / "returned by".
  final List<ExamRef> users;

  /// `gradingScales[]`.
  final List<ExamRef> gradingScales;

  Map<String, Object?> get exam => wizard.exam;

  /// The real exam id (`examId`), null when the answer has none.
  int? get examId {
    final v = exam['examId'];
    return v is num && v > 0 ? v.toInt() : null;
  }
}

/// What the teacher changed in the exam editor's edit mode.
class ExamEdit {
  const ExamEdit({
    this.examTypeId,
    this.name = '',
    this.text = '',
    required this.start,
    required this.end,
    this.roomIds,
  });

  /// Id of the chosen element of the form's `examTypes`; null: unchanged.
  final int? examTypeId;
  final String name;
  final String text;
  final DateTime start;
  final DateTime end;

  /// Null: the exam's rooms stay as received.
  final List<int>? roomIds;
}

/// A grade of the exam's grading scale (`examStatistics.grades[]`).
class ExamGradeOption {
  const ExamGradeOption({
    required this.id,
    required this.displayName,
    this.weight,
    this.raw = const {},
  });

  final int id;
  final String displayName;

  /// The numeric value of the grade (used for the average).
  final double? weight;
  final Map<String, Object?> raw;
}

/// One pupil of an exam with the grade and note entered so far.
class ExamGradeEntry {
  const ExamGradeEntry({
    required this.studentId,
    this.name = '',
    this.gradeId,
    this.note = '',
    this.student = const {},
  });

  final int studentId;
  final String name;

  /// Null: no grade.
  final int? gradeId;
  final String note;

  /// The pupil's reference as received, sent back as it is.
  final Map<String, Object?> student;

  ExamGradeEntry withGrade(int? gradeId) => ExamGradeEntry(
    studentId: studentId,
    name: name,
    gradeId: gradeId,
    note: note,
    student: student,
  );

  ExamGradeEntry withNote(String note) => ExamGradeEntry(
    studentId: studentId,
    name: name,
    gradeId: gradeId,
    note: note,
    student: student,
  );
}

/// `GET view/v1/exam-grades?exam=`: the pupils with their grades and the
/// grades the exam's scale offers.
class ExamGrades {
  const ExamGrades({
    this.entries = const [],
    this.options = const [],
    this.statistics = const {},
  });

  final List<ExamGradeEntry> entries;
  final List<ExamGradeOption> options;

  /// `examStatistics`, verbatim (sent back with recomputed counts).
  final Map<String, Object?> statistics;

  /// No grades to choose from: the exam has no grading scale.
  bool get hasScale => options.isNotEmpty;
}
