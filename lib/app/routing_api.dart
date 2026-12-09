import 'dart:typed_data';

import '../core/absence_details.dart';
import '../core/absence_summary.dart';
import '../core/class_lead.dart';
import '../core/class_register.dart';
import '../core/exam_grades.dart';
import '../core/excuses.dart';
import '../core/grades.dart';
import '../core/info.dart';
import '../core/interfaces.dart';
import '../core/messaging.dart';

import '../core/models.dart';
import '../core/pupil_photos.dart';
import '../core/substitution_planning.dart';
import '../core/office_hour_booking.dart';
import '../core/teacher_tools.dart';

/// Sends demo accounts (host `*.invalid`) to [demo] and everything else to
/// [real], so demo profiles live alongside real ones in the same database.
class RoutingUntisApi
    implements
        FullUntisApi,
        TeacherToolsApi,
        RoomPatchApi,
        RoomFormApi,
        ClassAbsencesApi,
        PupilPhotoApi,
        ExcuseApi,
        GradesApi,
        ClassLeadApi,
        SubstitutionPlanningApi,
        MessagingApi,
        OfficeHourBookingApi {
  RoutingUntisApi({required this.real, required this.demo});

  final FullUntisApi real;
  final FullUntisApi demo;

  static bool isDemoHost(String host) => host.endsWith('.invalid');
  FullUntisApi _for(String host) => isDemoHost(host) ? demo : real;

  @override
  Future<List<School>> searchSchools(String query) => real.searchSchools(query);

  @override
  Future<LoginResult> login({
    required School school,
    required String username,
    required String passwordOrKey,
    bool anonymous = false,
    String? twoFactorToken,
    bool skipAppSecret = false,
    String? hostOverride,
  }) => _for(hostOverride ?? school.host).login(
    school: school,
    username: username,
    passwordOrKey: passwordOrKey,
    anonymous: anonymous,
    twoFactorToken: twoFactorToken,
    skipAppSecret: skipAppSecret,
    hostOverride: hostOverride,
  );

  @override
  Future<TimetableResponse> timetable({
    required String host,
    required String school,
    required UntisCredentials auth,
    required TimetableTarget target,
    required DateTime start,
    required DateTime end,
    required int masterDataTimestamp,
  }) => _for(host).timetable(
    host: host,
    school: school,
    auth: auth,
    target: target,
    start: start,
    end: end,
    masterDataTimestamp: masterDataTimestamp,
  );

  @override
  Future<List<Message>> messagesOfDay({
    required String host,
    required String school,
    required UntisCredentials auth,
    required DateTime date,
  }) =>
      _for(host)
          .messagesOfDay(host: host, school: school, auth: auth, date: date);

  @override
  Future<String> restAuthToken({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) => _for(host).restAuthToken(host: host, school: school, auth: auth);

  @override
  Future<void> probeTeacherSources({
    required String host,
    required String school,
    required UntisCredentials auth,
    required TimetableTarget target,
    required DateTime weekStart,
  }) => _for(host).probeTeacherSources(
    host: host,
    school: school,
    auth: auth,
    target: target,
    weekStart: weekStart,
  );

  @override
  List<({String method, DateTime at, String json})> get debugLog =>
      [...real.debugLog, ...demo.debugLog]
        ..sort((a, b) => a.at.compareTo(b.at));

  @override
  Future<List<HomeworkItem>> homework({
    required String host,
    required String school,
    required UntisCredentials auth,
    required TimetableTarget target,
    required DateTime start,
    required DateTime end,
  }) => _for(host).homework(
    host: host,
    school: school,
    auth: auth,
    target: target,
    start: start,
    end: end,
  );

  @override
  Future<List<ExamItem>> exams({
    required String host,
    required String school,
    required UntisCredentials auth,
    required TimetableTarget target,
    required DateTime start,
    required DateTime end,
  }) => _for(host).exams(
    host: host,
    school: school,
    auth: auth,
    target: target,
    start: start,
    end: end,
  );

  @override
  Future<List<AbsenceItem>> absences({
    required String host,
    required String school,
    required UntisCredentials auth,
    required DateTime start,
    required DateTime end,
    int? studentId,
  }) => _for(host).absences(
    host: host,
    school: school,
    auth: auth,
    start: start,
    end: end,
    studentId: studentId,
  );

  @override
  Future<List<RawAbsence>> rawAbsences({
    required String host,
    required String school,
    required UntisCredentials auth,
    required DateTime start,
    required DateTime end,
    int? studentId,
  }) => _for(host).rawAbsences(
    host: host,
    school: school,
    auth: auth,
    start: start,
    end: end,
    studentId: studentId,
  );

  @override
  Future<AbsenceLookups> absenceLookups({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) => _for(host).absenceLookups(host: host, school: school, auth: auth);

  @override
  Future<List<OfficeHourItem>> officeHours({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int klasseId,
    required DateTime start,
  }) => _for(host).officeHours(
    host: host,
    school: school,
    auth: auth,
    klasseId: klasseId,
    start: start,
  );

  @override
  Future<List<InboxMessage>> inbox({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) => _for(host).inbox(host: host, school: school, auth: auth);

  @override
  Future<InboxMessageDetail> inboxMessage({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int id,
  }) => _for(host).inboxMessage(host: host, school: school, auth: auth, id: id);

  @override
  Future<AbsenceReportOptions> absenceReportOptions({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int studentId,
  }) => _for(host).absenceReportOptions(
    host: host,
    school: school,
    auth: auth,
    studentId: studentId,
  );

  @override
  Future<void> reportAbsence({
    required String host,
    required String school,
    required UntisCredentials auth,
    required AbsenceReport report,
  }) => _for(host)
      .reportAbsence(host: host, school: school, auth: auth, report: report);

  @override
  Future<List<AbsenceRecord>> absenceRecords({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int studentId,
    required DateTime start,
    required DateTime end,
  }) => _for(host).absenceRecords(
    host: host,
    school: school,
    auth: auth,
    studentId: studentId,
    start: start,
    end: end,
  );

  @override
  Future<AbsenceRights> absenceRights({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) => _for(host).absenceRights(host: host, school: school, auth: auth);

  @override
  Future<void> deleteAbsences({
    required String host,
    required String school,
    required UntisCredentials auth,
    required List<int> ids,
  }) =>
      _for(host)
          .deleteAbsences(host: host, school: school, auth: auth, ids: ids);

  @override
  Future<PeriodRegisterData> periodData({
    required String host,
    required String school,
    required UntisCredentials auth,
    required List<int> ttIds,
  }) =>
      _for(host)
          .periodData(host: host, school: school, auth: auth, ttIds: ttIds);

  @override
  Future<void> submitLessonTopic({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int ttId,
    required String topic,
  }) => _for(host).submitLessonTopic(
    host: host,
    school: school,
    auth: auth,
    ttId: ttId,
    topic: topic,
  );

  @override
  Future<int?> createAbsence({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int ttId,
    required int studentId,
    required DateTime start,
    required DateTime end,
  }) => _for(host).createAbsence(
    host: host,
    school: school,
    auth: auth,
    ttId: ttId,
    studentId: studentId,
    start: start,
    end: end,
  );

  @override
  Future<void> deleteAbsence({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int absenceId,
  }) => _for(
    host,
  ).deleteAbsence(host: host, school: school, auth: auth, absenceId: absenceId);

  @override
  Future<void> editAbsence({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int ttId,
    required ClassRegAbsence absence,
  }) => _for(host).editAbsence(
    host: host,
    school: school,
    auth: auth,
    ttId: ttId,
    absence: absence,
  );

  @override
  Future<int?> submitHomework({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int ttId,
    required Homework homework,
  }) => _for(host).submitHomework(
    host: host,
    school: school,
    auth: auth,
    ttId: ttId,
    homework: homework,
  );

  @override
  Future<Map<int, String>> absenceReasons({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) => _for(host).absenceReasons(host: host, school: school, auth: auth);

  @override
  Future<void> submitAbsencesChecked({
    required String host,
    required String school,
    required UntisCredentials auth,
    required List<int> ttIds,
  }) => _for(
    host,
  ).submitAbsencesChecked(host: host, school: school, auth: auth, ttIds: ttIds);

  @override
  Future<Map<int, String>> eventReasons({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) => _for(host).eventReasons(host: host, school: school, auth: auth);

  @override
  Future<void> createClassRegEvent({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int ttId,
    int? studentId,
    int? eventReasonId,
    required String text,
    DateTime? start,
    int? eventId,
  }) => _for(host).createClassRegEvent(
    host: host,
    school: school,
    auth: auth,
    ttId: ttId,
    studentId: studentId,
    eventReasonId: eventReasonId,
    text: text,
    start: start,
    eventId: eventId,
  );

  // ---- Teacher tools (room changes, exams) --------------------------------

  TeacherToolsApi _tools(String host) {
    final Object a = _for(host);
    if (a is TeacherToolsApi) return a;
    throw const UntisException(-1, 'Not supported for this account.');
  }

  @override
  Future<FreeRooms> roomChangeData({
    required String host,
    required String school,
    required UntisCredentials auth,
    required List<int> periodIds,
  }) => _tools(host).roomChangeData(
    host: host,
    school: school,
    auth: auth,
    periodIds: periodIds,
  );

  @override
  Future<FreeRooms> availableRooms({
    required String host,
    required String school,
    required UntisCredentials auth,
    required DateTime start,
    required DateTime end,
  }) => _tools(host).availableRooms(
    host: host,
    school: school,
    auth: auth,
    start: start,
    end: end,
  );

  @override
  Future<RoomChangeResult> submitRoomChange({
    required String host,
    required String school,
    required UntisCredentials auth,
    required List<int> periodIds,
    required int orgRoomId,
    required int roomId,
  }) => _tools(host).submitRoomChange(
    host: host,
    school: school,
    auth: auth,
    periodIds: periodIds,
    orgRoomId: orgRoomId,
    roomId: roomId,
  );

  /// Null for the demo / older APIs: the repository then falls back to
  /// [submitRoomChange].
  @override
  Future<RoomChangeResult?> patchLessonRooms({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int periodId,
    required List<int> roomIds,
    bool wholeBlock = false,
  }) async {
    final Object a = _for(host);
    if (a is! RoomPatchApi) return null;
    return a.patchLessonRooms(
      host: host,
      school: school,
      auth: auth,
      periodId: periodId,
      roomIds: roomIds,
      wholeBlock: wholeBlock,
    );
  }

  /// Null for the demo / older APIs: the repository then uses
  /// [availableRooms].
  @override
  Future<FreeRooms?> bookableRooms({
    required String host,
    required String school,
    required UntisCredentials auth,
    required DateTime start,
    required DateTime end,
  }) async {
    final Object a = _for(host);
    if (a is! RoomFormApi) return null;
    return a.bookableRooms(
      host: host,
      school: school,
      auth: auth,
      start: start,
      end: end,
    );
  }

  @override
  Future<bool> submitPeriodInfo({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int periodId,
    required String text,
  }) => _tools(host).submitPeriodInfo(
    host: host,
    school: school,
    auth: auth,
    periodId: periodId,
    text: text,
  );

  @override
  Future<StaffNotes> lessonStaffNotes({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int periodId,
  }) => _tools(host).lessonStaffNotes(
    host: host,
    school: school,
    auth: auth,
    periodId: periodId,
  );

  @override
  Future<StaffNotes?> submitStaffNotes({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int periodId,
    required String text,
    bool wholeBlock = false,
  }) => _tools(host).submitStaffNotes(
    host: host,
    school: school,
    auth: auth,
    periodId: periodId,
    text: text,
    wholeBlock: wholeBlock,
  );

  @override
  Future<RoomBookingResult> createRoomBooking({
    required String host,
    required String school,
    required UntisCredentials auth,
    required RoomBookingRequest booking,
  }) => _tools(
    host,
  ).createRoomBooking(host: host, school: school, auth: auth, booking: booking);

  @override
  Future<ExamWizard> examWizard({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int periodId,
    required DateTime start,
    required DateTime end,
  }) => _tools(host).examWizard(
    host: host,
    school: school,
    auth: auth,
    periodId: periodId,
    start: start,
    end: end,
  );

  @override
  Future<void> createExam({
    required String host,
    required String school,
    required UntisCredentials auth,
    required ExamWizard wizard,
    required NewExam exam,
  }) => _tools(host).createExam(
    host: host,
    school: school,
    auth: auth,
    wizard: wizard,
    exam: exam,
  );

  @override
  Future<List<TeacherExam>> teacherExams({
    required String host,
    required String school,
    required UntisCredentials auth,
    required DateTime start,
    required DateTime end,
    int? teacherId,
  }) => _tools(host).teacherExams(
    host: host,
    school: school,
    auth: auth,
    start: start,
    end: end,
    teacherId: teacherId,
  );

  @override
  Future<void> deleteExam({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int examId,
  }) =>
      _tools(host)
          .deleteExam(host: host, school: school, auth: auth, examId: examId);

  @override
  Future<ExamEditForm> examForm({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int examId,
  }) =>
      _tools(host)
          .examForm(host: host, school: school, auth: auth, examId: examId);

  @override
  Future<void> updateExam({
    required String host,
    required String school,
    required UntisCredentials auth,
    required ExamEditForm form,
    required ExamEdit edit,
  }) => _tools(
    host,
  ).updateExam(host: host, school: school, auth: auth, form: form, edit: edit);

  @override
  Future<ExamGrades> examGrades({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int examId,
  }) =>
      _tools(host)
          .examGrades(host: host, school: school, auth: auth, examId: examId);

  @override
  Future<void> saveExamGrades({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int examId,
    required ExamGrades grades,
    required List<ExamGradeEntry> entries,
  }) => _tools(host).saveExamGrades(
    host: host,
    school: school,
    auth: auth,
    examId: examId,
    grades: grades,
    entries: entries,
  );

  @override
  Future<List<ClassAbsenceRecord>> classAbsences({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int klasseId,
    required DateTime start,
    required DateTime end,
  }) {
    final Object a = _for(host);
    if (a is! ClassAbsencesApi) {
      throw const UntisException(-1, 'Not supported for this account.');
    }
    return a.classAbsences(
      host: host,
      school: school,
      auth: auth,
      klasseId: klasseId,
      start: start,
      end: end,
    );
  }

  @override
  Future<Uint8List?> pupilPhoto({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int studentId,
    String? imageUrl,
  }) async {
    final Object a = _for(host);
    if (a is! PupilPhotoApi) return null;
    return a.pupilPhoto(
      host: host,
      school: school,
      auth: auth,
      studentId: studentId,
      imageUrl: imageUrl,
    );
  }

  OfficeHourBookingApi _officeHours(String host) {
    final Object a = _for(host);
    if (a is! OfficeHourBookingApi) {
      throw const UntisException(-1, 'Not supported for this account.');
    }
    return a;
  }

  @override
  Future<List<OfficeHourRegistration>> officeHourRegistrations({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) =>
      _officeHours(host)
          .officeHourRegistrations(host: host, school: school, auth: auth);

  @override
  Future<OfficeHourSlots> officeHourSlots({
    required String host,
    required String school,
    required UntisCredentials auth,
    required OfficeHourItem officeHour,
  }) => _officeHours(host).officeHourSlots(
    host: host,
    school: school,
    auth: auth,
    officeHour: officeHour,
  );

  @override
  Future<OfficeHourSlots> bookOfficeHour({
    required String host,
    required String school,
    required UntisCredentials auth,
    required OfficeHourItem officeHour,
    required OfficeHourSlot slot,
    required String userText,
    String teacherText = '',
  }) => _officeHours(host).bookOfficeHour(
    host: host,
    school: school,
    auth: auth,
    officeHour: officeHour,
    slot: slot,
    userText: userText,
    teacherText: teacherText,
  );

  @override
  Future<void> cancelOfficeHour({
    required String host,
    required String school,
    required UntisCredentials auth,
    required OfficeHourItem officeHour,
    String userText = '',
  }) => _officeHours(host).cancelOfficeHour(
    host: host,
    school: school,
    auth: auth,
    officeHour: officeHour,
    userText: userText,
  );

  GradesApi _grades(String host) {
    final Object a = _for(host);
    if (a is! GradesApi) {
      throw const UntisException(-1, 'Not supported for this account.');
    }
    return a;
  }

  @override
  Future<GradesMeta> gradesMeta({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int lessonId,
  }) => _grades(host)
      .gradesMeta(host: host, school: school, auth: auth, lessonId: lessonId);

  @override
  Future<GradeBook> gradesData({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int lessonId,
    required int termId,
  }) => _grades(host).gradesData(
    host: host,
    school: school,
    auth: auth,
    lessonId: lessonId,
    termId: termId,
  );

  @override
  Future<GradeEditorMeta> gradeEditorMeta({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int lessonId,
    required int studentId,
    int examId = -1,
    int examTypeId = -1,
    int gradeId = -1,
    int periodId = -1,
  }) => _grades(host).gradeEditorMeta(
    host: host,
    school: school,
    auth: auth,
    lessonId: lessonId,
    studentId: studentId,
    examId: examId,
    examTypeId: examTypeId,
    gradeId: gradeId,
    periodId: periodId,
  );

  @override
  Future<void> saveGrade({
    required String host,
    required String school,
    required UntisCredentials auth,
    required GradeDraft draft,
  }) =>
      _grades(host)
          .saveGrade(host: host, school: school, auth: auth, draft: draft);

  @override
  Future<void> deleteGrade({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int gradeId,
  }) => _grades(host)
      .deleteGrade(host: host, school: school, auth: auth, gradeId: gradeId);

  ExcuseApi _excuses(String host) {
    final Object a = _for(host);
    if (a is! ExcuseApi) {
      throw const UntisException(-1, 'Not supported for this account.');
    }
    return a;
  }

  @override
  Future<ExcuseMeta> excuseMeta({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) => _excuses(host).excuseMeta(host: host, school: school, auth: auth);

  @override
  Future<List<ExcuseAbsence>> excuseAbsences({
    required String host,
    required String school,
    required UntisCredentials auth,
    required ExcuseMeta meta,
    required ExcuseQuery query,
  }) => _excuses(host).excuseAbsences(
    host: host,
    school: school,
    auth: auth,
    meta: meta,
    query: query,
  );

  @override
  Future<ExcuseAbsence?> saveExcuse({
    required String host,
    required String school,
    required UntisCredentials auth,
    required ExcuseMeta meta,
    required ExcuseAbsence absence,
    required ExcuseStatus status,
    required String text,
  }) => _excuses(host).saveExcuse(
    host: host,
    school: school,
    auth: auth,
    meta: meta,
    absence: absence,
    status: status,
    text: text,
  );

  @override
  Future<ClassLeadData> classLeadData({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int klasseId,
    required DateTime start,
    required DateTime end,
    required ExcuseMeta meta,
  }) {
    final Object a = _for(host);
    if (a is! ClassLeadApi) {
      throw const UntisException(-1, 'Not supported for this account.');
    }
    return a.classLeadData(
      host: host,
      school: school,
      auth: auth,
      klasseId: klasseId,
      start: start,
      end: end,
      meta: meta,
    );
  }

  SubstitutionPlanningApi _substitution(String host) {
    final Object a = _for(host);
    if (a is! SubstitutionPlanningApi) {
      throw const UntisException(-1, 'Not supported for this account.');
    }
    return a;
  }

  @override
  Future<List<SubstitutionRequest>> substitutionRequests({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) =>
      _substitution(host)
          .substitutionRequests(host: host, school: school, auth: auth);

  @override
  Future<void> answerSubstitutionRequest({
    required String host,
    required String school,
    required UntisCredentials auth,
    required SubstitutionRequest request,
    required bool accept,
  }) => _substitution(host).answerSubstitutionRequest(
    host: host,
    school: school,
    auth: auth,
    request: request,
    accept: accept,
  );

  @override
  Future<List<TeacherAbsence>> teacherAbsences({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) =>
      _substitution(host)
          .teacherAbsences(host: host, school: school, auth: auth);

  @override
  Future<SubstitutionAvailability> homeAvailability({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) =>
      _substitution(host)
          .homeAvailability(host: host, school: school, auth: auth);

  @override
  Future<TeacherAbsenceForm> teacherAbsenceForm({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) =>
      _substitution(host)
          .teacherAbsenceForm(host: host, school: school, auth: auth);

  @override
  Future<int?> createTeacherAbsence({
    required String host,
    required String school,
    required UntisCredentials auth,
    required TeacherAbsenceDraft draft,
  }) => _substitution(
    host,
  ).createTeacherAbsence(host: host, school: school, auth: auth, draft: draft);

  MessagingApi _messaging(String host) {
    final Object a = _for(host);
    if (a is! MessagingApi) {
      throw const UntisException(-1, 'Not supported for this account.');
    }
    return a;
  }

  @override
  Future<MessagePermissions> messagePermissions({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) =>
      _messaging(host)
          .messagePermissions(host: host, school: school, auth: auth);

  @override
  Future<List<RecipientGroup>> messageRecipients({
    required String host,
    required String school,
    required UntisCredentials auth,
    required RecipientOption option,
  }) => _messaging(
    host,
  ).messageRecipients(host: host, school: school, auth: auth, option: option);

  @override
  Future<List<MessageRecipient>> searchMessageRecipients({
    required String host,
    required String school,
    required UntisCredentials auth,
    required RecipientOption option,
    required String query,
  }) => _messaging(host).searchMessageRecipients(
    host: host,
    school: school,
    auth: auth,
    option: option,
    query: query,
  );

  @override
  Future<SendResult> sendMessage({
    required String host,
    required String school,
    required UntisCredentials auth,
    required OutgoingMessage message,
  }) => _messaging(host)
      .sendMessage(host: host, school: school, auth: auth, message: message);

  @override
  Future<void> replyToMessage({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int id,
    required String subject,
    required String content,
  }) => _messaging(host).replyToMessage(
    host: host,
    school: school,
    auth: auth,
    id: id,
    subject: subject,
    content: content,
  );

  @override
  Future<List<SentMessage>> sentMessages({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) => _messaging(host).sentMessages(host: host, school: school, auth: auth);

  @override
  Future<InboxMessageDetail> sentMessage({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int id,
  }) =>
      _messaging(host)
          .sentMessage(host: host, school: school, auth: auth, id: id);

  @override
  Future<List<ReadConfirmation>> readConfirmations({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int id,
  }) =>
      _messaging(host)
          .readConfirmations(host: host, school: school, auth: auth, id: id);

  @override
  Future<void> confirmMessageRead({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int id,
  }) =>
      _messaging(host)
          .confirmMessageRead(host: host, school: school, auth: auth, id: id);

  @override
  Future<void> revokeMessage({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int id,
  }) =>
      _messaging(host)
          .revokeMessage(host: host, school: school, auth: auth, id: id);
}
