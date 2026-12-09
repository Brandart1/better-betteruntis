/// Parsers and payloads for room changes and exam creation (teachers).
///
/// The room calls come from the official Untis Mobile app's API classes
/// (GetRoomChangeDataResponse `{availableRoomIds, errors}`,
/// GetAvailableRoomsResponse `{roomIds}`, SubmitRoomChangeResponse
/// `{errors, periods}`, UMError `{code, title, details}`); no real answer
/// has been seen yet, so everything is parsed tolerantly. The exam calls are in
/// exam_rest_parsers.dart.
library;

import '../core/teacher_tools.dart';
import 'parsers.dart';

Map<String, Object?> _map(Object? v) =>
    v is Map ? v.map((k, val) => MapEntry('$k', val)) : const {};

int? _int(Object? v) => switch (v) {
  int i => i,
  num n => n.toInt(),
  String s => int.tryParse(s.trim()),
  _ => null,
};

String _str(Object? v) => switch (v) {
  String s => s,
  num n => n.toString(),
  _ => '',
};

String _firstStr(Map<String, Object?> j, List<String> keys) {
  for (final k in keys) {
    final s = _str(j[k]).trim();
    if (s.isNotEmpty) return s;
  }
  return '';
}

/// Ids from a list of ids or of `{id}` objects; positive, unique, in order.
List<int> _ids(Object? v) {
  final out = <int>[];
  for (final e in v is List ? v : const []) {
    final id = e is Map ? _int(_map(e)['id'] ?? _map(e)['roomId']) : _int(e);
    if (id != null && id > 0 && !out.contains(id)) out.add(id);
  }
  return out;
}

/// `errors` list (UMError items, plain strings or `{message}`).
List<TeacherToolError> parseTeacherToolErrors(Object? v) {
  final out = <TeacherToolError>[];
  for (final e in v is List ? v : const []) {
    if (e is String && e.trim().isNotEmpty) {
      out.add(TeacherToolError(title: e.trim()));
    } else if (e is Map) {
      final j = _map(e);
      final err = TeacherToolError(
        code: _firstStr(j, ['code', 'errorCode', 'category']),
        title: _firstStr(j, ['title', 'message', 'msg']),
        details: _firstStr(j, ['details', 'detail', 'description']),
      );
      if (err.code.isNotEmpty ||
          err.title.isNotEmpty ||
          err.details.isNotEmpty) {
        out.add(err);
      }
    }
  }
  return out;
}

/// getRoomChangeData2017 / getAvailableRooms2017 answer. Accepts
/// `availableRoomIds`, `roomIds`, `rooms`, `availableRooms` or a bare list.
FreeRooms parseFreeRooms(Object? raw) {
  if (raw is List) return FreeRooms(roomIds: _ids(raw));
  final j = _map(raw);
  final nested = _map(j['roomChangeData']);
  final src = nested.isNotEmpty ? nested : j;
  for (final k in ['availableRoomIds', 'roomIds', 'availableRooms', 'rooms']) {
    if (src[k] is List) {
      return FreeRooms(
        roomIds: _ids(src[k]),
        errors: parseTeacherToolErrors(src['errors'] ?? j['errors']),
      );
    }
  }
  return FreeRooms(
    errors: parseTeacherToolErrors(src['errors'] ?? j['errors']),
  );
}

/// submitRoomChange2017 answer `{errors, periods}`.
RoomChangeResult parseRoomChangeResult(Object? raw) {
  final j = _map(raw);
  final periods = j['periods'];
  return RoomChangeResult(
    errors: parseTeacherToolErrors(j['errors']),
    periodCount: periods is List ? periods.length : 0,
  );
}

/// Body of the REST room change (the official app's calendar-entry PATCH):
/// always the **complete** list of desired room ids.
Map<String, Object?> roomsPayload(List<int> roomIds) => {
  'rooms': {'value': roomIds},
};

/// The rooms of a calendar entry (the PATCH answer, same shape as
/// `view/v2/calendar-entry/{id}/detail`, also inside `{calendarEntries}` or
/// `{data}`): `rooms` as ids or `{id | roomId, status}` objects; rooms with
/// status REMOVED are left out. Null when the answer has no `rooms`.
List<int>? parseCalendarRooms(Object? raw) {
  var j = _map(raw);
  if (j['rooms'] == null) {
    final data = _map(j['data']);
    final entries = j['calendarEntries'] ?? data['calendarEntries'];
    if (data['rooms'] != null) {
      j = data;
    } else if (entries is List && entries.isNotEmpty) {
      j = _map(entries.first);
    }
  }
  var rooms = j['rooms'];
  if (rooms is Map) rooms = rooms['value'] ?? rooms['values'];
  if (rooms is! List) return null;
  final out = <int>[];
  for (final e in rooms) {
    if (e is Map && _str(_map(e)['status']).toUpperCase() == 'REMOVED') {
      continue;
    }
    for (final id in _ids([e])) {
      if (!out.contains(id)) out.add(id);
    }
  }
  return out;
}

/// Local date-time as the 2017 methods use it: `2026-11-16T08:00`.
String formatUntisDateTime(DateTime d) =>
    '${formatDate(d)}T${d.hour.toString().padLeft(2, '0')}:'
    '${d.minute.toString().padLeft(2, '0')}';

/// getAvailableRooms2017's date-time, as the official app formats it
/// (`yyyy-MM-dd'T'HH:mm'Z'`: local time with a literal `Z`):
/// `2026-11-16T08:00Z`.
String formatAvailableRoomsDateTime(DateTime d) => '${formatUntisDateTime(d)}Z';

