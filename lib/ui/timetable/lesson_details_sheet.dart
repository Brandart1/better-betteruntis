import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../calendar/calendar_sync_service.dart';
import '../../core/accessibility.dart';
import '../../core/info.dart';
import '../../core/interfaces.dart';
import '../../core/lesson_notes.dart';
import '../../core/models.dart';
import '../../core/settings.dart';
import '../../l10n/l10n.dart';
import 'lesson_layout.dart';
import 'lesson_style.dart';
import 'timetable_absences.dart';
import 'timetable_utils.dart';

/// Opens the lesson details for [blocks] (several = overlapping lessons, shown
/// in a pager) starting at [index].
Future<void> showLessonDetails(
  BuildContext context, {
  required List<LessonBlock> blocks,
  required int index,
  required NameResolver names,
  ValueChanged<TimetableTarget>? onOpenElement,
  List<AbsenceItem> absences = const [],
  ValueChanged<AbsenceItem>? onOpenAbsence,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) => LessonDetailsSheet(
      blocks: blocks,
      initialIndex: index,
      names: names,
      absences: absences,
      onOpenAbsence: onOpenAbsence == null
          ? null
          : (a) {
              Navigator.of(sheetContext).pop();
              onOpenAbsence(a);
            },
      onOpenElement: onOpenElement == null
          ? null
          : (t) {
              Navigator.of(sheetContext).pop();
              onOpenElement(t);
            },
    ),
  );
}

/// Bottom-sheet content: one [LessonDetailsPage] or a pager of them.
class LessonDetailsSheet extends StatefulWidget {
  const LessonDetailsSheet({
    super.key,
    required this.blocks,
    required this.names,
    this.initialIndex = 0,
    this.onOpenElement,
    this.absences = const [],
    this.onOpenAbsence,
  });

  final List<LessonBlock> blocks;
  final NameResolver names;
  final int initialIndex;

  /// The viewer's own absences; those during a lesson are listed with it.
  final List<AbsenceItem> absences;
  final ValueChanged<TimetableTarget>? onOpenElement;

  /// Tapping an absence banner opens that absence (as its timetable strip).
  final ValueChanged<AbsenceItem>? onOpenAbsence;

  @override
  State<LessonDetailsSheet> createState() => _LessonDetailsSheetState();
}

class _LessonDetailsSheetState extends State<LessonDetailsSheet> {
  late final _controller = PageController(initialPage: widget.initialIndex);
  late int _page = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height * 0.6;
    final pages = [
      for (final b in widget.blocks)
        LessonDetailsPage(
          block: b,
          names: widget.names,
          onOpenElement: widget.onOpenElement,
          absences: absencesDuring(widget.absences, b.start, b.end),
          onOpenAbsence: widget.onOpenAbsence,
        ),
    ];
    if (pages.length == 1) {
      return ConstrainedBox(
        constraints: BoxConstraints(maxHeight: height),
        child: pages.first,
      );
    }
    return SizedBox(
      height: height,
      child: Column(
        children: [
          Text(
            '${_page + 1} / ${pages.length}',
            style: Theme.of(context).textTheme.labelMedium,
          ),
          Expanded(
            child: PageView(
              controller: _controller,
              onPageChanged: (p) => setState(() => _page = p),
              children: pages,
            ),
          ),
        ],
      ),
    );
  }
}

/// Details of one (possibly merged) lesson.
class LessonDetailsPage extends ConsumerWidget {
  const LessonDetailsPage({
    super.key,
    required this.block,
    required this.names,
    this.onOpenElement,
    this.absences = const [],
    this.onOpenAbsence,
  });

  final LessonBlock block;
  final NameResolver names;
  final ValueChanged<TimetableTarget>? onOpenElement;

  /// The viewer's own absences during this lesson.
  final List<AbsenceItem> absences;

