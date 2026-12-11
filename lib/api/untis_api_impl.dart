/// WebUntis client implementing the [UntisApi] contract.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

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
import '../core/office_hour_booking.dart';
import '../core/teacher_tools.dart';
import '../core/pupil_photos.dart';
import '../core/substitution_planning.dart';
import 'absence_summary_parsers.dart';
import 'class_lead_parsers.dart';
import 'class_register_parsers.dart';
import 'exam_rest_parsers.dart';
import 'excuse_parsers.dart';
import 'grade_parsers.dart';
import 'json_rpc.dart';
import 'rate_limit_retry.dart';
import 'messaging_parsers.dart';
import 'office_hour_parsers.dart';
import 'parsers.dart';
import 'rest_teachers.dart';
import 'substitution_parsers.dart';
import 'teacher_tools_parsers.dart';

/// Where a pupil photo comes from (see [UntisApiImpl.pupilPhoto]).
enum _PhotoSource { imageUrl, imageDo, restImage }

/// Which credentials a photo GET uses: only the web session, or only the
/// bearer token.
enum _PhotoAuth { session, bearer }

class UntisApiImpl
    implements
        FullUntisApi,
        PupilPhotoApi,
        TeacherToolsApi,
        RoomPatchApi,
        RoomFormApi,
        ClassAbsencesApi,
        ExcuseApi,
        GradesApi,
        ClassLeadApi,
        SubstitutionPlanningApi,
        MessagingApi,
        OfficeHourBookingApi {
  /// [interceptors] are added to the default client (e.g. the web proxy
  /// rewrite); ignored when [dio] is given.
  UntisApiImpl({
    Dio? dio,
    DateTime Function()? now,
    bool isIos = false,
    List<Interceptor> interceptors = const [],
  }) : this._(dio ?? _defaultDio(interceptors), now, isIos);

  /// The app's client: [RateLimitRetry] first (it sees the school's host,
  /// before the web relay rewrites the URL), then [interceptors].
  static Dio _defaultDio(List<Interceptor> interceptors) {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
      ),
    );
    dio.interceptors
      ..add(RateLimitRetry(dio))
      ..addAll(interceptors);
    return dio;
  }

  UntisApiImpl._(Dio dio, DateTime Function()? now, this.isIos)
    : _dio = dio,
      _now = now ?? DateTime.now,
      _rpc = JsonRpcClient(dio: dio, now: now);

  final Dio _dio;
  final DateTime Function() _now;

  static const schoolSearchUrl =
      'https://schoolsearch.webuntis.com/schoolquery2';

  /// Selects the iOS mobileServiceUrl flag and deviceOs "IOS".
  final bool isIos;
  final JsonRpcClient _rpc;

  static String rpcUrl(String host, String school) =>
      'https://$host/WebUntis/jsonrpc_intern.do'
      '?school=${Uri.encodeQueryComponent(school)}';

  @override
  List<({String method, DateTime at, String json})> get debugLog =>
      _rpc.debugLog;

  @override
  Future<List<School>> searchSchools(String query) async {
    final q = query.trim();
    final params = RegExp(r'^\d+$').hasMatch(q)
        ? <String, Object?>{'schoolid': int.parse(q)}
        : <String, Object?>{'search': q};
    final result = await _rpc.call(schoolSearchUrl, 'searchSchool', params);
    return parseSchools(result, isIos: isIos);
  }

  @override
  Future<LoginResult> login({
    required School school,
    required String username,
    required String passwordOrKey,
    bool anonymous = false,
    String? twoFactorToken,
    bool skipAppSecret = false,
    String? hostOverride,
  }) async {
    final host = hostOf(hostOverride) ?? school.host;
    final url = rpcUrl(host, school.loginName);

    var secret = anonymous ? '' : passwordOrKey;
    if (!anonymous && !skipAppSecret) {
      try {
        final result = await _rpc.call(url, 'getAppSharedSecret', {
          'userName': username,
          'password': passwordOrKey,
          if (twoFactorToken != null && twoFactorToken.isNotEmpty)
            'token': twoFactorToken,
        });
        final s = result is String ? result.trim() : '';
        secret = s.isNotEmpty ? s : passwordOrKey;
      } on UntisException catch (e) {
        if (e.code == UntisException.twoFactorRequired || e.code == 0) {
          rethrow;
        }
        secret = passwordOrKey; // QR-code key: password is the secret.
      }
    }

    final creds = anonymous
        ? const UntisCredentials.anonymous()
        : UntisCredentials.user(username, secret);
    final result = await _rpc.call(url, 'getUserData2017', {
      'elementId': 0,
      'deviceOs': isIos ? 'IOS' : 'AND',
      'deviceOsVersion': '',
      'auth': _rpc.auth(creds),
    });
    final login = parseLoginResult(result, secret: secret);
    _rememberLookups(host, school.loginName, login.masterData);
    return login;
  }

  @override
  Future<TimetableResponse> timetable({
    required String host,
    required String school,
    required UntisCredentials auth,
    required TimetableTarget target,
    required DateTime start,
    required DateTime end,
    required int masterDataTimestamp,
  }) async {
    checkTarget(target);
    final result = await _rpc.call(rpcUrl(host, school), 'getTimetable2017', {
      'id': target.id,
      'type': target.type.apiName,
      'startDate': formatDate(start),
      'endDate': formatDate(end),
      'masterDataTimestamp': masterDataTimestamp,
      'timetableTimestamp': 0,
      'timetableTimestamps': <int>[],
      'auth': _rpc.auth(auth),
    });
    final res = parseTimetableResponse(result);
    _rememberLookups(host, school, res.masterDataDelta);

    // Some schools leave TEACHER elements out of the JSON-RPC timetable for
    // students, while the REST timetable (used by the official app) has them.
    final missingTeachers = res.periods.any(
      (p) => p.ofType(ElementType.teacher).isEmpty,
    );
    if (!missingTeachers || auth.anonymous) return res;
    try {
      final entries = await _restEntries(
        host: host,
        school: school,
        auth: auth,
        target: target,
        start: start,
        end: end,
      );
      return TimetableResponse(
        mergeRestTeachers(res.periods, entries),
        res.masterDataDelta,
      );
    } catch (_) {
      // Teachers are a bonus here; the timetable itself must still load.
      return res;
    }
  }

  /// Untis answers an unknown `type` with "request.type is null" (seen for
  /// parent accounts, whose own element isn't a timetable). Such a request
  /// is never sent; this throws a clear error instead.
  static void checkTarget(TimetableTarget target) {
    if (!timetableElementTypes.contains(target.type) || target.id <= 0) {
      throw UntisException(
        -1,
        'No timetable for this element '
        '(${target.type.apiName}#${target.id}). Open a class, teacher or '
        'room via "Browse timetables" instead.',
      );
    }
  }

  final _tokens = <String, ({String token, DateTime at})>{};

  @override
  Future<String> restAuthToken({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) => _token(host, school, auth);

  /// getAuthToken calls still running per account: callers at the same
  /// time share one.
  final _tokensLoading = <String, Future<String>>{};

  /// Bearer token for REST calls, cached for a few minutes per account.
  Future<String> _token(
    String host,
    String school,
    UntisCredentials auth,
  ) async {
    final key = '$host|$school|${auth.username}';
    final cached = _tokens[key];
    if (cached != null &&
        DateTime.now().difference(cached.at) < const Duration(minutes: 5)) {
      return cached.token;
    }
    return _tokensLoading[key] ??= _fetchToken(host, school, auth, key)
        .whenComplete(() {
          _tokensLoading.remove(key);
        });
  }

  Future<String> _fetchToken(
    String host,
    String school,
    UntisCredentials auth,
    String key,
  ) async {
    final r = await _rpc.call(rpcUrl(host, school), 'getAuthToken', {
      'auth': _rpc.auth(auth),
    });
    final token = r is Map ? r['token']?.toString() : r?.toString();
    if (token == null || token.isEmpty) {
      throw const UntisException(0, 'getAuthToken returned no token');
    }
    _tokens[key] = (token: token, at: DateTime.now());
    return token;
  }

  /// Working `format` id per `host|school|timetableType`. The id is
  /// school-specific: e.g. 4 works for MY_TIMETABLE while STANDARD (class)
  /// timetables answer 404 "Timetable format not found". `null` value = no
  /// format works; REST is skipped for that key this session.
  final _formats = <String, Future<int?>>{};

  /// Format ids tried in order, the default first.
  static List<int> formatCandidates(String timetableType) => [
    if (timetableType == 'MY_TIMETABLE') 4,
    for (var i = 1; i <= 12; i++)
      if (!(timetableType == 'MY_TIMETABLE' && i == 4)) i,
  ];

  static bool _isFormatNotFound(int? status, String body) =>
      status == 404 && body.toLowerCase().contains('format not found');

  Future<List<RestEntry>> _restEntries({
    required String host,
    required String school,
    required UntisCredentials auth,
    required TimetableTarget target,
    required DateTime start,
    required DateTime end,
  }) async {
    final token = await _token(host, school, auth);
    final type = target.type == ElementType.student
        ? 'MY_TIMETABLE'
        : 'STANDARD';

    Future<Response<String>> get(int format) async {
      final url =
          'https://$host/WebUntis/api/rest/view/v1/timetable/entries'
          '?start=${formatDate(start)}&end=${formatDate(end)}&format=$format'
          '&resourceType=${target.type.apiName}&resources=${target.id}'
          '&periodTypes=&timetableType=$type';
      final resp = await _dio.get<String>(
        url,
        options: Options(
          responseType: ResponseType.plain,
          validateStatus: (_) => true,
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
      );
      _rpc.record(
        'REST timetable/entries ${target.type.apiName}#${target.id} '
        '${formatDate(start)}..${formatDate(end)} format=$format [HTTP ${resp.statusCode}]',
        resp.data ?? '',
      );
      if (resp.statusCode == 401) {
        _tokens.remove('$host|$school|${auth.username}');
      }
      return resp;
    }

    final key = '$host|$school|$type';
    Response<String>? first;
    // Only one request discovers the format; concurrent ones wait for it.
    final format = await (_formats[key] ??= () async {
      for (final f in formatCandidates(type)) {
        final r = await get(f);
        if (_isFormatNotFound(r.statusCode, r.data ?? '')) continue;
        if ((r.statusCode ?? 0) >= 300) {
          // Some other failure (permissions, auth): don't cache a verdict.
          _formats.remove(key);
          first = r;
          return null;
        }
        first = r;
        return f;
      }
      return null; // No format works: skip REST for this key this session.
    }());
    if (format == null) return const [];

    // The discovering call already holds this target's response.
    final resp = first ?? await get(format);
    if (_isFormatNotFound(resp.statusCode, resp.data ?? '')) {
      _formats.remove(key); // School changed its formats; rediscover next time.
      return const [];
    }
    if ((resp.statusCode ?? 0) >= 300) return const [];
    return parseRestEntries(jsonDecode(resp.data ?? ''));
  }

  @override
  Future<List<Message>> messagesOfDay({
    required String host,
    required String school,
    required UntisCredentials auth,
    required DateTime date,
  }) async {
    final result = await _rpc.call(
      rpcUrl(host, school),
      'getMessagesOfDay2017',
      {'date': formatDate(date), 'auth': _rpc.auth(auth)},
    );
    return parseMessages(result);
  }

  @override
  Future<void> probeTeacherSources({
    required String host,
    required String school,
    required UntisCredentials auth,
    required TimetableTarget target,
    required DateTime weekStart,
  }) async {
    final start = formatDate(weekStart);
    final end = formatDate(weekStart.add(const Duration(days: 6)));
    final base = 'https://$host/WebUntis';

    String? token;
    try {
      final r = await _rpc.call(rpcUrl(host, school), 'getAuthToken', {
        'auth': _rpc.auth(auth),
      });
      token = r is Map ? r['token']?.toString() : r?.toString();
    } catch (_) {
      // Recorded in the log by the transport; continue with the other probes.
    }

    final probes = <(String, String)>[
      (
        'REST timetable/entries',
        '$base/api/rest/view/v1/timetable/entries?start=$start&end=$end'
            '&format=4&resourceType=${target.type.apiName}'
            '&resources=${target.id}&periodTypes=&timetableType=MY_TIMETABLE',
      ),
      (
        'REST timetable/filter',
        '$base/api/rest/view/v1/timetable/filter?resourceType=${target.type.apiName}'
            '&timetableType=STANDARD',
      ),
      (
        'public weekly/data',
        '$base/api/public/timetable/weekly/data?elementType=${target.type.code}'
            '&elementId=${target.id}&date=$start&formatId=1',
      ),
      ('REST app/data', '$base/api/rest/view/v1/app/data'),
    ];
    for (final (label, url) in probes) {
      try {
        final resp = await _dio.get<String>(
          url,
          options: Options(
            responseType: ResponseType.plain,
            validateStatus: (_) => true,
            headers: {
              'Accept': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
              'Tenant-Id': school,
            },
          ),
        );
        _rpc.record('PROBE $label [HTTP ${resp.statusCode}]', resp.data ?? '');
      } on DioException catch (e) {
        _rpc.record(
          'PROBE $label [no response]',
          '{"_requestFailed": "${e.type.name}"}',
        );
      }
    }
  }

  // ---- Info center ----------------------------------------------------------

  /// Absence lookups seen this session per `host|school` (from login, timetable
  /// deltas and [absenceLookups]). Used by the contract [absences]; the data
  /// layer persists its own copy.
  final _lookups = <String, AbsenceLookups>{};

  /// The one master data load per `host|school` that pupil photos without
  /// an imageUrl wait for.
  final _photoLookups = <String, Future<AbsenceLookups>>{};

  void _rememberLookups(String host, String school, MasterData? md) {
    if (md is! MasterDataWithLookups || md.lookups.isEmpty) return;
    final key = '$host|$school';
    _lookups[key] = (_lookups[key] ?? const AbsenceLookups()).merge(md.lookups);
  }

  Map<String, Object?> _rangeParams(
    TimetableTarget target,
    DateTime start,
    DateTime end,
    UntisCredentials auth,
  ) {
    checkTarget(target);
    return {
      'id': target.id,
      'type': target.type.apiName,
      'startDate': formatDate(start),
      'endDate': formatDate(end),
      'auth': _rpc.auth(auth),
    };
  }

  @override
  Future<List<HomeworkItem>> homework({
    required String host,
    required String school,
    required UntisCredentials auth,
    required TimetableTarget target,
    required DateTime start,
    required DateTime end,
  }) async => parseHomeworkItems(
    await _rpc.call(
      rpcUrl(host, school),
      'getHomeWork2017',
      _rangeParams(target, start, end, auth),
    ),
  );

  /// Exams of the JSON-RPC list, enriched with the website's own list
  /// (`view/v1/exams/for-student`, parents: `for-guardian`), which also has
  /// type, text, rooms, teachers and the grade. The REST list is best effort:
  /// any failure keeps the JSON-RPC list as it is.
  @override
  Future<List<ExamItem>> exams({
    required String host,
    required String school,
    required UntisCredentials auth,
    required TimetableTarget target,
    required DateTime start,
    required DateTime end,
  }) async {
    final rpc = _rpc.call(
      rpcUrl(host, school),
      'getExams2017',
      _rangeParams(target, start, end, auth),
    );
    final rest = target.type == ElementType.student
        ? _restExams(host, school, auth, start, end)
        : Future.value(const <ExamItem>[]);
    final old = parseExamItems(await rpc);
    final extra = await rest;
    if (extra.isEmpty) return old;
    final from = DateTime(start.year, start.month, start.day);
    final to = DateTime(end.year, end.month, end.day + 1);
    return mergeExams(old, [
      for (final e in extra)
        if (e.start.isBefore(to) && !e.end.isBefore(from)) e,
    ]);
  }

  /// Which exam endpoint answered per `host|school|user` ('for-student' or
  /// 'for-guardian'). Once one answered it stays: a later failure (5xx, 429,
  /// expired token) only skips that call.
  final _restExamMode = <String, String>{};

  /// When both endpoints last failed for a `host|school|user` that never
  /// had a working one: not asked again for [_restExamRetry].
  final _restExamNone = <String, DateTime>{};
  static const _restExamRetry = Duration(hours: 1);

  Future<List<ExamItem>> _restExams(
    String host,
    String school,
    UntisCredentials auth,
    DateTime start,
    DateTime end,
  ) async {
    final key = '$host|$school|${auth.username}';
    final mode = _restExamMode[key];
    final none = _restExamNone[key];
    if (mode == null &&
        none != null &&
        DateTime.now().difference(none) < _restExamRetry) {
      return const [];
    }
    final query = '?start=${_ymd(start)}&end=${_ymd(end)}';
    for (final kind
        in mode == null ? const ['for-student', 'for-guardian'] : [mode]) {
      try {
        final items = parseRestExams(
          await _restGet(
            host,
            school,
            auth,
            'view/v1/exams/$kind$query',
            'REST exams/$kind',
          ),
        );
        _restExamMode[key] = kind;
        return items;
      } on UntisException catch (e) {
        if (e.isNetwork || e.isTimeout) return const [];
      } catch (_) {}
    }
    if (mode == null) _restExamNone[key] = DateTime.now();
    return const [];
  }

  static String _ymd(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// [studentId] (parent accounts) is sent as `studentId`. That parameter is
  /// a guess (docs/API.md): if the server rejects the call with it, the call
  /// is repeated once without it.
  @override
  Future<List<RawAbsence>> rawAbsences({
    required String host,
    required String school,
    required UntisCredentials auth,
    required DateTime start,
    required DateTime end,
    int? studentId,
  }) async {
    Future<Object?> call({required bool withStudent}) =>
        _rpc.call(rpcUrl(host, school), 'getStudentAbsences2017', {
          'startDate': formatDate(start),
          'endDate': formatDate(end),
          'includeExcused': true,
          'includeUnExcused': true,
          if (withStudent) 'studentId': studentId,
          'auth': _rpc.auth(auth),
        });
    if (studentId == null) {
      return parseRawAbsences(await call(withStudent: false));
    }
    try {
      return parseRawAbsences(await call(withStudent: true));
    } on UntisException catch (e) {
      if (e.isNetwork || e.isTimeout) rethrow;
      return parseRawAbsences(await call(withStudent: false));
    }
  }

  /// One getUserData2017 call (the only known source of the full master data).
  @override
  Future<AbsenceLookups> absenceLookups({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) async {
    final result = await _rpc.call(rpcUrl(host, school), 'getUserData2017', {
      'elementId': 0,
      'deviceOs': isIos ? 'IOS' : 'AND',
      'deviceOsVersion': '',
      'auth': _rpc.auth(auth),
    });
    final lookups = parseAbsenceLookups(
      result is Map ? result['masterData'] : null,
    );
    _lookups['$host|$school'] =
        (_lookups['$host|$school'] ?? const AbsenceLookups()).merge(lookups);
    return lookups;
  }

  /// Resolves names with the lookups seen this session; loads them once via
  /// [absenceLookups] when an id is unknown (failures leave names empty).
  @override
  Future<List<AbsenceItem>> absences({
    required String host,
    required String school,
    required UntisCredentials auth,
    required DateTime start,
    required DateTime end,
    int? studentId,
  }) async {
    final raw = await rawAbsences(
      host: host,
      school: school,
      auth: auth,
      start: start,
      end: end,
      studentId: studentId,
    );
    final key = '$host|$school';
    if (!_lookups.containsKey(key) &&
        raw.any((a) => a.needsLookup(const AbsenceLookups()))) {
      try {
        await absenceLookups(host: host, school: school, auth: auth);
      } on UntisException {
        _lookups[key] = const AbsenceLookups(); // don't retry this session
      }
    }
    final lookups = _lookups[key] ?? const AbsenceLookups();
    return [for (final a in raw) a.resolve(lookups)];
  }

  @override
  Future<List<OfficeHourItem>> officeHours({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int klasseId,
    required DateTime start,
  }) async => parseOfficeHourItems(
    await _rpc.call(rpcUrl(host, school), 'getOfficeHours2017', {
      'klasseId': klasseId,
      'startDate': formatDate(start),
      'auth': _rpc.auth(auth),
    }),
  );

  // ---- Office hour booking (parents / pupils) ----------------------------

  @override
  Future<OfficeHourSlots> officeHourSlots({
    required String host,
    required String school,
    required UntisCredentials auth,
    required OfficeHourItem officeHour,
  }) async {
    final params = officeHourSlotsParams(officeHour);
    return _officeHourCall(host, school, auth, () async {
      _recordRequest('getOfficeHourRegistrations2017', params);
      final raw = await _rpc.call(
        rpcUrl(host, school),
        'getOfficeHourRegistrations2017',
        {...params, 'auth': _rpc.auth(auth)},
      );
      return parseOfficeHourSlots(raw, officeHourDay(officeHour));
    }, () => _officeHourWebSlots(host, school, auth, officeHour));
  }

  // ---- Office hours through the website's own calls ----------------------
  // /WebUntis/api/public/officehours/..., web session (cookie, CSRF header on
  // POST / DELETE). Used per account once the JSON-RPC calls were refused as
  // unknown / not allowed ([officeHourNeedsWebFallback]), for the session.

  /// Accounts (`host|school|user`) that use the website calls.
  final _officeHoursWeb = <String>{};

  Future<T> _officeHourCall<T>(
    String host,
    String school,
    UntisCredentials auth,
    Future<T> Function() viaRpc,
    Future<T> Function() viaWeb,
  ) async {
    final key = '$host|$school|${auth.username}';
    if (_officeHoursWeb.contains(key)) return viaWeb();
    try {
      return await viaRpc();
    } on UntisException catch (e) {
      if (!officeHourNeedsWebFallback(e)) rethrow;
      _officeHoursWeb.add(key);
      _rpc.record(
        'office hours: JSON-RPC refused, using the website calls',
        jsonEncode({'code': e.code, 'message': e.message}),
      );
      return viaWeb();
    }
  }

  static String _officeHoursUrl(String host, String path) =>
      'https://$host/WebUntis/api/public/officehours/$path';

  static const _officeHoursSession =
      'The school\'s server asked for a browser login for office hours. '
      'Please use the WebUntis website for now.';
  static const _officeHoursDenied =
      "Your school doesn't allow this for your account (HTTP 403).";

  Future<Object?> _officeHoursWebCall(
    String host,
    String school,
    UntisCredentials auth,
    String method,
    String path,
    String label, {
    Object? body,
  }) => _classic(
    host,
    school,
    auth,
    method,
    _officeHoursUrl(host, path),
    label,
    body: body,
    sessionMessage: _officeHoursSession,
    deniedMessage: _officeHoursDenied,
  );

  Future<OfficeHourSlots> _officeHourWebSlots(
    String host,
    String school,
    UntisCredentials auth,
    OfficeHourItem o,
  ) async => parseOfficeHourWebSlots(
    await _officeHoursWebCall(
      host,
      school,
      auth,
      'GET',
      'registrationdata?${officeHourWebSlotsQuery(o)}',
      'REST officehours registrationdata periodId=${o.id}',
    ),
    officeHourDay(o),
  );

  @override
  Future<List<OfficeHourRegistration>> officeHourRegistrations({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) async {
    try {
      return parseOfficeHourRegistrations(
        await _officeHoursWebCall(
          host,
          school,
          auth,
          'GET',
          'teacherRegistrations',
          'REST officehours teacherRegistrations',
        ),
      );
    } on UntisException catch (e) {
      // Not a teacher / not offered: nobody registered.
      if (e.code == UntisException.noRight ||
          e.message.contains('(HTTP 404)')) {
        return const [];
      }
      rethrow;
    }
  }

  @override
  Future<OfficeHourSlots> bookOfficeHour({
    required String host,
    required String school,
    required UntisCredentials auth,
    required OfficeHourItem officeHour,
    required OfficeHourSlot slot,
    required String userText,
    String teacherText = '',
  }) async {
    final params = bookOfficeHourParams(
      officeHour,
      slot,
      userText: userText,
      teacherText: teacherText,
    );
    return _officeHourCall(
      host,
      school,
      auth,
      () async {
        _recordRequest('submitOfficeHourRegistration2017', params);
        final raw = await _rpc.call(
          rpcUrl(host, school),
          'submitOfficeHourRegistration2017',
          {...params, 'auth': _rpc.auth(auth)},
        );
        return parseOfficeHourSlots(raw, officeHourDay(officeHour));
      },
      () async {
        final body = bookOfficeHourWebBody(
          officeHour,
          slot,
          userText: userText,
          teacherText: teacherText,
        );
        _recordRequest('REST officehours POST registrations', body);
        officeHourWebData(
          await _officeHoursWebCall(
            host,
            school,
            auth,
            'POST',
            'registrations',
            'REST officehours POST registrations periodId=${officeHour.id}',
            body: body,
          ),
        );
        // The answer's shape is unknown: read the slots again.
        return _officeHourWebSlots(host, school, auth, officeHour);
      },
    );
  }

  @override
  Future<void> cancelOfficeHour({
    required String host,
    required String school,
    required UntisCredentials auth,
    required OfficeHourItem officeHour,
    String userText = '',
  }) async {
    final params = cancelOfficeHourParams(officeHour, userText: userText);
    await _officeHourCall<void>(
      host,
      school,
      auth,
      () async {
        _recordRequest('deleteOfficeHourRegistration2017', params);
        await _rpc.call(
          rpcUrl(host, school),
          'deleteOfficeHourRegistration2017',
          {...params, 'auth': _rpc.auth(auth)},
        );
      },
      () async {
        _recordRequest('REST officehours DELETE registrations', params);
        officeHourWebData(
          await _officeHoursWebCall(
            host,
            school,
            auth,
            'DELETE',
            'registrations?${cancelOfficeHourWebQuery(officeHour, userText: userText)}',
            'REST officehours DELETE registrations periodId=${officeHour.id}',
          ),
        );
      },
    );
  }

  @override
  Future<List<InboxMessage>> inbox({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) async => parseInbox(
    await _restGet(host, school, auth, 'view/v1/messages', 'REST messages'),
  );

  @override
  Future<InboxMessageDetail> inboxMessage({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int id,
  }) async => parseInboxMessageDetail(
    await _restGet(
      host,
      school,
      auth,
      'view/v1/messages/$id',
      'REST messages/$id',
    ),
    id,
  );

  // ---- Writing messages ------------------------------------------------------
  // Calls from the decompiled official app (lib/core/messaging.dart); not yet
  // seen with a real account. Request parts carry no credentials and are
  // logged.

  /// Multipart body with the JSON part `request` (Retrofit `@Part`, Gson).
  /// Attachments would be further parts named `attachments` (not supported).
  static FormData messageForm(Map<String, Object?> request) => FormData()
    ..files.add(
      MapEntry(
        'request',
        MultipartFile.fromString(
          jsonEncode(request),
          contentType: DioMediaType('application', 'json', {
            'charset': 'utf-8',
          }),
        ),
      ),
    );

  @override
  Future<MessagePermissions> messagePermissions({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) async => parseMessagePermissions(
    await _restGet(
      host,
      school,
      auth,
      'view/v1/messages/permissions',
      'REST messages/permissions',
    ),
  );

  @override
  Future<List<RecipientGroup>> messageRecipients({
    required String host,
    required String school,
    required UntisCredentials auth,
    required RecipientOption option,
  }) async {
    if (option.searchOnly || option == RecipientOption.reply) return const [];
    if (option == RecipientOption.teacher) {
      return parseRecipientPersonGroups(
        await _restGet(
          host,
          school,
          auth,
          'view/v1/messages/recipients/static/persons',
          'REST messages/recipients/static/persons',
        ),
      );
    }
    final path = 'view/v1/messages/recipients/${option.apiName}';
    return parseRecipientSections(
      await _restGet(host, school, auth, path, 'REST $path'),
    );
  }

  @override
  Future<List<MessageRecipient>> searchMessageRecipients({
    required String host,
    required String school,
    required UntisCredentials auth,
    required RecipientOption option,
    required String query,
  }) async {
    final q = query.trim();
    if (q.isEmpty) return const [];
    if (option.searchOnly) {
      // STAFF / CUSTOM: the filter API; the school's filters are sent back
      // unchanged with the search text, as the official app does before the
      // user picks a filter.
      final base = 'view/v2/messages/recipients/${option.apiName}/filter';
      final filters = await _restSend(
        host,
        school,
        auth,
        'GET',
        base,
        'REST $base',
      );
      final body = {
        'filters': filters is Map ? (filters['filters'] ?? const []) : const [],
        'searchText': q,
      };
      _recordRequest('REST POST $base', body);
      return parseMessageRecipients(
        await _restSend(
          host,
          school,
          auth,
          'POST',
          base,
          'REST POST $base',
          body: body,
        ),
      );
    }
    final path =
        'view/v1/messages/recipients/${option.apiName}/search'
        '?searchText=${Uri.encodeQueryComponent(q)}';
    return parseMessageRecipients(
      await _restGet(
        host,
        school,
        auth,
        path,
        'REST messages/recipients/${option.apiName}/search',
      ),
    );
  }

  @override
  Future<SendResult> sendMessage({
    required String host,
    required String school,
    required UntisCredentials auth,
    required OutgoingMessage message,
  }) async {
    final request = sendMessagePayload(message);
    final path = sendMessagePath(message.option);
    _recordRequest('REST POST $path', request);
    return parseSendResult(
      await _restSend(
        host,
        school,
        auth,
        'POST',
        path,
        'REST POST $path',
        form: () => messageForm(request),
      ),
    );
  }

  @override
  Future<void> replyToMessage({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int id,
    required String subject,
    required String content,
  }) async {
    final request = {'subject': subject.trim(), 'content': content};
    final path = 'view/v2/messages/$id/reply';
    _recordRequest('REST POST $path', request);
    await _restSend(
      host,
      school,
      auth,
      'POST',
      path,
      'REST POST $path',
      form: () => messageForm(request),
    );
  }

  @override
  Future<List<SentMessage>> sentMessages({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) async => parseSentMessages(
    await _restGet(
      host,
      school,
      auth,
      'view/v1/messages/sent',
      'REST messages/sent',
    ),
  );

  @override
  Future<InboxMessageDetail> sentMessage({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int id,
  }) async => parseInboxMessageDetail(
    await _restGet(
      host,
      school,
      auth,
      'view/v1/messages/sent/$id',
      'REST messages/sent/$id',
    ),
    id,
  );

  @override
  Future<List<ReadConfirmation>> readConfirmations({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int id,
  }) async => parseReadConfirmations(
    await _restGet(
      host,
      school,
      auth,
      'view/v1/messages/sent/$id/request-confirmation-status',
      'REST messages/sent/$id/request-confirmation-status',
    ),
  );

  @override
  Future<void> confirmMessageRead({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int id,
  }) async {
    final path = 'view/v1/messages/$id/read-confirmation';
    await _restSend(host, school, auth, 'POST', path, 'REST POST $path');
  }

  @override
  Future<void> revokeMessage({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int id,
  }) async {
    final path = 'view/v1/messages/$id/revoke';
    await _restSend(host, school, auth, 'POST', path, 'REST POST $path');
  }

  // ---- Reporting absences ----------------------------------------------------
  //
  // The WebUntis web client reports an absence with
  // `POST /WebUntis/api/classreg/absences/students/self` and loads reasons and
  // defaults from `GET /WebUntis/api/classreg/absences/meta`. These endpoints
  // ignore the bearer token (2026-11-12: 302 to index.do / 403 at two
  // schools); they need a browser session. We open one the way the WebUntis
  // JS library's secret login does: getUserData2017 on jsonrpc_intern.do with
  // the OTP answers with a JSESSIONID cookie, sent along with
  // `schoolname="_<base64 school>"`. See [_webSession].

  static String classregUrl(String host, String path) =>
      'https://$host/WebUntis/api/classreg/$path';

  /// Reasons/defaults from `absences/meta` plus the `showCreateAbsence` flag
  /// of today's absence list. Either may fail; throws only when both fail.
  @override
  Future<AbsenceReportOptions> absenceReportOptions({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int studentId,
  }) async {
    AbsenceReportOptions? meta;
    ({bool? allowed, List<AbsenceReason> reasons})? list;
    UntisException? firstError;
    try {
      meta = parseAbsenceMeta(
        await _classic(
          host,
          school,
          auth,
          'GET',
          classregUrl(host, 'absences/meta'),
          'REST classreg absences/meta',
        ),
      );
    } on UntisException catch (e) {
      firstError = e;
    }
    final today = ymdNumber(_now());
    try {
      list = parseAbsenceListFlags(
        await _classic(
          host,
          school,
          auth,
          'GET',
          classregUrl(
            host,
            'absences/students?startDate=$today&endDate=$today'
            '&studentId=$studentId&excuseStatusId=-1',
          ),
          'REST classreg absences/students studentId=$studentId $today',
        ),
      );
    } on UntisException catch (e) {
      firstError ??= e;
    }
    if (meta == null && list == null) throw firstError!;
    return AbsenceReportOptions(
      reasons: (meta?.reasons.isNotEmpty ?? false)
          ? meta!.reasons
          : list?.reasons ?? const [],
      defaultReasonId: meta?.defaultReasonId,
      allowed: list?.allowed ?? meta?.allowed,
      defaultStartMinutes: meta?.defaultStartMinutes,
      defaultEndMinutes: meta?.defaultEndMinutes,
    );
  }

  @override
  Future<void> reportAbsence({
    required String host,
    required String school,
    required UntisCredentials auth,
    required AbsenceReport report,
  }) async {
    checkAbsenceReport(report);
    final body = absenceReportPayload(report);
    // The body has no credentials; it is logged so a failed report can be
    // compared with what the web client sends.
    _rpc.record(
      'REST classreg absences/students/self request body',
      jsonEncode(body),
    );
    checkAbsenceWriteResult(
      await _classic(
        host,
        school,
        auth,
        'POST',
        classregUrl(host, 'absences/students/self'),
        'REST classreg absences/students/self studentId=${report.studentId}',
        body: body,
      ),
    );
  }

  @override
  Future<List<AbsenceRecord>> absenceRecords({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int studentId,
    required DateTime start,
    required DateTime end,
  }) async => parseAbsenceRecords(
    await _classic(
      host,
      school,
      auth,
      'GET',
      classregUrl(
        host,
        'absences/students?startDate=${ymdNumber(start)}'
        '&endDate=${ymdNumber(end)}&studentId=$studentId&excuseStatusId=-1',
      ),
      'REST classreg absences/students studentId=$studentId '
          '${ymdNumber(start)}..${ymdNumber(end)}',
    ),
  );

  @override
  Future<AbsenceRights> absenceRights({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) async => parseAbsenceRights(
    await _classic(
      host,
      school,
      auth,
      'GET',
      classregUrl(host, 'absences/meta'),
      'REST classreg absences/meta (rights)',
    ),
  );

  /// `DELETE /WebUntis/api/classreg/absences/students` with
  /// `{absenceIds:[…]}`, as the web client sends it (seen 2026-11-12).
  @override
  Future<void> deleteAbsences({
    required String host,
    required String school,
    required UntisCredentials auth,
    required List<int> ids,
  }) async {
    if (ids.isEmpty) return;
    checkAbsenceDeleteResult(
      await _classic(
        host,
        school,
        auth,
        'DELETE',
        classregUrl(host, 'absences/students'),
        'REST classreg DELETE absences/students ids=${ids.join(',')}',
        body: absenceDeletePayload(ids),
      ),
    );
  }

  // ---- Class register (teachers) -----------------------------------------
  // Method names and params follow the Untis Mobile teacher API as other
  // clients use it; not yet confirmed against a real teacher account
  // (docs/API.md "Class register (teachers)"). Request bodies of the writes
  // carry no credentials and are logged, so a failure can be compared.

  void _recordRequest(String method, Map<String, Object?> params) =>
      _rpc.record('$method request body', jsonEncode(params));

  @override
  Future<PeriodRegisterData> periodData({
    required String host,
    required String school,
    required UntisCredentials auth,
    required List<int> ttIds,
  }) async {
    if (ttIds.isEmpty) return const PeriodRegisterData();
    final raw = await _rpc.call(rpcUrl(host, school), 'getPeriodData2017', {
      'ttIds': ttIds,
      'auth': _rpc.auth(auth),
    });
    return _withMasterData(
      parsePeriodData(raw),
      host: host,
      school: school,
      auth: auth,
    );
  }

  /// Fills in what getPeriodData2017 refers to by id only: class duty names
  /// (master data `duties`) and pupils' dates of birth missing from
  /// `referencedStudents`. Uses the master data seen this session; loads it
  /// once via [absenceLookups] when duties are unnamed (failures keep the
  /// data as it is).
  Future<PeriodRegisterData> _withMasterData(
    PeriodRegisterData d, {
    required String host,
    required String school,
    required UntisCredentials auth,
  }) async {
    final key = '$host|$school';
    var lookups = _lookups[key] ?? const AbsenceLookups();
    final unnamed = d.periods.values.any(
      (r) => r.classRoles.any(
        (c) =>
            c.name.isEmpty &&
            c.dutyId != null &&
            !lookups.duties.containsKey(c.dutyId),
      ),
    );
    if (unnamed && !_dutiesTried.contains(key)) {
      _dutiesTried.add(key);
      try {
        lookups = await absenceLookups(host: host, school: school, auth: auth);
      } catch (_) {}
    }
    if (lookups.duties.isEmpty && lookups.birthDates.isEmpty) return d;
    return PeriodRegisterData(
      periods: {
        for (final MapEntry(:key, :value) in d.periods.entries)
          key: value.classRoles.isEmpty
              ? value
              : value.copyWith(
                  classRoles: [
                    for (final c in value.classRoles)
                      c.name.isEmpty && lookups.duties[c.dutyId] != null
                          ? c.withName(lookups.duties[c.dutyId]!)
                          : c,
                  ],
                ),
      },
      students: {
        for (final MapEntry(:key, :value) in d.students.entries)
          key: value.withBirthDate(lookups.birthDates[key]),
      },
    );
  }

  /// Schools whose master data was loaded once for duty names.
  final _dutiesTried = <String>{};

  @override
  Future<void> submitLessonTopic({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int ttId,
    required String topic,
  }) async {
    final params = {'lessonTopic': topic, 'ttId': ttId};
    _recordRequest('submitLessonTopic', params);
    await _rpc.call(rpcUrl(host, school), 'submitLessonTopic', {
      ...params,
      'auth': _rpc.auth(auth),
    });
  }

  @override
  Future<int?> createAbsence({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int ttId,
    required int studentId,
    required DateTime start,
    required DateTime end,
  }) async {
    final params = {
      'periodId': ttId,
      'studentId': studentId,
      'startTime': formatUntisTime(start),
      'endTime': formatUntisTime(end),
    };
    _recordRequest('createImmediateAbsence2017', params);
    final result = await _rpc.call(
      rpcUrl(host, school),
      'createImmediateAbsence2017',
      {...params, 'auth': _rpc.auth(auth)},
    );
    return createdAbsenceId(result, studentId);
  }

  @override
  Future<void> editAbsence({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int ttId,
    required ClassRegAbsence absence,
  }) async {
    final params = editAbsenceParams(ttId, absence);
    _recordRequest('editAbsence2017', params);
    final result = await _rpc.call(rpcUrl(host, school), 'editAbsence2017', {
      ...params,
      'auth': _rpc.auth(auth),
    });
    final conflicts = absenceConflicts(result);
    if (conflicts > 0) {
      throw UntisException(
        0,
        'The absence overlaps $conflicts other '
        '${conflicts == 1 ? 'absence' : 'absences'} of this pupil; '
        'not saved',
      );
    }
  }

  @override
  Future<int?> submitHomework({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int ttId,
    required Homework homework,
  }) async {
    final params = submitHomeworkParams(ttId, homework);
    _recordRequest('submitHomeWork', params);
    final result = await _rpc.call(rpcUrl(host, school), 'submitHomeWork', {
      ...params,
      'auth': _rpc.auth(auth),
    });
    return submittedHomeworkId(result) ??
        (homework.id > 0 ? homework.id : null);
  }

  @override
  Future<Map<int, String>> absenceReasons({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) async {
    final known = _lookups['$host|$school']?.reasons;
    if (known != null && known.isNotEmpty) return known;
    return (await absenceLookups(
      host: host,
      school: school,
      auth: auth,
    )).reasons;
  }

  @override
  Future<void> deleteAbsence({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int absenceId,
  }) async {
    final params = {'absenceId': absenceId};
    _recordRequest('deleteAbsence2017', params);
    await _rpc.call(rpcUrl(host, school), 'deleteAbsence2017', {
      ...params,
      'auth': _rpc.auth(auth),
    });
  }

  @override
  Future<void> submitAbsencesChecked({
    required String host,
    required String school,
    required UntisCredentials auth,
    required List<int> ttIds,
  }) async {
    if (ttIds.isEmpty) return;
    final params = {'ttIds': ttIds};
    _recordRequest('submitAbsencesChecked2017', params);
    await _rpc.call(rpcUrl(host, school), 'submitAbsencesChecked2017', {
      ...params,
      'auth': _rpc.auth(auth),
    });
  }

  /// From the master data seen this session (login), else one
  /// getUserData2017 call via [absenceLookups].
  @override
  Future<Map<int, String>> eventReasons({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) async {
    final known = _lookups['$host|$school']?.eventReasons;
    if (known != null && known.isNotEmpty) return known;
    return (await absenceLookups(
      host: host,
      school: school,
      auth: auth,
    )).eventReasons;
  }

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
  }) async {
    if (studentId == null) {
      throw const UntisException(-1, 'A class register entry needs a pupil.');
    }
    final params = submitClassRegEventParams(
      ttId: ttId,
      studentId: studentId,
      start: start ?? DateTime.now(),
      text: text,
      reasonId: eventReasonId,
      eventId: eventId,
    );
    _recordRequest('submitClassRegEvents', params);
    final r = await _rpc.call(rpcUrl(host, school), 'submitClassRegEvents', {
      ...params,
      'auth': _rpc.auth(auth),
    });
    if (r is Map && r['success'] == false) {
      throw const UntisException(-1, 'The server did not save the entry.');
    }
  }

  // ---- Absence summaries (teachers) --------------------------------------
  // getClassregData2017 `{klasseId, startDate, endDate}` -> `{absences, ...}`
  // (same call as the class teacher dashboard); only the class teacher may.

  @override
  Future<List<ClassAbsenceRecord>> classAbsences({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int klasseId,
    required DateTime start,
    required DateTime end,
  }) async {
    final params = classregDataParams(klasseId, start, end);
    _recordRequest('getClassregData2017 (absences)', params);
    try {
      return parseClassAbsenceRecords(
        await _rpc.call(rpcUrl(host, school), 'getClassregData2017', {
          ...params,
          'auth': _rpc.auth(auth),
        }),
      );
    } on UntisException catch (e) {
      if (e.code != UntisException.noRight) rethrow;
      throw UntisException(
        e.code,
        'Only the class teacher can see the absences of this class '
        '(${e.message}).',
      );
    }
  }

  // ---- Excuses (SAA, teachers) -------------------------------------------
  // The official app's student absence administration (lib/core/excuses.dart):
  // bearer-token REST under /WebUntis/api/rest/view/…. A school without it
  // (HTTP 404) falls back to master data statuses, the class absence list
  // and JSON-RPC submitExcuse2017; remembered per school for the session.

  /// `host|school` whose server answered 404 to an SAA call.
  final _saaMissing = <String>{};

  /// [UntisException.code] of [_saa] for HTTP 404.
  static const restNotFound = -8531;

  static const _classTeachersOnly =
      'Only class teachers may excuse absences of this class';

  /// Bearer REST call returning decoded JSON: 404 -> [restNotFound], 403 ->
  /// [UntisException.noRight] (class teachers only), else [restError].
  Future<Object?> _saa(
    String host,
    String school,
    UntisCredentials auth,
    String method,
    String path,
    String label, {
    Object? body,
  }) async {
    final resp = await _bearerRequest(
      host,
      school,
      auth,
      method,
      'https://$host/WebUntis/api/rest/$path',
      label,
      body: body,
    );
    final status = resp.statusCode ?? 0;
    final text = resp.data ?? '';
    Object? decoded;
    try {
      decoded = text.trim().isEmpty ? null : jsonDecode(text);
    } on FormatException {
      if (status >= 200 && status < 300) {
        throw const UntisException(-1, 'Invalid JSON response');
      }
    }
    if (status == 404) {
      throw UntisException(restNotFound, 'HTTP 404 ($path)');
    }
    if (status == 403) {
      final msg = parseRestErrorMessage(decoded);
      throw UntisException(
        UntisException.noRight,
        msg == null
            ? '$_classTeachersOnly (HTTP 403).'
            : '$_classTeachersOnly ($msg).',
      );
    }
    if (status < 200 || status >= 300) throw restError(status, decoded);
    return decoded;
  }

  @override
  Future<ExcuseMeta> excuseMeta({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) async {
    final key = '$host|$school';
    if (!_saaMissing.contains(key)) {
      try {
        return parseExcuseMeta(
          await _saa(
            host,
            school,
            auth,
            'GET',
            'view/v1/classreg/absences/meta',
            'REST SAA absences/meta',
          ),
        );
      } on UntisException catch (e) {
        if (e.code != restNotFound) rethrow;
        _saaMissing.add(key);
      }
    }
    final lookups = await absenceLookups(
      host: host,
      school: school,
      auth: auth,
    );
    return excuseMetaFromLookups(lookups.statuses, lookups.reasons);
  }

  @override
  Future<List<ExcuseAbsence>> excuseAbsences({
    required String host,
    required String school,
    required UntisCredentials auth,
    required ExcuseMeta meta,
    required ExcuseQuery query,
  }) async {
    final key = '$host|$school';
    if (meta.rest && !_saaMissing.contains(key)) {
      final body = saaListPayload(query);
      _recordRequest('REST SAA POST absences', body);
      try {
        return parseSaaAbsences(
          await _saa(
            host,
            school,
            auth,
            'POST',
            'view/v4/classreg/absences',
            'REST SAA absences class=${query.classId}',
            body: body,
          ),
          meta,
        );
      } on UntisException catch (e) {
        if (e.code != restNotFound) rethrow;
        _saaMissing.add(key);
      }
    }
    final records = await classAbsences(
      host: host,
      school: school,
      auth: auth,
      klasseId: query.classId,
      start: query.start,
      end: DateTime(query.end.year, query.end.month, query.end.day, 23, 59),
    );
    return [for (final r in records) excuseAbsenceFromRecord(r, meta)];
  }

  @override
  Future<ExcuseAbsence?> saveExcuse({
    required String host,
    required String school,
    required UntisCredentials auth,
    required ExcuseMeta meta,
    required ExcuseAbsence absence,
    required ExcuseStatus status,
    required String text,
  }) async {
    final key = '$host|$school';
    if (absence.raw.isNotEmpty && !_saaMissing.contains(key)) {
      final body = saaSavePayload(absence, status, text);
      _recordRequest('REST SAA PUT absences', body);
      Object? r;
      try {
        r = await _saa(
          host,
          school,
          auth,
          'PUT',
          'view/v3/classreg/absences',
          'REST SAA save absence ${absence.id}',
          body: body,
        );
      } on UntisException catch (e) {
        if (e.code != restNotFound) rethrow;
        _saaMissing.add(key);
      }
      if (!_saaMissing.contains(key)) {
        final conflicts = saaConflicts(r);
        if (conflicts > 0) {
          throw UntisException(
            -1,
            'The server reported $conflicts '
            '${conflicts == 1 ? 'conflict' : 'conflicts'} with other '
            'absences of this pupil; not saved.',
          );
        }
        return saaModifiedAbsence(r, absence.id, meta);
      }
    }
    final params = submitExcuseParams(absence.id, status, text);
    _recordRequest('submitExcuse2017', params);
    final Object? r;
    try {
      r = await _rpc.call(rpcUrl(host, school), 'submitExcuse2017', {
        ...params,
        'auth': _rpc.auth(auth),
      });
    } on UntisException catch (e) {
      if (e.code != UntisException.noRight) rethrow;
      throw UntisException(e.code, '$_classTeachersOnly (${e.message}).');
    }
    final errors = submitExcuseErrors(r);
    if (errors.isNotEmpty) {
      throw UntisException(-1, 'Not saved: ${errors.join('; ')}');
    }
    return null;
  }

  // ---- Class teacher dashboard (lib/core/class_lead.dart) ---------------

  @override
  Future<ClassLeadData> classLeadData({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int klasseId,
    required DateTime start,
    required DateTime end,
    required ExcuseMeta meta,
  }) async {
    final params = classregDataParams(klasseId, start, end);
    _recordRequest('getClassregData2017', params);
    final Object? r;
    try {
      r = await _rpc.call(rpcUrl(host, school), 'getClassregData2017', {
        ...params,
        'auth': _rpc.auth(auth),
      });
    } on UntisException catch (e) {
      if (e.code != UntisException.noRight) rethrow;
      throw UntisException(
        e.code,
        'Only the class teacher can see this class (${e.message}).',
      );
    }
    return parseClassLeadData(r, meta);
  }

  // ---- Substitution planning (teachers) ----------------------------------
  // The official app's "Ask teacher" requests and own absences
  // (lib/core/substitution_planning.dart). Lists and answers go to the
  // Substitution Planning service (bearer token + X-TenantID); the absence
  // form and creating one are WebUntis REST.

  /// [UntisException.code] when the school doesn't use the substitution
  /// planning service (HTTP 404 there) or has no teacher absence calls.
  static const substitutionPlanningMissing = -8532;

  static const _noSubstitutionPlanning =
      "Your school doesn't use online substitution planning";

  /// Bearer call to the substitution service ([sp] true, path under
  /// `https://substitution.webuntis.com/api/`) or WebUntis REST (path under
  /// `/WebUntis/api/rest/`). 404 -> [substitutionPlanningMissing], 403 ->
  /// [UntisException.noRight] with [forbidden], else [restError].
  Future<Object?> _substitutionCall(
    String host,
    String school,
    UntisCredentials auth,
    String method,
    String path,
    String label, {
    required bool sp,
    required String forbidden,
    Object? body,
  }) async {
    final resp = await _bearerRequest(
      host,
      school,
      auth,
      method,
      sp
          ? 'https://$substitutionHost/api/$path'
          : 'https://$host/WebUntis/api/rest/$path'
                '${path.contains('?') ? '&' : '?'}'
                'school=${substitutionTenantId(school)}',
      label,
      body: body,
      headers: sp ? {'X-TenantID': substitutionTenantId(school)} : const {},
    );
    final status = resp.statusCode ?? 0;
    final text = resp.data ?? '';
    Object? decoded;
    try {
      decoded = text.trim().isEmpty ? null : jsonDecode(text);
    } on FormatException {
      // Answers without a JSON body are fine for the writes (Void).
      if (status >= 200 && status < 300 && method == 'GET') {
        throw const UntisException(-1, 'Invalid JSON response');
      }
    }
    if (status == 404) {
      throw UntisException(
        substitutionPlanningMissing,
        sp
            ? '$_noSubstitutionPlanning ($substitutionHost answered HTTP 404).'
            : "$_noSubstitutionPlanning: your school's WebUntis has no "
                  'teacher absence reporting (HTTP 404).',
      );
    }
    if (status == 403) {
      final msg = parseRestErrorMessage(decoded);
      throw UntisException(
        UntisException.noRight,
        '$forbidden (${msg ?? 'HTTP 403'}).',
      );
    }
    if (status < 200 || status >= 300) throw restError(status, decoded);
    return decoded;
  }

  @override
  Future<List<SubstitutionRequest>> substitutionRequests({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) async => parseSubstitutionRequests(
    await _substitutionCall(
      host,
      school,
      auth,
      'GET',
      'v2/view/ask-teacher-requests-view',
      'SP ask-teacher-requests-view',
      sp: true,
      forbidden: 'Your account may not answer substitution requests',
    ),
  );

  @override
  Future<void> answerSubstitutionRequest({
    required String host,
    required String school,
    required UntisCredentials auth,
    required SubstitutionRequest request,
    required bool accept,
  }) async {
    final action = accept ? 'accept' : 'decline';
    await _substitutionCall(
      host,
      school,
      auth,
      'POST',
      'v2/periods/${request.id}/changes/ask-teacher/teacher/$action',
      'SP ask-teacher $action ${request.id}',
      sp: true,
      forbidden: 'The request could not be ${accept ? 'accepted' : 'declined'}',
    );
  }

  @override
  Future<List<TeacherAbsence>> teacherAbsences({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) async => parseTeacherAbsences(
    await _substitutionCall(
      host,
      school,
      auth,
      'GET',
      'v2/view/teacher-absences',
      'SP teacher-absences',
      sp: true,
      forbidden: 'Your account may not see its absences',
    ),
  );

  @override
  Future<SubstitutionAvailability> homeAvailability({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) async => parseHomeAvailability(
    await _substitutionCall(
      host,
      school,
      auth,
      'GET',
      'view/v2/home',
      'REST home (availability)',
      sp: false,
      forbidden: 'Your account may not see the home view',
    ),
  );

  @override
  Future<TeacherAbsenceForm> teacherAbsenceForm({
    required String host,
    required String school,
    required UntisCredentials auth,
  }) async => parseTeacherAbsenceForm(
    await _substitutionCall(
      host,
      school,
      auth,
      'GET',
      'view/v1/teacher-absences/form',
      'REST teacher-absences/form',
      sp: false,
      forbidden: 'Your account may not report absences',
    ),
  );

  @override
  Future<int?> createTeacherAbsence({
    required String host,
    required String school,
    required UntisCredentials auth,
    required TeacherAbsenceDraft draft,
  }) async {
    final body = teacherAbsencePayload(draft);
    _recordRequest('REST POST teacher-absences', body);
    return createdTeacherAbsenceId(
      await _substitutionCall(
        host,
        school,
        auth,
        'POST',
        'view/v1/teacher-absences',
        'REST create teacher absence',
        sp: false,
        forbidden: 'Your account may not report absences',
        body: body,
      ),
    );
  }

  // ---- Pupil photos ------------------------------------------------------
  // Sources per pupil, in this order (docs/API.md "Pupil photos"):
  // (a) the `imageUrl` of the pupil (class register / master data), as given;
  // (b) `image.do?cat=5&id=<id>` (the WebUntis website's own photo URL) with
  // the web session; (c) `api/rest/view/v1/image?categoryId=5&entityId=<id>`
  // with the bearer token.

  /// After this many pupils in a row for whom no source answered with an
  /// image, the school's photos are not asked for again this session.
  static const pupilPhotoMaxFailures = 2;

  /// Answers shorter than this from (b) / (c) are taken for a placeholder,
  /// not a photo.
  static const pupilPhotoMinBytes = 100;

  /// Pupils in a row without any working source per `host|school`.
  final _photoFailures = <String, int>{};

  /// Per `host|school`: the source that worked last (remembered for the
  /// session); the next pupils ask that one only.
  final _photoSource = <String, _PhotoSource>{};

  /// Per `host|school`: whether imageUrl photos need the web session (true)
  /// or work with the bearer token (false); unknown until one answered.
  final _photoNeedsSession = <String, bool>{};

  static String pupilPhotoUrl(String host, String url) =>
      url.startsWith('/') ? 'https://$host$url' : url;

  /// The website's photo URL of a pupil ([category] 5 = student, 2 = teacher).
  static String pupilPhotoImageDoUrl(String host, int id, {int category = 5}) =>
      'https://$host/WebUntis/image.do?cat=$category&id=$id';

  /// The REST photo URL of a pupil.
  static String pupilPhotoRestUrl(String host, int id, {int category = 5}) =>
      'https://$host/WebUntis/api/rest/view/v1/image'
      '?categoryId=$category&entityId=$id';

  @override
  Future<Uint8List?> pupilPhoto({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int studentId,
    String? imageUrl,
  }) async {
    final key = '$host|$school';
    if ((_photoFailures[key] ?? 0) >= pupilPhotoMaxFailures) return null;
    var url = imageUrl;
    if (url == null || url.isEmpty) {
      url = _lookups[key]?.studentImages[studentId];
      if (url == null && !_lookups.containsKey(key)) {
        // One getUserData2017 (the whole master data) for all pupils of a
        // screen, not one per pupil; after a failure the next screen tries
        // again.
        final lookups = await (_photoLookups[key] ??=
            absenceLookups(host: host, school: school, auth: auth).catchError((
              Object _,
            ) {
              _photoLookups.remove(key);
              return const AbsenceLookups();
            }));
        url = lookups.studentImages[studentId];
      }
    }
    final hasUrl = url != null && url.isNotEmpty;
    var sources = [
      if (hasUrl) _PhotoSource.imageUrl,
      _PhotoSource.imageDo,
      _PhotoSource.restImage,
    ];
    final known = _photoSource[key];
    if (known != null && sources.contains(known)) sources = [known];
    for (final source in sources) {
      final Uint8List? img;
      switch (source) {
        case _PhotoSource.imageUrl:
          img = await _photoGet(
            host,
            school,
            auth,
            pupilPhotoUrl(host, url!),
            'pupil photo (imageUrl)',
          );
        case _PhotoSource.imageDo:
          img = await _photoGet(
            host,
            school,
            auth,
            pupilPhotoImageDoUrl(host, studentId),
            'pupil photo (image.do)',
            only: _PhotoAuth.session,
            minBytes: pupilPhotoMinBytes,
          );
        case _PhotoSource.restImage:
          img = await _photoGet(
            host,
            school,
            auth,
            pupilPhotoRestUrl(host, studentId),
            'pupil photo (rest image)',
            only: _PhotoAuth.bearer,
            minBytes: pupilPhotoMinBytes,
          );
      }
      if (img != null) {
        _photoFailures[key] = 0;
        if (_photoSource[key] != source) {
          _photoSource[key] = source;
          _rpc.record(
            'pupil photo: source works',
            jsonEncode({'source': source.name}),
          );
        }
        return img;
      }
    }
    final n = _photoFailures[key] = (_photoFailures[key] ?? 0) + 1;
    if (n == pupilPhotoMaxFailures) {
      _rpc.record('pupil photo: giving up', jsonEncode({'failedInARow': n}));
    }
    return null;
  }

  /// GET of an image: with the bearer token (only to [host]), and once more
  /// with the web session if that is refused. Logs status, content type
  /// and size, never the bytes. Null unless the answer is an image.
  Future<Uint8List?> _photoGet(
    String host,
    String school,
    UntisCredentials auth,
    String url,
    String label, {
    _PhotoAuth? only,
    int minBytes = 0,
  }) async {
    final sameHost = Uri.tryParse(url)?.host == host;
    final key = '$host|$school';
    final needsSession = only == null ? _photoNeedsSession[key] : null;
    // Known to need the web session: skip the bearer attempt.
    final first = switch (only) {
      _PhotoAuth.session => 1,
      _ => needsSession == true ? 1 : 0,
    };
    final last = only == _PhotoAuth.bearer ? 1 : 2;
    for (var attempt = first; attempt < last; attempt++) {
      Map<String, String>? session;
      String? token;
      if (attempt == 1) {
        session = await _webSession(host, school, auth);
        if (session == null) return null;
      } else if (sameHost) {
        try {
          token = await _token(host, school, auth);
        } on UntisException {
          token = null;
        }
      }
      final Response<List<int>> resp;
      try {
        resp = await _dio.get<List<int>>(
          url,
          options: Options(
            responseType: ResponseType.bytes,
            validateStatus: (_) => true,
            followRedirects: false,
            maxRedirects: 0,
            headers: {
              'Accept': 'image/*',
              'Authorization': ?(token == null ? null : 'Bearer $token'),
              ...?session,
            },
          ),
        );
      } on DioException catch (e) {
        _rpc.record(
          '$label [no response]',
          jsonEncode({'_requestFailed': e.message ?? e.type.name}),
        );
        throw UntisException(0, 'Network error: ${e.message ?? e.type.name}');
      }
      final status = resp.statusCode ?? 0;
      final bytes = resp.data ?? const <int>[];
      final type = resp.headers.value('content-type');
      final location = resp.headers.value('location');
      final image =
          isImageResponse(status, type, bytes) && bytes.length >= minBytes;
      _rpc.record(
        '$label${attempt == 1 ? ' (web session)' : ''} [HTTP $status]',
        jsonEncode({
          'url': _stripQuery(url).replaceAll(RegExp(r'/\d+(?=/|$)'), '/<id>'),
          'contentType': type,
          'bytes': bytes.length,
          'image': image,
          if (location != null) '_redirectTo': _stripQuery(location),
        }),
      );
      if (image) {
        if (sameHost && only == null) _photoNeedsSession[key] = attempt == 1;
        return Uint8List.fromList(bytes);
      }
      final refused =
          status == 401 || status == 403 || (status >= 300 && status < 400);
      // Known to work with the token: a refusal is about this photo.
      if (!refused || !sameHost || needsSession == false) return null;
    }
    return null;
  }

  /// A 200 with an `image/*` type, or with JPEG / PNG / GIF / WebP bytes
  /// (some servers say `application/octet-stream`).
  static bool isImageResponse(int status, String? contentType, List<int> b) {
    if (status != 200 || b.isEmpty) return false;
    final type = (contentType ?? '').toLowerCase();
    if (type.startsWith('image/')) return true;
    if (type.contains('json') ||
        type.contains('html') ||
        type.startsWith('text/')) {
      return false;
    }
    bool at(int i, List<int> m) {
      if (b.length < i + m.length) return false;
      for (var k = 0; k < m.length; k++) {
        if (b[i + k] != m[k]) return false;
      }
      return true;
    }

    return at(0, const [0xFF, 0xD8, 0xFF]) ||
        at(0, const [0x89, 0x50, 0x4E, 0x47]) ||
        at(0, const [0x47, 0x49, 0x46, 0x38]) ||
        (at(0, const [0x52, 0x49, 0x46, 0x46]) &&
            at(8, const [0x57, 0x45, 0x42, 0x50]));
  }

  // ---- Room changes and exams (teachers) ---------------------------------
  // Room calls: method names and params from the official Untis Mobile app's
  // API classes (GetRoomChangeDataRequest {periodIds}, GetAvailableRoomsRequest
  // {startDateTime, endDateTime}, SubmitRoomChangeRequest {periodIds,
  // orgRoomId, roomId}). Exam creation: no Untis Mobile call exists; the
  // WebUntis web endpoint is a guess. docs/API.md "Room booking and exams
  // (teachers)". Request bodies (no credentials) are logged.

  @override
  Future<FreeRooms> roomChangeData({
    required String host,
    required String school,
    required UntisCredentials auth,
    required List<int> periodIds,
  }) async {
    if (periodIds.isEmpty) return const FreeRooms();
    final params = {'periodIds': periodIds};
    _recordRequest('getRoomChangeData2017', params);
    return parseFreeRooms(
      await _rpc.call(rpcUrl(host, school), 'getRoomChangeData2017', {
        ...params,
        'auth': _rpc.auth(auth),
      }),
    );
  }

  @override
  Future<FreeRooms> availableRooms({
    required String host,
    required String school,
    required UntisCredentials auth,
    required DateTime start,
    required DateTime end,
  }) async {
    // The official app's format: local time with a literal 'Z'.
    final params = {
      'startDateTime': formatAvailableRoomsDateTime(start),
      'endDateTime': formatAvailableRoomsDateTime(end),
    };
    _recordRequest('getAvailableRooms2017', params);
    return parseFreeRooms(
      await _rpc.call(rpcUrl(host, school), 'getAvailableRooms2017', {
        ...params,
        'auth': _rpc.auth(auth),
      }),
    );
  }

  @override
  Future<RoomChangeResult> submitRoomChange({
    required String host,
    required String school,
    required UntisCredentials auth,
    required List<int> periodIds,
    required int orgRoomId,
    required int roomId,
  }) async {
    final params = {
      'periodIds': periodIds,
      'orgRoomId': orgRoomId,
      'roomId': roomId,
    };
    _recordRequest('submitRoomChange2017', params);
    return parseRoomChangeResult(
      await _rpc.call(rpcUrl(host, school), 'submitRoomChange2017', {
        ...params,
        'auth': _rpc.auth(auth),
      }),
    );
  }

  @override
  Future<RoomChangeResult?> patchLessonRooms({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int periodId,
    required List<int> roomIds,
    bool wholeBlock = false,
  }) async {
    // The complete room list in a calendar-entry PATCH (the website's
    // `{rooms: {value: [ids]}}`); submitRoomChange2017 let the old room come
    // back. Null (older servers without the REST calendar API): JSON-RPC.
    try {
      final answer = await _patchCalendarEntry(
        host,
        school,
        auth,
        periodId,
        roomsPayload(roomIds),
        wholeBlock: wholeBlock,
      );
      return RoomChangeResult(
        periodCount: 1,
        roomIds: parseCalendarRooms(answer),
      );
    } on UntisException catch (e) {
      if (_restMissing(e)) return null;
      rethrow;
    }
  }

  static bool _restMissing(UntisException e) =>
      e.code == -1 &&
      (e.message.contains('HTTP 404') || e.message.contains('HTTP 405'));

  /// `PATCH view/v2/calendar-entry/{id}` (`…/{id}/block` with [wholeBlock]),
  /// one field per request as the WebUntis website sends it; the older v1
  /// path when the server doesn't know v2 (404 / 405). Throws the v1 error
  /// when both are missing.
  Future<Object?> _patchCalendarEntry(
    String host,
    String school,
    UntisCredentials auth,
    int periodId,
    Map<String, Object?> body, {
    bool wholeBlock = false,
  }) async {
    for (final version in const ['v2', 'v1']) {
      final path =
          'view/$version/calendar-entry/$periodId${wholeBlock ? '/block' : ''}';
      _rpc.record('REST PATCH $path request body', jsonEncode(body));
      try {
        return await _restSend(
          host,
          school,
          auth,
          'PATCH',
          path,
          'REST PATCH $path',
          body: body,
        );
      } on UntisException catch (e) {
        if (!_restMissing(e) || version == 'v1') rethrow;
      }
    }
    return null;
  }

  @override
  Future<bool> submitPeriodInfo({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int periodId,
    required String text,
  }) async {
    // The REST field write first (like the official app's notesAll PATCH):
    // submitPeriodInfo2017 with an empty text also wiped the notes for
    // teachers (real teacher account, 2026-11-17). Older servers without the
    // REST calendar API get the JSON-RPC call.
    try {
      await _patchCalendarEntry(host, school, auth, periodId, {
        'notesAll': {'value': text},
      });
      return true;
    } on UntisException catch (e) {
      if (!_restMissing(e)) rethrow;
    }
    final params = {'periodId': periodId, 'periodInfo': text};
    _recordRequest('submitPeriodInfo2017', params);
    final result = await _rpc.call(
      rpcUrl(host, school),
      'submitPeriodInfo2017',
      {...params, 'auth': _rpc.auth(auth)},
    );
    // `{success: bool}`; a bare true or no answer at all counts as done.
    if (result is Map) return result['success'] != false;
    return result != false;
  }

  // Notes for teachers are REST only (the official app's CalendarPeriod
  // detail and PATCH); bearer token, no web session.

  @override
  Future<StaffNotes> lessonStaffNotes({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int periodId,
  }) async {
    final path = 'view/v2/calendar-entry/$periodId/detail';
    final answer = await _restSend(
      host,
      school,
      auth,
      'GET',
      path,
      'REST GET $path',
    );
    return parseStaffNotes(answer) ?? const StaffNotes();
  }

  @override
  Future<StaffNotes?> submitStaffNotes({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int periodId,
    required String text,
    bool wholeBlock = false,
  }) async {
    final answer = await _patchCalendarEntry(
      host,
      school,
      auth,
      periodId,
      staffNotesPayload(text),
      wholeBlock: wholeBlock,
    );
    return parseStaffNotes(answer);
  }

  /// Bearer REST request to `api/rest/[path]` returning decoded JSON;
  /// non-2xx answers map to [restError] (with the server's message).
  Future<Object?> _restSend(
    String host,
    String school,
    UntisCredentials auth,
    String method,
    String path,
    String label, {
    Object? body,
    FormData Function()? form,
  }) async {
    final resp = await _bearerRequest(
      host,
      school,
      auth,
      method,
      'https://$host/WebUntis/api/rest/$path',
      label,
      body: body,
      form: form,
    );
    final status = resp.statusCode ?? 0;
    final text = resp.data ?? '';
    Object? decoded;
    try {
      decoded = text.trim().isEmpty ? null : jsonDecode(text);
    } on FormatException {
      if (status >= 200 && status < 300) {
        throw const UntisException(-1, 'Invalid JSON response');
      }
    }
    if (status < 200 || status >= 300) {
      final e = restError(status, decoded);
      // The REST calendar API answers `{errors: [{code, title}]}`.
      final errors = decoded is Map
          ? parseTeacherToolErrors(decoded['errors'])
          : const <TeacherToolError>[];
      if (parseRestErrorMessage(decoded) != null || errors.isEmpty) throw e;
      throw UntisException(e.code, errors.map((x) => x.message).join('; '));
    }
    return decoded;
  }

  /// Books a room without a lesson: the WebUntis website's
  /// `POST view/v1/calendar-entry/additional-period/` (read from its code,
  /// not yet confirmed with a real teacher account). HTTP 403: the school
  /// only lets planners do this; `ERR_ROOM_NOT_AVAILABLE`: the room isn't
  /// free; HTTP 400 VALIDATION_ERROR: the validation messages.
  @override
  Future<RoomBookingResult> createRoomBooking({
    required String host,
    required String school,
    required UntisCredentials auth,
    required RoomBookingRequest booking,
  }) async {
    if (!booking.end.isAfter(booking.start)) {
      throw const UntisException(-1, 'The end must be after the start.');
    }
    if (booking.start.year != booking.end.year ||
        booking.start.month != booking.end.month ||
        booking.start.day != booking.end.day) {
      throw const UntisException(-1, 'A booking must be on a single day.');
    }
    const path = 'view/v1/calendar-entry/additional-period/';
    final body = roomBookingCalendarPayload(booking);
    _rpc.record('REST POST $path request body', jsonEncode(body));
    final Object? answer;
    try {
      answer = await _examRest(
        host,
        school,
        auth,
        'POST',
        path,
        'REST POST $path',
        body: body,
        noRightText:
            'Your school only lets planners book rooms without a lesson '
            'from the app. Please book on the WebUntis website',
      );
    } on UntisException catch (e) {
      final friendly = roomBookingErrorText(e.message);
      if (friendly != null) throw UntisException(e.code, friendly);
      rethrow;
    }
    return parseRoomBookingResult(answer);
  }

  /// The website's room list for the time range
  /// (`GET view/v1/calendar-entry/rooms/form`): BOOKABLE and RESERVABLE
  /// rooms. Null (use getAvailableRooms2017) when the call fails or every
  /// room says NONE.
  @override
  Future<FreeRooms?> bookableRooms({
    required String host,
    required String school,
    required UntisCredentials auth,
    required DateTime start,
    required DateTime end,
  }) async {
    final path =
        'view/v1/calendar-entry/rooms/form'
        '?startDateTime=${formatRestDateTime(start)}'
        '&endDateTime=${formatRestDateTime(end)}';
    try {
      final answer = await _examRest(
        host,
        school,
        auth,
        'GET',
        path,
        'REST GET $path',
        noRightText: "Your school doesn't list rooms for this account",
      );
      return parseRoomsForm(answer);
    } on UntisException {
      return null;
    }
  }

  // Exams: the WebUntis website's REST calls (read from its code, not yet
  // confirmed with a real teacher account; docs/API.md "Exams (teachers)").
  // Bearer token like the other REST calls. The website also sends a
  // `Tenant-Id` header (the numeric tenant of its app data); this client has
  // no tenant id, so it leaves the header out.

  /// Bearer REST call of the exam API: decoded JSON of a 2xx answer; a
  /// refused call throws with the server's messages (HTTP 400
  /// VALIDATION_ERROR: the validation messages; 403: [UntisException.noRight]).
  /// The signed-in user for the exam bodies: `user_id` and `username` from
  /// the bearer token's claims (what the website's `configStore.user` holds),
  /// else id -1 and the login name, like the website without a user.
  Future<Map<String, Object?>> _examUser(
    String host,
    String school,
    UntisCredentials auth,
  ) async {
    final claims = jwtClaims(await _token(host, school, auth));
    final id = switch (claims['user_id'] ?? claims['userId']) {
      final int i => i,
      final String s => int.tryParse(s),
      _ => null,
    };
    final name = switch (claims['username']) {
      final String s when s.isNotEmpty => s,
      _ => auth.username,
    };
    return examUser(id, name);
  }

  /// The payload of a JWT, or an empty map when it can't be read. Only used
  /// for the user's own id and name; nothing is verified.
  static Map<String, Object?> jwtClaims(String token) {
    final parts = token.split('.');
    if (parts.length < 2) return const {};
    try {
      final json = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );
      return json is Map ? json.cast<String, Object?>() : const {};
    } on FormatException {
      return const {};
    }
  }

  Future<Object?> _examRest(
    String host,
    String school,
    UntisCredentials auth,
    String method,
    String path,
    String label, {
    Object? body,
    required String noRightText,
  }) async {
    final resp = await _bearerRequest(
      host,
      school,
      auth,
      method,
      'https://$host/WebUntis/api/rest/$path',
      label,
      body: body,
    );
    final status = resp.statusCode ?? 0;
    final text = resp.data ?? '';
    Object? decoded;
    try {
      decoded = text.trim().isEmpty ? null : jsonDecode(text);
    } on FormatException {
      if (status >= 200 && status < 300) return null;
    }
    if (status >= 200 && status < 300) return decoded;
    final message = examErrorMessage(decoded);
    if (status == 403) {
      throw UntisException(
        UntisException.noRight,
        message == null ? noRightText : '$noRightText ($message)',
      );
    }
    throw UntisException(status == 401 ? -8520 : -1, message ?? 'HTTP $status');
  }

  @override
  Future<ExamWizard> examWizard({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int periodId,
    required DateTime start,
    required DateTime end,
  }) async {
    final path =
        'view/v1/exams/wizard-for-period?period=$periodId'
        '&start=${formatRestDateTime(start)}&end=${formatRestDateTime(end)}';
    final answer = await _examRest(
      host,
      school,
      auth,
      'GET',
      path,
      'REST exams wizard',
      noRightText: "Your school doesn't allow creating exams for this lesson",
    );
    return parseExamWizard(answer);
  }

  @override
  Future<void> createExam({
    required String host,
    required String school,
    required UntisCredentials auth,
    required ExamWizard wizard,
    required NewExam exam,
  }) async {
    if (!exam.end.isAfter(exam.start)) {
      throw const UntisException(-1, 'The end must be after the start.');
    }
    final body = examCreateBody(
      wizard,
      exam,
      user: await _examUser(host, school, auth),
    );
    _rpc.record('REST exams request body', jsonEncode(examBodyForLog(body)));
    await _examRest(
      host,
      school,
      auth,
      'POST',
      'view/v1/exams',
      'REST exams create',
      body: body,
      noRightText: "Your school doesn't allow creating exams for this account",
    );
  }

  @override
  Future<List<TeacherExam>> teacherExams({
    required String host,
    required String school,
    required UntisCredentials auth,
    required DateTime start,
    required DateTime end,
    int? teacherId,
  }) async {
    final answer = await _examRest(
      host,
      school,
      auth,
      'GET',
      'view/v1/exams?start=${formatDate(start)}&end=${formatDate(end)}'
          '${teacherId == null ? '' : '&teacher=$teacherId'}',
      'REST exams list',
      noRightText: "Your school doesn't show exams to this account",
    );
    return parseTeacherExams(answer);
  }

  @override
  Future<void> deleteExam({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int examId,
  }) async {
    await _examRest(
      host,
      school,
      auth,
      'DELETE',
      'view/v1/exams/$examId',
      'REST exams delete',
      noRightText: "Your school doesn't allow deleting this exam",
    );
  }

  @override
  Future<ExamEditForm> examForm({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int examId,
  }) async => parseExamEditForm(
    await _examRest(
      host,
      school,
      auth,
      'GET',
      'view/v1/exams/$examId/form',
      'REST exams form',
      noRightText: "Your school doesn't allow editing this exam",
    ),
  );

  @override
  Future<void> updateExam({
    required String host,
    required String school,
    required UntisCredentials auth,
    required ExamEditForm form,
    required ExamEdit edit,
  }) async {
    if (!edit.end.isAfter(edit.start)) {
      throw const UntisException(-1, 'The end must be after the start.');
    }
    final body = examUpdateBody(
      form,
      edit,
      user: await _examUser(host, school, auth),
    );
    _rpc.record(
      'REST exams update request body',
      jsonEncode(examBodyForLog(body)),
    );
    await _examRest(
      host,
      school,
      auth,
      'PUT',
      'view/v1/exams',
      'REST exams update',
      body: body,
      noRightText: "Your school doesn't allow editing this exam",
    );
  }

  @override
  Future<ExamGrades> examGrades({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int examId,
  }) async {
    final answer = await _examRest(
      host,
      school,
      auth,
      'GET',
      'view/v1/exam-grades?exam=$examId',
      'REST exam grades',
      noRightText: "Your school doesn't show the grades of this exam",
    );
    // The pupils' names come with the exam when the grades lack them.
    Object? students;
    try {
      students = switch (await _examRest(
        host,
        school,
        auth,
        'GET',
        'view/v1/exams/$examId',
        'REST exam grades students',
        noRightText: "Your school doesn't show this exam",
      )) {
        Map<Object?, Object?> m => m['students'],
        _ => null,
      };
    } on UntisException {
      students = null;
    }
    return parseExamGrades(answer, examStudents: students);
  }

  @override
  Future<void> saveExamGrades({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int examId,
    required ExamGrades grades,
    required List<ExamGradeEntry> entries,
  }) async {
    final body = examGradesBody(grades, entries);
    _rpc.record('REST exam grades save request body', jsonEncode(body));
    await _examRest(
      host,
      school,
      auth,
      'PATCH',
      'view/v1/exam-grades?exam=$examId',
      'REST exam grades save',
      body: body,
      noRightText: "Your school doesn't allow entering grades for this exam",
    );
  }

  // ---- Grades (teachers) -------------------------------------------------
  // The WebUntis website's legacy grade calls (session cookie, CSRF header on
  // writes), from its code, not yet seen with a real teacher account
  // (docs/API.md "Grades (teachers; ...)"). Request bodies carry no
  // credentials and are logged.

  static const _gradesUnavailable = "Grades aren't available for this lesson.";
  static const _gradesSession =
      "The school's server didn't accept the app's sign-in for the grades "
      '(it asked for a browser login). Please use the WebUntis website for '
      'now, and send the Debug log so this can be fixed.';

  static String _gradeUrl(String host, String path) =>
      classregUrl(host, 'grade/$path');

  @override
  Future<GradesMeta> gradesMeta({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int lessonId,
  }) async => parseGradesMeta(
    gradeReadData(
      await _classic(
        host,
        school,
        auth,
        'GET',
        classregUrl(host, 'gradesmatrix/meta?lessonId=$lessonId'),
        'REST grades meta lessonId=$lessonId',
        sessionText: _gradesSession,
        unavailableText: _gradesUnavailable,
      ),
    ),
    lessonId: lessonId,
  );

  @override
  Future<GradeBook> gradesData({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int lessonId,
    required int termId,
  }) async => parseGradeBook(
    gradeReadData(
      await _classic(
        host,
        school,
        auth,
        'GET',
        classregUrl(
          host,
          'gradesmatrix/data?lsId=$lessonId&schoolyearOrSemesterId=$termId',
        ),
        'REST grades data lessonId=$lessonId term=$termId',
        sessionText: _gradesSession,
        unavailableText: _gradesUnavailable,
      ),
    ),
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
  }) async {
    final query = gradeEditorQuery(
      lessonId: lessonId,
      studentId: studentId,
      examId: examId,
      examTypeId: examTypeId,
      gradeId: gradeId,
      periodId: periodId,
    );
    return parseGradeEditorMeta(
      gradeReadData(
        await _classic(
          host,
          school,
          auth,
          'GET',
          _gradeUrl(host, 'gradeEditor/meta?$query'),
          'REST grades editor lessonId=$lessonId gradeId=$gradeId',
          sessionText: _gradesSession,
          unavailableText: _gradesUnavailable,
        ),
      ),
    );
  }

  @override
  Future<void> saveGrade({
    required String host,
    required String school,
    required UntisCredentials auth,
    required GradeDraft draft,
  }) async {
    final body = gradeSavePayload(draft);
    _rpc.record('REST grades save request body', jsonEncode(body));
    checkGradeWriteResult(
      await _classic(
        host,
        school,
        auth,
        'POST',
        _gradeUrl(host, 'grade'),
        'REST grades save gradeId=${draft.gradeId}',
        body: body,
        sessionText: _gradesSession,
      ),
      'The server did not save the grade.',
    );
  }

  @override
  Future<void> deleteGrade({
    required String host,
    required String school,
    required UntisCredentials auth,
    required int gradeId,
  }) async {
    final body = gradeDeletePayload(gradeId);
    _rpc.record('REST grades delete request body', jsonEncode(body));
    checkGradeWriteResult(
      await _classic(
        host,
        school,
        auth,
        'DELETE',
        _gradeUrl(host, 'grade'),
        'REST grades delete gradeId=$gradeId',
        body: body,
        sessionText: _gradesSession,
      ),
      'The server did not delete the grade.',
    );
  }

  /// Client-side checks before anything is sent.
  static void checkAbsenceReport(AbsenceReport r) {
    if (r.studentId <= 0) {
      throw const UntisException(-1, 'No pupil selected.');
    }
    if (!r.end.isAfter(r.start)) {
      throw const UntisException(-1, 'The end must be after the start.');
    }
  }

  /// Web session request headers per `host|school|user`, with when the
  /// session was opened.
  final _webSessions = <String, ({Map<String, String> headers, DateTime at})>{};

  /// Opens (or reuses, for 10 minutes) a WebUntis browser session for the
  /// classic `/WebUntis/api/...` endpoints and returns the headers to send:
  /// `Cookie`, plus `X-CSRF-TOKEN` / `Tenant-Id` when `api/app/config` has
  /// them (the browser sends both). Null when the server sent no JSESSIONID;
  /// the caller then falls back to the bearer token alone. Only names are
  /// logged, never values.
  Future<Map<String, String>?> _webSession(
    String host,
    String school,
    UntisCredentials auth, {
    bool refresh = false,
  }) async {
    final key = '$host|$school|${auth.username}';
    final cached = _webSessions[key];
    if (!refresh &&
        cached != null &&
        _now().difference(cached.at) < const Duration(minutes: 10)) {
      return cached.headers;
    }
    // Callers at the same time (e.g. several pupil photos) share one login.
    // A refresh starts its own (it may come from within a login).
    final running = _webSessionsLoading[key];
    if (running != null && !refresh) return running;
    final login = _newWebSession(host, school, auth, key);
    _webSessionsLoading[key] = login;
    return login.whenComplete(() {
      if (identical(_webSessionsLoading[key], login)) {
        _webSessionsLoading.remove(key);
      }
    });
  }

  /// Web session logins still running per account.
  final _webSessionsLoading = <String, Future<Map<String, String>?>>{};

  Future<Map<String, String>?> _newWebSession(
    String host,
    String school,
    UntisCredentials auth,
    String key,
  ) async {
    _webSessions.remove(key);
    Headers? loginHeaders;
    try {
      await _rpc.call(
        '${rpcUrl(host, school)}&m=getUserData2017&v=i2.2',
        'getUserData2017',
        {'auth': _rpc.auth(auth)},
        onHeaders: (h) => loginHeaders = h,
      );
    } on UntisException catch (e) {
      _rpc.record(
        'web session: login failed',
        jsonEncode({'code': e.code, 'message': e.message}),
      );
      return null;
    }
    final cookies = parseSetCookies(loginHeaders?['set-cookie'] ?? const []);
    _rpc.record(
      'web session: cookies received',
      jsonEncode({'names': cookies.keys.toList()}),
    );
    if (!cookies.containsKey('JSESSIONID')) return null;
    // What the browser sends (seen 2026-11-12): cookies, X-CSRF-TOKEN,
    // Tenant-Id, Origin and Referer, and no Authorization header.
    final headers = <String, String>{
      'Cookie': sessionCookieHeader(cookies, school),
      'Origin': 'https://$host',
      'Referer': 'https://$host/WebUntis/embedded.do?showSidebar=false',
      'X-XSRF-TOKEN': ?cookies['XSRF-TOKEN'],
      'Tenant-Id': ?cookies['Tenant-Id'],
    };
    // The web client's own config; best effort, the session works without.
    try {
      final resp = await _bearerRequest(
        host,
        school,
        auth,
        'GET',
        'https://$host/WebUntis/api/app/config',
        'web session: api/app/config',
        followRedirects: false,
        headers: headers,
        logBody: false,
        sendToken: false,
      );
      Object? config;
      try {
        config = jsonDecode(resp.data ?? '');
      } on FormatException {
        config = null;
      }
      final found = findSessionValues(config);
      _rpc.record(
        'web session: api/app/config [HTTP ${resp.statusCode}] values found',
        jsonEncode({
          'topLevelKeys': config is Map
              ? [
                  ...config.keys.map((k) => '$k'),
                  if (config['data'] case final Map d)
                    ...d.keys.map((k) => 'data.$k'),
                ]
              : null,
          'csrfAt': found.csrfPath,
          'csrfHeader': found.csrfHeader,
          'tenantIdAt': found.tenantPath,
        }),
      );
      if (found.csrf case final csrf?) {
        headers[found.csrfHeader ?? 'X-CSRF-TOKEN'] = csrf;
      }
      if (found.tenantId case final t?) headers['Tenant-Id'] = t;
    } on UntisException {
      // Logged by _bearerRequest.
    }
    _webSessions[key] = (headers: headers, at: _now());
    return headers;
  }

  /// CSRF token, the header name to send it in, and the tenant id, found
  /// anywhere in [json] (WebUntis `api/app/config` has `data.csrfToken`,
  /// `data.csrfHeader` and `data.tenantId`), with the token's and tenant's
  /// key paths.
  static ({
    String? csrf,
    String? csrfPath,
    String? csrfHeader,
    String? tenantId,
    String? tenantPath,
  })
  findSessionValues(Object? json) {
    String? csrf, csrfPath, header, tenant, tenantPath;
    final tokenKey = RegExp(r'^_?csrf(_?token)?$', caseSensitive: false);
    final headerKey = RegExp(r'^csrf_?header(_?name)?$', caseSensitive: false);
    final headerName = RegExp(r'^[A-Za-z][A-Za-z0-9-]*$');
    final tenantKey = RegExp(r'^tenant_?id$', caseSensitive: false);
    void walk(Object? v, String path) {
      if (v is Map) {
        for (final e in v.entries) {
          final k = '${e.key}';
          final p = path.isEmpty ? k : '$path.$k';
          final val = e.value;
          final scalar = val is String || val is num;
          if (csrf == null && scalar && tokenKey.hasMatch(k)) {
            csrf = '$val';
            csrfPath = p;
          } else if (header == null &&
              val is String &&
              headerKey.hasMatch(k) &&
              headerName.hasMatch(val)) {
            header = val;
          } else if (tenant == null && scalar && tenantKey.hasMatch(k)) {
            tenant = '$val';
            tenantPath = p;
          } else if (tenant == null &&
              scalar &&
              k == 'id' &&
              path.toLowerCase().endsWith('tenant')) {
            tenant = '$val';
            tenantPath = p;
          }
          walk(val, p);
        }
      } else if (v is List) {
        for (var i = 0; i < v.length && i < 50; i++) {
          walk(v[i], '$path[$i]');
        }
      }
    }

    walk(json, '');
    return (
      csrf: csrf,
      csrfPath: csrfPath,
      csrfHeader: header,
      tenantId: tenant,
      tenantPath: tenantPath,
    );
  }

  /// `name=value` pairs of `Set-Cookie` headers (attributes dropped).
  static Map<String, String> parseSetCookies(List<String> setCookies) => {
    for (final line in setCookies)
      if (line.split(';').first case final pair when pair.contains('='))
        pair.substring(0, pair.indexOf('=')).trim(): pair
            .substring(pair.indexOf('=') + 1)
            .trim(),
  };

  /// `Cookie` header for a web session: its cookies plus the
  /// `schoolname="_<base64>"` cookie the web client sets.
  static String sessionCookieHeader(
    Map<String, String> cookies,
    String school,
  ) {
    final all = {
      'schoolname': '"_${base64.encode(utf8.encode(school))}"',
      ...cookies,
    };
    return all.entries.map((e) => '${e.key}=${e.value}').join('; ');
  }

  /// Request to a classic `/WebUntis/api/...` endpoint with the web session
  /// headers like the browser (no bearer token), or with only the bearer
  /// token when no session could be opened. Redirects are
  /// not followed: a 3xx (or an HTML page) means the server wants a browser
  /// login. A cached session that gets one is reopened once.
  Future<Object?> _classic(
    String host,
    String school,
    UntisCredentials auth,
    String method,
    String url,
    String label, {
    Object? body,
    String? sessionMessage,
    String? deniedMessage,
    String? sessionText,
    String? unavailableText,
  }) async {
    final key = '$host|$school|${auth.username}';
    final wasCached = _webSessions.containsKey(key);
    var session = await _webSession(host, school, auth);
    late Response<String> resp;
    for (var attempt = 0; attempt < 2; attempt++) {
      resp = await _bearerRequest(
        host,
        school,
        auth,
        method,
        url,
        session == null ? label : '$label (web session)',
        body: body,
        followRedirects: false,
        headers: session ?? const {},
        sendToken: session == null,
      );
      final s = resp.statusCode ?? 0;
      final rejected = (s >= 300 && s < 400) || s == 403;
      if (!rejected || session == null || !wasCached || attempt > 0) break;
      session = await _webSession(host, school, auth, refresh: true);
      if (session == null) break;
    }
    final status = resp.statusCode ?? 0;
    final text = resp.data ?? '';
    final looksHtml = text.trimLeft().startsWith('<');
    if ((status >= 300 && status < 400) || (looksHtml && status < 400)) {
      throw UntisException(
        sessionRequired,
        sessionMessage ??
            sessionText ??
            "The school's server didn't accept the app's sign-in for this "
                'function (it asked for a browser login). Please use the '
                'WebUntis website for this for now, and send the Debug log so '
                'this can be fixed.',
      );
    }
    Object? decoded;
    try {
      decoded = text.trim().isEmpty ? null : jsonDecode(text);
    } on FormatException {
      if (status >= 200 && status < 300) {
        throw const UntisException(-1, 'Invalid JSON response');
      }
    }
    if (unavailableText != null &&
        (status == 403 || status == 404 || status == 405)) {
      throw UntisException(UntisException.noRight, unavailableText);
    }
    if (status == 403) {
      throw UntisException(
        UntisException.noRight,
        parseRestErrorMessage(decoded) ??
            deniedMessage ??
            "Your school doesn't allow this for your account (HTTP 403).",
      );
    }
    if (status == 404 || status == 405) {
      throw UntisException(
        -1,
        "This school's WebUntis doesn't offer this function (HTTP $status).",
      );
    }
    if (status < 200 || status >= 300) {
      final e = restError(status, decoded);
      // Legacy answers say it as `{errors:[{title}]}`.
      final legacy = parseRestErrorMessage(decoded) == null
          ? classicErrorMessage(decoded)
          : null;
      throw legacy == null ? e : UntisException(e.code, legacy);
    }
    return decoded;
  }

  /// [UntisException.code] of [_classic] when the server answered with a
  /// login redirect / page instead of JSON.
  static const sessionRequired = -8530;

  /// Sends one bearer-authenticated request; every answer is recorded in the
  /// debug log (the token never is). A 401 drops the cached token and retries
  /// once.
  Future<Response<String>> _bearerRequest(
    String host,
    String school,
    UntisCredentials auth,
    String method,
    String url,
    String label, {
    Object? body,
    FormData Function()? form,
    bool followRedirects = true,
    Map<String, String> headers = const {},
    bool logBody = true,
    bool sendToken = true,
  }) async {
    final tokenKey = '$host|$school|${auth.username}';
    late Response<String> resp;
    for (var attempt = 0; attempt < 2; attempt++) {
      final token = sendToken ? await _token(host, school, auth) : null;
      try {
        resp = await _dio.request<String>(
          url,
          // A FormData can be sent only once: built anew for the retry.
          data: form != null
              ? form()
              : (body == null ? null : jsonEncode(body)),
          options: Options(
            method: method,
            responseType: ResponseType.plain,
            validateStatus: (_) => true,
            followRedirects: followRedirects,
            maxRedirects: followRedirects ? 5 : 0,
            contentType: form == null && body != null
                ? 'application/json'
                : null,
            headers: {
              'Accept': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
              ...headers,
            },
          ),
        );
      } on DioException catch (e) {
        final timedOut = switch (e.type) {
          DioExceptionType.connectionTimeout ||
          DioExceptionType.sendTimeout ||
          DioExceptionType.receiveTimeout => true,
          _ => false,
        };
        final msg = timedOut
            ? 'Timeout (${e.type.name})'
            : 'Network error: ${e.message ?? e.type.name}';
        _rpc.record(
          '$label [no response]',
          jsonEncode({'_requestFailed': msg}),
        );
        throw UntisException(timedOut ? UntisException.timeout : 0, msg);
      }
      final location = resp.headers.value('location');
      final raw = resp.data ?? '';
      // logBody false: the body may hold session values (a CSRF token).
      final data = logBody ? raw : '<not logged, ${raw.length} chars>';
      _rpc.record(
        '$label [HTTP ${resp.statusCode}]',
        location == null
            ? data
            : jsonEncode({'_redirectTo': _stripQuery(location), '_body': data}),
      );
      if (!sendToken || resp.statusCode != 401) break;
      _tokens.remove(tokenKey);
    }
    return resp;
  }

  /// [url] without its query (a login redirect may carry session ids).
  static String _stripQuery(String url) {
    final i = url.indexOf(RegExp('[?;]'));
    return i < 0 ? url : url.substring(0, i);
  }

  /// Authenticated REST GET returning decoded JSON. Every response is recorded
  /// in the debug log. A 401 drops the cached token and retries once; other
  /// non-2xx answers map to [restError].
  Future<Object?> _restGet(
    String host,
    String school,
    UntisCredentials auth,
    String path,
    String label,
  ) async {
    final url = 'https://$host/WebUntis/api/rest/$path';
    final tokenKey = '$host|$school|${auth.username}';
    Response<String>? resp;
    for (var attempt = 0; attempt < 2; attempt++) {
      final token = await _token(host, school, auth);
      try {
        resp = await _dio.get<String>(
          url,
          options: Options(
            responseType: ResponseType.plain,
            validateStatus: (_) => true,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          ),
        );
      } on DioException catch (e) {
        final timedOut = switch (e.type) {
          DioExceptionType.connectionTimeout ||
          DioExceptionType.sendTimeout ||
          DioExceptionType.receiveTimeout => true,
          _ => false,
        };
        final msg = timedOut
            ? 'Timeout (${e.type.name})'
            : 'Network error: ${e.message ?? e.type.name}';
        _rpc.record(
          '$label [no response]',
          jsonEncode({'_requestFailed': msg}),
        );
        throw UntisException(timedOut ? UntisException.timeout : 0, msg);
      }
      _rpc.record('$label [HTTP ${resp.statusCode}]', resp.data ?? '');
      if (resp.statusCode != 401) break;
      _tokens.remove(tokenKey);
    }
    final status = resp!.statusCode ?? 0;
    final body = resp.data ?? '';
    Object? decoded;
    try {
      decoded = body.trim().isEmpty ? null : jsonDecode(body);
    } on FormatException {
      if (status >= 200 && status < 300) {
        throw const UntisException(-1, 'Invalid JSON response');
      }
    }
    if (status < 200 || status >= 300) throw restError(status, decoded);
    return decoded;
  }

  /// Maps a non-2xx REST answer: 403 -> [UntisException.noRight], 401 -> -8520
  /// (authentication), anything else -> -1 (not "no connection").
  static UntisException restError(int status, Object? body) {
    final msg = parseRestErrorMessage(body) ?? 'HTTP $status';
    final code = switch (status) {
      403 => UntisException.noRight,
      401 => -8520,
      _ => -1,
    };
    return UntisException(code, msg);
  }
}
