// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get accessibilityContrastDark => 'White on black';

  @override
  String get accessibilityContrastDarkSubtitle =>
      'The whole app in white and black';

  @override
  String get accessibilityContrastLight => 'Black on white';

  @override
  String get accessibilityContrastLightSubtitle =>
      'The whole app in black and white';

  @override
  String get accessibilityContrastOff => 'Off';

  @override
  String get accessibilityContrastOffSubtitle => 'Normal colors';

  @override
  String get accessibilityDayView => 'Open on the day view';

  @override
  String get accessibilityDayViewSubtitle =>
      'Show today\'s lessons instead of the whole week';

  @override
  String get accessibilityDeviceLanguage => 'Device language';

  @override
  String get accessibilityHighContrast => 'High contrast';

  @override
  String get accessibilityLargeHeaders => 'Larger day headers';

  @override
  String get accessibilityLargeHeadersSubtitle =>
      'Bigger weekday and date; the day view spells them out';

  @override
  String get accessibilityReadAloud => 'Read aloud';

  @override
  String get accessibilitySpeakButton => 'Loudspeaker button';

  @override
  String get accessibilitySpeakButtonSubtitle =>
      'Reads the day\'s lessons with your device\'s voice';

  @override
  String get accessibilityTestVoice => 'Test the voice';

  @override
  String get accessibilityTestVoiceSample =>
      'First lesson: Maths with Ms Müller in room 101.';

  @override
  String get accessibilityTextSample =>
      'First lesson: Maths with Anna Müller in room R101';

  @override
  String get accessibilityTextSize => 'Text size';

  @override
  String get accessibilityTextSizeDefault => 'Default';

  @override
  String get accessibilityTextSizeLarge => 'Large';

  @override
  String get accessibilityTextSizeLarger => 'Larger';

  @override
  String get accessibilityTextSizeLargest => 'Largest';

  @override
  String get accessibilityTextSizeSmall => 'Small';

  @override
  String get accessibilityTimetable => 'Timetable';

  @override
  String get accessibilityTitle => 'Accessibility';

  @override
  String get accessibilityVoiceLanguage => 'Voice language';

  @override
  String get accessibilityVoiceLanguageSubtitle =>
      'Independent of the app language';

  @override
  String accessibilityVoiceSpeed(String percent) {
    return 'Voice speed · $percent';
  }

  @override
  String get accountsActive => 'Active';

  @override
  String get accountsAdd => 'Add account';

  @override
  String get accountsAddFirst => 'Add your first account';

  @override
  String get accountsAddSubtitle => 'Another person or another school';

  @override
  String get accountsChildLabel => 'My timetable shows';

  @override
  String get accountsLoadFailed => 'Couldn\'t load accounts.';

  @override
  String get accountsManage => 'Manage accounts';

  @override
  String get accountsManageEmpty => 'No accounts yet';

  @override
  String get accountsManageIntro =>
      'Add accounts from as many schools as you like. Tap one to switch to it.';

  @override
  String get accountsNoAccount => 'No account';

  @override
  String get accountsOptions => 'Account options';

  @override
  String get accountsProfileName => 'Profile name';

  @override
  String get accountsPublicTimetable => 'Public timetable';

  @override
  String get accountsRemove => 'Remove';

  @override
  String accountsRemoveBody(String account, String school) {
    return '$account at $school will be removed from this device, including its offline timetable. You can add it again anytime.';
  }

  @override
  String get accountsRemoveSyncNote =>
      'Your synced notes stay on the sync server. To delete them there, turn off sync for this account first.';

  @override
  String get accountsRemoveTitle => 'Remove account?';

  @override
  String get accountsRename => 'Rename';

  @override
  String accountsRenameHelper(String name) {
    return 'Leave empty to use \"$name\"';
  }

  @override
  String get accountsRenameTitle => 'Rename profile';

  @override
  String get accountsSave => 'Save';

  @override
  String get accountsSheetEmpty => 'No accounts yet.';

  @override
  String get accountsTapToAdd => 'Tap to add one';

  @override
  String get accountsTitle => 'Accounts';

  @override
  String get appUpdateAlreadyRunning => 'An update is already running.';

  @override
  String get appUpdateChecksumMismatch =>
      'The download is damaged (checksum mismatch).';

  @override
  String get appUpdateDownloadFailed =>
      'Download failed. Check your connection and try again.';

  @override
  String get appUpdateFailed => 'Update failed.';

  @override
  String appUpdateFailedDetail(String detail) {
    return 'Update failed: $detail.';
  }

  @override
  String get appUpdateInstallFailed => 'Installation failed.';

  @override
  String appUpdateInstallFailedDetail(String detail) {
    return 'Installation failed: $detail.';
  }

  @override
  String get appUpdateNoChecksum =>
      'This release has no checksum, so it can\'t be installed safely from the app. Download it from GitHub instead.';

  @override
  String get calendarAddToCalendar => 'Add to calendar';

  @override
  String get calendarChoiceHidden => '· turned off in calendar app';

  @override
  String calendarChoiceNew(String name) {
    return 'New calendar \"$name\"';
  }

  @override
  String get calendarChoiceSkip => 'Don\'t add';

  @override
  String get calendarChooseOne => 'Choose a calendar for at least one kind.';

  @override
  String calendarCountAdded(int count) {
    return '$count added';
  }

  @override
  String calendarCountRemoved(int count) {
    return '$count removed';
  }

  @override
  String calendarCountUpdated(int count) {
    return '$count updated';
  }

  @override
  String calendarDefaultName(String name, String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'regular': '$name – Timetable',
      'substitution': '$name – Substitutions',
      'exam': '$name – Exams',
      'cancelled': '$name – Cancelled',
      'other': '$name – Timetable',
    });
    return '$_temp0';
  }

  @override
  String calendarDeleteCount(int count) {
    return 'Delete ($count)';
  }

  @override
  String get calendarDeleteLocal => 'Delete calendars on this phone';

  @override
  String get calendarDeleteLocalBody =>
      'These calendars only exist on this phone. They are deleted with all their events. Syncs using them stop adding to them.';

  @override
  String get calendarDeleteLocalTitle => 'Delete calendars on this phone?';

  @override
  String calendarDeletedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deleted $count calendars.',
      one: 'Deleted 1 calendar.',
    );
    return '$_temp0';
  }

  @override
  String get calendarEmpty =>
      'No timetable is synced to your calendar yet.\n\nOpen a timetable, tap Export, choose \"Calendar (.ics)\" and then \"Add to calendar\".';

  @override
  String get calendarErrorAccountRemoved => 'The account was removed.';

  @override
  String get calendarErrorAppOnly => 'Calendars are only available in the app.';

  @override
  String calendarErrorCreateFailed(String name) {
    return 'Could not create the calendar \"$name\".';
  }

  @override
  String get calendarErrorLoadFailed => 'Could not load the timetable.';

  @override
  String get calendarErrorNoAccess =>
      'No calendar access. Allow it in the system settings.';

  @override
  String get calendarErrorNoConnection => 'No connection.';

  @override
  String calendarErrorOther(String error) {
    return 'Calendar error: $error';
  }

  @override
  String get calendarGoogleColours =>
      'Set the colours of Google calendars in Google Calendar. The app can only colour calendars it created itself.';

  @override
  String get calendarGoogleCreateButton => 'Create calendar on the web';

  @override
  String get calendarGoogleCreateOnWeb =>
      'For synced calendars, create them in Google Calendar on the web (this is not possible in the Google Calendar app), then come back and choose them below.';

  @override
  String get calendarGooglePhoneOnly =>
      '\"New calendar\" only creates a calendar on this phone. It is not synced to your Google account or other devices. Delete such calendars under Menu → Calendar sync → bin icon.';

  @override
  String get calendarGoogleSyncOn =>
      'Make sure sync is on: Google Calendar app → Settings → tap the calendar → Sync.';

  @override
  String get calendarGoogleTitle => 'Sync with your Google account';

  @override
  String get calendarGoogleWait =>
      'New calendars can take a long time to reach the phone. If one is missing, wait about 15 minutes and tap ↻ (Refresh) at the top. It should show up then.';

  @override
  String calendarIntro(String name) {
    return 'Lessons of $name are added to your calendar. Changes like substitutions and cancellations are updated whenever you open the app.';
  }

  @override
  String get calendarKeepUpToDate => 'Keep up to date';

  @override
  String get calendarKeepUpToDateHint =>
      'Update the calendar when the app is opened';

  @override
  String calendarLastSynced(String date) {
    return 'Last synced $date';
  }

  @override
  String get calendarManual => 'manual';

  @override
  String calendarNewHintAndroid(String account) {
    return 'A new calendar only exists on this phone (account \"$account\"). In Google Calendar, open the menu and turn it on under \"$account\" if it is not shown.';
  }

  @override
  String get calendarNewHintOther =>
      'New calendars are created in iCloud, or on this device without iCloud.';

  @override
  String get calendarNoLocal => 'There are no calendars on this phone.';

  @override
  String get calendarRefresh => 'Refresh calendars';

  @override
  String get calendarSaveAndSync => 'Save and sync';

  @override
  String calendarSavedGoogleHint(String counts, String account) {
    return '$counts. If the new calendars are missing in Google Calendar, turn on \"$account\" in its menu.';
  }

  @override
  String get calendarStateCancelled => 'Cancelled lessons';

  @override
  String get calendarStateExam => 'Exams';

  @override
  String get calendarStateRegular => 'Regular lessons';

  @override
  String get calendarStateSubstitution => 'Substitutions';

  @override
  String get calendarStopBody =>
      'Calendars created for this timetable are deleted. Lessons added to your own calendars are removed.';

  @override
  String get calendarStopSync => 'Stop sync';

  @override
  String get calendarStopTitle => 'Stop calendar sync?';

  @override
  String calendarStoppedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Stopped $count syncs without a calendar.',
      one: 'Stopped 1 sync without a calendar.',
    );
    return '$_temp0';
  }

  @override
  String get calendarSyncNow => 'Sync now';

  @override
  String calendarSyncedAt(String date) {
    return 'synced $date';
  }

  @override
  String get calendarTitle => 'Calendar sync';

  @override
  String get calendarUpToDate => 'Calendar is up to date';

  @override
  String calendarWeeks(int count) {
    return '$count weeks';
  }

  @override
  String get calendarWeeksAhead => 'Weeks ahead';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonClose => 'Close';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonDone => 'Done';

  @override
  String get commonOpen => 'Open';

  @override
  String get commonReset => 'Reset';

  @override
  String get commonTryAgain => 'Try again';

  @override
  String get exportAddToCalendar => 'Add to calendar';

  @override
  String get exportButton => 'Export';

  @override
  String exportCellReplaced(String status, String names) {
    return '$status (was $names)';
  }

  @override
  String get exportColorsSubtitle =>
      'Lesson colors from the timetable settings';

  @override
  String get exportColorsTitle => 'Include colors';

  @override
  String get exportColumnClasses => 'Classes';

  @override
  String get exportColumnDate => 'Date';

  @override
  String get exportColumnDay => 'Day';

  @override
  String get exportColumnEnd => 'End';

  @override
  String get exportColumnInfo => 'Info';

  @override
  String get exportColumnLesson => 'Lesson';

  @override
  String get exportColumnRooms => 'Rooms';

  @override
  String get exportColumnStart => 'Start';

  @override
  String get exportColumnStatus => 'Status';

  @override
  String get exportColumnSubject => 'Subject';

  @override
  String get exportColumnSubjectLong => 'Subject (long)';

  @override
  String get exportColumnTeachers => 'Teachers';

  @override
  String get exportDownloadIcs => 'Download .ics';

  @override
  String exportErrorFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String get exportErrorLoad => 'Could not load the timetable';

  @override
  String get exportErrorNoConnection =>
      'No connection – could not load the timetable.';

  @override
  String get exportErrorNoLessons => 'No lessons to export';

  @override
  String exportEventCancelled(String title) {
    return 'Cancelled: $title';
  }

  @override
  String exportEventClasses(String names) {
    return 'Classes: $names';
  }

  @override
  String exportEventExam(String title) {
    return 'Exam: $title';
  }

  @override
  String exportEventInsteadOf(String names) {
    return 'Instead of: $names';
  }

  @override
  String exportEventLessonNumbers(String numbers) {
    return 'Lesson $numbers';
  }

  @override
  String exportEventSubject(String subject) {
    return 'Subject: $subject';
  }

  @override
  String exportEventTeachers(String names) {
    return 'Teachers: $names';
  }

  @override
  String get exportEventUntitled => 'Lesson';

  @override
  String get exportFormatCalendar => 'Calendar (.ics)';

  @override
  String get exportIcsRegularHint =>
      'Weekly repeating events until the end of the school year, holidays left out.';

  @override
  String get exportIcsWeekHint =>
      'One event per lesson; cancelled lessons are marked as cancelled.';

  @override
  String get exportLandscapeSubtitle => 'A4, one page';

  @override
  String get exportLandscapeTitle => 'Landscape';

  @override
  String get exportNextWeek => 'Next week';

  @override
  String exportPdfFooter(String date) {
    return 'Exported with better-betteruntis · $date';
  }

  @override
  String get exportPickWeekHelp => 'Pick a day of the week';

  @override
  String get exportPreviousWeek => 'Previous week';

  @override
  String get exportProgressBuildingRegular => 'Building regular timetable…';

  @override
  String exportProgressCreating(String format) {
    return 'Creating $format…';
  }

  @override
  String get exportProgressDownloading => 'Downloading…';

  @override
  String get exportProgressExporting => 'Exporting…';

  @override
  String get exportProgressLoadingWeek => 'Loading week…';

  @override
  String exportProgressLoadingWeekOf(int current, int total) {
    return 'Loading week $current of $total…';
  }

  @override
  String get exportProgressPreparing => 'Preparing…';

  @override
  String get exportProgressSharing => 'Sharing…';

  @override
  String exportRegularHint(int weeks) {
    return 'The usual weekly timetable without substitutions or cancellations, derived from the next $weeks weeks.';
  }

  @override
  String get exportRegularTimetable => 'Regular timetable';

  @override
  String get exportSectionFormat => 'Format';

  @override
  String get exportSectionSeparator => 'Separator';

  @override
  String get exportSectionWhat => 'What';

  @override
  String get exportSeparatorComma => 'Comma ( , )';

  @override
  String get exportSeparatorSemicolon => 'Semicolon ( ; )';

  @override
  String get exportSheetLessons => 'Lessons';

  @override
  String get exportSheetTimetable => 'Timetable';

  @override
  String get exportSpecificWeek => 'Specific week';

  @override
  String get exportStatusCancelled => 'Cancelled';

  @override
  String get exportStatusExam => 'Exam';

  @override
  String get exportStatusRegular => 'Regular';

  @override
  String get exportStatusSubstitution => 'Substitution';

  @override
  String get exportTextSubtitle =>
      'Font sizes, bold subject and centering from the timetable settings';

  @override
  String get exportTextTitle => 'Use text settings';

  @override
  String get exportTitle => 'Export timetable';

  @override
  String get infocenterAbsence => 'Absence';

  @override
  String get infocenterAbsenceDeleted => 'Absence deleted';

  @override
  String get infocenterAbsenceReported => 'Absence reported';

  @override
  String get infocenterAbsencesBySubject => 'Absences by subject';

  @override
  String get infocenterAbsencesLoadFailed => 'Could not load absences';

  @override
  String get infocenterAllAbsences => 'All absences';

  @override
  String get infocenterAttachment => 'Attachment';

  @override
  String infocenterAttachmentsCount(int count) {
    return 'Attachments ($count)';
  }

  @override
  String get infocenterAttendanceAll => 'Attendance in all subjects';

  @override
  String get infocenterAttendanceExplained =>
      'Attendance is the share of lesson time you were there. Cancelled lessons don\'t count. A lesson counts as missed with any absence in it, also arriving late or leaving early.';

  @override
  String infocenterAttendanceValue(String percent) {
    return 'Attendance $percent';
  }

  @override
  String get infocenterBySubject => 'By subject';

  @override
  String get infocenterCannotChangeAbsence =>
      'The school doesn\'t let you change this absence anymore.';

  @override
  String get infocenterCheckConnection =>
      'Check your internet connection and try again.';

  @override
  String get infocenterCompleted => 'Completed';

  @override
  String get infocenterCustom => 'Custom';

  @override
  String get infocenterDelete => 'Delete';

  @override
  String get infocenterDeleteAbsence => 'Delete absence';

  @override
  String get infocenterDeleteAbsenceBody =>
      'It will be removed from WebUntis, so the school no longer sees it.';

  @override
  String get infocenterDeleteAbsenceTitle => 'Delete this absence?';

  @override
  String infocenterDeleteFailed(String error) {
    return 'Couldn\'t delete: $error';
  }

  @override
  String get infocenterDismiss => 'Dismiss';

  @override
  String get infocenterDone => 'Done';

  @override
  String infocenterDueOn(String date) {
    return 'Due $date';
  }

  @override
  String get infocenterDueToday => 'Due today';

  @override
  String get infocenterDueTomorrow => 'Due tomorrow';

  @override
  String get infocenterDuration => 'Duration';

  @override
  String get infocenterEditHomework => 'Edit homework';

  @override
  String get infocenterEnteredBy => 'Entered by';

  @override
  String get infocenterErrorNoConnection => 'No connection.';

  @override
  String get infocenterErrorNoRight =>
      'Your school doesn\'t allow this for your account.';

  @override
  String get infocenterErrorTimeout => 'The server didn\'t respond.';

  @override
  String infocenterErrorUnknown(String error) {
    return 'Something went wrong: $error';
  }

  @override
  String get infocenterExam => 'Exam';

  @override
  String get infocenterExamDetails => 'Exam details';

  @override
  String get infocenterExamsLoadFailed => 'Could not load exams';

  @override
  String get infocenterExamsPast => 'Past';

  @override
  String infocenterExamsPastCount(int count) {
    return 'Past ($count)';
  }

  @override
  String get infocenterExamsUpcoming => 'Upcoming';

  @override
  String get infocenterExcuse => 'Excuse';

  @override
  String infocenterExcuseValue(String status) {
    return 'Excuse: $status';
  }

  @override
  String get infocenterExcused => 'Excused';

  @override
  String infocenterGrade(String grade) {
    return 'Grade: $grade';
  }

  @override
  String get infocenterHasAttachments => 'Has attachments';

  @override
  String get infocenterHomeworkItem => 'Homework';

  @override
  String get infocenterHomeworkLoadFailed => 'Could not load homework';

  @override
  String get infocenterHomeworkNext2Weeks => 'Next 2 weeks';

  @override
  String get infocenterHomeworkPast4Weeks => 'Past 4 weeks';

  @override
  String get infocenterHomeworkThisWeek => 'This week';

  @override
  String infocenterHours(String hours) {
    return '$hours h';
  }

  @override
  String infocenterInDays(int count) {
    return 'in $count days';
  }

  @override
  String infocenterInWeeks(int count) {
    return 'in $count weeks';
  }

  @override
  String get infocenterInbox => 'Inbox';

  @override
  String get infocenterInboxEmpty => 'Your inbox is empty';

  @override
  String get infocenterInboxLoadFailed => 'Could not load the inbox';

  @override
  String get infocenterLastChangedBy => 'Last changed by';

  @override
  String infocenterLessonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lessons',
      one: '1 lesson',
    );
    return '$_temp0';
  }

  @override
  String get infocenterLinkOpenFailed => 'Couldn\'t open the link';

  @override
  String get infocenterLoading => 'Loading';

  @override
  String get infocenterMessage => 'Message';

  @override
  String get infocenterMessageLoadFailed => 'Could not load the message';

  @override
  String get infocenterMessagesOfTheDay => 'Messages of the day';

  @override
  String get infocenterMissedLessons => 'Missed lessons';

  @override
  String get infocenterMotdLoadFailed => 'Could not load messages of the day';

  @override
  String get infocenterNewestFirst => 'Newest first';

  @override
  String get infocenterNextDay => 'Next day';

  @override
  String get infocenterNo => 'No';

  @override
  String get infocenterNoAbsences => 'No absences';

  @override
  String get infocenterNoAbsencesInRange =>
      'Nothing recorded in this time range.';

  @override
  String get infocenterNoAccountMessage =>
      'Add an account to see its messages.';

  @override
  String get infocenterNoAccountTitle => 'No account';

  @override
  String get infocenterNoExamsNext8Weeks =>
      'Nothing scheduled in the next 8 weeks.';

  @override
  String get infocenterNoHomework => 'No homework';

  @override
  String get infocenterNoHomeworkCheer => 'No homework 🎉';

  @override
  String get infocenterNoHomeworkPast4Weeks =>
      'No homework in the past four weeks.';

  @override
  String get infocenterNoLessonsInRange => 'No lessons in this time range';

  @override
  String get infocenterNoMatches => 'No matches';

  @override
  String get infocenterNoMatchesMessage =>
      'No teacher or room matches your search.';

  @override
  String get infocenterNoMessagesOnDay => 'No messages on this day';

  @override
  String get infocenterNoMessagesToday => 'No messages today';

  @override
  String get infocenterNoOfficeHours => 'No office hours';

  @override
  String get infocenterNoOfficeHoursAll => 'None in the next two weeks.';

  @override
  String get infocenterNoOfficeHoursForClass =>
      'None for your class in the next two weeks.';

  @override
  String get infocenterNoPastExams => 'No exams in the past 8 weeks.';

  @override
  String get infocenterNoSubject => '(No subject)';

  @override
  String get infocenterNoUnexcusedAbsences => 'No unexcused absences';

  @override
  String get infocenterNoUpcomingExams => 'No upcoming exams';

  @override
  String get infocenterNotAvailableMessage =>
      'Your school doesn\'t offer this for your account.';

  @override
  String get infocenterNotAvailableTitle => 'Not available';

  @override
  String get infocenterNotCompleted => 'Not completed';

  @override
  String get infocenterNote => 'Note';

  @override
  String get infocenterNothingDueNext2Weeks =>
      'Nothing is due in the next two weeks.';

  @override
  String get infocenterNothingDueThisWeek => 'Nothing is due this week.';

  @override
  String get infocenterOfficeHoursLoadFailed => 'Could not load office hours';

  @override
  String get infocenterOldestFirst => 'Oldest first';

  @override
  String get infocenterOnlyMyClass => 'Only my class';

  @override
  String get infocenterOnlyUnexcused => 'Only unexcused';

  @override
  String get infocenterOverdue => 'Overdue';

  @override
  String infocenterPartialDay(int affected, int lessons) {
    String _temp0 = intl.Intl.pluralLogic(
      lessons,
      locale: localeName,
      other: 'Partial · $affected of $lessons lessons',
      one: 'Partial · $affected of 1 lesson',
    );
    return '$_temp0';
  }

  @override
  String get infocenterPastExamsLoadFailed => 'Could not load past exams';

  @override
  String get infocenterPatternDay => 'EEE, d MMM';

  @override
  String get infocenterPatternDayMonth => 'd MMM';

  @override
  String get infocenterPatternDayMonthYear => 'd MMM yyyy';

  @override
  String get infocenterPatternDayStamp => 'EEE, d MMM yyyy, HH:mm';

  @override
  String get infocenterPatternDayYear => 'EEE, d MMM yyyy';

  @override
  String get infocenterPatternStamp => 'd MMM yyyy, HH:mm';

  @override
  String infocenterPercent(String value) {
    return '$value %';
  }

  @override
  String get infocenterPreviousDay => 'Previous day';

  @override
  String infocenterRangeDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get infocenterRangeSchoolYear => 'School year';

  @override
  String infocenterRangeUpToToday(String range) {
    return '$range, up to today';
  }

  @override
  String get infocenterReason => 'Reason';

  @override
  String get infocenterRecordLoadFailed =>
      'Couldn\'t load who entered this absence.';

  @override
  String get infocenterRegistered => 'Registered';

  @override
  String get infocenterRegistrationPossible => 'Registration possible';

  @override
  String get infocenterReportAbsence => 'Report absence';

  @override
  String get infocenterReportBlocked =>
      'Your school doesn\'t allow reporting absences for this account. Please contact the school directly.';

  @override
  String get infocenterReportChild => 'Child';

  @override
  String get infocenterReportChooseChild => 'Choose a child.';

  @override
  String get infocenterReportChooseReason => 'Choose a reason.';

  @override
  String get infocenterReportEndBeforeStart =>
      'The end must be after the start.';

  @override
  String get infocenterReportErrorNoRight =>
      'Your school doesn\'t allow reporting absences for this account.';

  @override
  String get infocenterReportErrorOffline =>
      'No connection. Please try again when online.';

  @override
  String get infocenterReportErrorTimeout =>
      'The server didn\'t respond. Please try again.';

  @override
  String get infocenterReportFooter =>
      'The school sees the absence right away; whether it is excused is decided by the school.';

  @override
  String get infocenterReportFrom => 'From';

  @override
  String get infocenterReportNoReasons =>
      'The school offers no absence reasons; the absence is sent without one.';

  @override
  String get infocenterReportNoteHint => 'e.g. ill with a fever';

  @override
  String get infocenterReportNoteLabel => 'Note (optional)';

  @override
  String infocenterReportNoteTooLong(int max) {
    return 'The note is too long (max. $max characters).';
  }

  @override
  String infocenterReportReasonsFailed(String error) {
    return 'Could not load the absence reasons: $error';
  }

  @override
  String infocenterReportReasonsNotice(String notice) {
    return 'Reasons from the school data are shown ($notice).';
  }

  @override
  String get infocenterReportSend => 'Send';

  @override
  String get infocenterReportTooLong => 'An absence can last at most a year.';

  @override
  String get infocenterReportUntil => 'Until';

  @override
  String get infocenterReportWholeDay => 'Whole school day';

  @override
  String get infocenterRetry => 'Retry';

  @override
  String get infocenterSearchTeachersRooms => 'Search teachers or rooms';

  @override
  String infocenterShowingSavedData(String error) {
    return '$error Showing saved data.';
  }

  @override
  String get infocenterStatus => 'Status';

  @override
  String infocenterSubjectMissed(int missed, int lessons) {
    return 'Missed $missed of $lessons lessons';
  }

  @override
  String infocenterSubjectNoAbsences(int lessons) {
    String _temp0 = intl.Intl.pluralLogic(
      lessons,
      locale: localeName,
      other: 'No absences · $lessons lessons',
      one: 'No absences · 1 lesson',
    );
    return '$_temp0';
  }

  @override
  String infocenterSubjectUnexcused(int count) {
    return '$count unexcused';
  }

  @override
  String get infocenterSummaryAbsences => 'Absences';

  @override
  String get infocenterSummaryTotal => 'Total';

  @override
  String get infocenterTabAbsences => 'Absences';

  @override
  String get infocenterTabExams => 'Exams';

  @override
  String get infocenterTabHomework => 'Homework';

  @override
  String get infocenterTabMessages => 'Messages';

  @override
  String get infocenterTabOfficeHours => 'Office hours';

  @override
  String get infocenterTeacher => 'Teacher';

  @override
  String get infocenterTimeRange => 'Time range';

  @override
  String get infocenterTimetableLoadFailed => 'Could not load the timetable';

  @override
  String get infocenterTimetableNeeded =>
      'The lessons are needed to work out the attendance.';

  @override
  String get infocenterToday => 'Today';

  @override
  String get infocenterTomorrow => 'Tomorrow';

  @override
  String get infocenterUnexcused => 'Unexcused';

  @override
  String get infocenterUnknownSender => 'Unknown sender';

  @override
  String get infocenterUpcoming => 'Upcoming';

  @override
  String infocenterUserParent(String user) {
    return 'Parent ($user)';
  }

  @override
  String infocenterUserTeacher(String user) {
    return 'Teacher ($user)';
  }

  @override
  String get infocenterUserYou => 'You';

  @override
  String infocenterWasDueOn(String date) {
    return 'Was due $date';
  }

  @override
  String get infocenterWasDueYesterday => 'Was due yesterday';

  @override
  String get infocenterWhen => 'When';

  @override
  String get infocenterWholeDay => 'Whole day';

  @override
  String get infocenterYes => 'Yes';

  @override
  String get infocenterYesterday => 'Yesterday';

  @override
  String get infocenterYourHomework => 'Your homework';

  @override
  String get loginAccountNotSaved =>
      'Logged in, but the account couldn\'t be saved on this device. Please try again.';

  @override
  String get loginAddAnotherBody =>
      'Same school or a different one — switch between them anytime.';

  @override
  String get loginAddAnotherTitle => 'Add another account';

  @override
  String get loginAdvanced => 'Advanced';

  @override
  String loginAlreadyAddedBody(String account, String school) {
    return '$account at $school is already on this device.';
  }

  @override
  String get loginAlreadyAddedTitle => 'Already added';

  @override
  String get loginAnonymous => 'Log in anonymously';

  @override
  String get loginAnonymousBody =>
      'View the school\'s public timetable without an account (if your school allows it).';

  @override
  String get loginChangeSchool => 'Change';

  @override
  String get loginClearSearch => 'Clear';

  @override
  String loginDemoUnavailable(String message) {
    return 'The demo isn\'t available right now. $message';
  }

  @override
  String get loginDisclaimer =>
      'BetterBetterUntis is an independent app. It is not affiliated with, endorsed by or connected to Untis GmbH in any way. WebUntis is a trademark of Untis GmbH.';

  @override
  String get loginEnterManually => 'Enter details manually';

  @override
  String get loginErrorClientTime =>
      'Your device clock seems off. Turn on automatic date & time in your device settings, then try again.';

  @override
  String get loginErrorGeneric => 'Something went wrong. Please try again.';

  @override
  String get loginErrorLocked =>
      'This account is temporarily locked after too many attempts. Wait a bit, then try again.';

  @override
  String get loginErrorNetwork =>
      'Couldn\'t reach the server. Check your internet connection and try again.';

  @override
  String get loginErrorNoPublicAccess =>
      'This school doesn\'t offer a public timetable. Log in with your own account instead.';

  @override
  String get loginErrorNoRight =>
      'Your account isn\'t allowed to use the mobile app. Ask your school\'s WebUntis admin.';

  @override
  String loginErrorOther(String code, String message) {
    return 'Login failed ($code). $message';
  }

  @override
  String get loginErrorPassword =>
      'That username and password don\'t match. Check them and try again.';

  @override
  String get loginErrorSchool =>
      'We couldn\'t find that school on the server. Check the school name.';

  @override
  String get loginErrorTimeout =>
      'The server didn\'t answer in time. If you just mistyped your password, Untis may be slowing down repeated attempts. Wait a minute, check your password, and try again.';

  @override
  String get loginErrorTooManyResults =>
      'Too many schools match. Be more specific.';

  @override
  String get loginErrorTwoFactor => 'This account needs a two-factor code.';

  @override
  String get loginFindSchoolBody =>
      'Type its name or city, e.g. \"Goethe Gymnasium Berlin\". Add as many schools and accounts as you like.';

  @override
  String get loginFindSchoolTitle => 'Find your school';

  @override
  String get loginFormManualTitle => 'Enter details';

  @override
  String get loginHidePassword => 'Hide password';

  @override
  String get loginIdAustriaIntro =>
      'Untis apps can\'t log in with ID Austria directly. Instead, log in once on the web and scan the code WebUntis shows you.';

  @override
  String get loginIdAustriaIntroNote =>
      'Easiest on a computer or a second device, so you can scan the screen with this phone.';

  @override
  String get loginIdAustriaOpenPortal => 'Open bildung.gv.at';

  @override
  String get loginIdAustriaRequired =>
      'My school requires parents\' accounts to log in with ID Austria';

  @override
  String get loginIdAustriaStep1Body =>
      'Open bildung.gv.at in a browser, choose \"Login\" and sign in with ID Austria.';

  @override
  String get loginIdAustriaStep1Title =>
      'Log in to bildung.gv.at with ID Austria';

  @override
  String get loginIdAustriaStep2Body =>
      'In the portal, open your child\'s school\'s WebUntis (the WebUntis tile or link).';

  @override
  String get loginIdAustriaStep2Title => 'Open WebUntis';

  @override
  String get loginIdAustriaStep3Body =>
      'In WebUntis, click your name / profile picture to open your profile, then the tab \"Freigaben\" (Sharing). Next to \"Zugriff über Untis Mobile\" (Access via Untis Mobile) click \"Anzeigen\" (Display).';

  @override
  String get loginIdAustriaStep3Title => 'Show the QR code';

  @override
  String get loginIdAustriaStep4Body =>
      'Tap the button below and point the camera at the code. If WebUntis is open on this phone, use \"Paste link instead\" on the scanner screen.';

  @override
  String get loginIdAustriaStep4Title => 'Scan it with this app';

  @override
  String get loginIdAustriaTitle => 'Log in with ID Austria';

  @override
  String get loginLogIn => 'Log in';

  @override
  String loginNoSchoolsBody(String query) {
    return 'Nothing matches \"$query\". Check the spelling, try the city, or scan the QR code from your WebUntis profile.';
  }

  @override
  String get loginNoSchoolsTitle => 'No schools found';

  @override
  String get loginNotListed => 'Not listed? Enter details manually';

  @override
  String get loginOk => 'OK';

  @override
  String get loginOr => 'or';

  @override
  String get loginPassword => 'Password';

  @override
  String get loginPasswordEmpty => 'Enter your password';

  @override
  String get loginPasswordNote =>
      'Your password is only used to sign in and is never stored. The app keeps a secure key on this device.';

  @override
  String get loginProfileName => 'Profile name (optional)';

  @override
  String get loginProfileNameHelper =>
      'Shown in the account switcher, e.g. \"Me\" or \"Little sister\"';

  @override
  String get loginQrCameraDenied =>
      'Camera access is off. Allow it in Settings, or paste the link instead.';

  @override
  String get loginQrCameraFailed =>
      'The camera couldn\'t start. You can paste the link instead.';

  @override
  String get loginQrFlashlight => 'Flashlight';

  @override
  String get loginQrInstructions =>
      'Open WebUntis in a browser, go to your profile → \"Data access\" and point the camera at the QR code.';

  @override
  String get loginQrInvalid =>
      'That\'s not a WebUntis login code. In WebUntis, open your profile → \"Data access\" to show the right one.';

  @override
  String get loginQrPasteLink => 'Paste link instead';

  @override
  String get loginQrPasteTitle => 'Paste login link';

  @override
  String loginQrSchoolNotFound(String school) {
    return 'The school \"$school\" from this code couldn\'t be found.';
  }

  @override
  String get loginQrSigningIn => 'Signing in…';

  @override
  String get loginQrTip =>
      'Tip: in WebUntis on the web, open your profile → \"Freigaben\" (Sharing) to show a login QR code.';

  @override
  String get loginQrUseLink => 'Use link';

  @override
  String get loginRetry => 'Retry';

  @override
  String get loginScanQr => 'Scan QR code';

  @override
  String get loginSchoolField => 'School name or ID';

  @override
  String get loginSchoolFieldEmpty => 'Enter your school';

  @override
  String get loginSchoolFieldHelper =>
      'As shown on your WebUntis login page, e.g. \"gym-musterstadt\"';

  @override
  String loginSchoolNotFound(String name) {
    return 'We couldn\'t find a school called \"$name\". Use the exact school name from the WebUntis login page, or set the server under Advanced.';
  }

  @override
  String get loginSearchFailed => 'Couldn\'t search';

  @override
  String get loginSearchHint => 'School name or city';

  @override
  String get loginSearching => 'Searching schools…';

  @override
  String get loginServer => 'Server';

  @override
  String get loginServerHelper =>
      'Only change this if your school uses its own server.';

  @override
  String get loginServerHelperManual => 'Optional. Skips the school lookup.';

  @override
  String get loginServerInvalid => 'That doesn\'t look like a server address';

  @override
  String get loginShowPassword => 'Show password';

  @override
  String loginSignedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get loginSwitchToIt => 'Switch to it';

  @override
  String get loginTagline =>
      'Your timetable — fast, clear and available offline.';

  @override
  String get loginTooManyBody =>
      'Lots of schools match. Add the city or more of the name, e.g. \"Humboldt Köln\".';

  @override
  String get loginTooManyTitle => 'Too many results — be more specific';

  @override
  String get loginTryDemo => 'Try the demo';

  @override
  String get loginTwoFactorBody =>
      'Your account is protected with two-factor authentication. Enter the 6-digit code from your authenticator app.';

  @override
  String get loginTwoFactorTitle => 'Two-factor code';

  @override
  String get loginTwoFactorVerify => 'Verify';

  @override
  String get loginTwoFactorWrongCode =>
      'That code didn\'t work. Codes change every 30 seconds — try the current one.';

  @override
  String get loginUsername => 'Username';

  @override
  String get loginUsernameEmpty => 'Enter your username';

  @override
  String get loginWelcomeTo => 'Welcome to';

  @override
  String notificationsAsPlanned(String lesson) {
    return '$lesson takes place as planned';
  }

  @override
  String get notificationsAsPlannedBody => 'Your timetable is as planned.';

  @override
  String notificationsCancelled(String lesson) {
    return '$lesson cancelled';
  }

  @override
  String notificationsChangeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes',
      one: '1 change',
    );
    return '$_temp0';
  }

  @override
  String notificationsChanged(String lesson) {
    return '$lesson changed';
  }

  @override
  String get notificationsChannelChanges => 'Changes';

  @override
  String get notificationsChannelChangesDescription =>
      'Substitutions, cancellations, room changes and new messages';

  @override
  String get notificationsChannelDaily => 'Daily summary and reminders';

  @override
  String get notificationsChannelDailyDescription =>
      'Today\'s changes and tests, and reminders about tests and homework, at the time you chose';

  @override
  String get notificationsComingUp => 'Coming up';

  @override
  String get notificationsElementClass => 'class';

  @override
  String notificationsElementRemoved(String element, String name) {
    return 'no $element $name';
  }

  @override
  String get notificationsElementRoom => 'room';

  @override
  String get notificationsElementSubject => 'subject';

  @override
  String get notificationsElementTeacher => 'teacher';

  @override
  String notificationsExtraLesson(String lesson, String details) {
    return '$lesson: extra lesson ($details)';
  }

  @override
  String get notificationsHomework => 'Homework';

  @override
  String get notificationsLesson => 'Lesson';

  @override
  String notificationsMessagesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new messages',
      one: 'New message',
    );
    return '$_temp0';
  }

  @override
  String notificationsMore(int count) {
    return '+$count more';
  }

  @override
  String get notificationsNoChanges => 'no changes';

  @override
  String get notificationsNoSubject => '(no subject)';

  @override
  String notificationsOwn(String label) {
    return '$label (own)';
  }

  @override
  String notificationsReminderHomework(String day, String label) {
    return 'Homework for $day: $label';
  }

  @override
  String notificationsReminderTest(String day, String time, String label) {
    return 'Test $day $time: $label';
  }

  @override
  String notificationsSummaryTest(String time, String label) {
    return 'Test $time: $label';
  }

  @override
  String get notificationsTest => 'Test';

  @override
  String notificationsTestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tests',
      one: '1 test',
    );
    return '$_temp0';
  }

  @override
  String notificationsTimetableTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Timetable changes',
      one: 'Timetable change',
    );
    return '$_temp0';
  }

  @override
  String get settingsBoldSubject => 'Bold subject';

  @override
  String get settingsCenterText => 'Center text';

  @override
  String get settingsCenterTextHint =>
      'Center lesson text horizontally and vertically';

  @override
  String get settingsDetailSize => 'Teacher & room size';

  @override
  String get settingsKindCancelled => 'Cancelled';

  @override
  String get settingsKindExam => 'Exam';

  @override
  String settingsKindLessons(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'regular': 'Regular lessons',
      'irregular': 'Substitution lessons',
      'cancelled': 'Cancelled lessons',
      'exam': 'Exam lessons',
      'other': 'Lessons',
    });
    return '$_temp0';
  }

  @override
  String get settingsKindRegular => 'Regular';

  @override
  String settingsKindResetColor(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'regular': 'Reset regular color',
      'irregular': 'Reset substitution color',
      'cancelled': 'Reset cancelled color',
      'exam': 'Reset exam color',
      'other': 'Reset color',
    });
    return '$_temp0';
  }

  @override
  String get settingsKindSchoolColor => 'School color';

  @override
  String get settingsKindSubstitution => 'Substitution';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageBrowser => 'Browser language';

  @override
  String get settingsLanguageSynced =>
      'With sync on, your other web versions use it too.';

  @override
  String get settingsModeBorder => 'Border';

  @override
  String get settingsModeBorderTooltip => 'Color only the border';

  @override
  String get settingsModeFill => 'Fill';

  @override
  String get settingsModeFillTooltip => 'Color the whole lesson';

  @override
  String get settingsNotifDailySummary => 'Daily summary';

  @override
  String settingsNotifDailySummaryHint(String time) {
    return 'Today\'s changes and tests (also your own) at $time. Changes found after that are notified right away.';
  }

  @override
  String get settingsNotifDaysAhead => 'Days ahead';

  @override
  String settingsNotifDaysAheadValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Today and the next $count school days',
      one: 'Today and the next school day',
      zero: 'Today only',
    );
    return '$_temp0';
  }

  @override
  String get settingsNotifEnabled => 'Notify about changes';

  @override
  String get settingsNotifEnabledHint =>
      'Changes, new messages, the daily summary and reminders';

  @override
  String get settingsNotifEveryDay => 'Every day';

  @override
  String get settingsNotifExactTime => 'Allow exact time';

  @override
  String get settingsNotifExactTimeHint =>
      'Without “Alarms & reminders”, Android shows the daily notifications some minutes late.';

  @override
  String settingsNotifForAccount(String account) {
    return 'For $account';
  }

  @override
  String get settingsNotifHomework => 'Homework';

  @override
  String get settingsNotifHowAndroid =>
      'The app checks when you open it, every 15 minutes while it is open, and in the background every 15 minutes on school days from an hour before the daily time until 18:00, else about every 45 minutes (Android decides the exact time, e.g. later in battery saver).';

  @override
  String get settingsNotifHowForeground =>
      'The app checks when you open it and every 15 minutes while it is open. The daily notifications come at their time also when the app is closed, with what the app knew when it last checked; changes are only found while the app is open.';

  @override
  String get settingsNotifHowIos =>
      'The app checks when you open it, every 15 minutes while it is open, and in the background when iOS lets it: at most every 15 minutes, usually less often (iOS decides, depending on how often you use the app). Background checks need Background App Refresh, don\'t run after you swipe the app away, and only start once the phone has been unlocked after turning it on.';

  @override
  String get settingsNotifHowWeb =>
      'In the browser, changes are shown inside the app while it is open (no notifications while the page is closed).';

  @override
  String get settingsNotifMessages => 'New messages';

  @override
  String get settingsNotifMessagesHint => 'Unread messages in the inbox';

  @override
  String get settingsNotifNoAccount => 'No account selected';

  @override
  String get settingsNotifNotAllowed =>
      'Notifications are not allowed for this app. Allow them in the system settings, then turn them on here.';

  @override
  String get settingsNotifOff => 'Off';

  @override
  String get settingsNotifPrivacy =>
      'Everything stays on this device: the app asks WebUntis itself with your login, nothing goes through another server. Each change is notified once; the first check only remembers what is there already. With sync on, these options (not the switch at the top) reach your other devices.';

  @override
  String settingsNotifReminder(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days before',
      one: '1 day before',
    );
    return '$_temp0';
  }

  @override
  String get settingsNotifSummaryWebNote =>
      'In the browser, the summary shows when the app is open at or after that time.';

  @override
  String get settingsNotifTests => 'Tests';

  @override
  String get settingsNotifTime => 'Time';

  @override
  String get settingsNotifTimeHint => 'Of the summary and the reminders';

  @override
  String get settingsNotifTimePickerTitle => 'Daily notifications at';

  @override
  String get settingsNotifTimetable => 'Timetable changes';

  @override
  String get settingsNotifTimetableHint => 'In your own timetable';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotificationsOffHint =>
      'Substitutions, cancellations, new messages';

  @override
  String get settingsNotificationsOn => 'On';

  @override
  String get settingsPickerHexError => 'Use #RGB, #RRGGBB or #AARRGGBB';

  @override
  String get settingsPickerHexLabel => 'Hex code';

  @override
  String get settingsPickerHue => 'Hue';

  @override
  String get settingsPickerResetToDefault => 'Reset to default';

  @override
  String settingsPickerSwatch(String hex) {
    return 'Color $hex';
  }

  @override
  String get settingsPreview => 'Preview';

  @override
  String get settingsResetAll => 'Reset all';

  @override
  String get settingsResetDone => 'Settings reset';

  @override
  String get settingsSchoolColors => 'School colors';

  @override
  String get settingsSchoolColorsHint =>
      'Use the subject colors set by your school for regular lessons and substitutions';

  @override
  String get settingsSectionLessonColors => 'Lesson colors';

  @override
  String get settingsSectionLessons => 'Lessons';

  @override
  String get settingsSectionText => 'Text';

  @override
  String get settingsShowCancelled => 'Show cancelled lessons';

  @override
  String get settingsSubjectColorDefault => 'Default';

  @override
  String get settingsSubjectColors => 'Subject colors';

  @override
  String settingsSubjectColorsCount(int count) {
    return '$count custom';
  }

  @override
  String get settingsSubjectColorsEmpty =>
      'No subjects known yet. Open a timetable first.';

  @override
  String get settingsSubjectColorsHint => 'Own colors for single subjects';

  @override
  String get settingsSubjectColorsResetDone => 'Subject colors reset';

  @override
  String get settingsSubjectColorsSearch => 'Search subjects';

  @override
  String settingsSubjectResetColor(String subject) {
    return 'Reset $subject color';
  }

  @override
  String get settingsSubjectSize => 'Subject size';

  @override
  String get settingsThemeDefault => 'Theme default';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsUndo => 'Undo';

  @override
  String get shellAccessibility => 'Accessibility';

  @override
  String get shellBrowseAddFavourite => 'Add to favourites';

  @override
  String get shellBrowseAllClasses => 'All classes';

  @override
  String get shellBrowseAllRooms => 'All rooms';

  @override
  String get shellBrowseAllTeachers => 'All teachers';

  @override
  String get shellBrowseBuiltFromClasses =>
      'Built from class timetables — may miss lessons without a class.';

  @override
  String get shellBrowseClasses => 'Classes';

  @override
  String get shellBrowseDiscoverHint =>
      'Teachers aren\'t shared with students at your school. Scan all class timetables of this week to find them.';

  @override
  String get shellBrowseFavourites => 'Favourites';

  @override
  String get shellBrowseListEmpty =>
      'Nothing here — your school may not share this list.';

  @override
  String get shellBrowseNoConnection => 'No connection. Try again later.';

  @override
  String get shellBrowseNothingYet => 'Nothing here yet.';

  @override
  String get shellBrowseRemoveFavourite => 'Remove from favourites';

  @override
  String get shellBrowseRooms => 'Rooms';

  @override
  String get shellBrowseScan => 'Scan classes';

  @override
  String get shellBrowseScanAgain => 'Scan again';

  @override
  String shellBrowseScanFailed(String message) {
    return 'Scan failed: $message';
  }

  @override
  String get shellBrowseScanning => 'Scanning classes…';

  @override
  String shellBrowseScanningProgress(int done, int total) {
    return 'Scanning $done / $total classes…';
  }

  @override
  String get shellBrowseSearchHint => 'Search classes, teachers, rooms';

  @override
  String get shellBrowseTeachers => 'Teachers';

  @override
  String get shellBrowseTimetables => 'Browse timetables';

  @override
  String get shellBrowseTimetablesSubtitle => 'Classes, teachers, rooms';

  @override
  String get shellCalendarSync => 'Calendar sync';

  @override
  String get shellDebugRawApi => 'Debug: raw API data';

  @override
  String shellDragToMove(String item) {
    return 'Drag to move $item';
  }

  @override
  String get shellEditMenu => 'Edit menu';

  @override
  String get shellEditMenuHint =>
      'Choose what the menu shows. The others are under \"More\". Drag to reorder.';

  @override
  String get shellGetApp => 'Get the app';

  @override
  String get shellGetAppSubtitle => 'Android and iOS';

  @override
  String get shellManageAccounts => 'Manage accounts';

  @override
  String get shellMore => 'More';

  @override
  String get shellMyTimetable => 'My timetable';

  @override
  String get shellSettings => 'Settings';

  @override
  String get shellSync => 'Sync';

  @override
  String get shellSyncSubtitle => 'Notes on all your devices';

  @override
  String get shellTeacherNoticeIntro =>
      'This app can show teachers\' timetables. Please don\'t use them to find a free period to call or visit a teacher: that time belongs to their work.';

  @override
  String get shellTeacherNoticeNotFree =>
      'A period that looks free often isn\'t: hall duty (Gangaufsicht), on-call duty, meetings and other school tasks usually don\'t appear in the timetable because of the way timetables are generated.';

  @override
  String get shellTeacherNoticeOfficeHours =>
      'To talk to a teacher, use their office hours (side menu → Office hours) or contact them through the school.';

  @override
  String get shellTeacherNoticeOpenOfficeHours => 'Open office hours';

  @override
  String get shellTeacherNoticePromise =>
      'I won\'t use teacher timetables to contact teachers in their free periods.';

  @override
  String get shellTeacherNoticeTitle => 'About teacher timetables';

  @override
  String get shellUnderMore => 'Under \"More\"';

  @override
  String get shellUpdateDownloading => 'Downloading…';

  @override
  String shellUpdateDownloadingPercent(int percent) {
    return 'Downloading… $percent %';
  }

  @override
  String shellUpdateErrorGitHub(String error) {
    return '$error You can also download it from GitHub.';
  }

  @override
  String get shellUpdateFailed => 'Update failed.';

  @override
  String get shellUpdateInstalling =>
      'Installing… Confirm in the system dialog. If Android says this app may not install unknown apps, allow it in the settings it offers, then tap Update now again.';

  @override
  String get shellUpdateLater => 'Later';

  @override
  String get shellUpdateNeedsPermission =>
      'Allow BetterBetterUntis to install apps (\"Install unknown apps\" in the settings), then come back and tap Update now again.';

  @override
  String get shellUpdateNow => 'Update now';

  @override
  String get shellUpdateOpenGitHub => 'Open GitHub';

  @override
  String shellUpdateOpenStore(String store) {
    return 'Open $store';
  }

  @override
  String shellUpdateStoreHint(String store) {
    return 'Open $store and update BetterBetterUntis there (My Apps). It can take a few minutes to show up.';
  }

  @override
  String get shellUpdateTitle => 'Update available';

  @override
  String shellUpdateVersions(String latest, String current) {
    return 'Version $latest is available. You have $current.';
  }

  @override
  String shellVersionFooter(String version, String channel) {
    return 'Version $version · $channel';
  }

  @override
  String get shellWhatsNew => 'What\'s new';

  @override
  String get shellWhatsNewAllReleases => 'All releases on GitHub';

  @override
  String get shellWhatsNewLoadFailed => 'Couldn\'t load the release notes.';

  @override
  String get shellWhatsNewNone => 'No release notes available.';

  @override
  String get shellWhatsNewSubtitle => 'Release notes';

  @override
  String shellWhatsNewVersion(String version) {
    return 'Version $version';
  }

  @override
  String get syncAccountHint =>
      'This identifies you if you ask for your data to be deleted.';

  @override
  String syncAccountId(String id) {
    return 'Sync account: $id';
  }

  @override
  String get syncAccountLabel => 'Sync account';

  @override
  String get syncAgree => 'I agree';

  @override
  String get syncAlreadySyncsBody =>
      'Sync is already set up for this account (without a passphrase), e.g. on another device. Turn it on here too? Your notes on this device and the synced ones are merged.';

  @override
  String get syncAlreadySyncsTitle => 'This account already syncs';

  @override
  String get syncAnonymousBody =>
      'Public timetable logins can\'t sync: sync needs a personal WebUntis login. Your notes for this account are only stored on this device.';

  @override
  String get syncAnonymousTitle => 'Sync isn\'t available';

  @override
  String syncAtLeastChars(int min) {
    return 'At least $min characters';
  }

  @override
  String get syncChangePassphrase => 'Change passphrase';

  @override
  String get syncChangePassphraseConfirm => 'Change';

  @override
  String get syncChangePassphraseIntro =>
      'Your other devices stay unlocked. Use the new passphrase on new devices.';

  @override
  String get syncChecking => 'Checking for an existing sync';

  @override
  String get syncCopied => 'Copied';

  @override
  String get syncCopyRecovery => 'Copy recovery code';

  @override
  String get syncCreateRecoveryCode => 'Create recovery code';

  @override
  String get syncCreatingRecovery => 'Creating a recovery code';

  @override
  String get syncDisclaimerAge =>
      'If you are under 14, ask a parent or guardian before turning sync on.';

  @override
  String get syncDisclaimerDelete =>
      'Turning sync off deletes them on the server. The notes on your devices stay.';

  @override
  String get syncDisclaimerStored =>
      'Your custom exams, homework and lesson details, and your settings (lesson and subject colours, text, accessibility, side menu), are then stored on the BetterBetterUntis server (hosted by Cloudflare), under your WebUntis school and user id. That is how your other devices find them. Accounts, passwords and calendar sync are not synced.';

  @override
  String get syncDisclaimerTitle => 'Turn on sync?';

  @override
  String get syncDoesntMatch => 'Doesn\'t match';

  @override
  String get syncE2eIsOff => 'End-to-end encryption is off';

  @override
  String get syncE2eIsOn => 'End-to-end encryption is on';

  @override
  String get syncE2eOffBody =>
      'Your notes on the server are replaced by an unencrypted copy that the server can read. Your other devices stay signed in and switch to unencrypted sync by themselves (also devices that are still locked).';

  @override
  String get syncE2eOffInfo =>
      'The server can read your synced notes. With encryption, it only stores a copy it can\'t read.';

  @override
  String get syncE2eOffTitle => 'Turn off encryption?';

  @override
  String get syncE2eOnConfirm => 'Turn on';

  @override
  String get syncE2eOnInfo =>
      'The server only stores encrypted notes that it can\'t read.';

  @override
  String get syncE2eOnIntro =>
      'Your notes on the server are replaced by an encrypted copy. Your other devices then need this passphrase once.';

  @override
  String get syncE2eTurnOff => 'Turn off encryption';

  @override
  String get syncE2eTurnOn => 'Turn on encryption';

  @override
  String get syncEncryptE2eSubtitle =>
      'The server only stores encrypted notes that it can\'t read. You enter the passphrase once on each device.';

  @override
  String get syncEncryptE2eTitle => 'Encrypt with a passphrase (recommended)';

  @override
  String get syncEncryptGoodToKnow =>
      'Good to know: if you forget the passphrase and have no recovery code, nobody can get the synced copy back. Only that copy is lost; the notes on your devices stay and can be synced again with a new passphrase.\n\nIn the web version the app itself is loaded from the server, so encryption there protects less than in the phone apps. It still protects the stored data.';

  @override
  String get syncEncryptPlainSubtitle =>
      'Simpler, but the server (and anyone with access to it) can read your notes.';

  @override
  String get syncEncryptPlainTitle => 'No encryption';

  @override
  String get syncEncryptTitle => 'Encrypt your notes?';

  @override
  String get syncEnterPassphrase => 'Enter passphrase';

  @override
  String get syncEnterYourPassphrase => 'Enter your passphrase';

  @override
  String get syncEnterYourRecoveryCode => 'Enter your recovery code';

  @override
  String get syncForgetBody =>
      'This device forgets its sync session and encryption key. Your notes on this device stay, and nothing on the server is deleted (turn sync on again and then off to delete it there).';

  @override
  String get syncForgetButton => 'Forget sync on this device';

  @override
  String get syncForgetConfirm => 'Forget';

  @override
  String get syncForgetTitle => 'Forget sync on this device?';

  @override
  String get syncForgetting => 'Forgetting sync';

  @override
  String get syncGetApps => 'Get the Android / iOS app';

  @override
  String get syncHidePassphrase => 'Hide passphrase';

  @override
  String get syncIntro =>
      'Keep your custom exams, homework, lesson details and settings (colours, text, accessibility, side menu) the same on all your devices (also the web version).';

  @override
  String get syncIsOff => 'Sync is off';

  @override
  String get syncIsOn => 'Sync is on';

  @override
  String get syncKeyRetentionHelp =>
      'Shorter is safer if others use this browser or you have browser extensions; longer means entering the passphrase less often.';

  @override
  String get syncKeyRetentionLabel => 'Remember key in this browser';

  @override
  String syncLastSync(String time) {
    return 'Last sync: $time';
  }

  @override
  String get syncLockedBody =>
      'Your synced notes are end-to-end encrypted. Enter your sync passphrase or recovery code to sync on this device.';

  @override
  String get syncLockedHelp =>
      'Forgot the passphrase and lost the recovery code? Turn sync off (this deletes the synced copy on the server) and turn it on again with a new passphrase. The notes on your devices stay.';

  @override
  String get syncLockedTitle => 'Sync is locked on this device';

  @override
  String get syncLogInFirst => 'Log in first to sync your notes.';

  @override
  String get syncMsgAccountGone => 'This account no longer exists.';

  @override
  String get syncMsgAlreadyOff =>
      'Sync had already been turned off or reset on another device, so nothing was deleted on the server. Sync is now off on this device; your notes here were kept.';

  @override
  String get syncMsgAnonymous =>
      'Public timetable logins can\'t sync: sync needs a personal WebUntis login.';

  @override
  String get syncMsgClockSkew =>
      'Your device\'s clock is ahead. Set the correct time and sync again.';

  @override
  String get syncMsgCorrupt =>
      'The encryption settings on the sync server are damaged. Reset sync to start over.';

  @override
  String get syncMsgDailyLimit =>
      'Daily sync limit reached, continues tomorrow.';

  @override
  String get syncMsgE2eAlreadyOn => 'End-to-end encryption is already on.';

  @override
  String get syncMsgE2eExists =>
      'End-to-end encryption was already set up on another device.';

  @override
  String get syncMsgE2eNotOn => 'End-to-end encryption is not on.';

  @override
  String get syncMsgE2eNotSetUp =>
      'End-to-end encryption is not set up for this account.';

  @override
  String get syncMsgE2eNotUnlocked =>
      'End-to-end encryption is not on (or not unlocked) on this device.';

  @override
  String get syncMsgE2ePending =>
      'Encryption is being turned on; this finishes at the next sync. Until then nothing is uploaded unencrypted.';

  @override
  String get syncMsgE2eRequired =>
      'End-to-end encryption was turned on on another device.';

  @override
  String get syncMsgE2eTurnedOffElsewhere =>
      'End-to-end encryption was turned off on another device.';

  @override
  String get syncMsgE2eUnfinished =>
      'Turning on encryption did not finish. Nothing was uploaded unencrypted since. Turn on encryption again to finish it.';

  @override
  String syncMsgFailed(String error) {
    return 'Sync failed: $error';
  }

  @override
  String get syncMsgHostNotAllowed =>
      'Sync is not available for this WebUntis server.';

  @override
  String get syncMsgKeyChanged =>
      'The encryption key changed on another device. Unlock again.';

  @override
  String get syncMsgLoginUnconfirmed =>
      'The sync server could not confirm your WebUntis login. Try again later.';

  @override
  String get syncMsgLostPassphrase =>
      'The connection was lost while changing the passphrase, so it is not known whether it changed: the old or the new one works now. Change it again when you are online.';

  @override
  String get syncMsgLostRecovery =>
      'The connection was lost while creating the recovery code. Your old recovery code may have stopped working: create a new recovery code when you are online again.';

  @override
  String get syncMsgModeChanging => 'The sync mode keeps changing.';

  @override
  String get syncMsgNoToken => 'The sync server sent no session token.';

  @override
  String get syncMsgNotAvailable => 'Sync is not available in this build.';

  @override
  String get syncMsgNotOn => 'Sync is not on for this account.';

  @override
  String get syncMsgNotSaved =>
      'The synced notes could not be saved on this device (storage full?). Sync tries again later.';

  @override
  String syncMsgNotTurnedOff(String now, String stored) {
    return 'Sync was not turned off: this account now signs in as another WebUntis user ($now) than the one sync was set up with ($stored). Nothing was deleted on the server.';
  }

  @override
  String syncMsgOtherAccount(String account) {
    return 'The sync server answered for another account ($account). Sync stopped; your notes on this device were kept.';
  }

  @override
  String get syncMsgOtherAccountWeb =>
      'This browser is now signed in to sync with another account (another tab or window). Sync stopped for this account; your notes here were kept.';

  @override
  String syncMsgOtherUser(String user) {
    return 'This account now signs in to sync as a different WebUntis user ($user). Sync stopped; your notes on this device were kept.';
  }

  @override
  String syncMsgPassphraseMin(String min) {
    return 'The passphrase must have at least $min characters.';
  }

  @override
  String get syncMsgPending =>
      'Turning on encryption could not be confirmed (no answer from the sync server). It is finished automatically at the next sync; until then nothing is uploaded unencrypted. Create a new recovery code afterwards.';

  @override
  String get syncMsgRateLimited =>
      'Too many sync requests. Try again in a minute.';

  @override
  String get syncMsgRecoveryMayNotWork =>
      'Your recovery code may not work: create a new recovery code.';

  @override
  String get syncMsgRecoveryUnseen =>
      'Your recovery code may not have been saved. If you don\'t have it, create a new recovery code.';

  @override
  String get syncMsgRejected => 'The sync server rejected the request.';

  @override
  String syncMsgReloginFailed(String error) {
    return 'Signed out of sync (the session expired or sync was turned off on another device), and signing in again failed: $error';
  }

  @override
  String syncMsgReloginLater(String error) {
    return 'The sync session expired and signing in again failed: $error Sync tries again later.';
  }

  @override
  String get syncMsgReset =>
      'Sync was turned off or reset on another device. Your notes on this device were kept; turn sync on again to continue.';

  @override
  String get syncMsgSchoolUnconfirmed =>
      'The sync server could not confirm this school with WebUntis.';

  @override
  String syncMsgServerError(String status) {
    return 'The sync server had a problem (HTTP $status). Try again later.';
  }

  @override
  String get syncMsgSignedOut =>
      'Signed out of sync (the session expired or sync was turned off on another device).';

  @override
  String get syncMsgSignedOutDevice => 'Signed out of sync on this device.';

  @override
  String syncMsgSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count notes or settings could not be synced (too long or not readable with this key).',
      one: '1 note or setting could not be synced (too long or not readable with this key).',
    );
    return '$_temp0';
  }

  @override
  String get syncMsgStopped => 'Sync stopped.';

  @override
  String get syncMsgStorageQuota =>
      'Your synced notes take up too much space on the server (at most 5 MB per account). Delete some long lesson details.';

  @override
  String get syncMsgTooLarge => 'The sync request was too large.';

  @override
  String get syncMsgTooManyNotes =>
      'Too many notes to sync (at most 5 000 per account).';

  @override
  String get syncMsgUnavailable => 'Sync isn\'t available in this build.';

  @override
  String get syncMsgUnexpected => 'The sync server sent an unexpected answer.';

  @override
  String get syncMsgUnlockFirst => 'Unlock sync on this device first.';

  @override
  String get syncMsgUnlockFirstPassphrase =>
      'Unlock sync on this device first (enter the passphrase).';

  @override
  String get syncMsgUnreachable =>
      'The sync server could not be reached. Check your connection.';

  @override
  String get syncMsgUnsupported =>
      'The encryption settings on the sync server are not supported by this app version.';

  @override
  String get syncMsgUnsupportedUpdate =>
      'The encryption settings on the sync server are not supported by this app version. Update the app.';

  @override
  String syncMsgUntisLogin(String error) {
    return 'Could not log in to WebUntis for sync: $error';
  }

  @override
  String get syncMsgUntisUnreachable =>
      'The sync server could not reach WebUntis. Try again later.';

  @override
  String syncMsgWebSingleAccount(String url) {
    return 'The web version of BetterBetterUntis only supports one synced account. To sync more accounts, use the Android or iOS app ($url).';
  }

  @override
  String get syncMsgWrongSecret => 'Wrong passphrase or recovery code.';

  @override
  String get syncNewRecoveryBody => 'Your old recovery code stops working.';

  @override
  String get syncNewRecoveryCode => 'New recovery code';

  @override
  String get syncNewRecoveryConfirm => 'Create';

  @override
  String get syncNewRecoveryTitle => 'Create a new recovery code?';

  @override
  String get syncNotYet => 'Not synced yet';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncOffBody =>
      'Your notes are only stored on this device. With sync, they and your settings (colours, text, accessibility, side menu) are also stored on the BetterBetterUntis server, optionally end-to-end encrypted.';

  @override
  String get syncPassphrase => 'Passphrase';

  @override
  String get syncPleaseWait => 'Please wait';

  @override
  String get syncPleaseWaitEllipsis => 'Please wait…';

  @override
  String get syncPrivacyNotice => 'Privacy notice';

  @override
  String get syncRecoveryCode => 'Recovery code';

  @override
  String get syncRecoveryIntro =>
      'If you forget your passphrase, this code unlocks sync. Write it down or save it in a password manager.';

  @override
  String get syncRecoveryOnce =>
      'It won\'t be shown again. You can create a new one later in the sync settings (the old one then stops working).';

  @override
  String get syncRecoverySaved => 'I saved the recovery code';

  @override
  String get syncRecoveryTitle => 'Your recovery code';

  @override
  String get syncRepeatPassphrase => 'Repeat passphrase';

  @override
  String get syncRetentionDay => '1 day';

  @override
  String get syncRetentionMonth => '30 days';

  @override
  String get syncRetentionTab => 'Only while this tab is open';

  @override
  String get syncRetentionUntilSignOut =>
      'Until I turn off sync or sign out on this device';

  @override
  String get syncRetentionWeek => '7 days';

  @override
  String get syncSetPassphraseIntro =>
      'You need this passphrase on every device that syncs. Nobody, not even the developer, can recover it for you.';

  @override
  String get syncSetPassphraseTitle => 'Set a sync passphrase';

  @override
  String get syncShowPassphrase => 'Show passphrase';

  @override
  String syncSomethingWentWrong(String error) {
    return 'Something went wrong: $error';
  }

  @override
  String get syncStoppedBody =>
      'This device no longer syncs: the session ended (and signing in again did not work), or sync was turned off or reset on another device. Your notes on this device were kept.';

  @override
  String get syncStoppedTitle => 'Sync stopped';

  @override
  String get syncStrengthOk => 'OK';

  @override
  String get syncStrengthStrong => 'Strong';

  @override
  String syncStrengthTooShort(int min) {
    return 'Too short (at least $min characters)';
  }

  @override
  String get syncStrengthWeak =>
      'Weak: longer or with more kinds of characters is better';

  @override
  String get syncSyncing => 'Syncing…';

  @override
  String get syncTitle => 'Sync';

  @override
  String get syncTurnOff => 'Turn off sync';

  @override
  String get syncTurnOffBody =>
      'Everything stored about you on the BetterBetterUntis server is deleted: your synced notes, the encryption data and the sessions of all your devices. Other devices stop syncing.\n\nThe notes on this device (and on your other devices) stay.';

  @override
  String get syncTurnOffConfirm => 'Turn off and delete';

  @override
  String get syncTurnOffHint =>
      'Turning sync off deletes your data on the server. The notes on your devices stay.';

  @override
  String get syncTurnOffTitle => 'Turn off sync?';

  @override
  String get syncTurnOn => 'Turn on sync';

  @override
  String get syncTurnOnAgain => 'Turn on again';

  @override
  String get syncTurnedOff =>
      'Sync is off. The data on the server was deleted.';

  @override
  String get syncTurningOff => 'Turning off sync';

  @override
  String get syncTurningOffE2e => 'Turning off encryption';

  @override
  String get syncTurningOn => 'Turning on sync';

  @override
  String get syncTurningOnE2e => 'Turning on encryption…';

  @override
  String get syncUnavailableBody =>
      'This version of the app was built without a sync server. Your notes are only stored on this device.';

  @override
  String get syncUnavailableTitle => 'Sync isn\'t available in this build';

  @override
  String get syncUnlock => 'Unlock';

  @override
  String get syncUnlockAlreadyEncrypted =>
      'Sync for this account is already end-to-end encrypted (set up on another device). Enter the sync passphrase to use it here.';

  @override
  String get syncUnlockIntro =>
      'Your synced notes are end-to-end encrypted. Enter your sync passphrase to use them on this device.';

  @override
  String get syncUnlockRecoveryIntro =>
      'Enter the recovery code you saved when you turned on encryption.';

  @override
  String get syncUnlockTitle => 'Unlock sync';

  @override
  String get syncUsePassphrase => 'Use the passphrase instead';

  @override
  String get syncUseRecoveryCode => 'Use a recovery code instead';

  @override
  String get syncWebSingleAccountBody =>
      'The web version of BetterBetterUntis only supports one synced account. To sync more accounts, use the Android or iOS app.';

  @override
  String get syncWithRecoverySubtitle =>
      'Unlocks sync if you forget the passphrase.';

  @override
  String get syncWithRecoveryTitle => 'Create a recovery code (recommended)';

  @override
  String get teacherColleagueLessons => 'Colleagues\' lessons of my classes';

  @override
  String get teacherColleagueLessonsHint =>
      'In your timetable, show lessons that other teachers give in the classes and subjects you teach (faded)';

  @override
  String get teacherConfirmReading => 'Confirm reading';

  @override
  String get teacherConfirmReadingRequest =>
      'The sender asks you to confirm that you have read this message.';

  @override
  String teacherConfirmedReadingOn(String date) {
    return 'You confirmed reading on $date';
  }

  @override
  String teacherCouldNotConfirm(String error) {
    return 'Could not confirm: $error';
  }

  @override
  String get teacherDetailsClassRegister => 'Absences & lesson topic';

  @override
  String get teacherDetailsCreateExam => 'Create exam';

  @override
  String get teacherDetailsExamLocked =>
      'Exams can be created until the lesson starts.';

  @override
  String get teacherDetailsGrades => 'Grades';

  @override
  String get teacherDrawerBookRoom => 'Book a room';

  @override
  String get teacherDrawerBookRoomSubtitle => 'A free room without a lesson';

  @override
  String get teacherDrawerClassRegister => 'Class register';

  @override
  String get teacherDrawerClassRegisterSubtitle => 'Today\'s and past lessons';

  @override
  String get teacherDrawerExams => 'Exams';

  @override
  String get teacherDrawerExamsSubtitle => 'Your exams, create new ones';

  @override
  String get teacherDrawerExcuses => 'Excuses';

  @override
  String get teacherDrawerExcusesSubtitle => 'Excuse your class\'s absences';

  @override
  String get teacherDrawerMyAbsences => 'My absences';

  @override
  String get teacherDrawerMyAbsencesSubtitle => 'Report yourself absent';

  @override
  String get teacherDrawerMyClass => 'My class';

  @override
  String get teacherDrawerMyClassSubtitle => 'Class teacher overview';

  @override
  String get teacherDrawerSubstitutionRequests => 'Substitution requests';

  @override
  String get teacherDrawerSubstitutionRequestsSubtitle =>
      'Accept or decline covering a lesson';

  @override
  String get teacherExamCreated => 'Exam created.';

  @override
  String get teacherFreeAllRooms => 'All rooms';

  @override
  String get teacherFreeCustom => 'Custom…';

  @override
  String teacherFreeLessonNumbers(String numbers) {
    return 'lesson $numbers';
  }

  @override
  String teacherFreeLoadError(String error) {
    return 'Could not load the free rooms: $error';
  }

  @override
  String get teacherFreeNextLesson => 'Next lesson';

  @override
  String get teacherFreeNoLessonNow => 'No lesson is running right now.';

  @override
  String get teacherFreeNoMoreLessons => 'No more lessons today.';

  @override
  String get teacherFreeRooms => 'Free rooms';

  @override
  String get teacherFreeShow => 'Show free rooms';

  @override
  String teacherFreeSummary(String when, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rooms',
      one: '1 room',
    );
    return 'Free $when: $_temp0';
  }

  @override
  String get teacherFreeThisLesson => 'This lesson';

  @override
  String get teacherFreeWhenTitle => 'Free rooms when?';

  @override
  String teacherInsteadOf(String teacher) {
    return 'instead of $teacher';
  }

  @override
  String get teacherNewMessage => 'New message';

  @override
  String get teacherNoRoom => 'No room';

  @override
  String teacherNotOwnColleague(String teacher) {
    return '$teacher teaches this lesson. It shows in your timetable because you teach this subject in this class.';
  }

  @override
  String get teacherNotOwnColleagueUnknown =>
      'Another teacher teaches this lesson. It shows in your timetable because you teach this subject in this class.';

  @override
  String get teacherNotOwnNone => 'You don\'t give this lesson.';

  @override
  String teacherNotOwnSubstitute(String teacher) {
    return '$teacher holds this lesson instead of you.';
  }

  @override
  String get teacherNotesAdd => 'Add note';

  @override
  String get teacherNotesEdit => 'Edit note';

  @override
  String get teacherNotesForPupils => 'Notes for pupils';

  @override
  String get teacherNotesNone => 'None';

  @override
  String teacherNotesSaveError(String error) {
    return 'Could not save the notes: $error';
  }

  @override
  String get teacherOfficeHourBook => 'Book a time';

  @override
  String get teacherOfficeHourRegistrations =>
      'Registrations for my office hours';

  @override
  String get teacherOfficeHourYourBooking => 'Your booking';

  @override
  String get teacherPatternDayShort => 'EEE d MMM';

  @override
  String get teacherPupilNotesAdd => 'Add notes for pupils';

  @override
  String get teacherPupilNotesEdit => 'Edit notes for pupils';

  @override
  String get teacherPupilNotesHelper =>
      'Pupils, parents and teachers see these notes.';

  @override
  String get teacherPupilNotesRemoved => 'Notes for pupils removed.';

  @override
  String get teacherPupilNotesSaved => 'Notes for pupils saved.';

  @override
  String get teacherReadConfirmationSent => 'Read confirmation sent';

  @override
  String get teacherReply => 'Reply';

  @override
  String get teacherRoomAdd => 'Add a room';

  @override
  String get teacherRoomBooking => 'Room booking';

  @override
  String get teacherRoomBookingHint => 'A booked room without a class';

  @override
  String get teacherRoomLocked =>
      'Rooms can be changed until the lesson starts.';

  @override
  String teacherRoomRemove(String room) {
    return 'Remove $room';
  }

  @override
  String teacherRoomReplace(String room) {
    return 'Replace $room';
  }

  @override
  String get teacherSentMessages => 'Sent messages';

  @override
  String get teacherStaffNotes => 'Notes for teachers';

  @override
  String get teacherStaffNotesAdd => 'Add notes for teachers';

  @override
  String get teacherStaffNotesEdit => 'Edit notes for teachers';

  @override
  String get teacherStaffNotesHelper =>
      'Only teachers see these notes, not pupils or parents.';

  @override
  String get teacherStaffNotesHint =>
      'e.g. seating plan, what to watch out for';

  @override
  String teacherStaffNotesLoadError(String error) {
    return 'Couldn\'t load them: $error';
  }

  @override
  String get teacherStaffNotesReadOnly =>
      'Your school doesn\'t let you edit them.';

  @override
  String teacherSubstitutionRequestTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count substitution requests',
      one: 'Substitution request',
    );
    return '$_temp0';
  }

  @override
  String get teacherSupervision => 'Supervision';

  @override
  String get teacherSupervisionHint => 'Break / corridor supervision';

  @override
  String get teacherYourDetailsDeviceOnly =>
      'Your details · only on this device';

  @override
  String get timetableAbsenceDeleted => 'Absence deleted';

  @override
  String get timetableAbsenceExcused => 'Excused';

  @override
  String timetableAbsenceStripExcused(String label) {
    return '$label, excused';
  }

  @override
  String timetableAbsenceStripUnexcused(String label) {
    return '$label, unexcused';
  }

  @override
  String get timetableAbsenceUnexcused => 'Unexcused';

  @override
  String get timetableAbsent => 'Absent';

  @override
  String timetableAbsentWithReason(String reason) {
    return 'Absent · $reason';
  }

  @override
  String get timetableAddDetails => 'Add details';

  @override
  String get timetableAddFavourite => 'Add to favourites';

  @override
  String get timetableAddHomework => 'Add homework';

  @override
  String get timetableAddLessonDetails => 'Add lesson details';

  @override
  String get timetableBackToWeek => 'Back to week overview';

  @override
  String get timetableCheckConnection =>
      'Check your internet connection and try again.';

  @override
  String get timetableChipCancelled => 'Cancelled';

  @override
  String get timetableChipCustomExam => 'Custom exam';

  @override
  String get timetableChipExam => 'Exam';

  @override
  String get timetableChipSubstitution => 'Substitution';

  @override
  String get timetableDetailsClasses => 'Classes';

  @override
  String timetableDetailsDue(String date) {
    return 'Due $date';
  }

  @override
  String get timetableDetailsHomework => 'Homework';

  @override
  String get timetableDetailsJoinOnline => 'Join online lesson';

  @override
  String get timetableDetailsLesson => 'Lesson';

  @override
  String timetableDetailsLessonNumbers(String numbers) {
    return 'Lesson $numbers';
  }

  @override
  String get timetableDetailsOnline => 'Online lesson';

  @override
  String get timetableDetailsRooms => 'Rooms';

  @override
  String get timetableDetailsTeachers => 'Teachers';

  @override
  String get timetableDismiss => 'Dismiss';

  @override
  String get timetableEditDetails => 'Edit details';

  @override
  String get timetableEditHomework => 'Edit homework';

  @override
  String get timetableEditLessonDetails => 'Edit lesson details';

  @override
  String get timetableErrorOffline => 'No connection. Showing saved timetable.';

  @override
  String get timetableErrorTimeout =>
      'Server didn\'t respond. Showing saved timetable.';

  @override
  String timetableErrorUnknown(String error) {
    return 'Something went wrong: $error';
  }

  @override
  String get timetableExamDetails => 'Exam details';

  @override
  String get timetableExport => 'Export';

  @override
  String get timetableHomeworkHint => 'e.g. p. 12, exercises 3–5';

  @override
  String get timetableHomeworkMark => 'Homework';

  @override
  String get timetableJumpToDate => 'Jump to date';

  @override
  String get timetableLoadFailed => 'Could not load the timetable';

  @override
  String get timetableMarkAsExam => 'Mark as exam';

  @override
  String get timetableNextDay => 'Next day (→)';

  @override
  String get timetableNextWeek => 'Next week (→)';

  @override
  String get timetableNoAccount => 'No account selected';

  @override
  String get timetableNoConnection => 'No connection';

  @override
  String get timetableNoLessons => 'No lessons';

  @override
  String get timetableNoPersonalBody =>
      'This account doesn\'t have a timetable of its own, and no children are linked to it. Parent accounts: if you added this account before, remove it and log in again to load your children.\n\nYou can still open any class, teacher or room.';

  @override
  String get timetableNoPersonalTitle => 'No personal timetable';

  @override
  String get timetableNotUpdatedYet => 'Not updated yet';

  @override
  String get timetableNoteHint => 'e.g. mündliche Wiederholung, topics, pages';

  @override
  String get timetableNotePrivate => 'Only for you, not sent to the school.';

  @override
  String get timetablePreviousDay => 'Previous day (←)';

  @override
  String get timetablePreviousWeek => 'Previous week (←)';

  @override
  String get timetableReadAloud => 'Read this day aloud';

  @override
  String get timetableRemoveCustomExam => 'Remove custom exam';

  @override
  String get timetableRemoveDetails => 'Remove details';

  @override
  String get timetableRemoveFavourite => 'Remove from favourites';

  @override
  String get timetableRemoveHomework => 'Remove homework';

  @override
  String get timetableRetry => 'Retry';

  @override
  String get timetableSave => 'Save';

  @override
  String get timetableSkip => 'Skip';

  @override
  String get timetableSlowFirstLoad =>
      'The first load of a teacher or room timetable might take a while.';

  @override
  String get timetableSpeechCancelled => 'cancelled';

  @override
  String timetableSpeechDate(String weekday, int day, String month) {
    return '$weekday, $day $month.';
  }

  @override
  String get timetableSpeechExam => 'exam';

  @override
  String timetableSpeechHoliday(String name) {
    return 'Holiday: $name.';
  }

  @override
  String get timetableSpeechHomework => 'homework';

  @override
  String timetableSpeechInRooms(String what, String rooms) {
    return '$what in room $rooms';
  }

  @override
  String timetableSpeechLesson(String ordinal) {
    return '$ordinal lesson';
  }

  @override
  String timetableSpeechLessonsRange(int from, int to) {
    return 'lessons $from to $to';
  }

  @override
  String timetableSpeechList(String rest, String last) {
    return '$rest and $last';
  }

  @override
  String get timetableSpeechNoLessons => 'No lessons.';

  @override
  String get timetableSpeechOrdinals =>
      'first, second, third, fourth, fifth, sixth, seventh, eighth, ninth, tenth, eleventh, twelfth, thirteenth, fourteenth, fifteenth';

  @override
  String timetableSpeechSentence(String when, String details) {
    return '$when: $details.';
  }

  @override
  String get timetableSpeechSubstitution => 'substitution';

  @override
  String timetableSpeechWithTeachers(String what, String teachers) {
    return '$what with $teachers';
  }

  @override
  String get timetableStopReading => 'Stop reading';

  @override
  String get timetableTitle => 'Timetable';

  @override
  String get timetableToday => 'Today (T)';

  @override
  String timetableUpdatedHoursAgo(int hours) {
    return 'Updated $hours h ago';
  }

  @override
  String get timetableUpdatedJustNow => 'Updated just now';

  @override
  String timetableUpdatedMinutesAgo(int minutes) {
    return 'Updated $minutes min ago';
  }

  @override
  String timetableUpdatedOn(String date) {
    return 'Updated on $date';
  }

  @override
  String get timetableYourDetails => 'Your details';

  @override
  String get timetableYourHomework => 'Your homework';
}