  /// Tapping an absence banner opens that absence.
  final ValueChanged<AbsenceItem>? onOpenAbsence;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The sheet stays open while the user edits their notes: apply the
    // current ones instead of those the block was built with.
    final notes = ref.watch(lessonNotesProvider);
    final block = LessonBlock([
      for (final q in this.block.periods)
        if (q.noteKey case final key?)
          q.withUserNote(
            noteKey: key,
            userExam: notes[key]?.exam ?? false,
            userNote: notes[key]?.text ?? '',
            userHomework: notes[key]?.homework ?? '',
          )
        else
          q,
    ]);
    final noteKeys = [for (final q in block.periods) ?q.noteKey];
    final theme = Theme.of(context);
    final settings = ref.watch(timetableSettingsProvider);
    final accent = LessonStyle.of(
      theme.colorScheme,
      block,
      settings,
      names,
      ref.watch(accessibilityProvider.select((a) => a.highContrast)),
    );
    final p = block.first;
    final subjects = p.ofType(ElementType.subject).toList();
    final title = subjects.isNotEmpty
        ? subjects.map((s) => names.longName(s, original: s.id == 0)).join(', ')
        : (p.customTitle.isNotEmpty
              ? p.customTitle
              : context.l10n.timetableDetailsLesson);
    final numbers = lessonNumbers(names.timeGrid, block.start, block.end);
    final when = [
      dateFormat(context, 'EEE d MMM').format(block.start),
      '${hhmm(minuteOfDay(block.start))} – ${hhmm(minuteOfDay(block.end))}',
      if (numbers.isNotEmpty)
        context.l10n.timetableDetailsLessonNumbers(numbers),
    ].join(' · ');

    final texts = <String>{
      for (final q in block.periods) ...[
        q.substitutionText,
        q.lessonText,
        q.infoText,
      ],
      if (p.exam != null) ...[p.exam!.name, p.exam!.text],
    }.where((t) => t.trim().isNotEmpty && t.trim() != title).toList();
    final homework = <int, Homework>{
      for (final h in block.periods.expand((q) => q.homework)) h.id: h,
    }.values.toList();
    final link = block.periods
        .map((q) => q.onlineLink)
        .firstWhereOrNull((l) => l != null && l.isNotEmpty);

    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                key: const ValueKey('details-accent'),
                width: 6,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: accent.background,
                  border: accent.border == null
                      ? null
                      : Border.all(color: accent.border!, width: 1.5),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 4),
                    Text(
                      when,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _StatusChips(block: block, settings: settings),
        for (final a in absences)
          _AbsenceNote(
            absence: a,
            onTap: onOpenAbsence == null ? null : () => onOpenAbsence!(a),
          ),
        if (noteKeys.isNotEmpty)
          _UserNoteSection(block: block, noteKeys: noteKeys),
        _ElementSection(
          context.l10n.timetableDetailsTeachers,
          ElementType.teacher,
          p,
          names,
          onOpenElement,
        ),
        _ElementSection(
          context.l10n.timetableDetailsClasses,
          ElementType.klasse,
          p,
          names,
          onOpenElement,
        ),
        _ElementSection(
          context.l10n.timetableDetailsRooms,
          ElementType.room,
          p,
          names,
          onOpenElement,
        ),
        for (final t in texts)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(t, style: theme.textTheme.bodyMedium)),
              ],
            ),
          ),
        if (homework.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            context.l10n.timetableDetailsHomework,
            style: theme.textTheme.titleSmall,
          ),
          for (final h in homework)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                h.completed ? Icons.check_circle : Icons.menu_book_outlined,
              ),
              title: Text(h.text),
              subtitle: Text(
                [
                  context.l10n.timetableDetailsDue(
                    dateFormat(context, 'EEE d MMM').format(h.endDate),
                  ),
                  if (h.remark.isNotEmpty) h.remark,
                ].join(' · '),
              ),
            ),
        ],
        if (p.isOnline || link != null) ...[
          const SizedBox(height: 16),
          if (link != null)
            FilledButton.tonalIcon(
              onPressed: () => launchUrl(
                Uri.parse(link),
                mode: LaunchMode.externalApplication,
              ),
              icon: const Icon(Icons.videocam_outlined),
              label: Text(context.l10n.timetableDetailsJoinOnline),
            )
          else
            Row(
              children: [
                const Icon(Icons.wifi),
                const SizedBox(width: 8),
                Text(context.l10n.timetableDetailsOnline),
              ],
            ),
        ],
      ],
    );
  }
}

