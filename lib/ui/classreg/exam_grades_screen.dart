import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/exam_grades.dart';
import '../../core/models.dart';
import '../../core/teacher_tools.dart';
import 'room_booking_screen.dart';

/// Grades and notes of the pupils of one exam (teachers). Read with
/// `GET view/v1/exam-grades`, saved with `PATCH` (all pupils at once). Only
/// editable when the server allows it (`canWriteGrades`); leaving with
/// unsaved changes asks first.
class ExamGradesScreen extends ConsumerStatefulWidget {
  const ExamGradesScreen({
    super.key,
    required this.account,
    required this.exam,
  });

  final Account account;
  final TeacherExam exam;

  @override
  ConsumerState<ExamGradesScreen> createState() => _ExamGradesScreenState();
}

class _ExamGradesScreenState extends ConsumerState<ExamGradesScreen> {
  ExamGrades? _grades;
  Object? _loadError;

  /// The entries as loaded / last saved, and as edited.
  List<ExamGradeEntry> _saved = const [];
  List<ExamGradeEntry> _entries = const [];
  final _notes = <int, TextEditingController>{};

  bool _saving = false;
  String? _error;

  TeacherToolsRepository get _repo => ref.read(teacherToolsRepositoryProvider);

  bool get _editable => widget.exam.canWriteGrades;

  bool get _dirty {
    if (_saved.length != _entries.length) return false;
    for (var i = 0; i < _saved.length; i++) {
      if (_saved[i].gradeId != _entries[i].gradeId ||
          _saved[i].note != _entries[i].note) {
        return true;
      }
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    if (widget.exam.hasGradingScale) unawaited(_load());
  }

  @override
  void dispose() {
    for (final c in _notes.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loadError = null);
    try {
      final g = await _repo.examGrades(widget.account, widget.exam.examId);
      if (!mounted) return;
      setState(() {
        _grades = g;
        _saved = g.entries;
        _entries = g.entries;
        for (final c in _notes.values) {
          c.dispose();
        }
        _notes
          ..clear()
          ..addAll({
            for (final e in g.entries)
              e.studentId: TextEditingController(text: e.note),
          });
      });
    } catch (e) {
      if (mounted) setState(() => _loadError = e);
    }
  }

  void _setGrade(int studentId, int? gradeId) => setState(() {
    _entries = [
      for (final e in _entries)
        e.studentId == studentId ? e.withGrade(gradeId) : e,
    ];
  });

  void _setNote(int studentId, String note) => setState(() {
    _entries = [
      for (final e in _entries) e.studentId == studentId ? e.withNote(note) : e,
    ];
  });

  Future<void> _save() async {
    final g = _grades;
    if (g == null || _saving || !_dirty) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    try {
      await _repo.saveExamGrades(
        widget.account,
        widget.exam.examId,
        g,
        _entries,
      );
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saved = _entries;
      });
      messenger.showSnackBar(const SnackBar(content: Text('Grades saved.')));
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = teacherToolErrorText(e);
      });
    }
  }

  Future<bool> _confirmLeave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('The grades you entered are not saved yet.'),
        actions: [
          TextButton(
            key: const ValueKey('grades-keep'),
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            key: const ValueKey('grades-discard'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    return leave == true;
  }

  /// Average of the grades entered (weights of the scale), null when none.
  double? _average(ExamGrades g) {
    var sum = 0.0;
    var n = 0;
    for (final e in _entries) {
      final o = g.options.where((o) => o.id == e.gradeId).firstOrNull;
      if (o == null) continue;
      sum += o.weight ?? 0;
      n++;
    }
    return n == 0 ? null : (sum / n * 100).round() / 100;
  }

  Widget _message(String text, {Key? key}) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(text, key: key, textAlign: TextAlign.center),
    ),
  );

  static const _noScale =
      'This exam has no grading scale. Set one for the exam on the WebUntis '
      'website first, then enter the grades here.';

  Widget _row(ExamGrades g, ExamGradeEntry e) {
    final noteController = _notes[e.studentId];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            e.name.isEmpty ? '#${e.studentId}' : e.name,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          if (_editable)
            DropdownButtonFormField<int>(
              key: ValueKey('grade-${e.studentId}'),
              initialValue: e.gradeId ?? 0,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Grade',
                border: OutlineInputBorder(),
                isDense: true,
              ),
              items: [
                const DropdownMenuItem(value: 0, child: Text('No grade')),
                for (final o in g.options)
                  DropdownMenuItem(
                    value: o.id,
                    child: Text(o.displayName, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: _saving
                  ? null
                  : (v) =>
                        _setGrade(e.studentId, v == null || v == 0 ? null : v),
            )
          else
            Text(
              key: ValueKey('grade-${e.studentId}'),
              g.options
                      .where((o) => o.id == e.gradeId)
                      .firstOrNull
                      ?.displayName ??
                  'No grade',
            ),
          const SizedBox(height: 8),
          if (_editable)
            TextField(
              key: ValueKey('note-${e.studentId}'),
              controller: noteController,
              enabled: !_saving,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (v) => _setNote(e.studentId, v),
              decoration: const InputDecoration(
                labelText: 'Note',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            )
          else if (e.note.isNotEmpty)
            Text(e.note, key: ValueKey('note-${e.studentId}')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final exam = widget.exam;
    final g = _grades;
    final title = exam.name.isNotEmpty ? exam.name : 'Exam';
    Widget body;
    if (!exam.hasGradingScale || (g != null && !g.hasScale)) {
      body = _message(_noScale, key: const ValueKey('grades-no-scale'));
    } else if (g == null) {
      body = _loadError == null
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ErrorBox(
                      'Could not load the grades: '
                      '${teacherToolErrorText(_loadError!)}',
                      key: const ValueKey('grades-load-error'),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      key: const ValueKey('grades-retry'),
                      onPressed: _load,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
    } else if (_entries.isEmpty) {
      body = _message('This exam has no pupils.');
    } else {
      final avg = _average(g);
      body = ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          if (!_editable)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Text(
                key: ValueKey('grades-read-only'),
                'You may read the grades of this exam, not change them.',
              ),
            ),
          for (final e in _entries) _row(g, e),
          if (avg != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text(
                key: const ValueKey('grades-average'),
                'Average: $avg',
              ),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: ErrorBox(
                'Could not save the grades: $_error',
                key: const ValueKey('grades-error'),
              ),
            ),
          if (_editable)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: FilledButton.icon(
                key: const ValueKey('grades-save'),
                onPressed: _dirty && !_saving ? _save : null,
                icon: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
                label: const Text('Save grades'),
              ),
            ),
        ],
      );
    }
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (await _confirmLeave()) navigator.pop();
      },
      child: Scaffold(
        appBar: AppBar(title: Text('Grades: $title')),
        body: body,
      ),
    );
  }
}