/// Local date-time with seconds, as the REST calendar API takes it:
/// `2026-11-16T08:00:00`.
String formatRestDateTime(DateTime d) => '${formatUntisDateTime(d)}:00';

/// Body of the room booking without a lesson, as the WebUntis website sends
/// it (`POST view/v1/calendar-entry/additional-period/`, read from its code):
/// plain id arrays, `subjectId` only when set. The call has no text field.
Map<String, Object?> roomBookingCalendarPayload(RoomBookingRequest b) => {
  'startDateTime': formatRestDateTime(b.start),
  'endDateTime': formatRestDateTime(b.end),
  'subjectId': ?b.subjectId,
  'klassen': <int>[],
  'teachers': [?b.teacherId],
  'rooms': [b.roomId],
};

/// What to show for a refused room booking, or null when the server's message
/// isn't a known code (callers then show the server's own text).
/// `ERR_ROOM_NOT_AVAILABLE` is the website's "Room not available".
String? roomBookingErrorText(String message) =>
    message.contains('ERR_ROOM_NOT_AVAILABLE')
    ? 'The room is not free at that time.'
    : null;

/// `GET view/v1/calendar-entry/rooms/form` → `{rooms: [{id, availability}]}`:
/// the BOOKABLE and RESERVABLE rooms (RESERVABLE ones in
/// [FreeRooms.reservable]). Null when the answer is unusable: no rooms list,
/// or every room is NONE (one client saw that for its account), so the
/// caller falls back to getAvailableRooms2017.
FreeRooms? parseRoomsForm(Object? raw) {
  final rooms = _map(raw)['rooms'];
  if (rooms is! List) return null;
  final ids = <int>[];
  final reservable = <int>{};
  for (final r in rooms) {
    final m = _map(r);
    final id = _int(m['id']);
    if (id == null || id <= 0 || ids.contains(id)) continue;
    switch (_str(m['availability']).toUpperCase()) {
      case 'BOOKABLE':
        ids.add(id);
      case 'RESERVABLE':
        ids.add(id);
        reservable.add(id);
    }
  }
  if (ids.isEmpty) return null;
  return FreeRooms(roomIds: ids, reservable: reservable);
}

/// Answer of a room booking: the id (`{id}`, `{data:{id}}`, `{booking:{id}}`)
/// and error lists / `success:false` like the exam answer.
RoomBookingResult parseRoomBookingResult(Object? raw) {
  final j = _map(raw);
  final id = parseCreatedExamId(raw) ?? _int(_map(j['booking'])['id']);
  return RoomBookingResult(
    errors: [
      ...parseExamErrors(raw),
      ...parseTeacherToolErrors(j['validationErrors']),
    ],
    id: id != null && id > 0 ? id : null,
  );
}

/// The new exam's id from the answer (`{data:{id}}`, `{id}`, `{exam:{id}}`,
/// `{data:{exam:{id}}}`), else null.
int? parseCreatedExamId(Object? raw) {
  final j = _map(raw);
  final data = _map(j['data']);
  for (final m in [data, j, _map(data['exam']), _map(j['exam'])]) {
    final id = _int(m['id'] ?? m['examId']);
    if (id != null && id > 0) return id;
  }
  return null;
}

/// Error messages a 2xx exam answer may still carry
/// (`{errors:[…]}`, `{data:{errors:[…]}}`, `{data:{success:false, message}}`).
List<TeacherToolError> parseExamErrors(Object? raw) {
  final j = _map(raw);
  final data = _map(j['data']);
  final errors = [
    ...parseTeacherToolErrors(j['errors']),
    ...parseTeacherToolErrors(data['errors']),
  ];
  if (errors.isEmpty && (data['success'] == false || j['success'] == false)) {
    errors.add(
      TeacherToolError(
        title: _firstStr(data.isNotEmpty ? data : j, ['message', 'error']),
        code: 'success:false',
      ),
    );
  }
  return errors;
}

/// Body of the REST write of a lesson's notes for teachers (one field, like
/// the official app's CalendarPeriod PATCH).
Map<String, Object?> staffNotesPayload(String text) => {
  'notesStaff': {'value': text},
};

/// The notes for teachers of a CalendarPeriod (`GET view/v2/calendar-entry/
/// {id}/detail`, or the PATCH answer): `notesStaff` as a string or
/// `{value}` / `{text}`, also inside `{calendarEntries:[…]}` or `{data}`.
/// `permissions` without WRITE_NOTES_STAFF make them read-only; no
/// `permissions` list (or an empty one) leaves them editable. Null when the answer has
/// neither `notesStaff` nor `permissions`.
StaffNotes? parseStaffNotes(Object? raw) {
  bool known(Map<String, Object?> m) =>
      m.containsKey('notesStaff') || m['permissions'] is List;
  var j = _map(raw);
  if (!known(j)) {
    final data = _map(j['data']);
    final entries = j['calendarEntries'] ?? data['calendarEntries'];
    if (known(data)) {
      j = data;
    } else if (entries is List && entries.isNotEmpty) {
      j = _map(entries.first);
    }
  }
  if (!known(j)) return null;
  final notes = j['notesStaff'];
  final perms = j['permissions'];
  final text = notes is Map
      ? _firstStr(_map(notes), ['value', 'text'])
      : _str(notes).trim();
  final permissions = _permissions(perms);
  final editable = permissions == null || permissions.writeNotesStaff;
  return StaffNotes(text: text, editable: editable, permissions: permissions);
}

LessonPermissions? _permissions(Object? perms) {
  if (perms is! List) return null;
  final values = {
    for (final p in perms)
      if ('$p'.trim().isNotEmpty) '$p'.trim().toUpperCase(),
  };
  return values.isEmpty ? null : LessonPermissions(values);
}
