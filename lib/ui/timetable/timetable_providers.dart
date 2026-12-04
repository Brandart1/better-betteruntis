import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/lesson_notes.dart';
import '../../core/models.dart';
import '../../core/providers.dart';

/// Key of one week of one timetable. Equality uses the account id (not the
/// Account instance) so re-emitted accounts don't resubscribe the stream.
class WeekRequest {
  const WeekRequest(this.account, this.target, this.weekStart);

  final Account account;
  final TimetableTarget target;
  final DateTime weekStart;

  @override
  bool operator ==(Object other) =>
      other is WeekRequest &&
      other.account.id == account.id &&
      other.target == target &&
      other.weekStart == weekStart;

  @override
  int get hashCode => Object.hash(account.id, target, weekStart);
}

/// A day "My timetable" should show next (set when a notification about a
/// timetable change is opened); the timetable screen jumps there and
/// clears it.
final timetableJumpProvider = NotifierProvider<TimetableJump, DateTime?>(
  TimetableJump.new,
);

class TimetableJump extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;

  void set(DateTime? day) => state = day;
}

/// The date (and day view or not) the visible timetable shows: Browse opens
/// other timetables there instead of today, and a timetable screen that
/// becomes visible again (back, "My timetable") moves there.
final browseDateProvider =
    NotifierProvider<BrowseDate, ({DateTime date, bool day})?>(BrowseDate.new);

class BrowseDate extends Notifier<({DateTime date, bool day})?> {
  @override
  ({DateTime date, bool day})? build() => null;

  void set(({DateTime date, bool day})? shown) => state = shown;
}

/// Periods of one week as loaded, cache-first via
/// [TimetableRepository.watchWeek]. No automatic retry: the UI shows an error
/// with a retry button instead.
final rawWeekPeriodsProvider = StreamProvider.autoDispose
    .family<List<Period>, WeekRequest>(
      (ref, req) => ref
          .watch(timetableRepositoryProvider)
          .watchWeek(req.account, req.target, req.weekStart),
      retry: (_, _) => null,
    );

/// [rawWeekPeriodsProvider] with the user's lesson notes (own exams and
/// details) applied.
final weekPeriodsProvider = Provider.autoDispose
    .family<AsyncValue<List<Period>>, WeekRequest>((ref, req) {
      final notes = ref.watch(lessonNotesProvider);
      return ref
          .watch(rawWeekPeriodsProvider(req))
          .whenData((p) => applyLessonNotes(p, req.account.id, notes));
    });
