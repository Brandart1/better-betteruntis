import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/grades.dart';
import '../../core/interfaces.dart';
import '../../core/models.dart';
import '../timetable/timetable_utils.dart';
import 'room_booking_screen.dart' show ErrorBox, teacherToolErrorText;

/// Opens the grades of the lesson [lessonId] ("Grades" in the lesson
/// details). [date] is the lesson's day, the default date of a new grade.
Future<void> openGrades(
  BuildContext context, {
  required Account account,
  required int lessonId,
  required String title,
  required DateTime date,
}) => Navigator.of(context).push<void>(
  MaterialPageRoute(
    builder: (_) => GradesScreen(
      account: account,
      lessonId: lessonId,
      title: title,
      date: date,
    ),
  ),
);

/// The pupils of a lesson with their grades; add, change and delete single
/// grades as far as the server allows (`canCreateGrade` / `canWriteGrade` /
/// `canDeleteGrade`). Final marks and report remarks are not covered.
class GradesScreen extends ConsumerStatefulWidget {
  const GradesScreen({
    super.key,
    required this.account,
    required this.lessonId,
    required this.title,
    required this.date,
  });

  final Account account;
  final int lessonId;
  final String title;
  final DateTime date;

  @override
  ConsumerState<GradesScreen> createState() => _GradesScreenState();
}

class _GradesScreenState extends ConsumerState<GradesScreen> {
  GradesMeta? _meta;
  GradeBook? _book;
  int? _termId;
  Object? _error;
  var _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final repo = ref.read(gradesRepositoryProvider);
    try {
      final meta = _meta ?? await repo.meta(widget.account, widget.lessonId);
      final termId =
          _termId ?? meta.schoolyear?.id ?? meta.terms.firstOrNull?.id;
      if (termId == null) {
        throw const UntisException(-1, 'The server named no school year.');
      }
      final book = await repo.book(widget.account, widget.lessonId, termId);
      if (!mounted) return;
      setState(() {
        _meta = meta;
        _termId = termId;
        _book = book;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _edit(
    GradeRow row, {
    GradeColumn? column,
    GradeCell? cell,
  }) async {
    final meta = _meta!;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _GradeEditorSheet(
        account: widget.account,
        lessonId: widget.lessonId,
        student: row,
        column: column,
        gradeId: cell?.gradeId ?? -1,
        date: column?.date ?? widget.date,
        canSave: cell == null ? meta.canCreate : meta.canWrite,
      ),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(cell == null ? 'Grade saved.' : 'Grade changed.'),
        ),
      );
      await _load();
    }
  }

  Future<void> _delete(GradeRow row, GradeCell cell) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete grade?'),
        content: Text(
          'The grade ${cell.markName} of ${row.name} will be deleted on the '
          'school server.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('grade-delete-confirm'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await ref
          .read(gradesRepositoryProvider)
          .delete(widget.account, cell.gradeId);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Could not delete the grade: ${teacherToolErrorText(e)}',
          ),
        ),
      );
      return;
    }
    messenger.showSnackBar(const SnackBar(content: Text('Grade deleted.')));
    if (mounted) await _load();
  }

  Future<void> _chipActions(
    GradeRow row,
    GradeColumn? column,
    GradeCell cell,
  ) async {
    final meta = _meta!;
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text('${row.name}: ${cell.markName}'),
              subtitle: Text(column?.title ?? 'Grade'),
            ),
            if (meta.canWrite)
              ListTile(
                key: const ValueKey('grade-action-edit'),
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Edit grade'),
                onTap: () => Navigator.of(ctx).pop('edit'),
              ),
            if (meta.canDelete)
              ListTile(
                key: const ValueKey('grade-action-delete'),
                leading: const Icon(Icons.delete_outline),
                title: const Text('Delete grade'),
                onTap: () => Navigator.of(ctx).pop('delete'),
              ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (action == 'edit') await _edit(row, column: column, cell: cell);
    if (action == 'delete') await _delete(row, cell);
  }

  @override
  Widget build(BuildContext context) {
    final meta = _meta;
    final book = _book;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title.isEmpty ? 'Grades' : 'Grades · ${widget.title}',
        ),
      ),
      body: _loading && book == null
          ? const Center(child: CircularProgressIndicator())
          : _error != null && book == null
          ? _Failure(error: _error!, onRetry: _load)
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.only(bottom: 72),
                children: [
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: ErrorBox(teacherToolErrorText(_error!)),
                    ),
                  if (meta != null && meta.terms.length > 1)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: Wrap(
                        spacing: 8,
                        children: [
                          for (final t in meta.terms)
                            ChoiceChip(
                              key: ValueKey('grade-term-${t.id}'),
                              label: Text(t.name),
                              selected: t.id == _termId,
                              onSelected: (_) {
                                _termId = t.id;
                                _load();
                              },
                            ),
                        ],
                      ),
                    ),
                  if (meta != null &&
                      !meta.canCreate &&
                      !meta.canWrite &&
                      !meta.canDelete)
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: Text(
                        "You can't change the grades of this lesson.",
                      ),
                    ),
                  if (book != null && book.rows.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: Text('No pupils in this lesson.')),
                    ),
                  if (book != null)
                    for (final row in book.rows)
                      _PupilTile(
                        row: row,
                        book: book,
                        canCreate: meta?.canCreate ?? false,
                        canAct:
                            (meta?.canWrite ?? false) ||
                            (meta?.canDelete ?? false),
                        onAdd: () => _edit(row),
                        onGrade: (c, cell) => _chipActions(row, c, cell),
                      ),
                ],
              ),
            ),
    );
  }
}

