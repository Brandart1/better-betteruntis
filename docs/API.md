# WebUntis internal API — working notes

This API isn't documented anywhere; these notes come from observing it. Treat everything here as best-effort and parse responses tolerantly.

## Hosts
- School search: `POST https://schoolsearch.webuntis.com/schoolquery2` (JSON-RPC).
- Server host:
  - Use the custom API URL if the user set one.
  - Otherwise use `mobileServiceUrl` when `useMobileServiceUrl{Android,Ios}` is true and the URL isn't blank.
  - Otherwise use `serverUrl`.
  - In every case keep only the host.
- JSON-RPC endpoint: `https://<host>/WebUntis/jsonrpc_intern.do?school=<loginName>`
- REST endpoint (needs a bearer token): `https://<host>/WebUntis/api/rest`
- Every request is a POST with JSON. Responses come back as `application/json` or `application/json-rpc`; accept both.

## JSON-RPC envelope
Request:

`{"id":"<client-id>","jsonrpc":"2.0","method":"<m>","params":[{...}]}`

The response contains either `result` or `error`. The error shape is `{code, message, data:{exceptionTypeName, message, serverTime}}`.

## Formats
| Kind | Example | Notes |
|---|---|---|
| Date | `2025-09-15` | |
| DateTime | `2025-09-15T08:00` | Optionally followed by `:ss` and/or `Z`. Local time, no zone. |
| Time | `T08:00` | Note the leading `T`. |
| Timestamp | `1731230000000` | Epoch milliseconds. |

## Auth
Every authenticated call puts this inside its params object:

`"auth":{"user":"<u>","otp":<int>,"clientTime":<ms>}`

- Anonymous login: `user:"#anonymous#"` and `otp:0`.
- `otp` is a TOTP (RFC 6238):
  - Key: Base32-decode the shared secret after uppercasing it, skipping any invalid characters.
  - Counter: `clientTime / 30000`, as 8 bytes big-endian.
  - HMAC-SHA1 over the counter, then dynamic truncation, `% 1e6`.
  - Send it as an integer, without zero-padding.
- `clientTime` must be the same timestamp used to compute the OTP. If the device clock is off, the server returns `-8524`.

## Login
1. `searchSchool`: send one of `{search}`, `{schoolid}` or `{schoolname}`. The result is `{schools:[{server, loginName, schoolId, displayName, address, serverUrl, mobileServiceUrl, useMobileServiceUrlAndroid, useMobileServiceUrlIos, tenantId}]}`. If several schools come back, pick the exact match on `schoolId` or `loginName`. `-6003` means too many results.
2. `getAppSharedSecret {userName, password, token?}` (no `auth`) returns the secret as a plain string.
   - On `-8519`, ask the user for a 2FA code and retry with `token`.
   - On any other error, treat the password as the secret. This is how QR codes with `key` work.
   - Store only the secret, never the password.
3. `getUserData2017 {elementId:0, deviceOs, deviceOsVersion, auth}` returns:
   - `masterData`: the full set.
   - `userData`: `elemId`, `elemType`, `displayName`, `schoolName`, `klassenIds`, `children`, `rights`. (`klassenIds` can be empty, also for students. `children`: see "Parent accounts".)
   - `settings`
   - `messengerSettings`

QR code format: `untis://setschool?school=&user=&key=`. Our extras are `anonymous`, `apiUrl` and `skipAppSecret`.

## Data methods
- `getTimetable2017 {id, type, startDate, endDate, masterDataTimestamp, timetableTimestamp:0, timetableTimestamps:[], auth}`
  - `type` is one of `CLASS`, `TEACHER`, `SUBJECT`, `ROOM`, `STUDENT`.
  - Returns `{timetable:{periods:[...]}, masterData:<delta since timestamp>}`.
  - Each period has:
    - `id`, `lessonId`, `startDateTime`, `endDateTime`
    - colors: `foreColor`, `backColor`, `innerForeColor`, `innerBackColor`
    - `text {lesson, substitution, info}`
    - `elements [{type, id, orgId}]`
    - `can []`, `is []` (REGULAR / IRREGULAR / CANCELLED / EXAM / …)
    - `homeWorks`, `exam`
    - `isOnlinePeriod`, `onlinePeriodLink`
    - `blockHash`
  - Elements:
    - `orgId` is the planned element. It defaults to `id` when missing.
    - `id != orgId` means a substitution.
    - `id == 0` means the element was removed.
- `getPeriodData2017 {ttIds, auth}` returns `{dataByTTId:{<id>:{topic, text, homeWorks, absences, …}}, referencedStudents}`.
- `getMessagesOfDay2017 {date, auth}` returns `{messages:[{id, subject, body(html), attachments}]}`.
- `getHomeWork2017` / `getExams2017 {id, type, startDate, endDate, auth}`
  - Homework returns `homeWorks` plus `lessonsById`.
  - Exams return `exams[{…subjectId, klasseIds, roomIds, teacherIds…}]`.
- `getStudentAbsences2017 {startDate, endDate, includeExcused, includeUnExcused, auth}`
  - Parent accounts additionally send `studentId: <child id>` (**assumed**, see below); if the server rejects that, the call is repeated once without it.
- `getOfficeHours2017 {klasseId, startDate, auth}` returns name strings directly (`displayNameTeacher`, `displayNameRooms`). See "Office hours" below for what is assumed.
- `getAuthToken {auth}` returns `{token}`, a JWT used as `Authorization: Bearer` for REST calls, e.g. `GET /view/v1/messages` (the inbox).
- Room finder: there is no dedicated method. Call `getTimetable2017` with `type:ROOM` for each saved room.
- Teachers' own timetable (client behaviour): always requested directly (`type:TEACHER`, own id), never rebuilt from class timetables, so supervisions (`is: BREAK_SUPERVISION`) and periods without a class come along. "Colleagues' lessons": after the own week is shown, one `getTimetable2017 type:CLASS` per class of the teacher's planned lessons in that week (cached like any week, refreshed after 5 min); periods of an assigned (class, subject) pair whose current teacher is someone else are shown faded. Failures there are ignored.

## Parent (legal guardian) accounts
Confirmed (user report): using a parent's own `userData.elemType`/`elemId` as a timetable makes `getTimetable2017` fail with "request.type is null", i.e. the parent element is not a timetable element. Our client never sends `getTimetable2017` (or homework/exams) with a type outside CLASS/TEACHER/SUBJECT/ROOM/STUDENT or with id ≤ 0; it fails early with a clear message.

