// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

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
