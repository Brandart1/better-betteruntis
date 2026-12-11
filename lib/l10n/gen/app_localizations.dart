import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('de'),
  ];

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get commonOpen;

  /// No description provided for @commonReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get commonReset;

  /// No description provided for @commonTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonTryAgain;

  /// Title of the absences screen and its side-menu entry.
  ///
  /// In en, this message translates to:
  /// **'Absences'**
  String get infocenterTabAbsences;

  /// Title of the exams screen and its side-menu entry.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get infocenterTabExams;

  /// Title of the homework screen and its side-menu entry.
  ///
  /// In en, this message translates to:
  /// **'Homework'**
  String get infocenterTabHomework;

  /// Title of the messages screen and its side-menu entry.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get infocenterTabMessages;

  /// Title of the teachers' office hours screen and its side-menu entry.
  ///
  /// In en, this message translates to:
  /// **'Office hours'**
  String get infocenterTabOfficeHours;

  /// No description provided for @shellAccessibility.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get shellAccessibility;

  /// No description provided for @shellBrowseAddFavourite.
  ///
  /// In en, this message translates to:
  /// **'Add to favourites'**
  String get shellBrowseAddFavourite;

  /// Browse timetables: heading of the full list below the favourites.
  ///
  /// In en, this message translates to:
  /// **'All classes'**
  String get shellBrowseAllClasses;

  /// No description provided for @shellBrowseAllRooms.
  ///
  /// In en, this message translates to:
  /// **'All rooms'**
  String get shellBrowseAllRooms;

  /// No description provided for @shellBrowseAllTeachers.
  ///
  /// In en, this message translates to:
  /// **'All teachers'**
  String get shellBrowseAllTeachers;

  /// No description provided for @shellBrowseBuiltFromClasses.
  ///
  /// In en, this message translates to:
  /// **'Built from class timetables — may miss lessons without a class.'**
  String get shellBrowseBuiltFromClasses;

  /// No description provided for @shellBrowseClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get shellBrowseClasses;

  /// No description provided for @shellBrowseDiscoverHint.
  ///
  /// In en, this message translates to:
  /// **'Teachers aren\'t shared with students at your school. Scan all class timetables of this week to find them.'**
  String get shellBrowseDiscoverHint;

  /// No description provided for @shellBrowseFavourites.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get shellBrowseFavourites;

  /// No description provided for @shellBrowseListEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here — your school may not share this list.'**
  String get shellBrowseListEmpty;

  /// No description provided for @shellBrowseNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection. Try again later.'**
  String get shellBrowseNoConnection;

  /// No description provided for @shellBrowseNothingYet.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get shellBrowseNothingYet;

  /// No description provided for @shellBrowseRemoveFavourite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get shellBrowseRemoveFavourite;

  /// No description provided for @shellBrowseRooms.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get shellBrowseRooms;

  /// No description provided for @shellBrowseScan.
  ///
  /// In en, this message translates to:
  /// **'Scan classes'**
  String get shellBrowseScan;

  /// No description provided for @shellBrowseScanAgain.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get shellBrowseScanAgain;

  /// No description provided for @shellBrowseScanFailed.
  ///
  /// In en, this message translates to:
  /// **'Scan failed: {message}'**
  String shellBrowseScanFailed(String message);

  /// No description provided for @shellBrowseScanning.
  ///
  /// In en, this message translates to:
  /// **'Scanning classes…'**
  String get shellBrowseScanning;

  /// No description provided for @shellBrowseScanningProgress.
  ///
  /// In en, this message translates to:
  /// **'Scanning {done} / {total} classes…'**
  String shellBrowseScanningProgress(int done, int total);

  /// No description provided for @shellBrowseSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search classes, teachers, rooms'**
  String get shellBrowseSearchHint;

  /// No description provided for @shellBrowseTeachers.
  ///
  /// In en, this message translates to:
  /// **'Teachers'**
  String get shellBrowseTeachers;

  /// Side-menu entry: look at the timetable of any class, teacher or room.
  ///
  /// In en, this message translates to:
  /// **'Browse timetables'**
  String get shellBrowseTimetables;

  /// No description provided for @shellBrowseTimetablesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Classes, teachers, rooms'**
  String get shellBrowseTimetablesSubtitle;

  /// Side-menu entry: copy the timetable into the phone's calendars.
  ///
  /// In en, this message translates to:
  /// **'Calendar sync'**
  String get shellCalendarSync;

  /// No description provided for @shellDebugRawApi.
  ///
  /// In en, this message translates to:
  /// **'Debug: raw API data'**
  String get shellDebugRawApi;

  /// Screen reader label of the drag handle of a side-menu entry in edit mode.
  ///
  /// In en, this message translates to:
  /// **'Drag to move {item}'**
  String shellDragToMove(String item);

  /// Side menu: button/entry that opens the edit mode (choose and reorder entries).
  ///
  /// In en, this message translates to:
  /// **'Edit menu'**
  String get shellEditMenu;

  /// No description provided for @shellEditMenuHint.
  ///
  /// In en, this message translates to:
  /// **'Choose what the menu shows. The others are under \"More\". Drag to reorder.'**
  String get shellEditMenuHint;

  /// Side-menu entry (web version only): download the Android/iOS app.
  ///
  /// In en, this message translates to:
  /// **'Get the app'**
  String get shellGetApp;

  /// No description provided for @shellGetAppSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Android and iOS'**
  String get shellGetAppSubtitle;

  /// No description provided for @shellManageAccounts.
  ///
  /// In en, this message translates to:
  /// **'Manage accounts'**
  String get shellManageAccounts;

  /// Side-menu row that expands the entries the user moved out of the menu.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get shellMore;

  /// Side-menu entry: the user's own timetable (home screen).
  ///
  /// In en, this message translates to:
  /// **'My timetable'**
  String get shellMyTimetable;

  /// No description provided for @shellSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get shellSettings;

  /// Side-menu entry: sync notes and settings between the user's devices.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get shellSync;

  /// No description provided for @shellSyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notes on all your devices'**
  String get shellSyncSubtitle;

  /// No description provided for @shellTeacherNoticeIntro.
  ///
  /// In en, this message translates to:
  /// **'This app can show teachers\' timetables. Please don\'t use them to find a free period to call or visit a teacher: that time belongs to their work.'**
  String get shellTeacherNoticeIntro;

  /// No description provided for @shellTeacherNoticeNotFree.
  ///
  /// In en, this message translates to:
  /// **'A period that looks free often isn\'t: hall duty (Gangaufsicht), on-call duty, meetings and other school tasks usually don\'t appear in the timetable because of the way timetables are generated.'**
  String get shellTeacherNoticeNotFree;

  /// No description provided for @shellTeacherNoticeOfficeHours.
  ///
  /// In en, this message translates to:
  /// **'To talk to a teacher, use their office hours (side menu → Office hours) or contact them through the school.'**
  String get shellTeacherNoticeOfficeHours;

  /// No description provided for @shellTeacherNoticeOpenOfficeHours.
  ///
  /// In en, this message translates to:
  /// **'Open office hours'**
  String get shellTeacherNoticeOpenOfficeHours;

  /// No description provided for @shellTeacherNoticePromise.
  ///
  /// In en, this message translates to:
  /// **'I won\'t use teacher timetables to contact teachers in their free periods.'**
  String get shellTeacherNoticePromise;

  /// No description provided for @shellTeacherNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'About teacher timetables'**
  String get shellTeacherNoticeTitle;

  /// Edit mode of the side menu: subtitle of an entry that is hidden under More.
  ///
  /// In en, this message translates to:
  /// **'Under \"More\"'**
  String get shellUnderMore;

  /// No description provided for @shellUpdateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get shellUpdateDownloading;

  /// No description provided for @shellUpdateDownloadingPercent.
  ///
  /// In en, this message translates to:
  /// **'Downloading… {percent} %'**
  String shellUpdateDownloadingPercent(int percent);

  /// No description provided for @shellUpdateErrorGitHub.
  ///
  /// In en, this message translates to:
  /// **'{error} You can also download it from GitHub.'**
  String shellUpdateErrorGitHub(String error);

  /// No description provided for @shellUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Update failed.'**
  String get shellUpdateFailed;

  /// No description provided for @shellUpdateInstalling.
  ///
  /// In en, this message translates to:
  /// **'Installing… Confirm in the system dialog. If Android says this app may not install unknown apps, allow it in the settings it offers, then tap Update now again.'**
  String get shellUpdateInstalling;

  /// No description provided for @shellUpdateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get shellUpdateLater;

  /// No description provided for @shellUpdateNeedsPermission.
  ///
  /// In en, this message translates to:
  /// **'Allow BetterBetterUntis to install apps (\"Install unknown apps\" in the settings), then come back and tap Update now again.'**
  String get shellUpdateNeedsPermission;

  /// No description provided for @shellUpdateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get shellUpdateNow;

  /// No description provided for @shellUpdateOpenGitHub.
  ///
  /// In en, this message translates to:
  /// **'Open GitHub'**
  String get shellUpdateOpenGitHub;

  /// No description provided for @shellUpdateOpenStore.
  ///
  /// In en, this message translates to:
  /// **'Open {store}'**
  String shellUpdateOpenStore(String store);

  /// No description provided for @shellUpdateStoreHint.
  ///
  /// In en, this message translates to:
  /// **'Open {store} and update BetterBetterUntis there (My Apps). It can take a few minutes to show up.'**
  String shellUpdateStoreHint(String store);

  /// No description provided for @shellUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get shellUpdateTitle;

  /// No description provided for @shellUpdateVersions.
  ///
  /// In en, this message translates to:
  /// **'Version {latest} is available. You have {current}.'**
  String shellUpdateVersions(String latest, String current);

  /// Bottom of the side menu.
  ///
  /// In en, this message translates to:
  /// **'Version {version} · {channel}'**
  String shellVersionFooter(String version, String channel);

  /// Side-menu entry and title of the release notes dialog/screen.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get shellWhatsNew;

  /// No description provided for @shellWhatsNewAllReleases.
  ///
  /// In en, this message translates to:
  /// **'All releases on GitHub'**
  String get shellWhatsNewAllReleases;

  /// No description provided for @shellWhatsNewLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the release notes.'**
  String get shellWhatsNewLoadFailed;

  /// No description provided for @shellWhatsNewNone.
  ///
  /// In en, this message translates to:
  /// **'No release notes available.'**
  String get shellWhatsNewNone;

  /// No description provided for @shellWhatsNewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Release notes'**
  String get shellWhatsNewSubtitle;

  /// No description provided for @shellWhatsNewVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String shellWhatsNewVersion(String version);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
