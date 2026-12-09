import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/exam_grades.dart';
import '../../core/models.dart';
import '../../core/teacher_tools.dart';
import '../timetable/timetable_utils.dart';
import 'room_booking_screen.dart';

/// Opens the editor for the existing exam [examId]. Resolves to true when it
/// was saved.
Future<bool> openExamEdit(
  BuildContext context, {
  required Account account,
  required int examId,
}) async {
  final saved = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => ExamEditScreen(account: account, examId: examId),
    ),
  );
  return saved ?? false;
}

/// The exam editor in edit mode: name, text, type, date and time and rooms of
/// an existing exam, prefilled from the website's exam form
/// (`GET view/v1/exams/{id}/form`) and saved with `PUT view/v1/exams`. The
/// subject, classes, pupils and everything else stay as the server sent them
/// (a lesson-based period choice, as when creating, doesn't apply).
class ExamEditScreen extends ConsumerStatefulWidget {
  const ExamEditScreen({
    super.key,
    required this.account,
    required this.examId,
  });

  final Account account;
  final int examId;

  @override
  ConsumerState<ExamEditScreen> createState() => _ExamEditScreenState();
}

class _ExamEditScreenState extends ConsumerState<ExamEditScreen> {
  final _name = TextEditingController();
  final _text = TextEditingController();

  ExamEditForm? _form;
  Object? _loadError;

  late DateTime _date;
  late TimeOfDay _from;
  late TimeOfDay _to;
  int? _typeId;
  Set<int>? _roomIds;

  bool _sending = false;
  String? _error;