/// "Absent · reason" with the excuse state and the absence's own text;
/// with [onTap] a button that opens the absence.
class _AbsenceNote extends StatelessWidget {
  const _AbsenceNote({required this.absence, this.onTap});
  final AbsenceItem absence;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final a = absence;
    final theme = Theme.of(context);
    final colors = absenceColors(context, a);
    final status = a.excuseStatus.trim();
    final sub = [
      '${hhmm(minuteOfDay(a.start))} – ${hhmm(minuteOfDay(a.end))}',
      if (status.isNotEmpty)
        status
      else
        a.excused
            ? context.l10n.timetableAbsenceExcused
            : context.l10n.timetableAbsenceUnexcused,
      if (a.text.trim().isNotEmpty) a.text.trim(),
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Material(
        key: ValueKey('details-absence-${a.id}'),
        color: colors.bg,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.person_off_outlined, size: 20, color: colors.fg),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        absenceLabel(a, context.l10n),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: colors.fg,
                        ),
                      ),
                      Text(
                        sub,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.fg,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onTap != null)
                  Icon(Icons.chevron_right, size: 20, color: colors.fg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusChips extends StatelessWidget {
  const _StatusChips({required this.block, required this.settings});
  final LessonBlock block;
  final TimetableSettings settings;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final l = context.l10n;
    (Color, Color) colors(int? custom, Color bg, Color fg) =>
        custom == null ? (bg, fg) : (Color(custom), onColorFor(Color(custom)));
    final (cBg, cFg) = colors(
      settings.cancelledColor,
      cs.errorContainer,
      cs.onErrorContainer,
    );
    final (eBg, eFg) = colors(
      settings.examColor,
      cs.errorContainer,
      cs.onErrorContainer,
    );
    final (iBg, iFg) = colors(
      settings.irregularColor,
      cs.tertiaryContainer,
      cs.onTertiaryContainer,
    );
    final chips = <Widget>[
      if (block.isCancelled)
        _chip(Icons.block, l.timetableChipCancelled, cBg, cFg),
      if (block.isExam)
        _chip(
          Icons.assignment_outlined,
          block.periods.any((p) => p.isSchoolExam)
              ? l.timetableChipExam
              : l.timetableChipCustomExam,
          eBg,
          eFg,
        ),
      if (!block.isCancelled && block.isIrregular)
        _chip(Icons.swap_horiz, l.timetableChipSubstitution, iBg, iFg),
    ];
    if (chips.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Wrap(spacing: 8, runSpacing: 8, children: chips),
    );
  }

  Widget _chip(IconData icon, String label, Color bg, Color fg) => Chip(
    avatar: Icon(icon, size: 18, color: fg),
    label: Text(label, style: TextStyle(color: fg)),
    backgroundColor: bg,
    side: BorderSide.none,
    visualDensity: VisualDensity.compact,
  );
}

class _ElementSection extends StatelessWidget {
  const _ElementSection(
    this.title,
    this.type,
    this.period,
    this.names,
    this.onOpen,
  );

  final String title;
  final ElementType type;
  final Period period;
  final NameResolver names;
  final ValueChanged<TimetableTarget>? onOpen;

  @override
  Widget build(BuildContext context) {
    final refs = period.ofType(type).toList();
    if (refs.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final r in refs)
                ElementChip(element: r, names: names, onOpen: onOpen),
            ],
          ),
        ],
      ),
    );
  }
}

/// Chip for a teacher/class/room. Substitutions show "old → new" with the old
/// name struck through; tapping opens that element's timetable.
class ElementChip extends StatelessWidget {
  const ElementChip({
    super.key,
    required this.element,
    required this.names,
    this.onOpen,
  });

  final ElementRef element;
  final NameResolver names;
  final ValueChanged<TimetableTarget>? onOpen;

