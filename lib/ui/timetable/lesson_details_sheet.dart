import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../calendar/calendar_sync_service.dart';
import '../../core/accessibility.dart';
import '../../core/colleague_lessons.dart';
import '../../core/info.dart';
import '../../core/interfaces.dart';
import '../../core/lesson_notes.dart';
import '../../core/models.dart';
import '../../core/settings.dart';
import '../../core/teacher_tools.dart';
import '../../l10n/l10n.dart';
import 'lesson_layout.dart';
import 'lesson_style.dart';
import 'timetable_absences.dart';
import 'timetable_utils.dart';

/// The lesson sheet's room row: [action] on [block].
typedef RoomActionCallback = void Function(
  LessonBlock block,
  RoomAction action,
);

/// Opens the lesson details for [blocks] (several = overlapping lessons, shown
/// in a pager) starting at [index].
Future<void> showLessonDetails(
  BuildContext context, {
  required List<LessonBlock> blocks,
  required int index,
  required NameResolver names,
  ValueChanged<TimetableTarget>? onOpenElement,
  ValueChanged<LessonBlock>? onOpenClassRegister,
  RoomActionCallback? onRoomAction,
  ValueChanged<LessonBlock>? onCreateExam,
  ValueChanged<LessonBlock>? onOpenGrades,
  ValueChanged<LessonBlock>? onEditLessonInfo,
  StaffNotesAccess? staffNotes,
  int? ownTeacherId,
  List<AbsenceItem> absences = const [],
}) {
  ValueChanged<LessonBlock>? closing(
    BuildContext sheetContext,
    ValueChanged<LessonBlock>? cb,
  ) => cb == null
      ? null
      : (b) {
          Navigator.of(sheetContext).pop();
          cb(b);
        };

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
      onOpenElement: onOpenElement == null
          ? null
          : (t) {
              Navigator.of(sheetContext).pop();
              onOpenElement(t);
            },
      onOpenClassRegister: onOpenClassRegister == null
          ? null
          : (b) {
              Navigator.of(sheetContext).pop();
              onOpenClassRegister(b);
            },
      onRoomAction: onRoomAction == null
          ? null
          : (b, a) {
              Navigator.of(sheetContext).pop();
              onRoomAction(b, a);
            },
      onCreateExam: closing(sheetContext, onCreateExam),
      onOpenGrades: closing(sheetContext, onOpenGrades),
      onEditLessonInfo: closing(sheetContext, onEditLessonInfo),
      // Edited inside the sheet, which stays open.
      staffNotes: staffNotes,
      ownTeacherId: ownTeacherId,
    ),
  );
}

/// Loads and saves the notes for teachers of a block (a teacher's own
/// lessons only).
class StaffNotesAccess {
  const StaffNotesAccess({required this.load, required this.save});

  final Future<StaffNotes> Function(LessonBlock block) load;

  /// Returns the notes as saved; throws [UntisException] when refused.
  final Future<StaffNotes> Function(LessonBlock block, String text) save;
}

/// Bottom-sheet content: one [LessonDetailsPage] or a pager of them.
class LessonDetailsSheet extends StatefulWidget {
  const LessonDetailsSheet({
    super.key,
    required this.blocks,
    required this.names,
    this.initialIndex = 0,
    this.onOpenElement,
    this.onOpenClassRegister,
    this.onRoomAction,
    this.onCreateExam,
    this.onOpenGrades,
    this.onEditLessonInfo,
    this.staffNotes,
    this.ownTeacherId,
    this.absences = const [],
  });

  final List<LessonBlock> blocks;
  final NameResolver names;
  final int initialIndex;

  /// The viewer's own absences; those during a lesson are listed with it.
  final List<AbsenceItem> absences;
  final ValueChanged<TimetableTarget>? onOpenElement;

  /// Teachers' own timetable: opens the class register of a block.
  final ValueChanged<LessonBlock>? onOpenClassRegister;

  /// Teachers' own timetable: replace / remove / add a room of a block
  /// (offered until the lesson starts).
  final RoomActionCallback? onRoomAction;

  /// Teachers with the class register: creates an exam on the server
  /// (replaces the device-only "Mark as exam").
  final ValueChanged<LessonBlock>? onCreateExam;

  /// Teachers with the class register: opens the lesson's grades.
  final ValueChanged<LessonBlock>? onOpenGrades;

  /// Teachers with the class register: edits the lesson info everyone sees
  /// on the server (replaces the device-only "Add details").
  final ValueChanged<LessonBlock>? onEditLessonInfo;

