import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/class_register.dart';
import '../../core/models.dart';
import '../../core/providers.dart';
import '../../core/teacher_tools.dart';
import '../infocenter/exams_tab.dart';
import '../infocenter/info_providers.dart';
import '../timetable/timetable_utils.dart';
import 'exam_edit_screen.dart';
import 'exam_editor_screen.dart';
import 'exam_grades_screen.dart';
import 'room_booking_screen.dart' show teacherToolErrorText;

/// "Exams" in the drawer for teachers with the class register: their
/// upcoming and past exams and "New exam", which opens the exam editor.
///
/// The list comes from the server's exam list (REST, with the right to delete
/// per exam); when the server doesn't offer it to this account, it is the Info
/// center's exam list (from the teacher's own timetable element).
class TeacherExamsScreen extends ConsumerStatefulWidget {
  const TeacherExamsScreen({super.key});

  /// Reloads the lists [ExamsTab] shows (same queries as the tab).
  static Future<void> refreshExams(WidgetRef ref, Account account) {
    final today = dateOnly(DateTime.now());
    final upQ = InfoQuery(account, start: today, end: addDays(today, 56));
    final pastQ = InfoQuery(account, start: addDays(today, -56), end: today);
    return Future.wait([
      forceRefresh(ref, #exams, examsProvider(upQ), upQ),
      forceRefresh(ref, #exams, examsProvider(pastQ), pastQ),
    ]);
  }

  @override
  ConsumerState<TeacherExamsScreen> createState() => _TeacherExamsScreenState();
}

class _TeacherExamsScreenState extends ConsumerState<TeacherExamsScreen> {
  String? _loadedFor;
  Future<List<TeacherExam>?>? _exams;

  void _load(Account account) {
    final today = dateOnly(DateTime.now());
    _loadedFor = account.id;
    _exams = ref
        .read(teacherToolsRepositoryProvider)
        .teacherExams(account, addDays(today, -56), addDays(today, 112));
  }

  Future<void> _reload(Account account) async {
    setState(() => _load(account));
    await TeacherExamsScreen.refreshExams(ref, account);
  }

  Future<void> _delete(Account account, TeacherExam e) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete exam?'),
        content: Text(
          '${_title(e)} will be deleted on the school server for everyone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('exam-delete-confirm'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await ref
          .read(teacherToolsRepositoryProvider)
          .deleteExam(account, e.examId, day: e.start);
    } catch (err) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Could not delete the exam: ${teacherToolErrorText(err)}',
          ),
        ),
      );
      return;
    }
    messenger.showSnackBar(const SnackBar(content: Text('Exam deleted.')));
    if (mounted) await _reload(account);
  }

  Future<void> _edit(Account account, TeacherExam e) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await openExamEdit(
      context,
      account: account,
      examId: e.examId,
    );
    if (!saved || !mounted) return;
    messenger.showSnackBar(const SnackBar(content: Text('Exam saved.')));
    await _reload(account);
  }

  static String _title(TeacherExam e) => e.name.isNotEmpty
      ? e.name
      : (e.typeName.isNotEmpty ? e.typeName : 'Exam');

  String _when(TeacherExam e) {
    final start = e.start;
    if (start == null) return '';
    final end = e.end;
    return '${dateFormat(context, 'EEE d MMM y').format(start)} · '
        '${hhmm(minuteOfDay(start))}'
        '${end == null ? '' : ' – ${hhmm(minuteOfDay(end))}'}';
  }

  Widget _list(Account account, List<TeacherExam> exams) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 72),
      children: [
        for (final e in exams)
          ListTile(
            key: ValueKey('exam-${e.examId}'),
            title: Text(_title(e)),
            subtitle: Text(
              [
                _when(e),
                if (e.typeName.isNotEmpty && e.typeName != _title(e))
                  e.typeName,
                if (e.subjectName.isNotEmpty) e.subjectName,
                if (e.classNames.isNotEmpty) e.classNames.join(', '),
              ].where((x) => x.isNotEmpty).join(' · '),
            ),
            trailing: !(e.canEdit || e.canReadGrades || e.canDelete)
                ? null
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (e.canReadGrades)
                        IconButton(
                          key: ValueKey('exam-grades-${e.examId}'),
                          tooltip: 'Grades',
                          icon: const Icon(Icons.grade_outlined),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  ExamGradesScreen(account: account, exam: e),
                            ),
                          ),
                        ),
                      if (e.canEdit)
                        IconButton(
                          key: ValueKey('exam-edit-${e.examId}'),
                          tooltip: 'Edit exam',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => _edit(account, e),
                        ),
                      if (e.canDelete)
                        IconButton(
                          key: ValueKey('exam-delete-${e.examId}'),
                          tooltip: 'Delete exam',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _delete(account, e),
                        ),
                    ],
                  ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final account = ref.watch(activeAccountProvider).value;
    final teacher = account != null && hasClassRegister(account);
    if (teacher && _loadedFor != account.id) _load(account);
    return Scaffold(
      appBar: AppBar(title: const Text('Exams')),
      floatingActionButton: !teacher
          ? null
          : FloatingActionButton.extended(
              key: const ValueKey('exams-new'),
              onPressed: () async {
                final created = await openExamEditor(context, account: account);
                if (!created || !context.mounted) return;
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Exam created.')));
                await _reload(account);
              },
              icon: const Icon(Icons.add),
              label: const Text('New exam'),
            ),
      body: !teacher
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Only teacher accounts can create exams.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : FutureBuilder<List<TeacherExam>?>(
              future: _exams,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                final exams = snap.data;
                if (exams != null && exams.isNotEmpty) {
                  return _list(account, exams);
                }
                // Not offered by the server (or none): the Info center list.
                return Padding(
                  // Room for the button below the last exam.
                  padding: const EdgeInsets.only(bottom: 72),
                  child: ExamsTab(account: account),
                );
              },
            ),
    );
  }
}