  TeacherToolsRepository get _repo => ref.read(teacherToolsRepositoryProvider);

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _name.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loadError = null);
    try {
      final f = await _repo.examForm(widget.account, widget.examId);
      if (!mounted) return;
      final exam = f.exam;
      final start = DateTime.tryParse('${exam['examStart']}') ?? DateTime.now();
      final end =
          DateTime.tryParse('${exam['examEnd']}') ??
          start.add(const Duration(minutes: 50));
      final type = exam['examType'];
      final typeId = type is Map ? type['id'] : null;
      setState(() {
        _form = f;
        _name.text = '${exam['examName'] ?? ''}';
        _text.text = '${exam['examText'] ?? ''}';
        _date = dateOnly(start);
        _from = TimeOfDay.fromDateTime(start);
        _to = TimeOfDay.fromDateTime(end);
        _typeId = typeId is num && f.wizard.examTypes.any((t) => t.id == typeId)
            ? typeId.toInt()
            : null;
      });
    } catch (e) {
      if (mounted) setState(() => _loadError = e);
    }
  }

  DateTime _at(TimeOfDay t) =>
      DateTime(_date.year, _date.month, _date.day, t.hour, t.minute);

  bool get _validTime => _at(_to).isAfter(_at(_from));

  /// The exam's own rooms (ids) until the teacher changes them.
  Set<int> _currentRooms(ExamEditForm f) {
    final rooms = f.exam['rooms'];
    return _roomIds ??
        {
          for (final r in rooms is List ? rooms : const [])
            if (r is Map && r['id'] is num) (r['id'] as num).toInt(),
        };
  }

  String _roomName(ExamEditForm f, int id) {
    final fromForm = f.wizard.rooms.where((r) => r.id == id).firstOrNull;
    if (fromForm != null) return fromForm.displayName;
    final rooms = f.exam['rooms'];
    for (final r in rooms is List ? rooms : const []) {
      if (r is Map && r['id'] == id) return '${r['displayName'] ?? '#$id'}';
    }
    return '#$id';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: addDays(dateOnly(DateTime.now()), -365),
      lastDate: addDays(dateOnly(DateTime.now()), 365),
    );
    if (picked != null && mounted) setState(() => _date = dateOnly(picked));
  }

  Future<void> _pickTime(bool start) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: start ? _from : _to,
    );
    if (picked == null || !mounted) return;
    setState(() => start ? _from = picked : _to = picked);
  }

  Future<void> _pickRooms(ExamEditForm f) async {
    final chosen = {..._currentRooms(f)};
    final offered = <int, String>{
      for (final r in f.wizard.rooms) r.id: r.displayName,
      for (final id in chosen) id: _roomName(f, id),
    };
    final result = await showDialog<Set<int>>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setInner) => AlertDialog(
          title: const Text('Rooms'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final e in offered.entries)
                  CheckboxListTile(
                    key: ValueKey('exam-edit-room-${e.key}'),
                    title: Text(e.value),
                    value: chosen.contains(e.key),
                    onChanged: (v) => setInner(
                      () =>
                          v == true ? chosen.add(e.key) : chosen.remove(e.key),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              key: const ValueKey('exam-edit-rooms-done'),
              onPressed: () => Navigator.of(ctx).pop(chosen),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    );
    if (result != null && mounted) setState(() => _roomIds = result);
  }

  Future<void> _save(ExamEditForm f) async {
    if (_sending || !_validTime) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await _repo.updateExam(
        widget.account,
        f,
        ExamEdit(
          examTypeId: _typeId,
          name: _name.text,
          text: _text.text,
          start: _at(_from),
          end: _at(_to),
          roomIds: _roomIds == null ? null : (_roomIds!.toList()..sort()),
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = teacherToolErrorText(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final f = _form;
    return Scaffold(
      appBar: AppBar(title: const Text('Edit exam')),
      body: f == null
          ? Center(
              child: _loadError == null
                  ? const CircularProgressIndicator()
                  : Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ErrorBox(
                            'Could not load the exam: '
                            '${teacherToolErrorText(_loadError!)}',
                            key: const ValueKey('exam-edit-load-error'),
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            key: const ValueKey('exam-edit-retry'),
                            onPressed: _load,
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                if (f.wizard.examTypes.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Exam type', style: theme.textTheme.titleSmall),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            for (final t in f.wizard.examTypes)
                              ChoiceChip(
                                key: ValueKey('exam-type-${t.id}'),
                                label: Text(t.displayName),
                                selected: _typeId == t.id,
                                onSelected: _sending
                                    ? null
                                    : (_) => setState(() => _typeId = t.id),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: TextField(
                    key: const ValueKey('exam-name'),
                    controller: _name,
                    enabled: !_sending,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: TextField(
                    key: const ValueKey('exam-text'),
                    controller: _text,
                    enabled: !_sending,
                    minLines: 2,
                    maxLines: 6,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Text (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text('When', style: theme.textTheme.titleSmall),
                ),
                ListTile(
                  key: const ValueKey('exam-date'),
                  title: const Text('Date'),
                  subtitle: Text(
                    dateFormat(context, 'EEEE d MMMM y').format(_date),
                  ),
                  onTap: _sending ? null : _pickDate,
                ),
                ListTile(
                  key: const ValueKey('exam-from'),
                  title: const Text('From'),
                  subtitle: Text(_from.format(context)),
                  onTap: _sending ? null : () => _pickTime(true),
                ),
                ListTile(
                  key: const ValueKey('exam-to'),
                  title: const Text('To'),
                  subtitle: Text(_to.format(context)),
                  onTap: _sending ? null : () => _pickTime(false),
                ),
                if (!_validTime)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                    child: Text(
                      key: const ValueKey('exam-edit-time-error'),
                      'The end must be after the start.',
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
                if (f.wizard.selectRoom)
                  ListTile(
                    key: const ValueKey('exam-room'),
                    title: const Text('Rooms'),
                    subtitle: Text(
                      _currentRooms(f).isEmpty
                          ? 'No room'
                          : _currentRooms(f)
                                .map((r) => _roomName(f, r))
                                .join(', '),
                    ),
                    onTap: _sending ? null : () => _pickRooms(f),
                  ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: ErrorBox(
                      'Could not save the exam: $_error',
                      key: const ValueKey('exam-error'),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: FilledButton.icon(
                    key: const ValueKey('exam-send'),
                    onPressed: _sending || !_validTime ? null : () => _save(f),
                    icon: _sending
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: const Text('Save changes'),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: Text(
                    'The changes are saved on the school server for everyone.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
    );
  }
}