class _Failure extends StatelessWidget {
  const _Failure({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              teacherToolErrorText(error),
              key: const ValueKey('grades-error'),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}

class _PupilTile extends StatelessWidget {
  const _PupilTile({
    required this.row,
    required this.book,
    required this.canCreate,
    required this.canAct,
    required this.onAdd,
    required this.onGrade,
  });

  final GradeRow row;
  final GradeBook book;
  final bool canCreate;
  final bool canAct;
  final VoidCallback onAdd;
  final void Function(GradeColumn? column, GradeCell cell) onGrade;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[];
    // Newest column dates last; columns without a date keep their order.
    final entries = row.grades.entries.toList()
      ..sort((a, b) {
        final da = book.column(a.key)?.date;
        final db = book.column(b.key)?.date;
        if (da == null || db == null) return 0;
        return da.compareTo(db);
      });
    for (final e in entries) {
      final column = book.column(e.key);
      final date = column?.date;
      chips.add(
        ActionChip(
          key: ValueKey('grade-${e.value.gradeId}'),
          label: Text(
            [
              e.value.markName,
              if (column != null) column.title,
              if (date != null) dateFormat(context, 'd MMM').format(date),
            ].join(' · '),
          ),
          onPressed: canAct ? () => onGrade(column, e.value) : null,
        ),
      );
    }
    return ListTile(
      key: ValueKey('pupil-${row.studentId}'),
      title: Text(row.name),
      subtitle: chips.isEmpty
          ? const Text('No grades yet')
          : Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Wrap(spacing: 8, runSpacing: 4, children: chips),
            ),
      trailing: canCreate
          ? IconButton(
              key: ValueKey('grade-add-${row.studentId}'),
              tooltip: 'Add grade',
              icon: const Icon(Icons.add),
              onPressed: onAdd,
            )
          : null,
    );
  }
}

/// Adds or changes one grade: exam type, mark, date and an optional text.
class _GradeEditorSheet extends ConsumerStatefulWidget {
  const _GradeEditorSheet({
    required this.account,
    required this.lessonId,
    required this.student,
    required this.column,
    required this.gradeId,
    required this.date,
    required this.canSave,
  });

  final Account account;
  final int lessonId;
  final GradeRow student;
  final GradeColumn? column;
  final int gradeId;
  final DateTime date;
  final bool canSave;

  @override
  ConsumerState<_GradeEditorSheet> createState() => _GradeEditorSheetState();
}

