import '../core/class_register.dart';
import '../core/grades.dart';
import '../core/interfaces.dart';
import '../core/models.dart';

/// [GradesRepository] on top of [GradesApi]; nothing is cached, the grades
/// are always loaded fresh.
class GradesRepositoryImpl implements GradesRepository {
  GradesRepositoryImpl({required this.api, required this.accounts});

  final UntisApi api;
  final AccountRepository accounts;

  GradesApi get _api {
    final Object a = api;
    if (a is GradesApi) return a;
    throw const UntisException(-1, 'Grades are not supported here.');
  }

  void _check(Account a) {
    if (!hasClassRegister(a)) {
      throw const UntisException(
        UntisException.noRight,
        'Only teacher accounts can enter grades.',
      );
    }
  }

  @override
  Future<GradesMeta> meta(Account account, int lessonId) async {
    _check(account);
    final m = await _api.gradesMeta(
      host: account.host,
      school: account.school.loginName,
      auth: await accounts.credentials(account.id),
      lessonId: lessonId,
    );
    return m;
  }

  @override
  Future<GradeBook> book(Account account, int lessonId, int termId) async {
    _check(account);
    final book = await _api.gradesData(
      host: account.host,
      school: account.school.loginName,
      auth: await accounts.credentials(account.id),
      lessonId: lessonId,
      termId: termId,
    );
    return GradeBook(
      columns: book.columns,
      rows: [...book.rows]..sort((a, b) => a.name.compareTo(b.name)),
    );
  }

  @override
  Future<GradeEditorMeta> editorMeta(
    Account account, {
    required int lessonId,
    required int studentId,
    int examId = -1,
    int examTypeId = -1,
    int gradeId = -1,
  }) async {
    _check(account);
    return _api.gradeEditorMeta(
      host: account.host,
      school: account.school.loginName,
      auth: await accounts.credentials(account.id),
      lessonId: lessonId,
      studentId: studentId,
      examId: examId,
      examTypeId: examTypeId,
      gradeId: gradeId,
    );
  }

  @override
  Future<void> save(Account account, GradeDraft draft) async {
    _check(account);
    if (draft.markId < 0 || draft.examTypeId < 0) {
      throw const UntisException(-1, 'Choose an exam type and a mark.');
    }
    await _api.saveGrade(
      host: account.host,
      school: account.school.loginName,
      auth: await accounts.credentials(account.id),
      draft: draft,
    );
  }

  @override
  Future<void> delete(Account account, int gradeId) async {
    _check(account);
    await _api.deleteGrade(
      host: account.host,
      school: account.school.loginName,
      auth: await accounts.credentials(account.id),
      gradeId: gradeId,
    );
  }
}
