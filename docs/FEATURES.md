# Feature parity checklist

Behavioral spec for the clean-room rewrite. Written from observing what BetterUntis does — no code is taken from it.
Legend: `[ ]` todo · `[~]` partial · `[x]` done · **P** = polish / beyond parity.

## Login & accounts
- [ ] Welcome screen with school search (name or address) → results list → prefilled login form
- [ ] QR code login / `untis://setschool?...` deep link (school, user, key, anonymous, apiUrl, skipAppSecret)
- [ ] Manual input: profile name, school name/ID, username, password/key, anonymous toggle
- [ ] Advanced: custom server URL, proxy
- [ ] Demo / "try it out" profile
- [ ] Validation + friendly error messages
- [ ] Anonymous profiles: prompt to choose a personal timetable element
- [ ] Multi-account: switch, add, edit, delete (with confirm); per-profile settings; multiple schools at once
- [ ] Credentials in secure storage (Keychain / Android Keystore)

## Timetable
- [ ] Horizontally paged week view; optional fling and snap-to-day
- [ ] Days to display (default = school week), custom week range
- [ ] Time grid from school; hide timestamps; hour range; reset lesson numbering
- [ ] Pinch zoom with persisted zoom level
- [ ] Pull to refresh + "last refreshed" label; cached-first, offline capable
- [ ] Jump to date / week picker
- [ ] Now indicator; past-day tint
- [ ] Lesson states: regular / irregular / cancelled / exam (+ past variants); substitutions count as irregular; optional "different background = irregular"; hide cancelled; online flag
- [ ] School subject colors (optional)
- [ ] Holidays, breaks, merged multi-hour lessons, side-by-side overlapping lessons
- [ ] Item styling: padding, radius, centered, bold, font sizes, light text
- [ ] **Teachers always shown** (fix BetterUntis bug)
- [ ] **P** Tap a day header → full-screen single-day view
- [ ] **P** Own absences in "My timetable" (pupils, parents' selected child): strip with the reason beside the covered lessons, excused / unexcused colours, tap for details; also in the lesson details

## Element browsing
- [ ] Drawer: personal timetable, browse classes/teachers/rooms/subjects (search + tabs), bookmarks (add/remove), messages / homework / exams / absences / office hours, free rooms, settings
- [ ] Drawer is customizable (pencil): choose which entries are shown directly (the rest under "More", by default Accessibility and What's new) and their order, per device; entries the account or school doesn't offer are left out
- [ ] Home-screen shortcut to an element (Android) / Quick Action (iOS) — **P**

## Lesson detail
- [ ] Pager across overlapping lessons; time, title + state suffix
- [ ] Chips for teachers/classes/rooms → open their timetable
- [ ] Lesson info text, online note, links, homework with due date, topic
- [~] Teacher-only: edit topic, absence check (branch `teacher`, 0.6.0 alphas; server calls unconfirmed) — see docs/TEACHER_FEATURES.md

## Info center
One screen per drawer entry (`/info/messages`, `/info/homework`, `/info/exams`, `/info/absences`, `/info/office-hours`; `/info` opens the messages).
- [ ] Messages of the day + inbox, attachments, clickable links
- [ ] Events: exams, homework
- [ ] Exams also come from the website's own list (type, text, rooms, teachers, your grade) when the school answers it; otherwise as before
- [ ] Absences with filter (only unexcused, reverse, time range: school year / 7 / 14 / 30 / 90 days)
- [ ] Parents: report an absence for a child (reason, from/until, note); endpoint assumed, see API.md
- [x] Pupils: report an absence for yourself, only where the school allows it (`canReportAbsence`, e.g. pupils of age); the school's answer is re-asked after 24 h and on pull-to-refresh (confirmed by a pupil allowed to, 2026-12-10)
- [x] Delete an absence you reported (with confirmation), parents and pupils, only where the school allows it (`canDelete`) (confirmed by a pupil allowed to, 2026-12-10)
- [ ] Office hours

## Free rooms
- [ ] Saved room list per profile; free for rest of day/week vs occupied, relative to a selectable hour

## Notifications & background
- [ ] Break notification: next lesson info (subject/room/teacher/class each None/Short/Long)
- [ ] Before-first-lesson notification (lead time, default 30 min); optional in multi-hour lessons
- [x] Background refresh (Android WorkManager, every 15 min in school hours; iOS BGTaskScheduler app refresh when iOS allows it, at most every 15 min, after the first unlock, plus start/resume; web while open)
- [x] Change notifications: substitutions, cancellations, room changes (today + N school days), new messages
- [x] Daily summary at a chosen time (today's changes and tests, own ones included); later changes notified at once
- [x] Reminders N days before tests and homework (school and own)
- [ ] Auto-mute during lessons — Android only (iOS has no API; use Focus filter / skip)
- [ ] Widgets (BetterUntis never shipped them) — **P**

## Settings
- [ ] General: language, double-back-to-exit (Android), week display options
- [ ] Styling: all item colors, reset colors, theme color / dynamic color, dark mode auto/light/dark, OLED black
- [ ] Timetable options (see above)
- [x] Notifications options (per account)
- [ ] About: version, repo, license (GPLv3), libraries
- [ ] Opt-in crash reporting (default **off**, unlike BetterUntis)
- [ ] **P** Backup/export & import of profiles + settings

## Localization
- [ ] English + German first; ARB-based so community translations are easy
