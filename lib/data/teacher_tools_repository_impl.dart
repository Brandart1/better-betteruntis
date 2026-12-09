import 'dart:async';

import '../core/class_register.dart';
import '../core/exam_grades.dart';
import '../core/interfaces.dart';
import '../core/models.dart';
import '../core/teacher_tools.dart';

/// [TeacherToolsRepository] on top of [TeacherToolsApi]. Free rooms are
/// always loaded fresh; after a room change or a new exam the teacher's own
/// timetable weeks involved are refreshed so the change shows.
class TeacherToolsRepositoryImpl implements TeacherToolsRepository {
  TeacherToolsRepositoryImpl({
    required this.api,
    required this.accounts,
    required this.timetables,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now;

  final DateTime Function() clock;

  final UntisApi api;
  final AccountRepository accounts;
  final TimetableRepository timetables;

  TeacherToolsApi get _api {
    final Object a = api;
    if (a is TeacherToolsApi) return a;
    throw const UntisException(-1, 'Not supported here.');
  }

  void _check(Account a) {
    if (!hasClassRegister(a)) {
      throw const UntisException(
        UntisException.noRight,
        'Only teacher accounts can book rooms or create exams.',
      );
    }
  }

  static bool _methodMissing(UntisException e) =>
      e.code == -32601 || e.message.toLowerCase().contains('method not found');

  @override
  Future<FreeRooms> freeRoomsForLesson(Account account, List<Period> periods) {
    _check(account);
    return _wrap(() async {
      if (periods.isEmpty) return const FreeRooms();
      final auth = await accounts.credentials(account.id);
      try {
        return await _api.roomChangeData(
          host: account.host,
          school: account.school.loginName,
          auth: auth,
          periodIds: [for (final p in periods) p.id],
        );
      } on UntisException catch (e) {
        if (!_methodMissing(e)) rethrow;
      }
      final (start, end) = _span(periods);
      return _api.availableRooms(
        host: account.host,
        school: account.school.loginName,
        auth: auth,
        start: start,
        end: end,
      );
    });
  }

  @override
  Future<FreeRooms> freeRoomsBetween(
    Account account,
    DateTime start,
    DateTime end,
  ) {
    _check(account);
    return _wrap(() async {
      final auth = await accounts.credentials(account.id);
      return _api.availableRooms(
        host: account.host,
        school: account.school.loginName,
        auth: auth,
        start: start,
        end: end,
      );
    });
  }

  @override
  Future<FreeRooms> freeRoomsAt(
    Account account,
    DateTime start,
    DateTime end,
  ) => _wrap(() async {
    if (!end.isAfter(start)) {
      throw const UntisException(-1, 'The end must be after the start.');
    }
    final auth = await accounts.credentials(account.id);
    return _api.availableRooms(
      host: account.host,
      school: account.school.loginName,
      auth: auth,
      start: start,
      end: end,
    );
  });

  @override
  Future<FreeRooms> freeRoomsForSlots(Account account, List<TimeSlot> slots) {
    _check(account);
    return _wrap(() async {
      if (slots.isEmpty) return const FreeRooms(slotCount: 0);
      final auth = await accounts.credentials(account.id);
      final count = <int, int>{};
      final order = <int>[];
      final errors = <TeacherToolError>[];
      final reservable = <int>{};
      final Object a = api;
      for (final s in slots) {
        // The website's room list first (BOOKABLE / RESERVABLE); when it is
        // no use (failed, or every room NONE) the classic free-room call.
        final r =
            (a is RoomFormApi
                ? await a.bookableRooms(
                    host: account.host,
                    school: account.school.loginName,
                    auth: auth,
                    start: s.start,
                    end: s.end,
                  )
                : null) ??
            await _api.availableRooms(
              host: account.host,
              school: account.school.loginName,
              auth: auth,
              start: s.start,
              end: s.end,
            );
        reservable.addAll(r.reservable);
        for (final e in r.errors) {
          if (!errors.any((x) => x.message == e.message)) errors.add(e);
        }
        for (final id in r.roomIds) {
          if (!count.containsKey(id)) order.add(id);
          count[id] = (count[id] ?? 0) + 1;
        }
      }
      return FreeRooms(
        roomIds: [
          for (final id in order)
            if (count[id] == slots.length) id,
        ],
        partlyFree: {
          for (final id in order)
            if (count[id]! < slots.length) id: count[id]!,
        },
        errors: errors,
        slotCount: slots.length,
        reservable: reservable,
      );
    });
  }

  @override
  Future<List<Period>> lessonsDuring(Account account, List<TimeSlot> slots) {
    _check(account);
    return _wrap(() async {
      final mondays = {for (final s in slots) _mondayOf(s.start)};
      final out = <Period>[];
      for (final m in mondays) {
        for (final p in await _ownWeek(account, m)) {
          // Own room bookings aren't lessons (a second room may be wanted).
          if (!_isLesson(p) || p.isRoomBooking) continue;
          if (slots.any((s) => s.overlaps(p.start, p.end)) &&
              !out.any((q) => q.id == p.id)) {
            out.add(p);
          }
        }
      }
      return out..sort((a, b) => a.start.compareTo(b.start));
    });
  }

  @override
  Future<List<RoomBookingOutcome>> bookRoom(
    Account account, {
    required int roomId,
    required List<TimeSlot> slots,
  }) {
    _check(account);
    return _wrap(() async {
      if (slots.isEmpty) throw const UntisException(-1, 'No time selected.');
      if (roomId <= 0) throw const UntisException(-1, 'No room selected.');
      for (final s in slots) {
        if (!s.end.isAfter(s.start)) {
          throw const UntisException(-1, 'The end must be after the start.');
        }
      }
      final busy = await lessonsDuring(account, slots);
      if (busy.isNotEmpty) {
        throw UntisException(
          -1,
          'You have a lesson at that time (${busy.length == 1 ? '1 lesson' : '${busy.length} lessons'}). '
          'Change the room of that lesson instead.',
        );
      }
      final auth = await accounts.credentials(account.id);
      final out = <RoomBookingOutcome>[];
      for (final s in slots) {
        try {
          final r = await _api.createRoomBooking(
            host: account.host,
            school: account.school.loginName,
            auth: auth,
            booking: RoomBookingRequest(
              roomId: roomId,
              start: s.start,
              end: s.end,
              teacherId: account.elementType == ElementType.teacher
                  ? account.elementId
                  : null,
            ),
          );
          if (!r.ok) {
            out.add(
              RoomBookingOutcome(
                s,
                error: r.errors.map((e) => e.message).join('\n'),
              ),
            );
            break;
          }
          out.add(RoomBookingOutcome(s));
        } on UntisException catch (e) {
          // The first refusal stops the rest (the same error each time).
          if (out.isEmpty) rethrow;
          out.add(RoomBookingOutcome(s, error: e.message));
          break;
        }
      }
      if (out.any((o) => o.ok)) {
        await _refresh(account, [
          for (final o in out)
            if (o.ok) o.slot.start,
        ]);
      }
      return out;
    });
  }

  @override
  Future<RoomChangeResult> changeRoom(
    Account account,
    List<Period> periods, {
    required int orgRoomId,
    required int roomId,
  }) {
    _check(account);
    return _wrap(() async {
      if (periods.isEmpty) {
        throw const UntisException(-1, 'No lesson selected.');
      }
      final auth = await accounts.credentials(account.id);
      RoomChangeResult? result;
      final Object a = api;
      if (a is RoomPatchApi) {
        // The official app's way: PATCH the complete room list (one call,
        // for the whole block when it has several periods).
        final edit = roomId == 0
            ? RoomEdit.remove(orgRoomId)
            : orgRoomId == 0
            ? RoomEdit.add(roomId)
            : RoomEdit.replace(orgRoomId, roomId);
        result = await a.patchLessonRooms(
          host: account.host,
          school: account.school.loginName,
          auth: auth,
          periodId: periods.first.id,
          roomIds: edit.apply([
            for (final r in currentRoomsOf(periods.first)) r.id,
          ]),
          wholeBlock: periods.length > 1,
        );
      }
      // Older servers without the REST calendar API: JSON-RPC.
      result ??= await _api.submitRoomChange(
        host: account.host,
        school: account.school.loginName,
        auth: auth,
        periodIds: [for (final p in periods) p.id],
        orgRoomId: orgRoomId,
        roomId: roomId,
      );
      if (result.ok) {
        await _refresh(account, [for (final p in periods) p.start]);
      }
      return result;
    });
  }

  @override
  Future<void> setLessonInfo(
    Account account,
    List<Period> periods,
    String text,
  ) {
    _check(account);
    return _wrap(() async {
      if (periods.isEmpty) {
        throw const UntisException(-1, 'No lesson selected.');
      }
      final auth = await accounts.credentials(account.id);
      for (final p in periods) {
        final ok = await _api.submitPeriodInfo(
          host: account.host,
          school: account.school.loginName,
          auth: auth,
          periodId: p.id,
          text: text.trim(),
        );
        if (!ok) {
          throw const UntisException(
            -1,
            'The server did not save the lesson info.',
          );
        }
      }
      await _refresh(account, [for (final p in periods) p.start]);
    });
  }

  @override
  Future<StaffNotes> staffNotes(Account account, List<Period> periods) {
    _check(account);
    return _wrap(() async {
      if (periods.isEmpty) {
        throw const UntisException(-1, 'No lesson selected.');
      }
      final auth = await accounts.credentials(account.id);
      return _api.lessonStaffNotes(
        host: account.host,
        school: account.school.loginName,
        auth: auth,
        periodId: periods.first.id,
      );
    });
  }

  @override
  Future<StaffNotes> setStaffNotes(
    Account account,
    List<Period> periods,
    String text,
  ) {
    _check(account);
    return _wrap(() async {
      if (periods.isEmpty) {
        throw const UntisException(-1, 'No lesson selected.');
      }
      final auth = await accounts.credentials(account.id);
      // Notes for teachers aren't part of the timetable: nothing to refresh.
      final saved = await _api.submitStaffNotes(
        host: account.host,
        school: account.school.loginName,
        auth: auth,
        periodId: periods.first.id,
        text: text.trim(),
        wholeBlock: periods.length > 1,
      );
      return saved ?? StaffNotes(text: text.trim());
    });
  }

  @override
  Future<ExamWizard> examWizard(
    Account account, {
    required int periodId,
    required DateTime start,
    required DateTime end,
  }) {
    _check(account);
    return _wrap(() async {
      final auth = await accounts.credentials(account.id);
      return _api.examWizard(
        host: account.host,
        school: account.school.loginName,
        auth: auth,
        periodId: periodId,
        start: start,
        end: end,
      );
    });
  }

  @override
  Future<void> createExam(Account account, NewExam exam, {ExamWizard? wizard}) {
    _check(account);
    return _wrap(() async {
      if (exam.periodId <= 0) {
        throw const UntisException(
          -1,
          'An exam must belong to one of your lessons.',
        );
      }
      if (exam.name.trim().isEmpty &&
          exam.examType.trim().isEmpty &&
          exam.examTypeId == null) {
        throw const UntisException(-1, 'Enter a name or an exam type.');
      }
      if (!exam.end.isAfter(exam.start)) {
        throw const UntisException(-1, 'The end must be after the start.');
      }
      final auth = await accounts.credentials(account.id);
      final host = account.host;
      final school = account.school.loginName;
      final w =
          wizard ??
          await _api.examWizard(
            host: host,
            school: school,
            auth: auth,
            periodId: exam.periodId,
            start: exam.start,
            end: exam.end,
          );
      await _api.createExam(
        host: host,
        school: school,
        auth: auth,
        wizard: w,
        exam: exam,
      );
      await _refresh(account, [exam.start]);
    });
  }

  @override
  Future<List<TeacherExam>?> teacherExams(
    Account account,
    DateTime start,
    DateTime end,
  ) async {
    try {
      _check(account);
      final auth = await accounts.credentials(account.id);
      return await _api.teacherExams(
        host: account.host,
        school: account.school.loginName,
        auth: auth,
        start: start,
        end: end,
        teacherId: account.elementId,
      );
    } catch (_) {
      // 403 / 404 / offline: the caller falls back to the Info center list.
      return null;
    }
  }

  @override
  Future<void> deleteExam(Account account, int examId, {DateTime? day}) {
    _check(account);
    return _wrap(() async {
      final auth = await accounts.credentials(account.id);
      await _api.deleteExam(
        host: account.host,
        school: account.school.loginName,
        auth: auth,
        examId: examId,
      );
      if (day != null) await _refresh(account, [day]);
    });
  }

  @override
  Future<ExamEditForm> examForm(Account account, int examId) {
    _check(account);
    return _wrap(() async {
      final auth = await accounts.credentials(account.id);
      return _api.examForm(
        host: account.host,
        school: account.school.loginName,
        auth: auth,
        examId: examId,
      );
    });
  }

  @override
  Future<void> updateExam(Account account, ExamEditForm form, ExamEdit edit) {
    _check(account);
    return _wrap(() async {
      if (form.examId == null) {
        throw const UntisException(-1, 'The exam has no id.');
      }
      if (edit.name.trim().isEmpty &&
          (form.exam['examName'] as String? ?? '').trim().isEmpty) {
        throw const UntisException(-1, 'Enter a name.');
      }
      if (!edit.end.isAfter(edit.start)) {
        throw const UntisException(-1, 'The end must be after the start.');
      }
      final auth = await accounts.credentials(account.id);
      await _api.updateExam(
        host: account.host,
        school: account.school.loginName,
        auth: auth,
        form: form,
        edit: edit,
      );
      final old = DateTime.tryParse('${form.exam['examStart']}');
      await _refresh(account, [edit.start, ?old]);
    });
  }

  @override
  Future<ExamGrades> examGrades(Account account, int examId) {
    _check(account);
    return _wrap(() async {
      final auth = await accounts.credentials(account.id);
      return _api.examGrades(
        host: account.host,
        school: account.school.loginName,
        auth: auth,
        examId: examId,
      );
    });
  }

  @override
  Future<void> saveExamGrades(
    Account account,
    int examId,
    ExamGrades grades,
    List<ExamGradeEntry> entries,
  ) {
    _check(account);
    return _wrap(() async {
      if (!grades.hasScale) {
        throw const UntisException(
          -1,
          'This exam has no grading scale. Set one on the WebUntis website.',
        );
      }
      final auth = await accounts.credentials(account.id);
      await _api.saveExamGrades(
        host: account.host,
        school: account.school.loginName,
        auth: auth,
        examId: examId,
        grades: grades,
        entries: entries,
      );
    });
  }

  final _courses = <String, TeacherCourses>{};

  static DateTime _mondayOf(DateTime d) =>
      DateTime(d.year, d.month, d.day - (d.weekday - 1));

  static bool _isLesson(Period p) =>
      !p.isCancelled &&
      !p.flags.contains(PeriodFlag.breakSupervision) &&
      !p.flags.contains(PeriodFlag.officeHour);

  Future<List<Period>> _ownWeek(Account account, DateTime monday) => timetables
      .watchWeek(
        account,
        TimetableTarget(account.elementType, account.elementId),
        monday,
      )
      .first
      .timeout(const Duration(seconds: 20));

  @override
  Future<TeacherCourses> courses(Account account) {
    _check(account);
    return _wrap(() async {
      final cached = _courses[account.id];
      if (cached != null) return cached;
      final now = _mondayOf(clock());
      final periods = <Period>[];
      Object? error;
      var loaded = 0;
      for (var w = -2; w <= 3; w++) {
        try {
          periods.addAll(
            await _ownWeek(
              account,
              DateTime(now.year, now.month, now.day + 7 * w),
            ),
          );
          loaded++;
        } catch (e) {
          error ??= e;
        }
      }
      if (loaded == 0) {
        if (error is UntisException) throw error;
        throw const UntisException(0, 'Timetable not available.');
      }
      // Exam subjects: only lessons with a class (no "Aufsichtsstunde").
      final c = TeacherCourses.of(
        periods.where((p) => _isLesson(p) && p.canHoldExam),
      );
      if (!c.isEmpty) _courses[account.id] = c;
      return c;
    });
  }

  @override
  Future<List<Period>> lessonsOn(Account account, DateTime day) {
    _check(account);
    return _wrap(() async {
      final week = await _ownWeek(account, _mondayOf(day));
      return [
        for (final p in week)
          // Exam periods: no supervisions or lessons without a class.
          if (_isLesson(p) &&
              p.canHoldExam &&
              p.start.year == day.year &&
              p.start.month == day.month &&
              p.start.day == day.day)
            p,
      ]..sort((a, b) => a.start.compareTo(b.start));
    });
  }

  /// Refreshes the own timetable weeks of [days]; failures are ignored (the
  /// change itself went through).
  Future<void> _refresh(Account account, List<DateTime> days) async {
    final target = TimetableTarget(account.elementType, account.elementId);
    final mondays = {for (final d in days) _mondayOf(d)};
    for (final m in mondays) {
      try {
        await timetables.refresh(account, target, m);
      } catch (_) {}
    }
  }

  static (DateTime, DateTime) _span(List<Period> periods) {
    var start = periods.first.start;
    var end = periods.first.end;
    for (final p in periods) {
      if (p.start.isBefore(start)) start = p.start;
      if (p.end.isAfter(end)) end = p.end;
    }
    return (start, end);
  }

  static Future<T> _wrap<T>(Future<T> Function() f) async {
    try {
      return await f();
    } on UntisException {
      rethrow;
    } catch (e) {
      throw UntisException(-1, 'Internal error: $e');
    }
  }
}
