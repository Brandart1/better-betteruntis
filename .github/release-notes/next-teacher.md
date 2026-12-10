## New in this release

Teacher test build (branch `teacher`). Absences, lesson topic, previous topics and class register entries are confirmed with real teacher accounts. Room booking without a lesson and creating exams follow the WebUntis website's calls but are not yet confirmed; most other teacher calls now follow the official Untis app 6.8.1 — if something fails, please send the entries from the Debug screen.

### New
- **Teachers: who registered for your office hours**: Info center → Office hours → "Registrations for my office hours" lists the registrations by day with the time, who booked (name and pupils) and what they wrote. Uses the WebUntis website's call; not yet tried with a real teacher account, please report problems with the Debug log.
- **Booking office hours works more often** (parents and pupils): when a school doesn't accept the app's usual call for office hours, the app now uses the same calls as the WebUntis website to load the free times, book and cancel. Booking this way is not yet confirmed with a real account.
- **Grades** (teachers): "Grades" in the lesson details of your own lessons shows the pupils of the lesson with their grades. Add a grade at a pupil (exam type, mark, date, optional comment), or tap a grade to change or delete it. Only what the school allows is offered. Uses the WebUntis website's grade calls; not yet tried with a real teacher account, please report problems with the Debug log.
- **Book a room follows the WebUntis website**: the free rooms come from the school's room list (rooms that only need a reservation say "Needs confirmation"; if the school doesn't give that list, the app asks for free rooms as before), and the booking uses the website's own call. If your school only lets planners book this way, the app says so and you book on the WebUntis website. The booking has no "what for" note any more, because the call can't carry one. Not yet tried with a real teacher account; please report problems with the Debug log.
- **The lesson details only offer what the school allows for that lesson**: once its details are loaded, room buttons, Create exam, "Absences & lesson topic" and the edit buttons of the notes disappear when the server doesn't allow them. If the server doesn't say (or the call fails), everything stays visible like before. Room changes and notes now use the website's current call, with the older one as a fallback.
- **Creating exams follows the WebUntis website**: the exam types, rooms and pupils now come from the school for the lesson you pick, and an exam always belongs to one of your lessons. The Exams screen lists your exams from the school and lets you delete them (with a confirmation). Not yet tried with a real teacher account; please report problems with the Debug log.
- **Edit an exam and enter its grades**: in the Exams screen, the pencil edits an exam you may change (name, text, type, date, time, rooms), and the star opens the pupils' grades and notes (you can change them if the school lets you; the exam needs a grading scale, which you set on the WebUntis website). Leaving the grades with unsaved changes asks first. The demo account has both to try. Not yet tried with a real teacher account; please report problems with the Debug log.
- **From Saturday on, your timetable opens on the next week** (from v0.5.17-beta), and the Today button takes you there. Schools with Saturday lessons switch on Sunday.
- **Your absences in your own timetable** (from v0.5.16-beta): a coloured strip beside the lessons you missed, with the reason written on it (green = excused, red = unexcused). Tap the strip for the absence's details; the details of a lesson you missed list the absence too. Parents see the absences of the selected child.
- "What's new" has a GitHub button that opens the page with all releases (from v0.5.16-beta).
- iPhone / iPad: the update notice offers to open SideStore or AltStore (if you installed the app from our source) instead of linking to GitHub (from v0.5.14-beta).
- Web: while the app loads it shows a loading screen, and if it can't start (for example during an update) a message to come back in a few minutes, instead of a blank page (from v0.5.14-beta).
- **iPhone / iPad: AltStore and SideStore source** (from v0.5.12-beta): the beta app can be installed and updated from our source; the link is in the README.
- **Daily summary and reminders** (from v0.5.11-beta): at a time you choose, today's changes and tests in one notification (changes after that come right away; Android checks every 15 min in school hours); reminders N days before tests and homework; notification options sync per account.
- **Rooms can be favourites** too (from v0.5.10-beta): star a room in Browse timetables or on its timetable; synced like class and teacher favourites.
- With sync on, **favourite classes and teachers** sync too (from v0.5.9-beta), per WebUntis account.
- Absences (from v0.5.8-beta): each absence says **Whole day** or **Partial · n of m lessons**, from the timetable (cancelled lessons don't count), and **By subject** shows the attendance in each subject as a percentage with missed and unexcused lessons.
- **Favourite classes and teachers** in Browse timetables (from v0.5.7-beta): tap the star next to a class or teacher, or in the top bar of its timetable, and it is also shown at the top of its list under "Favourites" (it keeps its place in the list).
- Your own homework on a lesson, like your own exams; both also appear in the Info center marked “Custom”.
- Pupils and parents: the first time they open **Teachers** in the timetables menu, a notice asks them not to use teacher timetables to contact teachers in free periods and points to the office hours (once per device). Teacher accounts don't see it.
- Turning on sync checks for an existing sync first: you only confirm, or enter its passphrase.
- The login screen now says that BetterBetterUntis is independent and not affiliated with Untis GmbH.
- Teachers: tap a lesson in your own timetable → **Absences & lesson topic**. Tap pupils to mark them absent, enter the lesson topic ("Lehrstoff", at the top with its own heading and whether it's entered) and save; this also confirms the attendance check. Double lessons are saved for both periods.
- Teachers: **Class register** in the menu: today's lessons (upcoming ones too) and your past lessons of the last 7, 14 or 30 days, with whether the attendance check and the topic are done; filter by "Attendance missing", "Topic missing" or "Done".
- Teachers: **Previous topics** under the topic field: the topics of the course's last lessons; tap one to copy it.
- Teachers: **Class register entries** (Klassenbucheinträge) in the lesson screen: the lesson's entries and recent ones of the course, and **New entry** (a pupil or the whole class, reason, text).
- Teachers: **pupil photos** next to the names in "Absences & lesson topic" (initials when there is none); long press a pupil for a larger photo, "Hide pupil photos" in the top bar. The photos come with the pupil list from WebUntis. Photos stay in memory only, nothing is saved or synced.
- Teachers: **Absence summary** ("Summary" in "Absences & lesson topic"): how often the pupils were absent in this lesson, in this subject or in all subjects — per pupil (tap one for their absences) or for the whole class, with excused / unexcused / open lessons and late arrivals. School year so far, or a range you choose.
- Teachers: lessons a **substitute** held for you open read-only, with "Entered by substitute …" and what they entered; the Class register lists them as "Substituted by …" instead of missing, and their topics show up under "Previous topics". Lessons you substituted in yourself can be filled in as usual.
- Teachers: **rooms of your own lessons** in the lesson details: ⟳ replaces a room, × removes it, + adds another room — until the lesson starts. ⟳ and + list the rooms free during the whole lesson (double lessons too), the planned room first when it is free again. The timetable updates afterwards.
- Teachers: **Book a room** in the menu, without a lesson: date, from–to as times or lesson numbers, once, daily, weekly, every 2 weeks or every n days; only rooms free on every date are offered, and the booking is refused when you have a lesson then.
- **Free rooms** in Browse → Rooms: show only the rooms that are free during this lesson, the next lesson or a time you choose.
- Teachers: **Create exam** on a lesson (replaces "Mark as exam" for teachers): type (a list of the school's exam types), name, text, one or more periods of that day, room (free rooms only), classes and pupils. **Exams** in the menu lists your exams and has **New exam** (date, your subjects and classes, the matching periods).
- Teachers: **Add details** on your own lessons now saves the lesson info in WebUntis ("Info zur Stunde"), so pupils and colleagues see it too, instead of only on your device. Details you added before stay, marked "only on this device".
- Booking rooms, creating exams and saving lesson details are best guesses at the server calls and may fail at first — the error is shown, and the Debug screen then has what was sent and what the server answered; please send it.
- Teachers: lessons that **colleagues give in your classes and subjects** (their regular lessons and substitutions) now show faded in your timetable, with their name; tap one to see it (read-only). Lessons a substitute holds for you are faded too. Turn it off in Settings → "Colleagues' lessons of my classes".
- Teachers: a **supervision before the first lesson** (e.g. Gangaufsicht 7:40) now shows, also when another teacher's timetable couldn't be opened before; very short lessons show their name instead of a cut-off line.
- New **colours for supervisions and room bookings** (a booked room without a class) in Settings, with preview, fill or border.
- Teachers: **Create exam** and "Absences & lesson topic" are no longer offered for supervisions, an Aufsichtsstunde or anything else without a class; the exam editor doesn't pick them as periods either.
- Teachers: once a lesson has started (or is over), the room buttons (⟳ × +) and **Create exam** show greyed out instead of disappearing — the server seems to refuse both then. Try creating an exam on a future lesson.
- Teachers: **late arrival, leaving early, reason and note** per pupil in "Absences & lesson topic": the clock button next to a pupil sets the part of the lesson they were missing ("Arrived now" / "Left now" while the lesson runs, or any times), an absence reason and a note. Double lessons get the matching part in each period. Uses the official app's call for changing absences; if it fails, please send the Debug log.
- Teachers: lesson details now have **Notes for pupils** (the lesson info, as before) and **Notes for teachers**, which only teachers see and which you can edit right in the lesson sheet.
- Teachers: **Homework** in "Absences & lesson topic": add and edit the homework you give in a lesson (text, a remark only teachers see, due date — the next lesson of the course by default — and done). Homework can't be deleted in the app; remove it in WebUntis.
- Teachers: **Excuses** in the menu: the absences of your class for the last 14 days, a week, a month or the school year, filtered by open / not excused / excused; tap one to mark it excused or not excused with an excuse text.
- Teachers: **My class** for class teachers: open absences of your class (excuse them right there), the pupils absent most often, recent class register entries, and links to Excuses, the class timetable and the absence summary.
- Teachers: **Substitution requests** in the menu: requests asking you to cover a colleague's lesson (subject, class, time, room, whom you'd replace, state); accept or decline the open ones. Your timetable is refreshed after accepting. If your school doesn't use online substitution planning, the screen says so.
- Teachers: **My absences** in the menu: your absences with the affected lessons and who substitutes them; **Report absence** with a reason, from–until and a note for your substitute. Remove a mistaken report in WebUntis for now.
- Web test version: saving excuses and notes for teachers works there too now (the web relay forwards those requests).
- **Messages**: write new messages, reply, see your sent messages with their read confirmations, confirm reading when asked, and revoke a sent message. Who you can write to depends on your school's settings. Attachments aren't supported yet.
- **Notifications** (Settings → Notifications, per account, off by default): substitutions, cancellations and room changes in your timetable for today and the next school days, new messages and (teachers) new substitution requests — tapping one opens Substitution requests. Android also checks in the background about every 45 minutes; iOS checks when you open the app; in the browser they show inside the app. Everything stays on your device.
- Teachers: in "Absences & lesson topic" pupils show small badges: **birthday** (on the lesson's day), **class duties** (e.g. class speaker) and **exemptions** with their reason. If the school keeps a **seating plan** for the lesson, "Seating plan" shows the pupils at their seats — tap a seat to mark absent, long press for late arrival, reason or note. All of it comes from WebUntis' class register; schools that don't use it show nothing new.
- Parents and pupils: **book a time in an office hour** (Info center → Office hours → "Book a time"): pick a free slot, add a note for the teacher, and cancel it again under "Your booking". Uses the official app's calls; not tried with a real school yet — if it fails, please send the Debug log.
- Web test version for teachers (no sync): https://bbu-teacher-alpha.brandart1.workers.dev
- Demo school: log in as `teacher` to try the teacher features.

### Fixed
- High contrast: excused absences and other "done" marks are black and white like everything else, no longer green (from v0.5.17-beta).
- Going back from another timetable (or choosing My timetable) shows the week you were just looking at, and keeps day view or week view (from v0.5.14-beta and v0.5.15-beta).
- Opening a teacher's, class's or room's timetable (from a lesson or from Browse) shows the date you were looking at (and stays in day view), not today (from v0.5.13-beta).
- The Today button no longer stays greyed out on the wrong week when the app has been open for more than a week (from v0.5.13-beta).
- Web version: **reporting an absence** works (from v0.5.9-beta): the relay now carries the WebUntis website login, keeps nothing and logs nothing.
- Absences: "Partial · n of m lessons" no longer counts a lesson twice when the timetable lists it more than once at the same time (from v0.5.9-beta).
- Teachers: **Create exam** offers the school's own exam types again when the server gives them to the app, and then sends the type's id like the WebUntis website does (the server may refuse an exam with only a type name). Otherwise the types of existing exams are offered as before.
- Custom homework, exams and lesson notes: the hint under the text field (e.g. "Only for you, not sent to the school.") wraps onto a second line on small screens instead of being cut off with "…".
- Teachers: your own timetable shows the class (and room) of each lesson again instead of your own name.
- Teachers: removing the notes for pupils no longer removes the notes for teachers too.
- Teachers: if the school server refuses a request for its rate limit, it is repeated after a short wait, and the lesson screen asks for its data only once.
- The app is fast again: the request limit from the previous builds is gone, so every screen loads at full speed. Pupil photos also need fewer requests: after three photos in a row that don't load, the app stops asking for them.
- Teachers: the class register sends far fewer requests. Lessons read a moment ago (in the overview, the lesson, previous topics, homework) are reused for 2 minutes instead of asked for again, the overview no longer reloads its weeks each time you come back from a lesson, and pupil photos share one login and one pupil list instead of one per pupil. Saving, or pulling down in the Class register overview, always loads fresh.
- Teachers: "All subjects" in the absence summary explains that only the class teacher may see all of a class's absences, instead of "invalid user role".
- Teachers: creating an exam now sends what the WebUntis website sends.
- Teachers: changing a lesson's room back to the planned room now works (the app sent the planned room instead of the current one).

- Teachers: adding or removing a **room** of a lesson now uses the same call as the official Untis app (the whole room list is sent), so the change should no longer snap back after a while.
- Teachers: **class register entries** are now saved with the official app's call (one entry per pupil for the whole class), dated at the lesson.
- Teachers: **Absence summary → All subjects** now loads the class's absences the way the official app does.
- Teachers: **pupil photos** come from the school's pupil list only, without trying other addresses first.
- Teachers: **pupil photos** are now also loaded from the address WebUntis' own website uses for them, when the school's pupil list has none. After two pupils in a row without any photo, the app stops asking.
- Teachers: **Create exam**: type the exam type freely or tap one your school already uses (the app guessed a type list the server doesn't have).
- **Messages**: the list of whom you may write to, recipient groups and the search in custom filters now read the server's real field names (groups were sent without their id before).
- Teachers: **Report absence** now sends the school like the official app.

### Changed
- Messages are displayed with a well-tested HTML library instead of the app's own parser: headings, tables and nested lists look right now. Images in messages still aren't loaded (privacy); their description is shown instead.
- "What's new" and release notes use a standard Markdown library; two-factor login codes come from a standard TOTP library (same codes as before).
- Android: in-app updates are much faster (ota_update library instead of own installer code). Only downloads with a matching checksum get installed; Android asks for "Install unknown apps" itself when needed. Alpha builds are also offered newer alphas of their own version line.
- The version info at the bottom of the menu shows the alpha number ("alpha.3" instead of "alpha").
- Teachers: **Substitution requests** and **My absences** show only when your school offers them, as in the official app (WebUntis decides); the Settings switch “Online substitution planning” is gone. Notifications for requests follow that too.
- Timetables show changes of the timetable's own class, teacher or room: e.g. a teacher sees who substitutes them in their own timetable, a room's timetable shows a lesson moved to another room, and lessons shared by several classes list all of them.
- Includes everything from v0.5.2-beta (web version, optional encrypted sync, "What's new", keyboard navigation, Android in-app updater, large-text fixes).
- Exams in the Info center now also use the website's own exam list: exam type, text, rooms, teachers and your grade show up where the school provides them. (from main, next beta)
- Deleting an absence you reported is now only offered if the school allows it. (from main, next beta)
- Pupils can now report and delete their own absences where the school allows it (at some schools, pupils of age). (from main, next beta)
- Error messages from website functions no longer talk about absences when something else failed. (from main, next beta)
- Creating an exam failed with "bookedUser darf nicht null sein": the app now sends you as the person who booked it, like the website. Editing an exam records you as the last editor.
