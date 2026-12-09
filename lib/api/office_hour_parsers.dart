/// Parsers and payloads for booking office hours (official app 6.8.1:
/// GetOfficeHourRegistrationsResponse {teacherText, userText,
/// timeSlots:[{startTime, endTime, state FREE|OTHER|SELF}]},
/// SubmitOfficeHourRegistrationRequest {periodId, teacherId,
/// startDateTime, endDateTime, teacherText, userText}).
library;

import '../core/info.dart';
import '../core/interfaces.dart';
import '../core/office_hour_booking.dart';
import 'parsers.dart';
import 'teacher_tools_parsers.dart';

/// getOfficeHourRegistrations2017 / submitOfficeHourRegistration2017
/// answer. Slot times are "THH:mm" on [day] (a full date-time is taken as
/// it is); slots without times are skipped, an unknown state counts as
/// taken by someone else.
OfficeHourSlots parseOfficeHourSlots(Object? raw, DateTime day) {
  final j = raw is Map ? raw : const {};
  DateTime? at(Object? v) {
    if (v is String && RegExp(r'\d{4}-\d{2}-\d{2}T').hasMatch(v)) {
      return parseDateTime(v);
    }
    final m = parseTime(v);
    return m == null
        ? null
        : DateTime(day.year, day.month, day.day, m ~/ 60, m % 60);
  }

  final slots = <OfficeHourSlot>[];
  final list = j['timeSlots'];
  for (final s in list is List ? list : const []) {
    if (s is! Map) continue;
    final start = at(s['startTime']);
    final end = at(s['endTime']);
    if (start == null || end == null) continue;
    slots.add(
      OfficeHourSlot(
        start: start,
        end: end.isBefore(start) ? start : end,
        state: switch ('${s['state']}'.toUpperCase()) {
          'FREE' => OfficeHourSlotState.free,
          'SELF' => OfficeHourSlotState.self,
          _ => OfficeHourSlotState.other,
        },
      ),
    );
  }
  slots.sort((a, b) => a.start.compareTo(b.start));
  String text(Object? v) => v is String ? v.trim() : '';
  return OfficeHourSlots(
    slots: slots,
    teacherText: text(j['teacherText']),
    userText: text(j['userText']),
  );
}

/// The office hour's day (for slot times).
DateTime officeHourDay(OfficeHourItem o) =>
    DateTime(o.start.year, o.start.month, o.start.day);

/// getOfficeHourRegistrations2017 params.
Map<String, Object?> officeHourSlotsParams(OfficeHourItem o) => {
  'periodId': o.id,
  'teacherId': o.teacherId,
};

/// submitOfficeHourRegistration2017 params: the slot as local
/// `yyyy-MM-ddTHH:mmZ` (literal Z, like the official app).
Map<String, Object?> bookOfficeHourParams(
  OfficeHourItem o,
  OfficeHourSlot slot, {
  required String userText,
  String teacherText = '',
}) => {
  'periodId': o.id,
  'teacherId': o.teacherId,
  'startDateTime': '${formatUntisDateTime(slot.start)}Z',
  'endDateTime': '${formatUntisDateTime(slot.end)}Z',
  'teacherText': teacherText,
  'userText': userText.trim(),
};

/// deleteOfficeHourRegistration2017 params.
Map<String, Object?> cancelOfficeHourParams(
  OfficeHourItem o, {
  String userText = '',
}) => {'periodId': o.id, 'teacherId': o.teacherId, 'userText': userText.trim()};

// ---------------------------------------------------------------------------
// The WebUntis website's own office hour calls (/WebUntis/api/public/
// officehours/..., web session). Answers are `{data: ...}` or
// `{errors: [...]}`; dates are yyyymmdd ints, times hhmm ints. GETs confirmed
// with a pupil account 2026-12-09; booking and the teacher list are not.
// ---------------------------------------------------------------------------

/// Whether a failed JSON-RPC office hour call means "the mobile call is not
/// there / not allowed for this school" (so the website calls are tried),
/// and not a network error or a real refusal such as "slot taken".
bool officeHourNeedsWebFallback(UntisException e) {
  if (e.isNetwork || e.isTimeout) return false;
  if (e.code == -32601 || e.code == UntisException.noRight) return true;
  return RegExp(
    r'method not found|unknown method|no such method|not supported|'
    r'not allowed|nicht erlaubt|not available',
    caseSensitive: false,
  ).hasMatch(e.message);
}