  /// Teachers' own timetable: the notes for teachers ("Notizen für
  /// Lehrkräfte"), which pupils never see.
  final StaffNotesAccess? staffNotes;

  /// Set in a teacher's own timetable: lessons someone else gives say so,
  /// and colleagues' lessons get none of the own-lesson actions.
  final int? ownTeacherId;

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
          onOpenClassRegister: widget.onOpenClassRegister,
          onRoomAction: widget.onRoomAction,
          onCreateExam: widget.onCreateExam,
          onOpenGrades: widget.onOpenGrades,
          onEditLessonInfo: widget.onEditLessonInfo,
          staffNotes: widget.staffNotes,
          ownTeacherId: widget.ownTeacherId,
          absences: absencesDuring(widget.absences, b.start, b.end),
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
    this.onOpenClassRegister,
    this.onRoomAction,
    this.onCreateExam,
    this.onOpenGrades,
    this.onEditLessonInfo,
    this.staffNotes,
    this.ownTeacherId,
    this.absences = const [],
  });

  final LessonBlock block;
  final NameResolver names;
  final ValueChanged<TimetableTarget>? onOpenElement;
  final ValueChanged<LessonBlock>? onOpenClassRegister;
  final RoomActionCallback? onRoomAction;
  final ValueChanged<LessonBlock>? onCreateExam;
  final ValueChanged<LessonBlock>? onOpenGrades;
  final ValueChanged<LessonBlock>? onEditLessonInfo;
  final StaffNotesAccess? staffNotes;

  /// See [LessonDetailsSheet.ownTeacherId].
  final int? ownTeacherId;

  /// The viewer's own absences during this lesson.
  final List<AbsenceItem> absences;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A colleague's lesson in the teacher's own timetable (shown faded):
    // read-only, none of the own-lesson actions. Lessons a substitute holds
    // for them keep theirs (the class register opens read-only).
    final me = ownTeacherId;
    final colleague = me != null && isColleagueLesson(this.block.first, me);
    final notOwn = me != null && !teachesLesson(this.block.first, me);
    final onOpenClassRegister = colleague ? null : this.onOpenClassRegister;
    final onRoomAction = colleague ? null : this.onRoomAction;
    final onCreateExam = colleague ? null : this.onCreateExam;
    final onOpenGrades = colleague ? null : this.onOpenGrades;
    final onEditLessonInfo = colleague ? null : this.onEditLessonInfo;
    final staffNotes = colleague || this.block.isCancelled
        ? null
        : this.staffNotes;
    // Rooms and exams can only change before the lesson starts (the server
    // seems to refuse both afterwards): the buttons show greyed out then.
    final started = !ref
        .watch(teacherToolsClockProvider)()
        .isBefore(this.block.start);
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
        // Teachers' own lessons show it under "Notes for pupils".
        if (onEditLessonInfo == null) q.infoText,
      ],
      if (p.exam != null) ...[p.exam!.name, p.exam!.text],
    }.where((t) => t.trim().isNotEmpty && t.trim() != title).toList();
    final homework = <int, Homework>{
      for (final h in block.periods.expand((q) => q.homework)) h.id: h,
    }.values.toList();
    final link = block.periods
        .map((q) => q.onlineLink)
        .firstWhereOrNull((l) => l != null && l.isNotEmpty);

    return _PermissionsHolder(
      builder: (context, perms, onPermissions) {
        // What the server allows for this lesson, once its detail is loaded;
        // unknown permissions (not loaded, failed, none sent) offer everything.
        final canRegister = perms == null || perms.accessClassRegister;
        final canExam = perms == null || perms.createExam;
        final canRoom = perms == null || perms.editRoom;
        final canInfo = perms == null || perms.writeNotesAll;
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
            if (notOwn)
              _NotOwnNote(period: p, names: names, colleague: colleague),
            // No class register for supervisions or lessons without a class.
            if (onOpenClassRegister != null &&
                canRegister &&
                !block.isCancelled &&
                block.periods.any((q) => !q.isCancelled && q.canHoldExam))
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: FilledButton.tonalIcon(
                  key: const ValueKey('details-classreg'),
                  onPressed: () => onOpenClassRegister(this.block),
                  icon: const Icon(Icons.fact_check_outlined),
                  label: Text(context.l10n.teacherDetailsClassRegister),
                ),
              ),
            if (onOpenGrades != null &&
                !block.isCancelled &&
                block.periods.any(
                  (q) => !q.isCancelled && q.canHoldExam && q.lessonId > 0,
                ))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: OutlinedButton.icon(
                  key: const ValueKey('lesson-grades'),
                  onPressed: () => onOpenGrades(this.block),
                  icon: const Icon(Icons.grade_outlined),
                  label: Text(context.l10n.teacherDetailsGrades),
                ),
              ),
            if (onCreateExam != null &&
                canExam &&
                !block.isCancelled &&
                // Never in supervisions or anything without a class.
                block.periods.any((q) => !q.isCancelled && q.canHoldExam) &&
                !block.periods.any((q) => q.isSchoolExam))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: OutlinedButton.icon(
                  key: const ValueKey('lesson-exam-create'),
                  onPressed: started ? null : () => onCreateExam(this.block),
                  icon: const Icon(Icons.assignment_add),
                  label: Text(context.l10n.teacherDetailsCreateExam),
                ),
              ),
            if (started &&
                onCreateExam != null &&
                canExam &&
                !block.isCancelled &&
                block.periods.any((q) => !q.isCancelled && q.canHoldExam) &&
                !block.periods.any((q) => q.isSchoolExam))
              Padding(
                key: const ValueKey('lesson-exam-locked'),
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  context.l10n.teacherDetailsExamLocked,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            if (noteKeys.isNotEmpty || onEditLessonInfo != null)
              _UserNoteSection(
                block: block,
                noteKeys: noteKeys,
                serverExams: onCreateExam != null,
                onEditLessonInfo: onEditLessonInfo == null
                    ? null
                    : () => onEditLessonInfo(this.block),
              ),
            if (onEditLessonInfo != null)
              _NotesSection(
                key: const ValueKey('pupil-notes'),
                title: context.l10n.teacherNotesForPupils,
                text: {
                  for (final q in block.periods)
                    if (q.infoText.trim().isNotEmpty) q.infoText.trim(),
                }.join('\n'),
                editKey: const ValueKey('lesson-info-edit'),
                showEdit: canInfo,
                onEdit: () => onEditLessonInfo(this.block),
              ),
            if (staffNotes != null)
              _StaffNotesSection(
                key: ValueKey('staff-notes-${this.block.first.id}'),
                block: this.block,
                access: staffNotes,
                onLoaded: onPermissions,
              ),
            for (final a in absences) _AbsenceNote(absence: a),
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
            if (onRoomAction != null && canRoom && !block.isCancelled)
              _RoomSection(
                period: p,
                names: names,
                onOpen: onOpenElement,
                // Rooms can only change before the lesson starts.
                editable: !started,
                onAction: (a) => onRoomAction(this.block, a),
              )
            else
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
      },
    );
  }
}

