// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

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
  String get commonCancel => 'Cancel';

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
}