class _GradeEditorSheetState extends ConsumerState<_GradeEditorSheet> {
  final _text = TextEditingController();
  GradeEditorMeta? _meta;
  Object? _loadError;
  String? _saveError;
  var _saving = false;
  int? _examTypeId;
  int? _markId;
  late DateTime _date = dateOnly(widget.date);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loadError = null);
    try {
      final meta = await ref
          .read(gradesRepositoryProvider)
          .editorMeta(
            widget.account,
            lessonId: widget.lessonId,
            studentId: widget.student.studentId,
            examId: widget.column?.examId ?? -1,
            examTypeId: widget.column?.examTypeId ?? -1,
            gradeId: widget.gradeId,
          );
      if (!mounted) return;
      final g = meta.grade;
      setState(() {
        _meta = meta;
        _examTypeId = g != null && g.examTypeId > 0
            ? g.examTypeId
            : (widget.column != null && widget.column!.examTypeId > 0
                  ? widget.column!.examTypeId
                  : meta.examTypes.firstOrNull?.id);
        _markId = g != null && g.markId >= 0 ? g.markId : null;
        _text.text = g?.text ?? '';
        if (g?.date != null) _date = dateOnly(g!.date!);
      });
    } catch (e) {
      if (mounted) setState(() => _loadError = e);
    }
  }

  /// The schema the chosen exam type uses.
  GradeMarkSchema? get _schema {
    final meta = _meta;
    if (meta == null) return null;
    final type = meta.examTypes.where((t) => t.id == _examTypeId).firstOrNull;
    final id = type != null && type.markSchemaId > 0
        ? type.markSchemaId
        : (meta.grade?.markSchemaId ??
              widget.column?.markSchemaId ??
              meta.defaultMarkSchemaId);
    return meta.schema(id) ?? meta.markSchemata.firstOrNull;
  }

  Future<void> _pickDate() async {
    final today = dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: addDays(today, -730),
      lastDate: addDays(today, 365),
    );
    if (picked != null && mounted) setState(() => _date = dateOnly(picked));
  }

  Future<void> _save() async {
    final schema = _schema;
    final examType = _examTypeId;
    final mark = _markId;
    if (schema == null || examType == null || mark == null) return;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await ref
          .read(gradesRepositoryProvider)
          .save(
            widget.account,
            GradeDraft(
              gradeId: widget.gradeId,
              studentId: widget.student.studentId,
              lessonId: widget.lessonId,
              examId: widget.column?.examId ?? -1,
              examTypeId: examType,
              markSchemaId: schema.id,
              markId: mark,
              text: _text.text,
              date: _date,
            ),
          );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _saveError = teacherToolErrorText(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final meta = _meta;
    final schema = _schema;
    final editing = widget.gradeId > 0;
    final padding = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + padding),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              editing ? 'Edit grade' : 'New grade',
              style: theme.textTheme.titleLarge,
            ),
            Text(
              widget.student.name,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            if (_loadError != null) ...[
              ErrorBox(teacherToolErrorText(_loadError!)),
              TextButton(onPressed: _load, child: const Text('Try again')),
            ] else if (meta == null)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else ...[
              Text('Exam type', style: theme.textTheme.labelLarge),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                children: [
                  for (final t in meta.examTypes)
                    ChoiceChip(
                      key: ValueKey('grade-type-${t.id}'),
                      label: Text(t.name),
                      selected: t.id == _examTypeId,
                      onSelected: (widget.column?.examId ?? -1) > 0
                          ? null
                          : (_) => setState(() {
                              _examTypeId = t.id;
                              _markId = null;
                            }),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                schema == null || schema.name.isEmpty
                    ? 'Mark'
                    : 'Mark (${schema.name})',
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                children: [
                  for (final m in schema?.marks ?? const <GradeMark>[])
                    ChoiceChip(
                      key: ValueKey('grade-mark-${m.id}'),
                      label: Text(m.name),
                      selected: m.id == _markId,
                      onSelected: (_) => setState(() => _markId = m.id),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                key: const ValueKey('grade-date'),
                onPressed: _pickDate,
                icon: const Icon(Icons.event),
                label: Text(dateFormat(context, 'EEE d MMM y').format(_date)),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('grade-text'),
                controller: _text,
                maxLength: 255,
                decoration: const InputDecoration(
                  labelText: 'Comment (optional)',
                  border: OutlineInputBorder(),
                ),
              ),
              if (_saveError != null) ErrorBox(_saveError!),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  key: const ValueKey('grade-save'),
                  onPressed:
                      widget.canSave &&
                          !_saving &&
                          _markId != null &&
                          schema != null
                      ? _save
                      : null,
                  child: Text(_saving ? 'Saving…' : 'Save'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