/// Holds the lesson's [LessonPermissions] once the staff-notes load (the
/// calendar entry detail) reports them; null until then.
class _PermissionsHolder extends StatefulWidget {
  const _PermissionsHolder({required this.builder});

  final Widget Function(
    BuildContext context,
    LessonPermissions? permissions,
    ValueChanged<LessonPermissions?> onPermissions,
  )
  builder;

  @override
  State<_PermissionsHolder> createState() => _PermissionsHolderState();
}

class _PermissionsHolderState extends State<_PermissionsHolder> {
  LessonPermissions? _permissions;

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _permissions, (p) {
        if (mounted) setState(() => _permissions = p);
      });
}

/// "Taught by …" on a lesson in a teacher's own timetable that someone else
/// gives.
class _NotOwnNote extends StatelessWidget {
  const _NotOwnNote({
    required this.period,
    required this.names,
    required this.colleague,
  });

  final Period period;
  final NameResolver names;

  /// A colleague's lesson (else one a substitute holds for the teacher).
  final bool colleague;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final who = [
      for (final t in period.ofType(ElementType.teacher))
        if (t.id != 0) names.longName(t),
    ].join(', ');
    final l = context.l10n;
    final text = colleague
        ? (who.isEmpty
              ? l.teacherNotOwnColleagueUnknown
              : l.teacherNotOwnColleague(who))
        : who.isEmpty
        ? l.teacherNotOwnNone
        : l.teacherNotOwnSubstitute(who);
    return Padding(
      key: const ValueKey('details-not-own'),
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.person_outline,
            size: 20,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Absent · reason" with the excuse state and the absence's own text.
class _AbsenceNote extends StatelessWidget {
  const _AbsenceNote({required this.absence});
  final AbsenceItem absence;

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
            ],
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
    final (sDefBg, sDefFg, _) = supervisionDefaults(cs);
    final (sBg, sFg) = colors(settings.supervisionColor, sDefBg, sDefFg);
    final (rDefBg, rDefFg, _) = roomBookingDefaults(cs);
    final (rBg, rFg) = colors(settings.roomBookingColor, rDefBg, rDefFg);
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
      if (!block.isCancelled && block.first.isBreakSupervision)
        _chip(Icons.visibility_outlined, l.teacherSupervision, sBg, sFg),
      if (!block.isCancelled && block.first.isRoomBooking)
        _chip(Icons.meeting_room_outlined, l.teacherRoomBooking, rBg, rFg),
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

/// The rooms of an own lesson, each with ⟳ (replace) and × (remove), and +
/// (add) after them; only while [editable] (before the lesson starts).
class _RoomSection extends StatelessWidget {
  const _RoomSection({
    required this.period,
    required this.names,
    required this.onOpen,
    required this.editable,
    required this.onAction,
  });

  final Period period;
  final NameResolver names;
  final ValueChanged<TimetableTarget>? onOpen;
  final bool editable;
  final ValueChanged<RoomAction> onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final refs = period.ofType(ElementType.room).toList();
    final l = context.l10n;
    // Greyed out (disabled) once the lesson has started.
    Widget icon(String key, IconData i, String tip, VoidCallback onTap) =>
        IconButton(
          key: ValueKey(key),
          icon: Icon(i, size: 20),
          tooltip: tip,
          visualDensity: VisualDensity.compact,
          onPressed: editable ? onTap : null,
        );
    return Padding(
      key: const ValueKey('details-rooms'),
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.timetableDetailsRooms, style: theme.textTheme.titleSmall),
          const SizedBox(height: 6),
          Wrap(
            spacing: 4,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final r in refs)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: ElementChip(
                        element: r,
                        names: names,
                        onOpen: onOpen,
                      ),
                    ),
                    // Removed rooms (id 0) have nothing to replace.
                    if (r.id != 0) ...[
                      icon(
                        'room-replace-${r.id}',
                        Icons.autorenew,
                        l.teacherRoomReplace(names.longName(r)),
                        () => onAction(RoomAction.replace(r)),
                      ),
                      icon(
                        'room-remove-${r.id}',
                        Icons.close,
                        l.teacherRoomRemove(names.longName(r)),
                        () => onAction(RoomAction.remove(r)),
                      ),
                    ],
                  ],
                ),
              icon(
                'room-add',
                Icons.add,
                l.teacherRoomAdd,
                () => onAction(const RoomAction.add()),
              ),
            ],
          ),
          if (refs.isEmpty && !editable) Text(l.teacherNoRoom),
          if (!editable)
            Padding(
              key: const ValueKey('details-rooms-locked'),
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l.teacherRoomLocked,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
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
  String? helper,
}) => showDialog<String>(
  context: context,
  builder: (_) => _LessonDetailsDialog(
    title: title,
    initial: initial,
    dismissLabel: dismissLabel,
    hint: hint,
    helper: helper,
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
    required this.helper,
  });
  final String title;
  final String initial;
  final String? dismissLabel;
  final String? hint;
  final String? helper;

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
          helperText: widget.helper ?? l.timetableNotePrivate,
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

