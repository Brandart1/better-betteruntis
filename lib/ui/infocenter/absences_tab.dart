import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/absence_stats.dart';
import '../../core/info.dart';
import '../../core/interfaces.dart';
import '../../core/models.dart';
import '../../l10n/l10n.dart';
import '../timetable/timetable_utils.dart';
import 'absence_lessons.dart';
import 'absence_report_screen.dart';
import 'absences_by_subject_screen.dart';
import 'info_common.dart';
import 'info_providers.dart';

enum AbsenceRange {
  schoolYear(null),
  days7(7),
  days14(14),
  days30(30),
  days90(90);

  const AbsenceRange(this.days);
  final int? days;

  String labelOf(AppLocalizations l) => switch (days) {
    null => l.infocenterRangeSchoolYear,
    final d => l.infocenterRangeDays(d),
  };
}

/// Start of the current school year: Sep 1 of this year, or of last year
/// before September. (The master-data school years aren't exposed to the UI.)
DateTime schoolYearStart(DateTime now) =>
    DateTime(now.month >= 9 ? now.year : now.year - 1, 9, 1);

/// Last day of the current school year (Aug 31).
DateTime schoolYearEnd(DateTime now) =>
    DateTime(schoolYearStart(now).year + 1, 8, 31);

class AbsenceFilter {
  const AbsenceFilter({
    this.onlyUnexcused = false,
    this.reverse = false,
    this.range = AbsenceRange.schoolYear,
  });

  final bool onlyUnexcused;

  /// Oldest first instead of newest first.
  final bool reverse;
  final AbsenceRange range;

  AbsenceFilter copyWith({
    bool? onlyUnexcused,
    bool? reverse,
    AbsenceRange? range,
  }) => AbsenceFilter(
    onlyUnexcused: onlyUnexcused ?? this.onlyUnexcused,
    reverse: reverse ?? this.reverse,
    range: range ?? this.range,
  );

  /// From the range's start up to the end of the school year, so absences
  /// reported in advance show up too.
  (DateTime, DateTime) dates(DateTime now) {
    final today = dateOnly(now);
    final days = range.days;
    return (
      days == null ? schoolYearStart(now) : addDays(today, -days),
      schoolYearEnd(now),
    );
  }

  List<AbsenceItem> apply(List<AbsenceItem> items) {
    final out =
        [
          for (final a in items)
            if (!onlyUnexcused || !a.excused) a,
        ]..sort(
          (a, b) =>
              reverse ? a.start.compareTo(b.start) : b.start.compareTo(a.start),
        );
    return out;
  }
}

final absenceFilterProvider =
    NotifierProvider<SessionValue<AbsenceFilter>, AbsenceFilter>(
      () => SessionValue(const AbsenceFilter()),
    );

/// Summary over all absences in the range (independent of the toggles).
({int total, int unexcused, double hours}) absenceSummary(
  List<AbsenceItem> items,
) {
  var minutes = 0;
  for (final a in items) {
    final m = a.end.difference(a.start).inMinutes;
    if (m > 0) minutes += m;
  }
  return (
    total: items.length,
    unexcused: items.where((a) => !a.excused).length,
    hours: minutes / 60,
  );
}

/// "2 h", "2.5 h" (German "2,5 h").
String formatHours(AppLocalizations l, double h) => l.infocenterHours(
  h == h.roundToDouble()
      ? '${h.round()}'
      : NumberFormat('0.0', l.localeName).format(h),
);

class AbsencesTab extends ConsumerWidget {
  const AbsencesTab({super.key, required this.account});
  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final filter = ref.watch(absenceFilterProvider);
    final (start, end) = filter.dates(now);
    final q = InfoQuery(account, start: start, end: end);
    final p = absencesProvider(q);
    final value = ref.watch(p);
    final notifier = ref.read(absenceFilterProvider.notifier);
    final l = context.l10n;

