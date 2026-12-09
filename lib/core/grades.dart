/// Grades of a lesson for teachers: the pupils of the lesson with their
/// grades, and entering / changing / deleting single grades.
///
/// Calls: the WebUntis website's legacy `api/classreg/gradesmatrix/*` and
/// `api/classreg/grade/*` (web session cookie + CSRF header), from the
/// website's code, not yet seen with a real teacher account (docs/API.md
/// "Grades (teachers; ...)"). Final marks, performance levels and report
/// remarks are not covered.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'interfaces.dart';
import 'models.dart';

/// A school year or semester the grades can be listed for.
class GradeTerm {
  const GradeTerm({required this.id, required this.name});

  final int id;
  final String name;
}

/// `gradesmatrix/meta`: what the account may do with the lesson's grades.
class GradesMeta {
  const GradesMeta({
    required this.lessonId,
    this.lessonText = '',
    this.schoolyear,
    this.semesters = const [],
    this.canCreate = false,
    this.canWrite = false,
    this.canDelete = false,
    this.hasGradingModel = true,
  });

  final int lessonId;

  /// E.g. "9b - Mathematics" as the server names the lesson.
  final String lessonText;
  final GradeTerm? schoolyear;
  final List<GradeTerm> semesters;
  final bool canCreate;
  final bool canWrite;
  final bool canDelete;
  final bool hasGradingModel;

  /// The terms to choose from: the school year first, then its semesters.
  List<GradeTerm> get terms => [?schoolyear, ...semesters];
}

/// One column of the grade matrix: an exam or a kind of grade ("Test 1").
class GradeColumn {
  const GradeColumn({
    required this.key,
    required this.examTypeId,
    this.examTypeName = '',
    this.markSchemaId = -1,
    this.examId = -1,
    this.examName = '',
    this.date,
    this.notYetPersisted = false,
  });

  /// `gradeKey`, the key of a row's grades.
  final String key;
  final int examTypeId;
  final String examTypeName;
  final int markSchemaId;

  /// -1: not tied to an exam.
  final int examId;
  final String examName;
  final DateTime? date;
  final bool notYetPersisted;

  /// What the column is called: the exam, else the exam type.
  String get title => examName.isNotEmpty
      ? examName
      : (examTypeName.isNotEmpty ? examTypeName : 'Grade');
}

/// One pupil's grade in a column.
class GradeCell {
  const GradeCell({required this.gradeId, required this.markName});

  final int gradeId;
  final String markName;
}

/// A pupil of the lesson with their grades by [GradeColumn.key].
class GradeRow {
  const GradeRow({
    required this.studentId,
    required this.name,
    this.grades = const {},
  });

  final int studentId;
  final String name;
  final Map<String, GradeCell> grades;
}

/// `gradesmatrix/data`.
class GradeBook {
  const GradeBook({this.columns = const [], this.rows = const []});

  final List<GradeColumn> columns;
  final List<GradeRow> rows;

  GradeColumn? column(String key) {
    for (final c in columns) {
      if (c.key == key) return c;
    }
    return null;
  }
}

/// A mark of a mark schema ("1", "2+", "sehr gut").
class GradeMark {
  const GradeMark({required this.id, required this.name});

  final int id;
  final String name;
}

class GradeMarkSchema {
  const GradeMarkSchema({
    required this.id,
    required this.name,
    this.marks = const [],
  });

  final int id;
  final String name;
  final List<GradeMark> marks;
}

class GradeExamType {
  const GradeExamType({
    required this.id,
    required this.name,
    this.markSchemaId = -1,
  });

  final int id;
  final String name;

  /// The mark schema this exam type uses; -1: any.
  final int markSchemaId;
}

/// A grade as `gradeEditor/meta` has it (when it exists).
class GradeDetail {
  const GradeDetail({
    required this.id,
    this.markSchemaId = -1,
    this.examTypeId = -1,
    this.markId = -1,
    this.text = '',
    this.date,
  });

  final int id;
  final int markSchemaId;
  final int examTypeId;
  final int markId;
  final String text;
  final DateTime? date;
}

/// `gradeEditor/meta`: choices for a grade, and the grade itself when edited.
class GradeEditorMeta {
  const GradeEditorMeta({
    this.studentName = '',
    this.lessonName = '',
    this.examName = '',
    this.examTypes = const [],
    this.markSchemata = const [],
    this.defaultMarkSchemaId = -1,
    this.grade,
  });

  final String studentName;
  final String lessonName;
  final String examName;
  final List<GradeExamType> examTypes;
  final List<GradeMarkSchema> markSchemata;
  final int defaultMarkSchemaId;
  final GradeDetail? grade;

  GradeMarkSchema? schema(int id) {
    for (final s in markSchemata) {
      if (s.id == id) return s;
    }
    return null;
  }
}

/// What is sent to create (`gradeId` -1) or change a grade.
class GradeDraft {
  const GradeDraft({
    this.gradeId = -1,
    required this.studentId,
    required this.lessonId,
    this.periodId,
    this.examId = -1,
    required this.examTypeId,
    required this.markSchemaId,
    required this.markId,
    this.text = '',
    required this.date,
  });

  final int gradeId;
  final int studentId;
  final int lessonId;

  /// The period the grade is entered in; null leaves it out (the website's
  /// grade matrix sends none).
  final int? periodId;
  final int examId;
  final int examTypeId;
  final int markSchemaId;
  final int markId;
  final String text;
  final DateTime date;
}

/// Optional API capability: the grade calls.
abstract interface class GradesApi {
  Future<GradesMeta> gradesMeta({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int lessonId,
  });

  /// The matrix of [lessonId] for the school year or semester [termId].
  Future<GradeBook> gradesData({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int lessonId,
    required int termId,
  });

  /// Choices for a grade; -1 for ids not known (new grade).
  Future<GradeEditorMeta> gradeEditorMeta({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int lessonId,
    required int studentId,
    int examId = -1,
    int examTypeId = -1,
    int gradeId = -1,
    int periodId = -1,
  });

  /// Creates or changes a grade. Throws [UntisException] when refused.
  Future<void> saveGrade({
    required String host,
    required String school,
    required UntisCredentials auth,
    required GradeDraft draft,
  });

  Future<void> deleteGrade({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int gradeId,
  });
}

abstract interface class GradesRepository {
  /// Throws [UntisException] with [UntisException.noRight] when the lesson's
  /// grades are not available to this account.
  Future<GradesMeta> meta(Account account, int lessonId);

  Future<GradeBook> book(Account account, int lessonId, int termId);

  Future<GradeEditorMeta> editorMeta(
    Account account, {
    required int lessonId,
    required int studentId,
    int examId = -1,
    int examTypeId = -1,
    int gradeId = -1,
  });

  Future<void> save(Account account, GradeDraft draft);

  Future<void> delete(Account account, int gradeId);
}

final gradesRepositoryProvider = Provider<GradesRepository>(
  (ref) => throw UnimplementedError('override gradesRepositoryProvider'),
);
