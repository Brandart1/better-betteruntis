/// Pure date/time helpers for the timetable UI (no widgets).
library;

import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../../core/models.dart';
import '../../l10n/l10n.dart';

/// Page index that corresponds to the current week/day in "infinite" pagers.
const kPagerOrigin = 10000;

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Monday of the week containing [d] (date only, DST-safe).
DateTime mondayOf(DateTime d) =>
    DateTime(d.year, d.month, d.day - (d.weekday - 1));

/// The day whose week the timetable treats as "this week" at [now]: [now]
/// itself on school days, the next Monday once the school week is over
/// (after the last of [weekdays], e.g. from Saturday for Mon–Fri).
DateTime weekShownOn(DateTime now, List<int> weekdays) {
  final today = dateOnly(now);
  final last = weekdays.isEmpty ? 5 : weekdays.reduce(math.max);
  if (today.weekday <= last) return today;
  return addDays(mondayOf(today), 7);
}

DateTime addDays(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days);

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

int minuteOfDay(DateTime d) => d.hour * 60 + d.minute;

/// Whole weeks between the Mondays of [from] and [to].
int weekOffset(DateTime from, DateTime to) =>
    (mondayOf(to).difference(mondayOf(from)).inHours / (24 * 7)).round();

String hhmm(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';

/// Locale-aware [DateFormat] that falls back to the default locale when the
/// app's locale has no date symbols loaded. In German a lone day of the
/// month gets its ordinal dot ("d MMM" → "9. Nov."), so the same patterns
/// serve both languages.
DateFormat dateFormat(BuildContext context, String pattern) {
  final l = Localizations.maybeLocaleOf(context);
  return localeDateFormat(pattern, l?.toLanguageTag(), l?.languageCode);
}

/// [dateFormat] for an explicit locale ([tag] e.g. "de-AT", [languageCode]
/// "de"); the default locale when [tag] is null or has no date symbols.
DateFormat localeDateFormat(
  String pattern,
  String? tag, [
  String? languageCode,
]) {
  if (tag != null) {
    try {
      if (DateFormat.localeExists(tag)) {
        final p = (languageCode ?? tag.split(RegExp('[-_]')).first) == 'de'
            ? germanDayDots(pattern)
            : pattern;
        return DateFormat(p, tag);
      }
    } catch (_) {}
  }
  return DateFormat(pattern);
}

/// [pattern] with a dot after every single `d` that has none ("EEE d MMM" →
/// "EEE d. MMM"); `dd` and quoted text stay as they are.
String germanDayDots(String pattern) {
  final out = StringBuffer();
  var quoted = false;
  for (var i = 0; i < pattern.length; i++) {
    final c = pattern[i];
    out.write(c);
    if (c == "'") quoted = !quoted;
    if (quoted || c != 'd') continue;
    final prev = i > 0 ? pattern[i - 1] : '';
    final next = i + 1 < pattern.length ? pattern[i + 1] : '';
    if (prev != 'd' && next != 'd' && next != '.') out.write('.');
  }
  return out.toString();
}

/// "10 – 14 Nov" or "27 Oct – 1 Nov" (or with years across a year boundary).
String formatWeekRange(BuildContext context, DateTime first, DateTime last) {
  final dm = dateFormat(context, 'd MMM');
  if (first.year != last.year) {
    final dmy = dateFormat(context, 'd MMM yyyy');
    return '${dmy.format(first)} – ${dmy.format(last)}';
  }
  if (first.month == last.month) {
    return '${dateFormat(context, 'd').format(first)} – ${dm.format(last)}';
  }
  return '${dm.format(first)} – ${dm.format(last)}';
}

/// The month(s) a week falls in, longest first, for the week title:
/// "December 2026", "Dec 2026"; "Nov – Dec 2026", "Nov – Dec";
/// "Dec 2026 – Jan 2027", "Dec – Jan". The day numbers are in the columns.
List<String> weekMonthLabels(
  BuildContext context,
  DateTime first,
  DateTime last,
) {
  String f(String pattern, DateTime d) =>
      dateFormat(context, pattern).format(d);
  if (first.year == last.year && first.month == last.month) {
    return [f('MMMM y', first), f('MMM y', first), f('MMM', first)];
  }
  final short = '${f('MMM', first)} – ${f('MMM', last)}';
  if (first.year == last.year) {
    return ['${f('MMM', first)} – ${f('MMM y', last)}', short];
  }
  return ['${f('MMM y', first)} – ${f('MMM y', last)}', short];
}

/// ISO 8601 week number (weeks start on Monday; week 1 holds 4 January).
int isoWeekNumber(DateTime date) {
  final d = DateTime.utc(date.year, date.month, date.day);
  final thursday = d.add(Duration(days: DateTime.thursday - d.weekday));
  final jan1 = DateTime.utc(thursday.year);
  return thursday.difference(jan1).inDays ~/ 7 + 1;
}

/// "just now", "5 min ago", "3 h ago", "on 9 Nov".
String formatUpdated(BuildContext context, DateTime? then, DateTime now) {
  final l = context.l10n;
  if (then == null) return l.timetableNotUpdatedYet;
  final diff = now.difference(then);
  if (diff.inMinutes < 1) return l.timetableUpdatedJustNow;
  if (diff.inMinutes < 60) return l.timetableUpdatedMinutesAgo(diff.inMinutes);
  if (diff.inHours < 24) return l.timetableUpdatedHoursAgo(diff.inHours);
  return l.timetableUpdatedOn(dateFormat(context, 'd MMM').format(then));
}

/// Weekdays (1 = Mon) to display: Mon–Fri plus Sat/Sun if the grid or the
/// periods contain them.
List<int> visibleWeekdays(TimeGrid grid, Iterable<Period> periods) {
  final days = {1, 2, 3, 4, 5};
  for (final d in [6, 7]) {
    if ((grid.days[d]?.isNotEmpty ?? false) ||
        periods.any((p) => p.start.weekday == d)) {
      days.add(d);
    }
  }
  return days.toList()..sort();
}

/// Units of [weekday], falling back to the first non-empty day.
List<TimeUnit> unitsFor(TimeGrid grid, int weekday) {
  final units = grid.days[weekday];
  if (units != null && units.isNotEmpty) return units;
  for (final d in [1, 2, 3, 4, 5, 6, 7]) {
    final u = grid.days[d];
    if (u != null && u.isNotEmpty) return u;
  }
  return const [];
}

/// Lesson-number label for a time span, e.g. "3" or "1–2" ("" if none).
String lessonNumbers(TimeGrid grid, DateTime start, DateTime end) {
  // Made-up hourly units: their labels aren't the school's lesson numbers.
  if (grid.isFallback) return '';
  final s = minuteOfDay(start), e = minuteOfDay(end);
  final hit = [
    for (final u in unitsFor(grid, start.weekday))
      if (u.start < e && u.end > s) u.label,
  ];
  if (hit.isEmpty) return '';
  return hit.length == 1 ? hit.first : '${hit.first}–${hit.last}';
}

/// Holiday covering [day], if any.
Holiday? holidayOn(List<Holiday> holidays, DateTime day) {
  final d = dateOnly(day);
  for (final h in holidays) {
    if (!d.isBefore(dateOnly(h.start)) && !d.isAfter(dateOnly(h.end))) return h;
  }
  return null;
}