/// The `data` of a website answer; throws the first error message of an
/// `{errors: [...]}` answer without data.
Object? officeHourWebData(Object? raw) {
  if (raw is! Map) return null;
  final data = raw['data'];
  final errors = raw['errors'];
  if (data == null && errors is List && errors.isNotEmpty) {
    String? msg;
    for (final e in errors) {
      final t = e is Map
          ? (e['message'] ?? e['text'] ?? e['errorMessage'] ?? e['code'])
          : e;
      if (t != null && '$t'.trim().isNotEmpty) {
        msg = '$t'.trim();
        break;
      }
    }
    throw UntisException(-1, msg ?? 'The school refused this.');
  }
  return data;
}

DateTime? _ymdDate(Object? v) {
  final n = v is int ? v : int.tryParse('$v');
  if (n == null || n < 10000101) return null;
  return DateTime(n ~/ 10000, n ~/ 100 % 100, n % 100);
}

/// `GET officehours/registrationdata` -> slots (hhmm int times on the
/// answer's `date`, else [day]). States FREE / OTHER / SELF as in the mobile
/// app (the site's SELECTED is a client-side state, never sent); an unknown
/// state counts as taken.
OfficeHourSlots parseOfficeHourWebSlots(Object? raw, DateTime day) {
  final j = officeHourWebData(raw);
  final m = j is Map ? j : const {};
  final d = _ymdDate(m['date']) ?? day;
  DateTime? at(Object? v) {
    final t = parseTime(v);
    return t == null ? null : DateTime(d.year, d.month, d.day, t ~/ 60, t % 60);
  }

  final slots = <OfficeHourSlot>[];
  final list = m['timeSlots'];
  for (final s in list is List ? list : const []) {
    if (s is! Map) continue;
    final start = at(s['startTime']);
    final end = at(s['endTime']);
    if (start == null || end == null) continue;
    slots.add(
      OfficeHourSlot(
        start: start,
        end: end.isBefore(start) ? start : end,
        state: switch ('${s['state']}'.toUpperCase()) {
          'FREE' => OfficeHourSlotState.free,
          'SELF' => OfficeHourSlotState.self,
          _ => OfficeHourSlotState.other,
        },
      ),
    );
  }
  slots.sort((a, b) => a.start.compareTo(b.start));
  String text(Object? v) => v is String ? v.trim() : '';
  return OfficeHourSlots(
    slots: slots,
    teacherText: text(m['teacherText']),
    userText: text(m['userText']),
  );
}

int _hhmm(DateTime t) => t.hour * 100 + t.minute;

/// `POST officehours/registrations` body: date and times of the chosen slot
/// (the slots come from registrationdata, so the date is theirs).
Map<String, Object?> bookOfficeHourWebBody(
  OfficeHourItem o,
  OfficeHourSlot slot, {
  required String userText,
  String teacherText = '',
}) => {
  'periodId': o.id,
  'teacherId': o.teacherId,
  'date': ymdNumber(slot.start),
  'startTime': _hhmm(slot.start),
  'endTime': _hhmm(slot.end),
  'userText': userText.trim(),
  'teacherText': teacherText,
};

/// Query of `officehours/registrationdata`.
String officeHourWebSlotsQuery(OfficeHourItem o) =>
    'periodId=${o.id}&teacherId=${o.teacherId}';

/// Query of `DELETE officehours/registrations`.
String cancelOfficeHourWebQuery(OfficeHourItem o, {String userText = ''}) =>
    'periodId=${o.id}&teacherId=${o.teacherId}'
    '&userText=${Uri.encodeQueryComponent(userText.trim())}';

/// `GET officehours/teacherRegistrations` -> registrations, by start time.
/// `data: null` (not a teacher) and junk give an empty list.
List<OfficeHourRegistration> parseOfficeHourRegistrations(Object? raw) {
  final data = officeHourWebData(raw);
  String text(Object? v) => v is String ? v.trim() : '';
  final out = <OfficeHourRegistration>[];
  for (final r in data is List ? data : const []) {
    if (r is! Map) continue;
    final d = _ymdDate(r['date']);
    if (d == null) continue;
    DateTime? at(Object? v) {
      final t = parseTime(v);
      return t == null
          ? null
          : DateTime(d.year, d.month, d.day, t ~/ 60, t % 60);
    }

    final start = at(r['startTime']) ?? d;
    final end = at(r['endTime']) ?? start;
    final students = <String>[];
    for (final s in r['students'] is List ? r['students'] as List : const []) {
      final n = text(s is Map ? s['displayName'] : s);
      if (n.isNotEmpty) students.add(n);
    }
    out.add(
      OfficeHourRegistration(
        start: start,
        end: end.isBefore(start) ? start : end,
        username: text(r['username']),
        students: students,
        text: text(r['userText']),
      ),
    );
  }
  out.sort((a, b) => a.start.compareTo(b.start));
  return out;
}