/// A titled server note of a teacher's own lesson ("Notes for pupils" /
/// "Notes for teachers") with its edit button.
class _NotesSection extends StatelessWidget {
  const _NotesSection({
    super.key,
    required this.title,
    this.text = '',
    this.textKey,
    this.editKey,
    this.onEdit,
    this.showEdit = true,
    this.children = const [],
  });

  final String title;

  /// Null: not known yet (no text line).
  final String? text;
  final Key? textKey;
  final Key? editKey;

  /// Null greys the button out (e.g. while saving).
  final VoidCallback? onEdit;
  final bool showEdit;

  /// Shown below the text (loading, errors, hints).
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final text = this.text;
    final empty = text == null || text.isEmpty;
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          if (text != null)
            Text(
              empty ? l.teacherNotesNone : text,
              key: textKey,
              style: empty ? muted : theme.textTheme.bodyMedium,
            ),
          ...children,
          if (showEdit)
            TextButton.icon(
              key: editKey,
              onPressed: onEdit,
              icon: Icon(empty ? Icons.add : Icons.edit_outlined),
              label: Text(empty ? l.teacherNotesAdd : l.teacherNotesEdit),
            ),
        ],
      ),
    );
  }
}

/// "Notes for teachers" of a teacher's own lesson: loaded when the sheet
/// opens, edited and saved in place (the sheet stays open).
class _StaffNotesSection extends StatefulWidget {
  const _StaffNotesSection({
    super.key,
    required this.block,
    required this.access,
    this.onLoaded,
  });