    final header = Align(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: kInfoMaxWidth),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              FilterChip(
                key: const ValueKey('absences-only-unexcused'),
                label: Text(l.infocenterOnlyUnexcused),
                selected: filter.onlyUnexcused,
                onSelected: (v) =>
                    notifier.set(filter.copyWith(onlyUnexcused: v)),
              ),
              FilterChip(
                key: const ValueKey('absences-reverse'),
                avatar: Icon(
                  filter.reverse ? Icons.arrow_upward : Icons.arrow_downward,
                  size: 18,
                ),
                showCheckmark: false,
                label: Text(
                  filter.reverse
                      ? l.infocenterOldestFirst
                      : l.infocenterNewestFirst,
                ),
                selected: filter.reverse,
                onSelected: (v) => notifier.set(filter.copyWith(reverse: v)),
              ),
              // The same chip as its neighbours, so it looks the same.
              FilterChip(
                key: const ValueKey('absences-by-subject'),
                avatar: const Icon(Icons.bar_chart, size: 18),
                showCheckmark: false,
                label: Text(l.infocenterBySubject),
                selected: false,
                onSelected: (_) => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => AbsencesBySubjectScreen(account: account),
                  ),
                ),
              ),
              PopupMenuButton<AbsenceRange>(
                key: const ValueKey('absences-range'),
                tooltip: l.infocenterTimeRange,
                initialValue: filter.range,
                onSelected: (r) => notifier.set(filter.copyWith(range: r)),
                itemBuilder: (_) => [
                  for (final r in AbsenceRange.values)
                    PopupMenuItem(value: r, child: Text(r.labelOf(l))),
                ],
                child: IgnorePointer(
                  child: FilterChip(
                    avatar: const Icon(Icons.date_range, size: 18),
                    showCheckmark: false,
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(filter.range.labelOf(l)),
                        const Icon(Icons.arrow_drop_down, size: 18),
                      ],
                    ),
                    selected: false,
                    onSelected: (_) {},
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return CachedListView<List<AbsenceItem>>(
      value: value,
      onRefresh: () async {
        // Pupils and parents: ask the school's absence rights again too.
        if (!account.anonymous && absenceStudentId(account) != null) {
          await ref
              .read(infoCenterRepositoryProvider)
              .absenceRights(account, force: true);
          ref.invalidate(absenceRightsProvider(account));
        }
        await forceRefresh(ref, #absences, p, q);
      },
      errorTitle: l.infocenterAbsencesLoadFailed,
      header: header,
      isEmpty: (items) => items.isEmpty,
      empty: InfoEmptyState(
        icon: Icons.verified_outlined,
        title: l.infocenterNoAbsences,
        message: l.infocenterNoAbsencesInRange,
      ),
      builder: (context, items) {
        final summary = absenceSummary(items);
        final shown = filter.apply(items);
        // The timetable of the days with absences, for "Whole day" /
        // "Partial" (cached weeks are not loaded again).
        final lessons = ref
            .watch(
              absenceLessonsProvider(
                AbsenceWeeks(account, absenceMondays(items)),
              ),
            )
            .value;
        return [
          SliverToBoxAdapter(child: _SummaryCard(summary: summary)),
          if (shown.isEmpty)
            SliverToBoxAdapter(
              child: InfoEmptyState(
                icon: Icons.thumb_up_alt_outlined,
                title: l.infocenterNoUnexcusedAbsences,
              ),
            )
          else
            SliverList.list(
              children: [
                for (final a in shown)
                  AbsenceCard(
                    account: account,
                    absence: a,
                    now: now,
                    coverage: lessons == null ? null : dayCoverage(a, lessons),
                  ),
              ],
            ),
          // Room for the "Report absence" button.
          if (showsReportAbsence(ref, account))
            const SliverToBoxAdapter(child: SizedBox(height: 72)),
        ];
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summary});
  final ({int total, int unexcused, double hours}) summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = context.l10n;
    Widget stat(String key, String value, String label, {Color? color}) =>
        Expanded(
          child: Column(
            children: [
              Text(
                value,
                key: ValueKey('absences-summary-$key'),
                style: theme.textTheme.headlineSmall?.copyWith(color: color),
              ),
              Text(
                label,
                style: theme.textTheme.labelMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
    return Card.filled(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Row(
          children: [
            stat('total', '${summary.total}', l.infocenterSummaryAbsences),
            stat(
              'unexcused',
              '${summary.unexcused}',
              l.infocenterUnexcused,
              color: summary.unexcused > 0 ? cs.error : null,
            ),
            stat(
              'hours',
              formatHours(l, summary.hours),
              l.infocenterSummaryTotal,
            ),
          ],
        ),
      ),
    );
  }
}

/// "Mon, 10 Nov · 07:45–09:20" or "Mon, 10 Nov 07:45 – Tue, 11 Nov 13:05".
String absenceWhen(BuildContext context, AbsenceItem a, DateTime now) {
  final l = context.l10n;
  final dateFmt = dateFormat(
    context,
    a.start.year == now.year
        ? l.infocenterPatternDay
        : l.infocenterPatternDayYear,
  );
  final time = dateFormat(context, 'HH:mm');
  return sameDay(a.start, a.end)
      ? '${dateFmt.format(a.start)} · ${formatTimeRange(context, a.start, a.end)}'
      : '${dateFmt.format(a.start)} ${time.format(a.start)} – '
            '${dateFmt.format(a.end)} ${time.format(a.end)}';
}

/// Opens the details of [a]. Returns true when the absence was deleted.
Future<bool> showAbsenceDetails(
  BuildContext context,
  Account account,
  AbsenceItem a,
  DateTime now, {
  bool showAllAbsences = false,
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => AbsenceDetailsSheet(
        account: account,
        absence: a,
        now: now,
        showAllAbsences: showAllAbsences,
      ),
    ) ??
    false;

/// Who `createdUser` / `updatedUser` is: this account, another parent (an
/// email), or a teacher (a short name like "Fch"). Null when unknown.
String? describeAbsenceUser(AppLocalizations l, String user, Account account) {
  final u = user.trim();
  if (u.isEmpty) return null;
  if (u.toLowerCase() == account.username.trim().toLowerCase()) {
    return l.infocenterUserYou;
  }
  if (u.contains('@')) return l.infocenterUserParent(u);
  return l.infocenterUserTeacher(u);
}

/// Everything known about one absence; for parents also who entered it and,
/// when the school still allows it, a delete button.
class AbsenceDetailsSheet extends ConsumerStatefulWidget {
  const AbsenceDetailsSheet({
    super.key,
    required this.account,
    required this.absence,
    required this.now,
    this.showAllAbsences = false,
  });
  final Account account;
  final AbsenceItem absence;
  final DateTime now;

  /// Adds an "All absences" button (when opened from the timetable).
  final bool showAllAbsences;

  @override
  ConsumerState<AbsenceDetailsSheet> createState() =>
      _AbsenceDetailsSheetState();
}

class _AbsenceDetailsSheetState extends ConsumerState<AbsenceDetailsSheet> {
  late final Future<AbsenceRecord?>? _record = _lookUpRecord();

  /// Parents: always. Pupils: only when the school lets them report or
  /// delete (one `absences/meta` request, cached). Others: not at all.
  Future<AbsenceRecord?>? _lookUpRecord() {
    final repo = ref.read(infoCenterRepositoryProvider);
    final account = widget.account;
    if (canReportAbsences(account)) {
      return repo.absenceRecord(account, widget.absence);
    }
    if (!isPupilAccount(account)) return null;
    return ref.read(absenceRightsProvider(account).future).then((r) async {
      if (!r.canReport && !r.canDelete) return null;
      return repo.absenceRecord(account, widget.absence);
    });
  }

  bool _deleting = false;
  String? _deleteError;

  Future<void> _delete() async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.infocenterDeleteAbsenceTitle),
        content: Text(l.infocenterDeleteAbsenceBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.commonCancel),
          ),
          FilledButton(
            key: const ValueKey('absence-delete-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.infocenterDelete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() {
      _deleting = true;
      _deleteError = null;
    });
    try {
      await ref
          .read(infoCenterRepositoryProvider)
          .deleteAbsence(widget.account, widget.absence.id);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _deleting = false;
        _deleteError = e is UntisException ? e.message : '$e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = widget.absence;
    final now = widget.now;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l = context.l10n;
    final minutes = a.end.difference(a.start).inMinutes;
    // Lessons of the account's own timetable the absence touches; the row
    // stays out while loading and when the timetable isn't available.
    final missed = ref
        .watch(
          absenceLessonsProvider(
            AbsenceWeeks(widget.account, absenceMondays([a])),
          ),
        )
        .value;
    final missedLessons = missed == null
        ? null
        : dayCoverage(a, missed)?.affected;
    Widget row(IconData icon, String label, String value) => ListTile(
      dense: true,
      leading: Icon(icon),
      title: Text(label, style: theme.textTheme.labelMedium),
      subtitle: Text(value, style: theme.textTheme.bodyLarge),
    );
    Widget note(String text, {Color? color}) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
      child: Text(
        text,
        style: theme.textTheme.bodySmall?.copyWith(
          color: color ?? cs.onSurfaceVariant,
        ),
      ),
    );

    final record = _record == null
        ? const <Widget>[]
        : [
            FutureBuilder<AbsenceRecord?>(
              future: _record,
              builder: (context, snap) {
                if (snap.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    child: LinearProgressIndicator(),
                  );
                }
                if (snap.hasError) {
                  return note(l.infocenterRecordLoadFailed);
                }
                final r = snap.data;
                if (r == null) return const SizedBox.shrink();
                final by = describeAbsenceUser(
                  l,
                  r.createdUser,
                  widget.account,
                );
                final changed = r.updatedUser.trim() == r.createdUser.trim()
                    ? null
                    : describeAbsenceUser(l, r.updatedUser, widget.account);
                final stamp = dateFormat(context, l.infocenterPatternStamp);
                return Column(
                  key: const ValueKey('absence-record'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (by != null)
                      row(
                        Icons.person_outline,
                        l.infocenterEnteredBy,
                        r.created == null
                            ? by
                            : '$by · ${stamp.format(r.created!)}',
                      ),
                    if (changed != null)
                      row(
                        Icons.edit_outlined,
                        l.infocenterLastChangedBy,
                        changed,
                      ),
                    if (r.canEdit && r.canDelete) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                        child: OutlinedButton.icon(
                          key: const ValueKey('absence-delete'),
                          onPressed: _deleting ? null : _delete,
                          icon: _deleting
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.delete_outline),
                          label: Text(l.infocenterDeleteAbsence),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: cs.error,
                            minimumSize: const Size.fromHeight(44),
                          ),
                        ),
                      ),
                      if (_deleteError case final err?)
                        note(l.infocenterDeleteFailed(err), color: cs.error),
                    ] else
                      note(l.infocenterCannotChangeAbsence),
                  ],
                );
              },
            ),
          ];

    return SafeArea(
      child: SingleChildScrollView(
        key: const ValueKey('absence-details'),
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                l.infocenterAbsence,
                style: theme.textTheme.titleLarge,
              ),
            ),
            row(Icons.event, l.infocenterWhen, absenceWhen(context, a, now)),
            if (minutes > 0)
              row(
                Icons.timelapse,
                l.infocenterDuration,
                formatHours(l, minutes / 60),
              ),
            if (missedLessons != null && missedLessons > 0)
              KeyedSubtree(
                key: const ValueKey('absence-missed-lessons'),
                child: row(
                  Icons.school_outlined,
                  l.infocenterMissedLessons,
                  l.infocenterLessonCount(missedLessons),
                ),
              ),
            if (a.start.isAfter(now))
              row(
                Icons.upcoming_outlined,
                l.infocenterStatus,
                l.infocenterUpcoming,
              ),
            row(
              a.excused ? Icons.check_circle_outline : Icons.priority_high,
              l.infocenterExcused,
              a.excused ? l.infocenterYes : l.infocenterNo,
            ),
            if (a.excuseStatus.trim().isNotEmpty)
              row(
                Icons.fact_check_outlined,
                l.infocenterExcuse,
                a.excuseStatus.trim(),
              ),
            if (a.reason.trim().isNotEmpty)
              row(Icons.label_outline, l.infocenterReason, a.reason.trim()),
            if (a.text.trim().isNotEmpty)
              row(Icons.notes, l.infocenterNote, a.text.trim()),
            ...record,
            if (widget.showAllAbsences)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                child: OutlinedButton.icon(
                  key: const ValueKey('absence-all'),
                  onPressed: () {
                    final router = GoRouter.of(context);
                    Navigator.of(context).pop(false);
                    router.push('/info/absences');
                  },
                  icon: const Icon(Icons.list_alt),
                  label: Text(l.infocenterAllAbsences),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class AbsenceCard extends ConsumerWidget {
  const AbsenceCard({
    super.key,
    required this.account,
    required this.absence,
    required this.now,
    this.coverage,
  });
  final Account account;
  final AbsenceItem absence;
  final DateTime now;

  /// Whole day or partial, from the timetable; null while unknown.
  final DayCoverage? coverage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = absence;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final ok = successColors(context);
    final l = context.l10n;
    final when = absenceWhen(context, a, now);
    return Card.outlined(
      key: ValueKey('absence-${a.id}'),
      margin: const EdgeInsets.symmetric(vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          final messenger = ScaffoldMessenger.of(context);
          if (await showAbsenceDetails(context, account, a, now)) {
            ref.invalidate(absencesProvider);
            messenger.showSnackBar(
              SnackBar(content: Text(l.infocenterAbsenceDeleted)),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(when, style: theme.textTheme.titleSmall),
                  ),
                  a.excused
                      ? InfoChip(
                          l.infocenterExcused,
                          icon: Icons.check,
                          background: ok.bg,
                          foreground: ok.fg,
                        )
                      : InfoChip(
                          l.infocenterUnexcused,
                          icon: Icons.priority_high,
                          background: cs.errorContainer,
                          foreground: cs.onErrorContainer,
                        ),
                ],
              ),
              if (coverage case final c?)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: InfoChip(
                    c.wholeDay
                        ? l.infocenterWholeDay
                        : l.infocenterPartialDay(c.affected, c.lessons),
                    key: ValueKey(
                      'absence-${a.id}-${c.wholeDay ? 'whole' : 'partial'}',
                    ),
                    icon: c.wholeDay ? Icons.event_busy : Icons.timelapse,
                    background: cs.secondaryContainer,
                    foreground: cs.onSecondaryContainer,
                  ),
                ),
              if (a.reason.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    a.reason.trim(),
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              if (a.excuseStatus.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    l.infocenterExcuseValue(a.excuseStatus.trim()),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
              if (a.text.trim().isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(a.text.trim(), style: theme.textTheme.bodySmall),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