Assumed (no real response seen yet):
- `userData.children` is a list like `[{id, displayName, klasseId?}]`. The parser also accepts `studentId`/`elemId`/`elementId`/`personId` for the id, `longName`/`name`/`firstName`+`lastName` for the name, `klasseId`/`klassenId`/`classId`/`klassenIds[0]`/`klasseIds[0]`/`klasse.id` for the class and an optional `type`.
- A child's timetable, homework and exams are requested with `type: STUDENT` and the child's id.
- `getStudentAbsences2017` takes `studentId` to pick the child. Unknown; if it is rejected we retry without it, which may return the parent's (empty) or all children's absences.
- `userData.elemType` for parents is something like `LEGAL_GUARDIAN` / `PARENT` (anything we don't know maps to `unknown`).

Client behaviour: "My timetable" is the own element when it is a timetable element (students, teachers — unchanged), else the selected child (first by default, switchable in the drawer, persisted per account), else a "no personal timetable" message pointing to Browse.

## Reporting absences (parents and pupils)
Parents report an absence for a child ("Abwesenheit melden") in the WebUntis web client; the school decides via rights whether that is allowed. No JSON-RPC method for this is known (`createImmediateAbsence2017` is the teacher's class-register call for one lesson, not this). We use the classic web endpoints instead.

Seen in public community notes on the WebUntis web client (not yet against a real response from our app):
- `GET /WebUntis/api/classreg/absences/meta` → `{data:{absenceReasons:[{id,name}], defaultAbsenceReason:{id}, defaultDate, defaultStartTime, defaultEndTime}}` (times as hhmm numbers, e.g. `750`).
- `GET /WebUntis/api/classreg/absences/students?startDate=yyyymmdd&endDate=yyyymmdd&studentId=<id>&excuseStatusId=-1` → `{data:{absences:[…], absenceReasons, excuseStatuses, showCreateAbsence, …}}`. `showCreateAbsence` is the school's "may report" flag for this user.
- `POST /WebUntis/api/classreg/absences/students/self` with JSON `{studentId, startDate, startTime, endDate, endTime, reasonId, text}`. Dates are yyyymmdd numbers, times hhmm numbers, `reasonId` -1 = none. Answer `{data:{result, conflicts:[…]}}`; saved only when `conflicts` is empty. Errors come as `{errors:[{code,title}]}`.
- The browser sends these with its session cookie plus `X-CSRF-TOKEN` and `Tenant-Id`.

Seen with real parent accounts (2026-11-12, two schools, password and QR login alike):
- The bearer token alone is **not** accepted: both GETs answer `302` to `/WebUntis/index.do` and the POST answers `403` with an HTML "WebUntis Access Denied" page.

Session (0.4.6+23, to be confirmed):
- We open a browser session the way the WebUntis JS library's secret login does: `POST jsonrpc_intern.do?school=<s>&m=getUserData2017&v=i2.2` with `{auth:{user, otp, clientTime}}`. Its `Set-Cookie` should carry `JSESSIONID`. All classic calls then send `Cookie: schoolname="_<base64 school>"; JSESSIONID=…` (plus any other cookies) and still the bearer token.
- Confirmed 2026-11-12: `getUserData2017` sets the cookies `JSESSIONID`, `schoolname` and `Tenant-Id`; with them `absences/meta` answers. `absences/students` and the POST still got the HTML "Access denied" while we also sent our bearer token and a wrong CSRF value.
- Then `GET /WebUntis/api/app/config` with that cookie. Its `data` has `csrfHeader` (the header **name**), `csrfToken` (the value) and `tenantId`. We send `<csrfHeader>: <csrfToken>` and `Tenant-Id`. An `XSRF-TOKEN` cookie is echoed as `X-XSRF-TOKEN`.
- What the browser sends on the POST (captured 2026-11-12): `Accept: application/json`, `Content-Type: application/json`, `X-CSRF-TOKEN`, `Tenant-Id`, `Origin: https://<host>`, `Referer: https://<host>/WebUntis/embedded.do?showSidebar=false`, `Cookie`, and **no** `Authorization`. With a session we send exactly these (0.4.6+24); the bearer token only when no session could be opened.
- The Debug log shows `web session: …` entries: cookie names received, the config's top-level keys and the key paths where CSRF / tenant were found (never values). A cached session that is redirected or refused is reopened once.
- Web version (since 0.5.8+161): the browser hides `Set-Cookie` and never sends our `Cookie`, so the relay carries the session in `X-BBU-Cookie` / `X-BBU-Set-Cookie` instead (docs/WEB.md, lib/app/web_proxy.dart). Before that, reporting absences and their reasons got 403 on the web.
- If it still fails, the server answers with a redirect or a login page; our client then reports "The school's server didn't accept the app's sign-in for this function" (code `-8530`, internal).

Assumed (to be confirmed with a real parent account):
- **Delete** (captured from the browser 2026-11-12): `DELETE /WebUntis/api/classreg/absences/students` with JSON `{absenceIds:[<id>]}` and the same session headers as the POST. Answer `{data:{success:true}}`.
- The `absences/students` list entries (real answer 2026-11-12): `{id, startDate, endDate, startTime, endTime, createDate, lastUpdate (ms), createdUser, updatedUser, reasonId, reason, text, interruptions, canEdit, studentName, excuseStatus, isExcused, excuse:{id, text, excuseDate, excuseStatus, isExcused, userId, username}}`. `createdUser` is a teacher's short name (e.g. `Fch`) or the parent's login (an email). `canEdit` is true only while the parent may still change/delete it (seen: only their latest report). The ids match getStudentAbsences2017's; we also match by start/end as a fallback.
- For parents, `studentId` is the child's id from `userData.children`, and `.../students/self` is the right path (the web client uses the same absence module for students and parents).
- The meta field names above; every field is optional in our parser. If the meta call fails, reasons come from the `absences/students` answer, else from master data `absenceReasons` (shown with a notice).

Deleting (2026-12-09): `GET absences/meta` has `data.canDelete` (bool) and `data.canReportAbsence`; both GETs answered 200 for a pupil account (`canDelete:false` at the test school), and each `absences/students` entry has `canEdit`. The `DELETE` itself is only confirmed from the browser capture of a parent (2026-11-12), **not yet** with a pupil account. The app offers "Delete absence" (with a confirmation) only when `canDelete` is true **and** the entry's `canEdit` is true; a failed meta call counts as false. The meta answer is cached per account (24 hours, see "Rights cache" below). The entry is found in the classreg list by id, else by start/end (getStudentAbsences2017 ids matched so far). After a successful delete every cached absence list is dropped and reloaded.

Pupils: **reporting and deleting confirmed 2026-12-10** with a real pupil account that is allowed to (v0.5.18-alpha.1). Pupils (2026-12-09, read-only check with a real pupil account): `GET absences/meta` answers 200 with `data.canReportAbsence` (bool), `data.canDelete` (bool) and `excuseStatuses, absenceReasons, defaultDate, defaultStartTime, defaultEndTime, canAbsenceReasonChange, isAbsenceReasonAndTextHidden, ...`. That pupil (probably under 18) had both false. Some schools let pupils of age report and delete; the server decides through these flags, the app never guesses by age. For a pupil the student id of the absence calls is the account's own STUDENT element id (= the token's `person_id`): `absences/students?studentId=<own id>` returned the pupil's absences, and the website reports via `POST absences/students/self {studentId, startDate, startTime, endDate, endTime, text, reasonId}` for pupils too. The list answer also has `showCreateAbsence`. **Not yet confirmed:** the pupil report and delete themselves (no account that may do it was available).

Rights cache: the app reads `canReportAbsence` and `canDelete` from one `absences/meta` call per account (pupil and parent accounts; none for teacher or anonymous accounts), kept in memory with a timestamp and trusted for 24 hours (people age). It is asked again when the Absences tab or the absence details need it and the answer is stale, and always on pull-to-refresh of the Absences tab. A failed call keeps the last answer if it is younger than 24 hours, else false; it is not retried in a loop (one try per check). Pupils get "Report absence" and the delete button only with the flags (delete also needs the entry's `canEdit`); the absence details look the classreg record up for a pupil only when `canReportAbsence` or `canDelete` is true.

Client behaviour: the Absences tab of parent accounts with children shows "Report absence". The form asks for the child (the selected one is the default), from/until (default: today, the whole school day from the time grid, else the server's default times, else 08:00 to 16:00), the reason and an optional note. If `showCreateAbsence` is false, the form says so and sending is disabled. HTTP 403 means no right. After a successful report every cached absence list of the account is dropped and reloaded.

## Class register (teachers)
Teacher accounts (`userData.elemType` TEACHER) get "Absences & lesson topic" for lessons of their own timetable, and "Class register" in the drawer (today's and past lessons with their attendance check / topic state). Built on branch `teacher` (0.6.0 alphas).

**All assumed** — no real teacher response seen yet. Method names and params follow how other Untis Mobile clients call the teacher API. The timetable period `id` is the `ttId`.
- `getPeriodData2017 {ttIds:[…], auth}` → `{dataByTTId:{"<ttId>":{ttId, absenceChecked, studentIds:[…], absences:[{id, studentId, startDateTime, endDateTime, absenceReasonId?, text?, excused?}], topic:{text}|"<text>", text, homeWorks, …}}, referencedStudents:[{id, firstName, lastName, klasseId?}]}`. The parser also accepts `lessonTopic`, `absencesChecked`, `students`, `displayName`/`name` for students.
- `submitLessonTopic {lessonTopic, ttId, auth}`
- `createImmediateAbsence2017 {periodId:<ttId>, studentId, startTime:"T08:00", endTime:"T08:45", auth}` — the whole lesson.
- `deleteAbsence2017 {absenceId, auth}`
- `editAbsence2017 {absenceId, periodId, startDateTime:"2026-11-10T08:00Z", endDateTime, absenceReasonId (0 = none), text, excuseStatusId (0 = none), excuseText, strategy:"WRITE", auth}` — from the decompiled official app (`EditAbsenceRequest`; also has `manualNotificationStatus`, left out). Date-times are local with a literal `Z`. No `studentId` (the absence id identifies the pupil). Answer `{result:{absences:[UMStudentAbsence], attendances, conflicts:[UMStudentAbsence], separateSaveAllowed}}`; non-empty `conflicts` = not saved (the official app then offers COMBINE or WRITE_SEPARATE; we show an error). Used for late arrival / leaving early, reason and note. `UMStudentAbsence {id, studentId, klasseId, startDateTime, endDateTime, absenceReasonId, absenceReason, excused, excuse:{id, excuseStatusId, text, date, number}, text, owner, studentOfAge, …}`.
- `createImmediateAbsence2017` answers `{absences:[UMStudentAbsence]}`; we take the new id from it (else re-read getPeriodData2017).
- Also in the official app: `createImmediateLateness2017 {periodId, studentId}` (the server picks the time; not used), `createAbsences2017 {strategy, periodId, studentIds, startDateTime, endDateTime, absenceReasonId, text, excuseStatusId, excuseText}` → `{resultPerStudent:{<id>:UMAbsenceResult}}` (not used).
- `submitAbsencesChecked2017 {ttIds:[…], auth}` — "attendance check done".
- Class register entries ("Klassenbucheinträge") are read from getPeriodData2017 per period: a list under `classRegEvents` (also accepted: `classregEvents`, `classRegEntries`, `events`), or one top-level list with a `ttId`/`periodId` per item. Per item (all keys guessed): id `id`/`eventId`; pupil `studentId`/`student{id, firstName, lastName}`/`studentIds:[one]`/`studentName` (none = the whole class); reason `eventReasonId`/`reasonId`/`classRegEventReasonId`/`eventReason{id, name|longName}`, or an inline name in `eventReasonName`/`reasonName`/`reason` (string); text `text`/`remark`/`description`/`comment`; date `dateTime`/`startDateTime`/`date`/`eventDate`/`createDate`/`createdAt` (ISO, yyyyMMdd or epoch ms; none = the lesson's start); author `teacherName`/`createdBy`/`creator`/`author`. Items with neither text nor reason are skipped.
- Reason names: master data `eventReasons` (`{id, name, longName, …}`, long name preferred) from the login's master data, else one `getUserData2017` call; kept for the session only (not persisted).
- `createClassRegEvent2017 {periodId:<ttId>, studentId?, eventReasonId?, text, auth}` — **method name and params are a guess** (modelled on `createImmediateAbsence2017`); `studentId` is left out for the whole class, `eventReasonId` when no reason is chosen. A double lesson gets one entry, in its first period. If the server answers e.g. -32601 "Method not found", the message and code are shown in the form, and the request body is in the Debug log as `createClassRegEvent2017 request body`.
- No class-wide "all entries of a class" call is known. The app shows the entries of the lesson itself plus those found in the earlier lessons of the same course that it loads for "Previous topics" (labelled "Recent entries in this course"): entries other teachers made in their own lessons are not visible.

Client behaviour: saving a lesson block (a double lesson = several ttIds) creates/deletes absences per period, then confirms the check for all, then sends the topic (only if changed) for each period. Request bodies of these writes (no credentials) are in the Debug log as `<method> request body`. The "Class register" overview loads the teacher's own weeks (fresh, else cached), keeps the not cancelled lessons (no break supervisions / office hours) from 7 / 14 / 30 days ago up to the end of today (today's upcoming ones included) and asks getPeriodData2017 for all of them in chunks of 40; lessons the server returns no data for are left out. Filtering (attendance / topic missing, done) happens in the app.

"Previous topics" (class register screen, loaded after the screen is up): the teacher's own timetable weeks, newest first, going back at most 6 weeks (cached weeks, else fetched; a week that fails is skipped, all failing is an error shown inline), stopping once 15 earlier lessons of the same course are found. Same course = same `lessonId`; if no earlier lesson has it, same subject(s) and class(es). Not cancelled, no break supervisions / office hours. getPeriodData2017 for those lessons (chunks of 40) gives the topics (the latest 5 with a topic; a topic repeated on the same day, e.g. a double lesson, once) and the entries.

### Pupil photos (from the WebUntis website's code)
The photo URLs come from the WebUntis website's own code. Confirmed on 2026-12-09 with a **pupil** account for the account's own photo only; other pupils' photos as a teacher are **not yet confirmed**. Per pupil of the class register screen the app tries, in this order (`{id}` = student id):
1. `imageUrl` of the pupil (getPeriodData2017 `referencedStudents`, else master data `students[].imageUrl` of getUserData2017): an opaque server-issued URL, fetched as is (absolute http(s) or a path starting with `/`; bearer token only to the account's own host, with the web session as a second try on 401 / 403 / 3xx).
2. `GET https://<host>/WebUntis/image.do?cat=5&id={id}` with the web session (cookies; `cat` 5 = student, 2 = teacher) → `image/jpeg`. On the web build the cookies travel in the relay's `x-bbu-cookie` header.
3. `GET https://<host>/WebUntis/api/rest/view/v1/image?categoryId=5&entityId={id}` with the bearer token. Answered HTTP 500 in the 2026-12-09 test, so it is only the second try after `image.do`.

The source that worked is remembered per host and school for the session; later pupils ask only that one. After 2 pupils in a row for whom no source answered, photos are not asked for again this session. A pupil without a photo (unknown: default avatar or an error): an answer that is not an image, or an image under 100 bytes (taken for a placeholder, sources 2 and 3 only), counts as "no photo".

Each GET sends `Accept: image/*`. An answer counts as an image when it is HTTP 200 with `image/*`, or JPEG / PNG / GIF / WebP bytes with another non-text type. Redirects are not followed.

Debug log: `pupil photo (imageUrl) [HTTP s]`, `pupil photo (image.do) (web session) [HTTP s]` and `pupil photo (rest image) [HTTP s]` with `{url (ids replaced by <id>, query removed), contentType, bytes, image, _redirectTo?}` — never the image bytes; `pupil photo: source works` (`{source}`) when a source is first remembered; `pupil photo: giving up` when photos are no longer asked for.

Client: photos are kept in memory per account and pupil for the session (also "has no photo"; failed loads are retried next time), never on disk, never synced; at most 4 load at once. Pupils without a photo (or one that can't be decoded) show their initials. "Hide pupil photos" in the screen's app bar is stored on the device only (settings key `pupilPhotos`, default on). Web: the relay (`worker/src/proxy.ts`) already forwards any path of an allowlisted host and binary bodies with their content type, plus the bearer `authorization` header (cookies never) — no relay change was needed.

### Absence summaries (teachers)
"Summary" in the class register screen counts the absences of the lesson's pupils (docs/TEACHER_FEATURES.md). Three scopes:
- **Lesson**: getPeriodData2017 of the lesson block.
- **Subject**: the teacher's own timetable weeks of the range (cached, else fetched; at most 45 weeks, the latest ones), the lessons of the course (same `lessonId`, else same subject(s) + class(es); not cancelled, already started), getPeriodData2017 for them in chunks of 40. Lessons a substitute held are asked for in their own chunks; if the server refuses those, they are skipped and counted as "no data". Per absence and lesson: one absent lesson, or a late arrival when the absence starts with the lesson but ends before it ends.
- **All subjects** — **assumed**, no teacher answer seen: `GET /WebUntis/api/classreg/absences/students?startDate=yyyymmdd&endDate=yyyymmdd&studentId=-1&klasseId=<id>&excuseStatusId=-1` with the web session headers (as for parents, see "Reporting absences"; `studentId=-1` is a guess for "all pupils"), per class of the lesson. If that fails (anything but network / timeout), `getStudentAbsences2017 {startDate, endDate, includeExcused, includeUnExcused, klasseId, auth}` (`klasseId` is a guess). Both answers go through one tolerant parser: list under `data.absences`, `absences`, `data` or top level; per entry `id`, start/end as `startDate`+`startTime` (yyyymmdd / hhmm) or `startDateTime`/`endDateTime`; pupil `studentId`/`student{id, firstName, lastName}`/`studentName`; excused `isExcused`/`excused`/`excuse.isExcused`; status `excuseStatus` (string) / `excuseStatusId` / `excuse.excuseStatus` ("offen"/"open" = open, any other status without excuse = unexcused, none = open); reason `reason` (string or `{name}`)/`absenceReason`; `text`; late `isLate`/`late`/`lateness` or a `type` containing LATE. Only entries of the lesson's pupils are kept (by id, else by name). Lessons per absence = time-grid units it overlaps (fallback grid: minutes / 45), so the count is approximate.
- Excuse state of getPeriodData2017 absences: `excused`/`isExcused`/`excuse.isExcused`; `excuseStatusId`/`excuse.excuseStatusId` and `excuseStatus` (string)/`excuse.excuseStatus` are now parsed too (assumed keys).
- Debug log: `REST classreg class absences request` (the GET path), `REST classreg absences/students klasseId=… from..to` (answer), `getStudentAbsences2017 (class) request body` and its answer.
- Default period: the school year containing today (master data `schoolyears`), else 1 September up to today.

### Substitutions (teachers)
A lesson of the teacher held by a substitute: in their own timetable the teacher element has `orgId` = own id and `id` = the substitute (or `id` 0 with an added teacher). The app treats such a lesson as the substitute's: the class register screen is read-only, saves / new entries are refused in the repository, getPeriodData2017 for such lessons is sent separately from the own ones (a refusal must not break the overview or previous topics). A lesson where the teacher is `id` (also with another `orgId`, i.e. they substitute) is their own and editable. **Assumed**: that the server shows the substituted lesson (not CANCELLED) and shares its data with the original teacher.

## Lesson info (teachers)
"Add details" on a teacher's own lesson writes the lesson info everyone sees ("Info zur Stunde", read back as the period's `text.info` → `Period.infoText`) instead of a device-only note. Built on branch `teacher` (0.6.0+109).

From the decompiled official app (see "Room booking and exams" below): `submitPeriodInfo2017 {periodId, periodInfo, auth}` (`SubmitPeriodInfoRequest extends AuthenticatedRequest`, `periodId: long`, `periodInfo: String`) → `{success: bool}`. Sent once per period of the block; `''` is sent to remove the text (assumed to clear it). The request body is in the Debug log as `submitPeriodInfo2017 request body`. **Not yet seen against a real server.**

Other write methods in that build, for later: `submitLessonTopic`, `submitHomeWork {ttId, homeWork}`, `submitClassRegEvents {ttId, event}`, `submitAbsences`, `createAbsences2017`, `editAbsence2017`, `createImmediateLateness2017`, `submitExcuse2017`, `getLessonTopic2017`, `getClassregData2017`.

**Notes for teachers (REST, assumed ids).** Untis Mobile's "Notizen für Lehrkräfte" is the CalendarPeriod field `notesStaff`, REST only (decompiled official app). Read: `GET /WebUntis/api/rest/view/v2/calendar-entry/{id}/detail` with `Authorization: Bearer <getAuthToken JWT>` → CalendarPeriod with `notesStaff` (string or `{value}`), `notesAll`, `teachingContent`, `permissions[]` (WRITE_NOTES_STAFF, WRITE_NOTES_ALL, WRITE_TEACHING_CONTENT, WRITE_HOMEWORK, …); `{calendarEntries:[…]}` and `{data}` wrappers are accepted. Write: `PATCH …/view/v2/calendar-entry/{id}` (or `…/{id}/block` for a block) with exactly `{"notesStaff":{"value":"<text>"}}` ('' clears); answer = the updated CalendarPeriod. **From the WebUntis website's code, not yet confirmed with a real teacher account:** the website edits a lesson with the **v2** PATCH (`updateCalendarEntryV2` / `updateBlockCalendarEntryV2`, `/block` when a block of several periods is selected), **one field per request**, each wrapped in `{value: …}`: `notesAll` (needs WRITE_NOTES_ALL; the notes for pupils, also sent by `submitPeriodInfo`), `notesStaff` (WRITE_NOTES_STAFF), `rooms` (EDIT_ROOM, the complete id list). The official app uses the v1 path (same bodies). We send v2 first and the same body on v1 when v2 answers 404 / 405 (and `submitPeriodInfo2017` / `submitRoomChange2017` when v1 is missing too). We send the first non-cancelled period's id, assuming calendar-entry id = JSON-RPC period id. In the official app `notesAll` (notes for pupils) is the same field as `submitPeriodInfo2017`, and `teachingContent` the same as `submitLessonTopic`. Errors: non-2xx with `{errors:[{code,title}]}` or `{errorMessage}`; 403 → no right. Request body logged, token not.

**Per-lesson permissions.** The same detail answer (`GET view/v2/calendar-entry/{id}/detail`, one request, shared with the notes) carries `permissions: [..]` (website enum): EDIT_ROOM, MOVE, EDIT_TEACHERS, ACCESS_CLASS_REGISTER, CANCEL, RECOVER, EDIT_RESOURCE, WRITE_NOTES_ALL, WRITE_NOTES_STAFF, WRITE_VIDEO_CALL, WRITE_HOMEWORK, WRITE_STUDENT_ABSENCE, WRITE_TEACHING_CONTENT, WRITE_CLASS_REGISTER_ENTRIES, CREATE_EXAM, EDIT_EXAM, READ_STUD_ABSENCE, READ_HOMEWORK, READ_CLASSREGEVENT, ACCESS_STUDENT_ASSIGN, ACCESS_STUDENT_PERIOD_ASSIGNMENT, SHOW_LESSON_NUMBER (read from the website's code, not yet confirmed with a real teacher account). The app reads them into `LessonPermissions` (`StaffNotes.permissions`) once the lesson sheet has loaded its notes, and then hides the room actions (EDIT_ROOM), "Create exam" (CREATE_EXAM), the edit button of "Notes for pupils" (WRITE_NOTES_ALL), the edit button of "Notes for teachers" (WRITE_NOTES_STAFF) and "Absences & lesson topic" (ACCESS_CLASS_REGISTER) when the list lacks them. **Unknown permissions never hide anything**: not loaded yet, the call failed (403 / 404), no `permissions` key or an empty list (a server that doesn't send them) show everything, as before. WRITE_HOMEWORK is parsed but gates nothing yet (the sheet's homework is a device-only note; the server homework editor is in the class register).

**Homework (teachers), from the official app.** JSON-RPC `submitHomeWork {auth, ttId:<period the homework is given in>, homeWork:{id:<0 new, else server id>, lessonId, startDate:"yyyy-MM-dd" (assigned), endDate:"yyyy-MM-dd" (due), text, remark, completed}}` (trimmed; no attachments) → `{success, submittedHomeWorkId}`; `success:false` is an error. No REST call and no delete call (the official app's delete is local only). Reading: `homeWorks` on timetable periods and (assumed) in getPeriodData2017; `getHomeWork2017 {id, type, startDate, endDate}` → `{homeWorks, lessonsById}`. The period right `WRITE_HOMEWORK` (`can` list) isn't parsed yet. We send the block's first period as `ttId`.

### Excuses (teachers, SAA)
From the decompiled official app (student absence administration), bearer token, `/WebUntis/api/rest/`:
- `GET view/v1/classreg/absences/meta` → `{classes, reasons, excuseStatuses:[{id, name, type: OPEN|NOT_EXCUSED|EXCUSED}], defaultExcuseStatusId, defaultReasonId, canEditReason, …}`
- `POST view/v4/classreg/absences` `{classId, dateRange:{start, end}, dateRangeType, excuseStatusType?}` → `{absences:[SaaAbsenceDto]}` (`{id, duration:{start,end}, reason, excuseStatus:{id,name,type}, excuseText, text, student:{id,name,…}, studentOfAge, editable, deletable, excuseStatusEditable, parent…NotificationStatus}`)
- `PUT view/v3/classreg/absences` `{saveStrategy:"ABSENCE_WRITE", itemToSave:{id, studentId, duration, reasonId, excuseStatusId, excuseText, text, studentOfAge, parentAutoNotificationStatus, parentManualNotificationStatus}}` → `{modifiedAbsences, attendances, conflicts, separateSaveAllowed}`; non-empty conflicts = not saved.
- Date-times local with a literal Z (`yyyy-MM-dd'T'HH:mm:00'Z'`). BBU sends both `dateRange` and `dateRangeType`. 403 → "Only class teachers may excuse absences of this class".
- On HTTP 404 (remembered per school for the session): master data `excuseStatuses` (type guessed from the name), the class absence list (`absences/students?klasseId` / getStudentAbsences2017) and JSON-RPC `submitExcuse2017 {absenceId, excuseStatusId, date:null, text}` → `{absence, errors}`. Unconfirmed with a real teacher account.

### Class teacher dashboard (getClassregData2017)
The official app's class-teacher tile calls JSON-RPC `getClassregData2017 {auth, klasseId, startDate:"yyyy-MM-dd", endDate}` once per class of `userData.klassenIds` → `{absences:[UMStudentAbsence], classRegEvents:[{id, elementType STUDENT|CLASS, elementId, eventReasonId, dateTime, text, write, delete}], referencedStudents:[{id, firstName, lastName, klasseId, birthDate, imageUrl, studentOfAge, medicalCertSince}]}`, and excuses with `submitExcuse2017 {absenceId, excuseStatusId, date:null, text}`. We map absences to Excuses (status from `excuse.excuseStatusId`) and entries to class register entries (reason names from master data `eventReasons`); entries with `delete:true` are skipped. No-right → "Only the class teacher can see this class". Not yet seen with a real teacher account.

### Substitution planning (teachers)
From the decompiled official app. Separate host `https://substitution.webuntis.com/api/`, WebUntis bearer token plus `X-TenantID: <URLEncoder.encode(school login)>`, no `?school=`:
- `GET v2/view/ask-teacher-requests-view` → `{substitutionRequests:[{period:{wuId, startDateTime, endDateTime, unitOfDay, subject, klassen, rooms, teachers:[{currentTeacher, removedTeacher, conflictState}]}, periodConflict:{id, startDateTime, endDateTime, unitOfDay, subject, klassen, rooms, originalTeacher, askTeacherStats}, state: PENDING|ACCEPTED|DECLINED|EXPIRED|TAKEN|ABORTED}]}`
- `POST v2/periods/{id}/changes/ask-teacher/teacher/accept` / `…/decline`: no body. `{id}` = `periodConflict.id`, else `period.wuId`.
- `GET v2/view/teacher-absences` → `{groups:[{group:{absence:{wuAbsenceId, teacher, reason:{id,displayName}, startDateTime, endDateTime, created, note, missedPeriods}, …}, periods:[…]}]}`
Date-times read as local, trailing Z dropped (unconfirmed). 404 → "Your school doesn't use online substitution planning".

### Teacher absences (WebUntis REST)
Bearer, `/WebUntis/api/rest/`: `GET view/v1/teacher-absences/form` → `{startDateTime, endDateTime, reasons:[{id, displayName}], teachers}`; `POST view/v1/teacher-absences` `{id:0, teacherId, startDateTime, endDateTime ("yyyy-MM-dd'T'HH:mm:00", local, no Z), reasonId?, note}` → `TeacherAbsenceDto`. Also in the app but unused there and by us: update `POST view/v1/teacher-absences/{id}`, `DELETE view/v1/teacher-absences/{id}`.

### Web relay methods
The relay (worker/src/proxy.ts) forwards GET, POST, HEAD, PUT, PATCH and DELETE (bodies for all but GET/HEAD) and the `X-TenantID` header; other methods get 405.

### Messages (writing)
From the decompiled official app, not yet seen with a real account. Bearer token, `/WebUntis/api/rest/`:
- `GET view/v1/messages/permissions` → `{permissions:[PARENTS|STUDENTS|TEACHER|STAFF|CUSTOM|REPLY], allowRequestReadConfirmation, canForbidReplies, showSentTab, showDraftsTab, maxFileCount, maxFileSize}`.
- Recipients: PARENTS/STUDENTS `GET view/v1/messages/recipients/{OPT}` (`{sections:[{sectionType, groups:[{id,title,subtitle,personIds,recipients}]}], persons}`); TEACHER `GET view/v1/messages/recipients/static/persons`; search `GET view/v1/messages/recipients/{OPT}/search?searchText=`; STAFF/CUSTOM `GET` then `POST view/v2/messages/recipients/{OPT}/filter` `{filters, searchText}` → `{recipients}`.
- Send: multipart, one part `request` (JSON, `application/json; charset=utf-8`; attachments would be `attachments` parts). PARENTS/STUDENTS → `POST view/v2/messages` `{recipientOption, recipientGroupIds:[String], recipientPersonIds:[Long], subject, content (plain text), copyToStudent, requestConfirmation, forbidReply}`; TEACHER/STAFF/CUSTOM → `POST view/v2/messages/users` with `recipientUserIds` and no `recipientOption`. Answer `{numberOfRecipients, numberOfCCRecipients}`.
- Reply: multipart `POST view/v2/messages/{id}/reply` `request` = `{subject, content}`. Sent box: `GET view/v1/messages/sent` (`{sentMessages}`), `…/sent/{id}`, `…/sent/{id}/request-confirmation-status`. Revoke `POST view/v1/messages/{id}/revoke`; read confirmation `POST view/v1/messages/{id}/read-confirmation`. The inbox list field is `incomeMessages`.

## Room booking and exams (teachers)
Teacher accounts with the class register get room actions (⟳ replace, × remove, + add) on lessons of their own timetable, "Book a room" (without a lesson) in the drawer, "Create exam" on lessons (instead of the device-only "Mark as exam") and "Exams" in the drawer (their exam list and "New exam"). Built on branch `teacher` (0.6.0 alphas).

**Room calls: names and params come from the official app; getRoomChangeData2017 and submitRoomChange2017 (replacing a room) were confirmed by a teacher on 2026-11-16.** Source: the official Untis Mobile Android app, decompiled (build Sept 2025, https://github.com/JeffScripter/UntisDecompiledSept2025, `smali_classes3/com/untis/mobile/api/UntisMobileApi.smali` and `api/dto/*`). The request classes extend `AuthenticatedRequest` (so they take the usual `auth`). The app has no other room or booking method, and no method to create or cancel a booking:
- `getRoomChangeData2017 {periodIds:[ttId…], auth}` → `{availableRoomIds:[id…], errors:[UMError]}`. These are the rooms free for those periods. We use it for "Book a room" and send the whole block (double lessons included).
- `getAvailableRooms2017 {startDateTime:"2026-11-10T09:40Z", endDateTime, auth}` → `{roomIds:[id…]}`. Format **from the official app** (`JsonRpcRequestBuilder.createGetAvailableRoomsRequest`: `yyyy-MM-dd'T'HH:mm'Z'`, local time with a literal `Z`; before 2026-11-16 we sent it without the `Z`). The official app calls it for its free-room tab in the timetable selection (no role check found in its view model). We use it for the exam room, the room bookings without a lesson (once per date), the free-room filter in Browse → Rooms (any signed-in account; a failure turns the filter off, "no right" hides it for the session), and as a fallback for the lesson's free rooms when `getRoomChangeData2017` answers "method not found".
- `submitRoomChange2017 {periodIds:[…], orgRoomId, roomId, auth}` → `{errors:[UMError], periods:[UMPeriod]}`.
  - **From the official app** (`services/booking/e.changeRoom(periodId, newRoom?, originalRoom?)`): `periodIds` = the period and its block ids, `orgRoomId` = `originalRoom?.id ?: 0`, `roomId` = `newRoom?.id ?: 0`. Its newer calendar API (`CalendarRequestsImpl.replaceRoom`) replaces the id of a room the lesson **has now** (rooms not `Removed`) in the room list. So `orgRoomId` is the **current** room (`ElementRef.id`). Until 2026-11-16 we sent the planned room (`orgId`); a teacher reported that going back to the original room then failed (the server didn't find the planned room in the changed lesson). Fixed.
  - Replace ⟳: `{orgRoomId: current, roomId: new}`. Going back to the planned room is a replace with the planned room (listed first as "Planned room" when free).
  - **Assumed** from the 0 defaults above: add + = `{orgRoomId: 0, roomId: new}`, remove × = `{orgRoomId: current, roomId: 0}`. Not seen against a server yet.
  - The calendar API way (what the app uses for room changes now): `PATCH view/v2/calendar-entry/{id}` (or `…/{id}/block` for the whole block) with `{rooms:{value:[roomId…]}}` — the complete new room list. The official app (`CalendarRequestsImpl.addRoom` / `deleteRoom` / `replaceRoom`) sends it to `view/v1/…`; the WebUntis website to `view/v2/…` (read from its code, not yet confirmed with a real teacher account). We try v2 first, then v1 on 404 / 405, then `submitRoomChange2017`. Its room picker: `GET view/v1/calendar-entry/rooms/form?startDateTime&endDateTime` → `{rooms:[{id, shortName, longName, displayName, capacity, availability: BOOKABLE|RESERVABLE|NONE, building, department, roomType}], buildings, departments, roomTypes}` (see "Room bookings without a lesson").
- `UMError {code, title, details, meta, source}`. Errors in a 2xx answer are shown in the screen: a non-empty `errors` list means the change failed.
- Parsers also accept `roomIds`/`rooms`/`availableRooms`/a bare list, with ids as numbers, strings or `{id}`.
- After a successful change, the teacher's own timetable week is refreshed.

**Exams: the WebUntis website's REST calls** (read from the website's code, **not yet confirmed with a real teacher account**; the official app has no exam writes). All under `/WebUntis/api/rest/`, bearer token like the other REST calls (the website also sends `Tenant-Id: <numeric tenant id>`; this client has no tenant id, so it leaves the header out). Date-times are local `YYYY-MM-DDTHH:mm:ss`. The earlier guesses (`POST /WebUntis/api/exams`, `/api/classreg/exams`, the master-data `examTypes`, the extern exam-types call) are gone.
- Wizard: `GET view/v1/exams/wizard-for-period?period=<periodId>&start=<dt>&end=<dt>` → `{exam, examTypes[{id, displayName, gradingScaleId}], rooms[{id, displayName}], students[{id, displayName, imageUrl, gender, klasse}], invigilators[{id, displayName}], selectExaminationRoom, selectExaminationTeacher, hasGrades, destroysIndividualAssignments}`. `exam` is the prefilled ExamDto (subject, classes, teachers, students, rooms, invigilators). The wizard is per period, so an exam always belongs to one of the teacher's own lessons; the website's `blockCheck` parameter is not sent. `destroysIndividualAssignments` (the website asks to tick a box) is ignored for now. The raw `exam` and the raw element maps are kept and sent back as received.
- Create: `POST view/v1/exams` with the wizard's `exam` map plus `examId: -1`, `examName` (empty input: the wizard's, the subject), `examText`, `examStart`, `examEnd`, `examType` (the full chosen element of `examTypes`; `{id: -1, …}` with the typed name if the wizard offers none, a guess), `rooms` (wizard's until the teacher picks one, only offered when `selectExaminationRoom`), `students` (wizard's = all, unless a selection is made), `invigilators` (the wizard's segments when they already span `examStart..examEnd`, else one segment with the first segment's teachers), `exported`/`deleted`/`isUntisExam: false`. `examBookedUser` and `examModifiedUser` = the signed-in user like the website's `configStore.user`: `{id: user_id, displayName/shortName/longName: username}` from the bearer token's JWT claims (id -1 and the login name when the token has none, as the website falls back to -1). The wizard sends them as null and the server refuses that ("bookedUser darf nicht null sein", first teacher test 2026-12-10, +216). The Debug log shows the body with these names hidden. The answer is not read; after success the own timetable week is refreshed.
- Errors: HTTP 400 `{errorCode: "VALIDATION_ERROR", validationErrors: [{path, errorMessage}]}` (also conflicts: a pupil's other exams, rooms) → the messages, one per line; other non-2xx `{errorCode?, errorMessage}` → the message; 403 → "your school doesn't allow …".
- List: `GET view/v1/exams?start=YYYY-MM-DD&end=YYYY-MM-DD&teacher=<own id>` → `{exams:[ExamDto]}`; per exam `examId, examName, examType.displayName, subject, classes, examStart, examEnd, canEdit, canDelete`. The "Exams" screen shows this list (with a delete button where `canDelete`); when the call fails (403, 404, offline) or is empty it shows the Info center's `getExams2017` list instead, whose ids are not known to match `examId`. The `teacher` filter is our addition (the website's filters take one numeric id each).
- Delete: `DELETE view/v1/exams/{examId}` after a confirmation; the answer is not read.
- Edit an exam (from the WebUntis website's code, not yet confirmed with a real teacher account): `GET view/v1/exams/{examId}/form` → the wizard's keys (`exam` = the full ExamDto, `examTypes`, `rooms`, `students`, `invigilators`, `selectExaminationRoom`, …) plus `users[{id, displayName}]` and `gradingScales[{id, displayName}]`. Save: `PUT view/v1/exams` with the form's `exam` verbatim (real `examId`), overridden with `examName`, `examText`, `examStart`, `examEnd`, `examType` (only when another type was chosen), `rooms` (only when changed), `invigilators` (rebuilt only when the time changed, as when creating). `exported`, `examReturned`, `examReturnedUser`, `gradingScale`, `students`, `examBookedUser` and all unknown fields stay as received (a missing `examBookedUser` becomes the id -1 placeholder, like the website); `examModifiedUser` = the signed-in user, as in create (+216). Errors as in create. Shown for exams with `canEdit` (the pencil in the Exams screen). The `users` and `gradingScales` lists are read but not offered yet.
- Exam grades (from the WebUntis website's code, not yet confirmed with a real teacher account): `GET view/v1/exam-grades?exam=<examId>` → `{studentGrades: [{student: {id, displayName?, …}, grade?: {id, …}, note}], examStatistics: {grades: [{id, displayName, weight}], numParticipants, countPerGrade?, …}}`; pupils without a name there are named from `GET view/v1/exams/{examId}` (`students`), and pupils the answer lacks are listed without a grade. `PATCH view/v1/exam-grades?exam=<examId>` sends **every** pupil: `{student (as received), grade: {id, displayName, shortName, longName} | {id: -1, displayName: "", shortName: "", longName: ""} for no grade, note}` and `examStatistics` = the GET's object with `averageGrade` (sum of count x weight / pupils with a grade, rounded to 2 decimals; left out when nobody has a grade, our choice), `numParticipantsWithGrade` and `countPerGrade: [{count, grade}]` (grades with at least one pupil) recomputed. The answer is not read. Shown for exams with `canReadGrades`, editable with `canWriteGrades`; an exam without a grading scale (`gradingScale` missing or id < 1) only shows a hint to set one on the website first.
- Debug log (edit / grades): `REST exams form`, `REST exams update request body`, `REST exams update`, `REST exam grades`, `REST exam grades students` (the exam's pupils), `REST exam grades save request body`, `REST exam grades save`.
- Debug log: `REST exams wizard`, `REST exams request body` (the POST body, no credentials), `REST exams create`, `REST exams list`, `REST exams delete`, each with `[HTTP n]` and the answer.
- After creating an exam, the own timetable week is refreshed. The exam then shows via the period's `exam` (getTimetable2017) and in getExams2017 (type TEACHER).

Exam editor ("New exam" from the menu):
- Subjects are only the teacher's own: the subjects and the classes per subject are taken from their own timetable, 2 weeks back to 3 weeks ahead. No server list of a teacher's lessons is known.
- Periods default to the teacher's lessons of that subject and class on the chosen date (a double lesson counts as one block). They can be changed to any consecutive units of the day's time grid.

Request bodies are in the Debug log as `getRoomChangeData2017 request body`, `getAvailableRooms2017 request body`, `submitRoomChange2017 request body`, `REST exams request body` and `REST POST view/v1/calendar-entry/additional-period/ request body` (room bookings); the answers next to them.

### Room bookings without a lesson
Drawer → "Book a room" (teachers). **From the WebUntis website's code, not yet confirmed with a real teacher account** (the official app has no such call). Checks on 2026-12-09 with a **pupil** account: `calendar-entry/rooms/form` and `GET v2/timetable/availableRooms` answered 200, `calendar-entry/new/form` answered 403 (the create form is not for pupils).
- Before anything is sent: the own timetable weeks of all dates are read; a lesson of the teacher (not cancelled, no supervision / office hour / own room booking) overlapping a date denies the booking.
- Free rooms, per date: `GET /WebUntis/api/rest/view/v1/calendar-entry/rooms/form?startDateTime=2026-11-10T08:00:00&endDateTime=…` → `{rooms:[{id, shortName, displayName, availability: BOOKABLE|RESERVABLE|NONE, building?, roomType?}], buildings, roomTypes, departments}`. Rooms that are BOOKABLE or RESERVABLE are offered (RESERVABLE ones marked "Needs confirmation"); NONE = taken. One open-source client saw `availability` NONE for every room of its account, so when **every** room is NONE, the list is missing, or the call fails (403 / 404 / any error), the app uses `getAvailableRooms2017` per date as before. Only rooms free on all dates are offered (the others are counted).
- Booking, per date: `POST /WebUntis/api/rest/view/v1/calendar-entry/additional-period/` (bearer token) with `{"startDateTime":"2026-11-10T08:00:00","endDateTime":"2026-11-10T08:45:00","klassen":[],"teachers":[<own teacher id>],"rooms":[<roomId>]}` — plain id arrays, no `{value}` wrappers; `subjectId` only when there is one (the app sends none yet). Same day only; the website's form also requires the end after the start and both inside the school year. **The call has no text field**, so the app has no "what for" note for bookings. The answer is not read by the website (success toast only); the app takes an `{id}` / `{data:{id}}` / `{booking:{id}}` if present.
- Errors: `{errorMessage}` — `ERR_ROOM_NOT_AVAILABLE` → "The room is not free at that time."; HTTP 400 `{errorCode: VALIDATION_ERROR, validationErrors:[{path, errorMessage}]}` → the messages; HTTP 403 → the school only lets planners create entries this way: "Your school only lets planners book rooms without a lesson from the app. Please book on the WebUntis website" (the website's own teacher booking page, `booking.do?mode=1`, is a server-rendered form the app can't call). Whether an ordinary teacher account may call it at all is **not determinable from the client** (the website's route has no permission guard; its UI entry is in substitution planning). The first refused date stops the rest.
- The earlier guesses (`POST view/v1/calendar-entry` with wrapped fields, `POST /WebUntis/api/bookings`) are gone.
- Repeats: once, daily (Mon–Fri), weekly, every 2 weeks, every n days (weekends skipped), until a date; at most 60 dates.

Also seen in the decompiled app (not used yet; for other features): `submitClassRegEvents {ttId, event:JsonClassRegEvent}` (our class register entries call `createClassRegEvent2017` does not exist there), `submitHomeWork {ttId, homeWork:JsonHomeWork}`, `submitLessonTopic`, `createImmediateLateness2017`, `editAbsence2017`, `getClassregData2017`, `getLessonTopic2017`, `submitPeriodInfo2017`.

### Grades (teachers; from the WebUntis website's code, not yet confirmed with a real teacher account)
The lesson's pupils with their grades, and entering / changing / deleting single grades. All calls are the website's legacy ones and go through the web session like the parents' absence report (see "Reporting absences"): `Cookie` from the session login, `Tenant-Id`, and on every non-GET call the CSRF header named by `api/app/config` (`csrfHeader`, usually `X-CSRF-TOKEN`, value `csrfToken`); no bearer token. On the web build they go through the relay like the other session calls. Base `G` = `/WebUntis/api/classreg/grade`, `M` = `/WebUntis/api/classreg/gradesmatrix`. Answers are `{data:...}` or `{errors:[{title|message|detail|code}]}`; the app shows the first error. Dates are `yyyymmdd` numbers.

| Call | Notes |
|---|---|
| `GET M/meta?lessonId=` | `data.schoolyear{id,name,semesters[{id,name}]}`, `data.lesson{id,text}`, `canCreateGrade`, `canWriteGrade`, `canDeleteGrade`, `hasGradingModel` (seen once with a pupil account). 403 / 404 / 405: the app says "Grades aren't available for this lesson." |
| `GET M/data?lsId=<lessonId>&schoolyearOrSemesterId=<id>` | `data.rows[{student{id,name}, grades{"<gradeKey>":{id, mark{name}}}}]`, `data.gradeColumns[{gradeKey, gradeDate, notYetPersisted, exam?{id,name,date}, examType{id,longname}, markSchema{id}}]`. The app asks with the school year id first; semesters are offered when `schoolyear.semesters` has some. |
| `GET G/gradeEditor/meta?lessonId&studentId&examId&examTypeId&gradeId&periodId` | `data.examTypes[{id,name,markSchemaId}]`, `data.markSchemata[{id,name,marks[{id,name}]}]`, `data.defaultMarkSchemaId`, `data.grade?{id,markSchemaId,examTypeId,mark{id},text,date}`. -1 for unknown ids. |
| `POST G/grade` | `{periodId?, gradeId (-1 = new), studentId, lessonId, examId (-1), examTypeId, markSchemaId, markId, text, date}`; any `data` (not null / false) counts as saved. |
| `DELETE G/grade` | JSON body `{gradeId}`. |

Inferred / unconfirmed: the field names of `M/data` rows and columns and of `gradeEditor/meta` come from the website's JavaScript, not from a real answer; `periodId` is left out of the POST body (the website's grade matrix sends none; the editor query sends -1); `mark.id` for the grade being edited. Final marks, performance levels and report remarks are not used.

Debug log: `REST grades meta|data|editor [HTTP s]` (answers), `REST grades save|delete request body` (the body, no credentials), `REST grades save|delete ... (web session) [HTTP s]`. Session values (CSRF token, cookies) are never logged.
## Exams (website list)
`GET /WebUntis/api/rest/view/v1/exams/for-student?start=YYYY-MM-DD&end=YYYY-MM-DD` with the bearer token (same token as `view/v1/messages`). Confirmed 200 with a pupil account (2026-12-09). Answer: `{examsDone:[…], examsUpcoming:[…], examsFuture:[…]}`; item `{exam:{examId, examType{id, displayName}, examName, examText, examStart, examEnd, subject{id, displayName, longName}, classes[], teachers[], rooms[], deleted, …}, grade, stateByDate, student}`. Date-times are `YYYY-MM-DDTHH:mm:ss` local, references `{id, displayName, shortName, longName}`. `grade` is null or an object; we show its `displayName` (shape beyond that unknown).
- `exams/for-guardian` (same query) is the parents' variant: **not confirmed**, response shape unknown. We parse it with the same parser, also accepting items without the `exam` wrapper.
- Client: for student targets the app asks this list next to `getExams2017` (for-student first; if that fails, for-guardian; if both fail, never again this session). The result is merged: by exam id, else by start time and subject id; the REST values win, gaps are filled from `getExams2017`, exams only in the old list stay. Names (subject, rooms, teachers, classes) are kept inline for when the ids are not in master data. Any error (403, 404, network) silently keeps the `getExams2017` list.

## Office hours
Assumed (no real response seen yet): `getOfficeHours2017 {klasseId, startDate, auth}`.
- `klasseId`: the account's first `klassenIds` entry, else the parent's selected child's class, else the class that occurs most in the cached "My timetable" weeks, else `-1` (**assumed** to mean "all classes"). Some student accounts have empty `klassenIds` — before this the request was never sent at all.
- A class-specific request that returns nothing is repeated once with `-1`.
- Response: a list under `officeHours` (also accepted: top-level list, `officeHourList`, `items`). Per item: `startDateTime`/`endDateTime` (ISO or epoch ms) or `date`/`startDate` (yyyyMMdd int/string or ISO) plus `startTime`/`endTime` (hhmm int, `"1345"`, `"13:45"`, `"T13:45"`); teacher `displayNameTeacher`/`teacherName`/`teacher` (string or `{displayName|longName|name}`); teacher id `teacherId`/`teacherID`/`teacherElementId`/`teacherIds[0]`/`teacher.id`/`teachers[0].id` (optional); rooms `displayNameRooms`/`rooms`/`roomName` (string or list); `email`, `phone`, `registrationPossible`, `registered`.
- Client: the list is grouped per teacher by the teacher id when present, else by name + email + phone; a one-word name (last name only) with neither also takes the rooms into account, so two "Müller"s don't merge. Same-named groups show their email or rooms in the header.

### Office hour booking (parents / pupils; teacher branch, from the official app 6.8.1, unconfirmed)
- `getOfficeHourRegistrations2017 {periodId: officeHour.id, teacherId}` → `{teacherText, userText, timeSlots:[{startTime "THH:mm", endTime, state FREE|OTHER|SELF}]}`. OTHER carries no name: there is no call for a teacher to see who booked.
- `submitOfficeHourRegistration2017 {periodId, teacherId, startDateTime, endDateTime, teacherText, userText}`, date-times local `yyyy-MM-ddTHH:mm` + literal `Z`; answers `{timeSlots}`.
- `deleteOfficeHourRegistration2017 {periodId, teacherId, userText}`.
- Debug log: `<method> request body`. Unknown: slot time format in real answers, the error when a slot was just taken, whether `teacherId` 0 (office hours without one) is accepted.
- **Fallback to the website's calls.** The JSON-RPC calls above are tried first. When one fails with "method not found" (code -32601), `noRight` (-8509) or a message like "unknown method" / "not supported" / "not allowed", the account switches to the website calls below for load slots / book / cancel, remembered per `host|school|user` until the app restarts (debug entry `office hours: JSON-RPC refused, using the website calls`). Network errors, timeouts and business refusals ("slot taken") do not switch.

### Office hours, website calls (`/WebUntis/api/public/officehours/...`)
GETs confirmed with a pupil account 2026-12-09; booking and the teacher list not yet confirmed. Web session cookie like the absence report (`_classic`); POST / DELETE also send the CSRF header from `api/app/config`. Answers are `{data: ...}` or `{errors: [...]}` (the first error message is shown). Dates are yyyymmdd ints, times hhmm ints.
- `GET settings` → `{allowRegistration, anonymous, showRoom, showEmail, showPhone, noAppointmentMsg, customText, ...}` (not used yet).
- `GET hours?date=yyyymmdd&klasseId=-1` → `[{teacherId, periodId, date, teacher, teacherFullName, startTime, endTime (strings), uStartTime, uEndTime (ints), rooms, email, phone, hour, available, registered, textByNoAppointment}]` (not used yet; the list still comes from `getOfficeHours2017`).
- `GET registrationdata?periodId=&teacherId=` → `{teacherId, userId, teacherName, date, room, startTime, endTime, teacherText, userText, timeSlots:[{startTime, endTime, state}]}`. `state` is `FREE | OTHER | SELF` (like the mobile app); the site's own `SELECTED` is only the client's highlight of the chosen slot (found in the site code, `officeHoursRegistrationView`, with `STATE_TEXT` FREE / OTHER "allocated" / SELF "registered"). Mapped onto the app's free / other / self; unknown states count as taken.
- Book: `POST registrations` JSON `{periodId, teacherId, date, startTime, endTime, userText, teacherText}`, date from registrationdata, times copied from the chosen slot. The answer's shape is unknown, so the slots are read again afterwards. Debug entry `REST officehours POST registrations request body`.
- Cancel: `DELETE registrations?periodId=&teacherId=&userText=`.
- `GET registrations` (own registrations; not used).
- Teachers: `GET teacherRegistrations` → `[{date, startTime, endTime, username, students:[{displayName}], userText}]`, `data: null` for non-teachers. 403, 404 and `data: null` show "No registrations". Info center → Office hours → "Registrations for my office hours" (teacher accounts only).

## Debug log
Only responses are recorded, never requests (so no passwords, OTPs or secrets). The one exception is the body of the absence report (`REST classreg absences/students/self request body`), which has no credentials in it, and the teacher writes (`<method> request body`, e.g. `submitRoomChange2017 request body`, `REST exams request body`, `REST POST view/v1/calendar-entry/additional-period/ request body`; also without credentials). Redirect answers are logged with their target URL, without its query or `;jsessionid`. Bearer tokens are never logged. `getAppSharedSecret` and `getAuthToken` results are replaced by their shape (`<redacted string, N chars>`). In `getUserData2017` responses, values of keys that look like credentials (`token`, `secret`, `password`, `otp`, `jwt`) are redacted. The latest `getUserData2017` response, a "userData only (master data left out)" copy of it, and the latest `getOfficeHours2017` response per `klasseId` stay in the log regardless of its 30-entry limit. The Debug screen menu can fetch both on demand.

## Master data
- `timeStamp`
- `klassen`, `teachers`, `rooms`, `subjects`, `departments`, `holidays`, `schoolyears`, `absenceReasons`, `excuseStatuses`, `eventReasons`, `duties`
- `timeGrid {days:[{day:"MON", units:[{label, startTime, endTime}]}]}`

Teacher fields: `{id, name, firstName, lastName, foreColor, backColor, active, displayAllowed}`.

## Error codes
| Code | Meaning |
|---|---|
| -6003 | Too many search results |
| -8500 | Invalid school |
| -8502 | No user specified |
| -8504 | Invalid password |
| -8509 | No right |
| -8511 | Locked |
| -8519 | 2FA required |
| -8520 / -8521 | Authentication |
| -8523 | No public access |
| -8524 | Client time |
| -7001…-7004 | Bad timetable params |
| -42000…-42003 | Access denied / maintenance |
| -32601 | Method not found |

## Rules for our client (the teacher-bug fixes)
1. Resolve names against **all** master-data entries. Use `active` only to filter pickers, never for lookup. BetterUntis dropped inactive teachers, and `active` defaults to false when the field is missing.
2. Teacher long name: `"first last".trim()`, then `name`, then `#id`. Short name: `name`, then `lastName`, then a placeholder.
3. Keep any `name`, `longName` or `displayName` fields on period elements and use them as a fallback. Also use names from office hours.
4. Apply the master-data delta **before** mapping periods, then persist `timeStamp`. Re-resolve names whenever master data changes. Offer "full refresh" with timestamp 0.
5. Parse enums tolerantly. An unknown `type`, `is` or `can` value must never drop the timetable.
6. Add a debug view of raw responses, so the next missing-data bug is easy to diagnose.