  @override
  Widget build(BuildContext context) {
    final r = element;
    const struck = TextStyle(decoration: TextDecoration.lineThrough);
    final InlineSpan label = switch (r.change) {
      ElementChange.regular ||
      ElementChange.added => TextSpan(text: names.longName(r)),
      ElementChange.substituted => TextSpan(
        children: [
          TextSpan(text: names.longName(r, original: true), style: struck),
          const TextSpan(text: ' → '),
          TextSpan(text: names.longName(r)),
        ],
      ),
      ElementChange.removed => TextSpan(
        text: names.longName(r, original: true),
        style: struck,
      ),
    };
    final id = r.id != 0 ? r.id : r.orgId;
    return ActionChip(
      avatar: Icon(switch (r.type) {
        ElementType.teacher => Icons.person_outline,
        ElementType.klasse => Icons.groups_outlined,
        ElementType.room => Icons.meeting_room_outlined,
        _ => Icons.label_outline,
      }, size: 18),
      label: Text.rich(label),
      // id 0: nothing to open. Negative ids are name-only teachers, whose
      // timetable is rebuilt from class timetables, so they open too.
      onPressed: onOpen == null || id == 0
          ? null
          : () => onOpen!(TimetableTarget(r.type, id)),
    );
  }
}

/// Asks for lesson details (e.g. "mündliche Wiederholung", exam topics)
/// or, with another [hint], the user's homework. Returns the text, or null
/// when cancelled/skipped. [dismissLabel] defaults to "Cancel", [hint] to the
/// lesson details hint; pass [homeworkHint] for the homework one.
Future<String?> askLessonDetails(
  BuildContext context, {
  required String title,
  String initial = '',
  String? dismissLabel,
  String? hint,
}) => showDialog<String>(
  context: context,
  builder: (_) => _LessonDetailsDialog(
    title: title,
    initial: initial,
    dismissLabel: dismissLabel,
    hint: hint,
  ),
);

/// Hint of the homework dialog: pass it as [askLessonDetails]' `hint`; the
/// dialog shows it translated ([AppLocalizations.timetableHomeworkHint]).
const homeworkHint = 'e.g. p. 12, exercises 3–5';

/// Saves the user's [note] for [keys] (all periods of a lesson) and brings
/// calendars synced from the app up to date.
void saveLessonNote(WidgetRef ref, List<String> keys, LessonNote note) {
  ref.read(lessonNotesProvider.notifier).set(keys, note);
  unawaited(
    ref
        .read(calendarSyncsProvider.notifier)
        .syncDue(force: true)
        .catchError((_) {}),
  );
}

class _LessonDetailsDialog extends StatefulWidget {
  const _LessonDetailsDialog({
    required this.title,
    required this.initial,
    required this.dismissLabel,
    required this.hint,
  });
  final String title;
  final String initial;
  final String? dismissLabel;
  final String? hint;

  @override
  State<_LessonDetailsDialog> createState() => _LessonDetailsDialogState();
}

class _LessonDetailsDialogState extends State<_LessonDetailsDialog> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final hint = switch (widget.hint) {
      null => l.timetableNoteHint,
      homeworkHint => l.timetableHomeworkHint,
      final h => h,
    };
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: const ValueKey('lesson-details-field'),
        controller: _text,
        autofocus: true,
        minLines: 2,
        maxLines: 6,
        // Sync limit (worker: 4 000 characters per note).
        maxLength: 4000,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          hintText: hint,
          helperMaxLines: 3,
          helperText: l.timetableNotePrivate,
          border: const OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('lesson-details-dismiss'),
          onPressed: () => Navigator.pop(context),
          child: Text(widget.dismissLabel ?? l.commonCancel),
        ),
        FilledButton(
          key: const ValueKey('lesson-details-save'),
          onPressed: () => Navigator.pop(context, _text.text.trim()),
          child: Text(l.timetableSave),
        ),
      ],
    );
  }
}