  final LessonBlock block;
  final StaffNotesAccess access;

  /// Called with the lesson's permissions when its detail has loaded.
  final ValueChanged<LessonPermissions?>? onLoaded;

  @override
  State<_StaffNotesSection> createState() => _StaffNotesSectionState();
}

class _StaffNotesSectionState extends State<_StaffNotesSection> {
  StaffNotes? _notes;
  String? _loadError;
  String? _saveError;
  var _saving = false;

  static String _message(Object e) => e is UntisException ? e.message : '$e';

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final notes = await widget.access.load(widget.block);
      if (!mounted) return;
      setState(() => _notes = notes);
      widget.onLoaded?.call(notes.permissions);
    } catch (e) {
      if (mounted) setState(() => _loadError = _message(e));
    }
  }

  Future<void> _edit() async {
    final before = _notes?.text ?? '';
    final l = context.l10n;
    final text = await askLessonDetails(
      context,
      title: before.isEmpty ? l.teacherStaffNotesAdd : l.teacherStaffNotesEdit,
      initial: before,
      hint: l.teacherStaffNotesHint,
      helper: l.teacherStaffNotesHelper,
    );
    if (text == null || text.trim() == before || !mounted) return;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      final saved = await widget.access.save(widget.block, text.trim());
      if (mounted) setState(() => _notes = saved);
    } catch (e) {
      if (mounted) {
        setState(() => _saveError = l.teacherNotesSaveError(_message(e)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall;
    final notes = _notes;
    final error = _loadError;
    final l = context.l10n;
    if (notes == null) {
      return _NotesSection(
        title: l.teacherStaffNotes,
        showEdit: false,
        text: null,
        children: [
          if (error == null)
            const Padding(
              key: ValueKey('staff-notes-loading'),
              padding: EdgeInsets.symmetric(vertical: 4),
              child: LinearProgressIndicator(),
            )
          else
            Text(
              l.teacherStaffNotesLoadError(error),
              key: const ValueKey('staff-notes-error'),
              style: small?.copyWith(color: theme.colorScheme.error),
            ),
        ],
      );
    }
    return _NotesSection(
      title: l.teacherStaffNotes,
      text: notes.text,
      textKey: const ValueKey('staff-notes-text'),
      editKey: const ValueKey('staff-notes-edit'),
      showEdit: notes.editable,
      onEdit: _saving ? null : _edit,
      children: [
        if (_saving)
          const Padding(
            key: ValueKey('staff-notes-saving'),
            padding: EdgeInsets.symmetric(vertical: 4),
            child: LinearProgressIndicator(),
          ),
        if (_saveError case final e?)
          Text(
            e,
            key: const ValueKey('staff-notes-save-error'),
            style: small?.copyWith(color: theme.colorScheme.error),
          ),
        if (!notes.editable)
          Text(
            l.teacherStaffNotesReadOnly,
            key: const ValueKey('staff-notes-readonly'),
            style: small?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
      ],
    );
  }
}

/// The user's own additions: lesson details, homework and the custom exam
/// mark.
class _UserNoteSection extends ConsumerWidget {
  const _UserNoteSection({
    required this.block,
    required this.noteKeys,
    this.serverExams = false,
    this.onEditLessonInfo,
  });
  final LessonBlock block;
  final List<String> noteKeys;

  /// Teachers edit the lesson info on the server ("Notes for pupils", its
  /// own section) instead of a details note on this device.
  final VoidCallback? onEditLessonInfo;

  /// Teachers with the class register create exams on the server ("Create
  /// exam" above), so the device-only "Mark as exam" is not offered.
  final bool serverExams;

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
                subtitle: Text(
                  onEditLessonInfo == null
                      ? l.timetableYourDetails
                      : l.teacherYourDetailsDeviceOnly,
                ),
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
              // Teachers: "Notes for pupils" below instead.
              if (onEditLessonInfo == null)
                TextButton.icon(
                  key: const ValueKey('lesson-details-edit'),
                  onPressed: editDetails,
                  icon: Icon(
                    note.text.isEmpty ? Icons.add : Icons.edit_outlined,
                  ),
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
              else if (!schoolExam && !serverExams)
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
