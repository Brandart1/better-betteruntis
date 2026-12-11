/// The account's own absences in "My timetable": which ones to load, where
/// they sit in a day column, and the strip that marks them.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/info.dart';
import '../../core/models.dart';
import '../../l10n/l10n.dart';
import '../infocenter/absences_tab.dart' show schoolYearEnd, schoolYearStart;
import '../infocenter/info_common.dart' show successColors;
import '../infocenter/info_providers.dart';
import 'timetable_utils.dart';

/// Whether "My timetable" of [a] is a pupil's (the own one or the selected
/// child's) whose absences the account may read.
bool showsOwnAbsences(Account a) =>
    !a.anonymous &&
    a.personalTarget?.type == ElementType.student &&
    (a.rights.isEmpty || a.rights.contains('R_MY_ABSENCES'));

/// The absence query covering the week starting [weekStart], or null when
/// [a] has no absences to show. Weeks of the current school year share the
/// Info center's default query (one request, one cache entry); other weeks
/// ask for themselves.
InfoQuery? absenceQueryFor(Account a, DateTime weekStart, DateTime now) {
  if (!showsOwnAbsences(a)) return null;
  final weekEnd = addDays(weekStart, 6);
  final yearStart = schoolYearStart(now);
  final yearEnd = schoolYearEnd(now);
  if (!weekEnd.isBefore(yearStart) && !weekStart.isAfter(yearEnd)) {
    return InfoQuery(a, start: yearStart, end: yearEnd);
  }
  return InfoQuery(a, start: weekStart, end: weekEnd);
}

/// Absences of the week starting on [WeekAbsences.weekStart] for "My
/// timetable"; empty while loading, on errors and for accounts without
/// absences (the timetable itself must never depend on them).
final weekAbsencesProvider = Provider.autoDispose
    .family<List<AbsenceItem>, WeekAbsences>((ref, w) {
      final q = absenceQueryFor(w.account, w.weekStart, DateTime.now());
      if (q == null) return const [];
      final all = ref.watch(absencesProvider(q)).value?.data;
      if (all == null) return const [];
      final from = w.weekStart;
      final to = addDays(w.weekStart, 7);
      return [
        for (final a in all)
          if (a.start.isBefore(to) && a.end.isAfter(from)) a,
      ];
    });

/// Key of [weekAbsencesProvider] (by account id, like the week requests).
class WeekAbsences {
  const WeekAbsences(this.account, this.weekStart);

  final Account account;
  final DateTime weekStart;

  @override
  bool operator ==(Object other) =>
      other is WeekAbsences &&
      other.account.id == account.id &&
      other.account.selectedChildId == account.selectedChildId &&
      other.weekStart == weekStart;

  @override
  int get hashCode =>
      Object.hash(account.id, account.selectedChildId, weekStart);
}

/// The part of one absence that falls on one day, in minutes of that day.
class AbsenceSpan {
  const AbsenceSpan(this.absence, this.startMinute, this.endMinute);

  final AbsenceItem absence;
  final int startMinute;
  final int endMinute;

  bool covers(DateTime start, DateTime end) {
    final s = minuteOfDay(start);
    final e = sameDay(start, end) ? minuteOfDay(end) : 24 * 60;
    return startMinute < e && s < endMinute;
  }
}

/// The parts of [absences] on [date], earliest first.
List<AbsenceSpan> absenceSpansOn(
  Iterable<AbsenceItem> absences,
  DateTime date,
) {
  final dayStart = dateOnly(date);
  final dayEnd = addDays(dayStart, 1);
  final spans = <AbsenceSpan>[];
  for (final a in absences) {
    if (!a.start.isBefore(dayEnd) || !a.end.isAfter(dayStart)) continue;
    final from = a.start.isBefore(dayStart) ? 0 : minuteOfDay(a.start);
    final to = a.end.isBefore(dayEnd) ? minuteOfDay(a.end) : 24 * 60;
    if (to > from) spans.add(AbsenceSpan(a, from, to));
  }
  spans.sort((x, y) => x.startMinute.compareTo(y.startMinute));
  return spans;
}

/// Absences that overlap the lesson from [start] to [end].
List<AbsenceItem> absencesDuring(
  Iterable<AbsenceItem> absences,
  DateTime start,
  DateTime end,
) => [
  for (final a in absences)
    if (a.start.isBefore(end) && a.end.isAfter(start)) a,
];

/// "Absent · Illness" (the reason, when the school gave one).
String absenceLabel(AbsenceItem a, [AppLocalizations? l]) {
  l ??= englishL10n;
  final reason = a.reason.trim();
  return reason.isEmpty
      ? l.timetableAbsent
      : l.timetableAbsentWithReason(reason);
}

/// Background and text colours of an absence mark: the success colours when
/// excused, the error colours otherwise.
({Color bg, Color fg}) absenceColors(BuildContext context, AbsenceItem a) {
  if (a.excused) return successColors(context);
  final cs = Theme.of(context).colorScheme;
  return (bg: cs.errorContainer, fg: cs.onErrorContainer);
}

/// Width of the absence strip at the left edge of a day column.
double absenceStripWidth({required bool detailed}) => detailed ? 24 : 13;

/// The vertical strip that marks an absence beside the lessons it covers,
/// with the reason written along it.
class AbsenceStrip extends StatelessWidget {
  const AbsenceStrip({
    super.key,
    required this.absence,
    this.detailed = false,
    this.onTap,
  });

  final AbsenceItem absence;

  /// Day view: wider, larger text.
  final bool detailed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = absenceColors(context, absence);
    final l = context.l10n;
    final label = absenceLabel(absence, l);
    return Semantics(
      button: onTap != null,
      label: absence.excused
          ? l.timetableAbsenceStripExcused(label)
          : l.timetableAbsenceStripUnexcused(label),
      excludeSemantics: true,
      child: Material(
        color: colors.bg,
        borderRadius: BorderRadius.circular(detailed ? 6 : 4),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: RotatedBox(
              quarterTurns: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.fade,
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.2),
                  style: TextStyle(
                    color: colors.fg,
                    fontSize: detailed ? 13 : 9,
                    height: 1.1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Vertical extent of [span] on a scale from [startMinute] to [endMinute]
/// with [pxPerMinute]; null when it lies outside.
(double top, double height)? absenceExtent(
  AbsenceSpan span,
  int startMinute,
  int endMinute,
  double pxPerMinute,
) {
  final from = math.max(span.startMinute, startMinute);
  final to = math.min(span.endMinute, endMinute);
  if (to <= from) return null;
  return ((from - startMinute) * pxPerMinute, (to - from) * pxPerMinute);
}