/// The user's own additions: lesson details, homework and the custom exam
/// mark.
class _UserNoteSection extends ConsumerWidget {
  const _UserNoteSection({required this.block, required this.noteKeys});
  final LessonBlock block;
  final List<String> noteKeys;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final p = block.first;
    final note = LessonNote(
      exam: p.userExam,
      text: p.userNote,
      homework: p.userHomework,
    );
    final schoolExam = block.periods.any((q) => q.isSchoolExam);
    final l = context.l10n;

    void save(LessonNote n) => saveLessonNote(ref, noteKeys, n);

    Future<void> editDetails() async {
      final text = await askLessonDetails(
        context,
        title: note.text.isEmpty
            ? l.timetableAddLessonDetails
            : l.timetableEditLessonDetails,
        initial: note.text,
      );
      if (text == null) return;
      save(note.copyWith(text: text));
    }

    Future<void> editHomework() async {
      final text = await askLessonDetails(
        context,
        title: note.homework.isEmpty
            ? l.timetableAddHomework
            : l.timetableEditHomework,
        initial: note.homework,
        hint: homeworkHint,
      );
      if (text == null) return;
      save(note.copyWith(homework: text));
    }

    Future<void> markExam() async {
      save(note.copyWith(exam: true));
      final text = await askLessonDetails(
        context,
        title: l.timetableExamDetails,
        initial: note.text,
        dismissLabel: l.timetableSkip,
      );
      if (text == null) return;
      save(note.copyWith(exam: true, text: text));
    }

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (note.text.isNotEmpty)
            Card.outlined(
              key: const ValueKey('lesson-user-note'),
              margin: EdgeInsets.zero,
              child: ListTile(
                leading: const Icon(Icons.edit_note),
                title: Text(note.text),
                subtitle: Text(l.timetableYourDetails),
                trailing: IconButton(
                  key: const ValueKey('lesson-details-remove'),
                  tooltip: l.timetableRemoveDetails,
                  icon: const Icon(Icons.close),
                  onPressed: () => save(note.copyWith(text: '')),
                ),
                onTap: editDetails,
              ),
            ),
          if (note.homework.isNotEmpty) ...[
            if (note.text.isNotEmpty) const SizedBox(height: 8),
            Card.outlined(
              key: const ValueKey('lesson-user-homework'),
              margin: EdgeInsets.zero,
              child: ListTile(
                leading: const Icon(Icons.menu_book_outlined),
                title: Text(note.homework),
                subtitle: Text(l.timetableYourHomework),
                trailing: IconButton(
                  key: const ValueKey('lesson-homework-remove'),
                  tooltip: l.timetableRemoveHomework,
                  icon: const Icon(Icons.close),
                  onPressed: () => save(note.copyWith(homework: '')),
                ),
                onTap: editHomework,
              ),
            ),
          ],
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              TextButton.icon(
                key: const ValueKey('lesson-details-edit'),
                onPressed: editDetails,
                icon: Icon(note.text.isEmpty ? Icons.add : Icons.edit_outlined),
                label: Text(
                  note.text.isEmpty
                      ? l.timetableAddDetails
                      : l.timetableEditDetails,
                ),
              ),
              TextButton.icon(
                key: const ValueKey('lesson-homework-edit'),
                onPressed: editHomework,
                icon: Icon(
                  note.homework.isEmpty ? Icons.add : Icons.edit_outlined,
                ),
                label: Text(
                  note.homework.isEmpty
                      ? l.timetableAddHomework
                      : l.timetableEditHomework,
                ),
              ),
              if (note.exam)
                TextButton.icon(
                  key: const ValueKey('lesson-exam-remove'),
                  onPressed: () => save(note.copyWith(exam: false)),
                  icon: Icon(
                    Icons.assignment_late_outlined,
                    color: theme.colorScheme.error,
                  ),
                  label: Text(
                    l.timetableRemoveCustomExam,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                )
              else if (!schoolExam)
                TextButton.icon(
                  key: const ValueKey('lesson-exam-add'),
                  onPressed: markExam,
                  icon: const Icon(Icons.assignment_outlined),
                  label: Text(l.timetableMarkAsExam),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
