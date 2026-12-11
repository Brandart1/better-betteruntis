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

  /// No description provided for @accessibilityContrastDark.
  ///
  /// In en, this message translates to:
  /// **'White on black'**
  String get accessibilityContrastDark;

  /// No description provided for @accessibilityContrastDarkSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The whole app in white and black'**
  String get accessibilityContrastDarkSubtitle;

  /// No description provided for @accessibilityContrastLight.
  ///
  /// In en, this message translates to:
  /// **'Black on white'**
  String get accessibilityContrastLight;

  /// No description provided for @accessibilityContrastLightSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The whole app in black and white'**
  String get accessibilityContrastLightSubtitle;

  /// No description provided for @accessibilityContrastOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get accessibilityContrastOff;

  /// No description provided for @accessibilityContrastOffSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Normal colors'**
  String get accessibilityContrastOffSubtitle;

  /// No description provided for @accessibilityDayView.
  ///
  /// In en, this message translates to:
  /// **'Open on the day view'**
  String get accessibilityDayView;

  /// No description provided for @accessibilityDayViewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show today\'s lessons instead of the whole week'**
  String get accessibilityDayViewSubtitle;

  /// Voice language choice: follow the app's/device's language.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get accessibilityDeviceLanguage;

  /// No description provided for @accessibilityHighContrast.
  ///
  /// In en, this message translates to:
  /// **'High contrast'**
  String get accessibilityHighContrast;

  /// No description provided for @accessibilityLargeHeaders.
  ///
  /// In en, this message translates to:
  /// **'Larger day headers'**
  String get accessibilityLargeHeaders;

  /// No description provided for @accessibilityLargeHeadersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Bigger weekday and date; the day view spells them out'**
  String get accessibilityLargeHeadersSubtitle;

  /// Section heading.
  ///
  /// In en, this message translates to:
  /// **'Read aloud'**
  String get accessibilityReadAloud;

  /// No description provided for @accessibilitySpeakButton.
  ///
  /// In en, this message translates to:
  /// **'Loudspeaker button'**
  String get accessibilitySpeakButton;

  /// No description provided for @accessibilitySpeakButtonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Reads the day\'s lessons with your device\'s voice'**
  String get accessibilitySpeakButtonSubtitle;

  /// No description provided for @accessibilityTestVoice.
  ///
  /// In en, this message translates to:
  /// **'Test the voice'**
  String get accessibilityTestVoice;

  /// Spoken by the "Test the voice" button, in the voice language (not the app language).
  ///
  /// In en, this message translates to:
  /// **'First lesson: Maths with Ms Müller in room 101.'**
  String get accessibilityTestVoiceSample;

  /// Sample text below the text size slider.
  ///
  /// In en, this message translates to:
  /// **'First lesson: Maths with Anna Müller in room R101'**
  String get accessibilityTextSample;

  /// No description provided for @accessibilityTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get accessibilityTextSize;

  /// No description provided for @accessibilityTextSizeDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get accessibilityTextSizeDefault;

  /// No description provided for @accessibilityTextSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get accessibilityTextSizeLarge;

  /// No description provided for @accessibilityTextSizeLarger.
  ///
  /// In en, this message translates to:
  /// **'Larger'**
  String get accessibilityTextSizeLarger;

  /// No description provided for @accessibilityTextSizeLargest.
  ///
  /// In en, this message translates to:
  /// **'Largest'**
  String get accessibilityTextSizeLargest;

  /// No description provided for @accessibilityTextSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get accessibilityTextSizeSmall;

  /// Section heading.
  ///
  /// In en, this message translates to:
  /// **'Timetable'**
  String get accessibilityTimetable;

  /// No description provided for @accessibilityTitle.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get accessibilityTitle;

  /// No description provided for @accessibilityVoiceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Voice language'**
  String get accessibilityVoiceLanguage;

  /// No description provided for @accessibilityVoiceLanguageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Independent of the app language'**
  String get accessibilityVoiceLanguageSubtitle;

  /// No description provided for @accessibilityVoiceSpeed.
  ///
  /// In en, this message translates to:
  /// **'Voice speed · {percent}'**
  String accessibilityVoiceSpeed(String percent);

  /// Screen-reader label of the check mark at the active account.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get accountsActive;

  /// Button/list entry and screen title: add another login (account).
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get accountsAdd;

  /// No description provided for @accountsAddFirst.
  ///
  /// In en, this message translates to:
  /// **'Add your first account'**
  String get accountsAddFirst;

  /// No description provided for @accountsAddSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Another person or another school'**
  String get accountsAddSubtitle;

  /// Side menu of a parent account with several children: label above the chips with the children's names.
  ///
  /// In en, this message translates to:
  /// **'My timetable shows'**
  String get accountsChildLabel;

  /// No description provided for @accountsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load accounts.'**
  String get accountsLoadFailed;

  /// No description provided for @accountsManage.
  ///
  /// In en, this message translates to:
  /// **'Manage accounts'**
  String get accountsManage;

  /// No description provided for @accountsManageEmpty.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet'**
  String get accountsManageEmpty;

  /// No description provided for @accountsManageIntro.
  ///
  /// In en, this message translates to:
  /// **'Add accounts from as many schools as you like. Tap one to switch to it.'**
  String get accountsManageIntro;

  /// No description provided for @accountsNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No account'**
  String get accountsNoAccount;

  /// No description provided for @accountsOptions.
  ///
  /// In en, this message translates to:
  /// **'Account options'**
  String get accountsOptions;

  /// No description provided for @accountsProfileName.
  ///
  /// In en, this message translates to:
  /// **'Profile name'**
  String get accountsProfileName;

  /// Name/subtitle of an anonymous account that shows the school's public timetable.
  ///
  /// In en, this message translates to:
  /// **'Public timetable'**
  String get accountsPublicTimetable;

  /// No description provided for @accountsRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get accountsRemove;

  /// No description provided for @accountsRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'{account} at {school} will be removed from this device, including its offline timetable. You can add it again anytime.'**
  String accountsRemoveBody(String account, String school);

  /// No description provided for @accountsRemoveSyncNote.
  ///
  /// In en, this message translates to:
  /// **'Your synced notes stay on the sync server. To delete them there, turn off sync for this account first.'**
  String get accountsRemoveSyncNote;

  /// No description provided for @accountsRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove account?'**
  String get accountsRemoveTitle;

  /// No description provided for @accountsRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get accountsRename;

  /// No description provided for @accountsRenameHelper.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to use \"{name}\"'**
  String accountsRenameHelper(String name);

  /// No description provided for @accountsRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename profile'**
  String get accountsRenameTitle;

  /// No description provided for @accountsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get accountsSave;

  /// No description provided for @accountsSheetEmpty.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet.'**
  String get accountsSheetEmpty;

  /// No description provided for @accountsTapToAdd.
  ///
  /// In en, this message translates to:
  /// **'Tap to add one'**
  String get accountsTapToAdd;

  /// Title of the accounts sheet and screen; tooltip of the account button without an account.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accountsTitle;

  /// No description provided for @appUpdateAlreadyRunning.
  ///
  /// In en, this message translates to:
  /// **'An update is already running.'**
  String get appUpdateAlreadyRunning;

  /// No description provided for @appUpdateChecksumMismatch.
  ///
  /// In en, this message translates to:
  /// **'The download is damaged (checksum mismatch).'**
  String get appUpdateChecksumMismatch;

  /// No description provided for @appUpdateDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed. Check your connection and try again.'**
  String get appUpdateDownloadFailed;

  /// No description provided for @appUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Update failed.'**
  String get appUpdateFailed;

  /// No description provided for @appUpdateFailedDetail.
  ///
  /// In en, this message translates to:
  /// **'Update failed: {detail}.'**
  String appUpdateFailedDetail(String detail);

  /// No description provided for @appUpdateInstallFailed.
  ///
  /// In en, this message translates to:
  /// **'Installation failed.'**
  String get appUpdateInstallFailed;

  /// No description provided for @appUpdateInstallFailedDetail.
  ///
  /// In en, this message translates to:
  /// **'Installation failed: {detail}.'**
  String appUpdateInstallFailedDetail(String detail);

  /// No description provided for @appUpdateNoChecksum.
  ///
  /// In en, this message translates to:
  /// **'This release has no checksum, so it can\'t be installed safely from the app. Download it from GitHub instead.'**
  String get appUpdateNoChecksum;

  /// Title and button of the screen that sets up a new calendar sync.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get calendarAddToCalendar;

  /// Appended to a calendar's name in the dropdown when the calendar app hides it.
  ///
  /// In en, this message translates to:
  /// **'· turned off in calendar app'**
  String get calendarChoiceHidden;

  /// Dropdown item: create a new calendar with this name.
  ///
  /// In en, this message translates to:
  /// **'New calendar \"{name}\"'**
  String calendarChoiceNew(String name);

  /// No description provided for @calendarChoiceSkip.
  ///
  /// In en, this message translates to:
  /// **'Don\'t add'**
  String get calendarChoiceSkip;

  /// No description provided for @calendarChooseOne.
  ///
  /// In en, this message translates to:
  /// **'Choose a calendar for at least one kind.'**
  String get calendarChooseOne;

  /// Result of a sync: events added; joined with the others by ", ".
  ///
  /// In en, this message translates to:
  /// **'{count} added'**
  String calendarCountAdded(int count);

  /// No description provided for @calendarCountRemoved.
  ///
  /// In en, this message translates to:
  /// **'{count} removed'**
  String calendarCountRemoved(int count);

  /// No description provided for @calendarCountUpdated.
  ///
  /// In en, this message translates to:
  /// **'{count} updated'**
  String calendarCountUpdated(int count);

  /// Name of a calendar the app creates in the phone's calendar, per lesson state.
  ///
  /// In en, this message translates to:
  /// **'{state, select, regular{{name} – Timetable} substitution{{name} – Substitutions} exam{{name} – Exams} cancelled{{name} – Cancelled} other{{name} – Timetable}}'**
  String calendarDefaultName(String name, String state);

  /// No description provided for @calendarDeleteCount.
  ///
  /// In en, this message translates to:
  /// **'Delete ({count})'**
  String calendarDeleteCount(int count);

  /// No description provided for @calendarDeleteLocal.
  ///
  /// In en, this message translates to:
  /// **'Delete calendars on this phone'**
  String get calendarDeleteLocal;

  /// No description provided for @calendarDeleteLocalBody.
  ///
  /// In en, this message translates to:
  /// **'These calendars only exist on this phone. They are deleted with all their events. Syncs using them stop adding to them.'**
  String get calendarDeleteLocalBody;

  /// No description provided for @calendarDeleteLocalTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete calendars on this phone?'**
  String get calendarDeleteLocalTitle;

  /// No description provided for @calendarDeletedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Deleted 1 calendar.} other{Deleted {count} calendars.}}'**
  String calendarDeletedCount(int count);

  /// No description provided for @calendarEmpty.
  ///
  /// In en, this message translates to:
  /// **'No timetable is synced to your calendar yet.\n\nOpen a timetable, tap Export, choose \"Calendar (.ics)\" and then \"Add to calendar\".'**
  String get calendarEmpty;

  /// No description provided for @calendarErrorAccountRemoved.
  ///
  /// In en, this message translates to:
  /// **'The account was removed.'**
  String get calendarErrorAccountRemoved;

  /// No description provided for @calendarErrorAppOnly.
  ///
  /// In en, this message translates to:
  /// **'Calendars are only available in the app.'**
  String get calendarErrorAppOnly;

  /// No description provided for @calendarErrorCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the calendar \"{name}\".'**
  String calendarErrorCreateFailed(String name);

  /// No description provided for @calendarErrorLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the timetable.'**
  String get calendarErrorLoadFailed;

  /// No description provided for @calendarErrorNoAccess.
  ///
  /// In en, this message translates to:
  /// **'No calendar access. Allow it in the system settings.'**
  String get calendarErrorNoAccess;

  /// No description provided for @calendarErrorNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection.'**
  String get calendarErrorNoConnection;

  /// No description provided for @calendarErrorOther.
  ///
  /// In en, this message translates to:
  /// **'Calendar error: {error}'**
  String calendarErrorOther(String error);

  /// No description provided for @calendarGoogleColours.
  ///
  /// In en, this message translates to:
  /// **'Set the colours of Google calendars in Google Calendar. The app can only colour calendars it created itself.'**
  String get calendarGoogleColours;

  /// No description provided for @calendarGoogleCreateButton.
  ///
  /// In en, this message translates to:
  /// **'Create calendar on the web'**
  String get calendarGoogleCreateButton;

  /// No description provided for @calendarGoogleCreateOnWeb.
  ///
  /// In en, this message translates to:
  /// **'For synced calendars, create them in Google Calendar on the web (this is not possible in the Google Calendar app), then come back and choose them below.'**
  String get calendarGoogleCreateOnWeb;

  /// No description provided for @calendarGooglePhoneOnly.
  ///
  /// In en, this message translates to:
  /// **'\"New calendar\" only creates a calendar on this phone. It is not synced to your Google account or other devices. Delete such calendars under Menu → Calendar sync → bin icon.'**
  String get calendarGooglePhoneOnly;

  /// No description provided for @calendarGoogleSyncOn.
  ///
  /// In en, this message translates to:
  /// **'Make sure sync is on: Google Calendar app → Settings → tap the calendar → Sync.'**
  String get calendarGoogleSyncOn;

  /// No description provided for @calendarGoogleTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync with your Google account'**
  String get calendarGoogleTitle;

  /// No description provided for @calendarGoogleWait.
  ///
  /// In en, this message translates to:
  /// **'New calendars can take a long time to reach the phone. If one is missing, wait about 15 minutes and tap ↻ (Refresh) at the top. It should show up then.'**
  String get calendarGoogleWait;

  /// No description provided for @calendarIntro.
  ///
  /// In en, this message translates to:
  /// **'Lessons of {name} are added to your calendar. Changes like substitutions and cancellations are updated whenever you open the app.'**
  String calendarIntro(String name);

  /// No description provided for @calendarKeepUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Keep up to date'**
  String get calendarKeepUpToDate;

  /// No description provided for @calendarKeepUpToDateHint.
  ///
  /// In en, this message translates to:
  /// **'Update the calendar when the app is opened'**
  String get calendarKeepUpToDateHint;

  /// No description provided for @calendarLastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced {date}'**
  String calendarLastSynced(String date);

  /// Subtitle of a sync that only runs when the user taps Sync now.
  ///
  /// In en, this message translates to:
  /// **'manual'**
  String get calendarManual;

  /// No description provided for @calendarNewHintAndroid.
  ///
  /// In en, this message translates to:
  /// **'A new calendar only exists on this phone (account \"{account}\"). In Google Calendar, open the menu and turn it on under \"{account}\" if it is not shown.'**
  String calendarNewHintAndroid(String account);

  /// No description provided for @calendarNewHintOther.
  ///
  /// In en, this message translates to:
  /// **'New calendars are created in iCloud, or on this device without iCloud.'**
  String get calendarNewHintOther;

  /// No description provided for @calendarNoLocal.
  ///
  /// In en, this message translates to:
  /// **'There are no calendars on this phone.'**
  String get calendarNoLocal;

  /// No description provided for @calendarRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh calendars'**
  String get calendarRefresh;

  /// No description provided for @calendarSaveAndSync.
  ///
  /// In en, this message translates to:
  /// **'Save and sync'**
  String get calendarSaveAndSync;

  /// No description provided for @calendarSavedGoogleHint.
  ///
  /// In en, this message translates to:
  /// **'{counts}. If the new calendars are missing in Google Calendar, turn on \"{account}\" in its menu.'**
  String calendarSavedGoogleHint(String counts, String account);

  /// No description provided for @calendarStateCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled lessons'**
  String get calendarStateCancelled;

  /// No description provided for @calendarStateExam.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get calendarStateExam;

  /// No description provided for @calendarStateRegular.
  ///
  /// In en, this message translates to:
  /// **'Regular lessons'**
  String get calendarStateRegular;

  /// No description provided for @calendarStateSubstitution.
  ///
  /// In en, this message translates to:
  /// **'Substitutions'**
  String get calendarStateSubstitution;

  /// No description provided for @calendarStopBody.
  ///
  /// In en, this message translates to:
  /// **'Calendars created for this timetable are deleted. Lessons added to your own calendars are removed.'**
  String get calendarStopBody;

  /// No description provided for @calendarStopSync.
  ///
  /// In en, this message translates to:
  /// **'Stop sync'**
  String get calendarStopSync;

  /// No description provided for @calendarStopTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop calendar sync?'**
  String get calendarStopTitle;

  /// No description provided for @calendarStoppedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Stopped 1 sync without a calendar.} other{Stopped {count} syncs without a calendar.}}'**
  String calendarStoppedCount(int count);

  /// No description provided for @calendarSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get calendarSyncNow;

  /// No description provided for @calendarSyncedAt.
  ///
  /// In en, this message translates to:
  /// **'synced {date}'**
  String calendarSyncedAt(String date);

  /// Title of the calendar sync screens (timetables kept in the phone's calendar).
  ///
  /// In en, this message translates to:
  /// **'Calendar sync'**
  String get calendarTitle;

  /// No description provided for @calendarUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Calendar is up to date'**
  String get calendarUpToDate;

  /// Subtitle of a sync: how many weeks are synced (2, 4, 8 or 12).
  ///
  /// In en, this message translates to:
  /// **'{count} weeks'**
  String calendarWeeks(int count);

  /// No description provided for @calendarWeeksAhead.
  ///
  /// In en, this message translates to:
  /// **'Weeks ahead'**
  String get calendarWeeksAhead;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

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

  /// No description provided for @exportAddToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get exportAddToCalendar;

  /// Button that creates and shares the export file (verb)
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get exportButton;

  /// PDF/XLSX cell: state of a substitution and the originally planned names
  ///
  /// In en, this message translates to:
  /// **'{status} (was {names})'**
  String exportCellReplaced(String status, String names);

  /// No description provided for @exportColorsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Lesson colors from the timetable settings'**
  String get exportColorsSubtitle;

  /// No description provided for @exportColorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Include colors'**
  String get exportColorsTitle;

  /// No description provided for @exportColumnClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get exportColumnClasses;

  /// No description provided for @exportColumnDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get exportColumnDate;

  /// No description provided for @exportColumnDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get exportColumnDay;

  /// CSV/XLSX column: end time of the lesson
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get exportColumnEnd;

  /// No description provided for @exportColumnInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get exportColumnInfo;

  /// CSV/XLSX column: lesson number(s) from the time grid, e.g. 3 or 1–2
  ///
  /// In en, this message translates to:
  /// **'Lesson'**
  String get exportColumnLesson;

  /// No description provided for @exportColumnRooms.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get exportColumnRooms;

  /// CSV/XLSX column: start time of the lesson
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get exportColumnStart;

  /// No description provided for @exportColumnStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get exportColumnStatus;

  /// No description provided for @exportColumnSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get exportColumnSubject;

  /// CSV/XLSX column: long name of the subject
  ///
  /// In en, this message translates to:
  /// **'Subject (long)'**
  String get exportColumnSubjectLong;

  /// No description provided for @exportColumnTeachers.
  ///
  /// In en, this message translates to:
  /// **'Teachers'**
  String get exportColumnTeachers;

  /// No description provided for @exportDownloadIcs.
  ///
  /// In en, this message translates to:
  /// **'Download .ics'**
  String get exportDownloadIcs;

  /// No description provided for @exportErrorFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String exportErrorFailed(String error);

  /// No description provided for @exportErrorLoad.
  ///
  /// In en, this message translates to:
  /// **'Could not load the timetable'**
  String get exportErrorLoad;

  /// No description provided for @exportErrorNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection – could not load the timetable.'**
  String get exportErrorNoConnection;

  /// No description provided for @exportErrorNoLessons.
  ///
  /// In en, this message translates to:
  /// **'No lessons to export'**
  String get exportErrorNoLessons;

  /// Calendar event title of a cancelled lesson
  ///
  /// In en, this message translates to:
  /// **'Cancelled: {title}'**
  String exportEventCancelled(String title);

  /// No description provided for @exportEventClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes: {names}'**
  String exportEventClasses(String names);

  /// No description provided for @exportEventExam.
  ///
  /// In en, this message translates to:
  /// **'Exam: {title}'**
  String exportEventExam(String title);

  /// Calendar event description: the originally planned teachers/rooms of a substitution
  ///
  /// In en, this message translates to:
  /// **'Instead of: {names}'**
  String exportEventInsteadOf(String names);

  /// Calendar event description: the lesson numbers
  ///
  /// In en, this message translates to:
  /// **'Lesson {numbers}'**
  String exportEventLessonNumbers(String numbers);

  /// No description provided for @exportEventSubject.
  ///
  /// In en, this message translates to:
  /// **'Subject: {subject}'**
  String exportEventSubject(String subject);

  /// No description provided for @exportEventTeachers.
  ///
  /// In en, this message translates to:
  /// **'Teachers: {names}'**
  String exportEventTeachers(String names);

  /// Calendar event title of a lesson without subject or title
  ///
  /// In en, this message translates to:
  /// **'Lesson'**
  String get exportEventUntitled;

  /// Export format chip: iCalendar file
  ///
  /// In en, this message translates to:
  /// **'Calendar (.ics)'**
  String get exportFormatCalendar;

  /// No description provided for @exportIcsRegularHint.
  ///
  /// In en, this message translates to:
  /// **'Weekly repeating events until the end of the school year, holidays left out.'**
  String get exportIcsRegularHint;

  /// No description provided for @exportIcsWeekHint.
  ///
  /// In en, this message translates to:
  /// **'One event per lesson; cancelled lessons are marked as cancelled.'**
  String get exportIcsWeekHint;

  /// No description provided for @exportLandscapeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A4, one page'**
  String get exportLandscapeSubtitle;

  /// PDF page orientation switch
  ///
  /// In en, this message translates to:
  /// **'Landscape'**
  String get exportLandscapeTitle;

  /// No description provided for @exportNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get exportNextWeek;

  /// No description provided for @exportPdfFooter.
  ///
  /// In en, this message translates to:
  /// **'Exported with better-betteruntis · {date}'**
  String exportPdfFooter(String date);

  /// No description provided for @exportPickWeekHelp.
  ///
  /// In en, this message translates to:
  /// **'Pick a day of the week'**
  String get exportPickWeekHelp;

  /// No description provided for @exportPreviousWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get exportPreviousWeek;

  /// No description provided for @exportProgressBuildingRegular.
  ///
  /// In en, this message translates to:
  /// **'Building regular timetable…'**
  String get exportProgressBuildingRegular;

  /// No description provided for @exportProgressCreating.
  ///
  /// In en, this message translates to:
  /// **'Creating {format}…'**
  String exportProgressCreating(String format);

  /// No description provided for @exportProgressDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get exportProgressDownloading;

  /// No description provided for @exportProgressExporting.
  ///
  /// In en, this message translates to:
  /// **'Exporting…'**
  String get exportProgressExporting;

  /// No description provided for @exportProgressLoadingWeek.
  ///
  /// In en, this message translates to:
  /// **'Loading week…'**
  String get exportProgressLoadingWeek;

  /// No description provided for @exportProgressLoadingWeekOf.
  ///
  /// In en, this message translates to:
  /// **'Loading week {current} of {total}…'**
  String exportProgressLoadingWeekOf(int current, int total);

  /// No description provided for @exportProgressPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing…'**
  String get exportProgressPreparing;

  /// No description provided for @exportProgressSharing.
  ///
  /// In en, this message translates to:
  /// **'Sharing…'**
  String get exportProgressSharing;

  /// No description provided for @exportRegularHint.
  ///
  /// In en, this message translates to:
  /// **'The usual weekly timetable without substitutions or cancellations, derived from the next {weeks} weeks.'**
  String exportRegularHint(int weeks);

  /// The usual weekly timetable without substitutions: export option and title of such an export
  ///
  /// In en, this message translates to:
  /// **'Regular timetable'**
  String get exportRegularTimetable;

  /// No description provided for @exportSectionFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get exportSectionFormat;

  /// CSV field separator (comma or semicolon)
  ///
  /// In en, this message translates to:
  /// **'Separator'**
  String get exportSectionSeparator;

  /// Export sheet section: what to export (regular timetable or a specific week)
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get exportSectionWhat;

  /// No description provided for @exportSeparatorComma.
  ///
  /// In en, this message translates to:
  /// **'Comma ( , )'**
  String get exportSeparatorComma;

  /// No description provided for @exportSeparatorSemicolon.
  ///
  /// In en, this message translates to:
  /// **'Semicolon ( ; )'**
  String get exportSeparatorSemicolon;

  /// Name of the XLSX sheet with one row per lesson
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get exportSheetLessons;

  /// Name of the XLSX sheet with the timetable grid
  ///
  /// In en, this message translates to:
  /// **'Timetable'**
  String get exportSheetTimetable;

  /// No description provided for @exportSpecificWeek.
  ///
  /// In en, this message translates to:
  /// **'Specific week'**
  String get exportSpecificWeek;

  /// State of a lesson in an export: the lesson is cancelled
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get exportStatusCancelled;

  /// No description provided for @exportStatusExam.
  ///
  /// In en, this message translates to:
  /// **'Exam'**
  String get exportStatusExam;

  /// State of a lesson in an export (CSV column, PDF/XLSX cell): takes place as planned
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get exportStatusRegular;

  /// No description provided for @exportStatusSubstitution.
  ///
  /// In en, this message translates to:
  /// **'Substitution'**
  String get exportStatusSubstitution;

  /// No description provided for @exportTextSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Font sizes, bold subject and centering from the timetable settings'**
  String get exportTextSubtitle;

  /// No description provided for @exportTextTitle.
  ///
  /// In en, this message translates to:
  /// **'Use text settings'**
  String get exportTextTitle;

  /// No description provided for @exportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export timetable'**
  String get exportTitle;

  /// No description provided for @infocenterAbsence.
  ///
  /// In en, this message translates to:
  /// **'Absence'**
  String get infocenterAbsence;

  /// No description provided for @infocenterAbsenceDeleted.
  ///
  /// In en, this message translates to:
  /// **'Absence deleted'**
  String get infocenterAbsenceDeleted;

  /// No description provided for @infocenterAbsenceReported.
  ///
  /// In en, this message translates to:
  /// **'Absence reported'**
  String get infocenterAbsenceReported;

  /// No description provided for @infocenterAbsencesBySubject.
  ///
  /// In en, this message translates to:
  /// **'Absences by subject'**
  String get infocenterAbsencesBySubject;

  /// No description provided for @infocenterAbsencesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load absences'**
  String get infocenterAbsencesLoadFailed;

  /// No description provided for @infocenterAllAbsences.
  ///
  /// In en, this message translates to:
  /// **'All absences'**
  String get infocenterAllAbsences;

  /// Name of an attachment that has no file name.
  ///
  /// In en, this message translates to:
  /// **'Attachment'**
  String get infocenterAttachment;

  /// No description provided for @infocenterAttachmentsCount.
  ///
  /// In en, this message translates to:
  /// **'Attachments ({count})'**
  String infocenterAttachmentsCount(int count);

  /// No description provided for @infocenterAttendanceAll.
  ///
  /// In en, this message translates to:
  /// **'Attendance in all subjects'**
  String get infocenterAttendanceAll;

  /// No description provided for @infocenterAttendanceExplained.
  ///
  /// In en, this message translates to:
  /// **'Attendance is the share of lesson time you were there. Cancelled lessons don\'t count. A lesson counts as missed with any absence in it, also arriving late or leaving early.'**
  String get infocenterAttendanceExplained;

  /// Screen-reader label of a subject's attendance bar.
  ///
  /// In en, this message translates to:
  /// **'Attendance {percent}'**
  String infocenterAttendanceValue(String percent);

  /// Chip that opens the absences per subject.
  ///
  /// In en, this message translates to:
  /// **'By subject'**
  String get infocenterBySubject;

  /// No description provided for @infocenterCannotChangeAbsence.
  ///
  /// In en, this message translates to:
  /// **'The school doesn\'t let you change this absence anymore.'**
  String get infocenterCannotChangeAbsence;

  /// No description provided for @infocenterCheckConnection.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get infocenterCheckConnection;

  /// No description provided for @infocenterCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get infocenterCompleted;

  /// Chip on homework or exams the user added themselves (not from the school).
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get infocenterCustom;

  /// No description provided for @infocenterDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get infocenterDelete;

  /// No description provided for @infocenterDeleteAbsence.
  ///
  /// In en, this message translates to:
  /// **'Delete absence'**
  String get infocenterDeleteAbsence;

  /// No description provided for @infocenterDeleteAbsenceBody.
  ///
  /// In en, this message translates to:
  /// **'It will be removed from WebUntis, so the school no longer sees it.'**
  String get infocenterDeleteAbsenceBody;

  /// No description provided for @infocenterDeleteAbsenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this absence?'**
  String get infocenterDeleteAbsenceTitle;

  /// No description provided for @infocenterDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t delete: {error}'**
  String infocenterDeleteFailed(String error);

  /// Tooltip: hide the error banner.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get infocenterDismiss;

  /// Chip on completed homework (adjective, not a button).
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get infocenterDone;

  /// No description provided for @infocenterDueOn.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String infocenterDueOn(String date);

  /// No description provided for @infocenterDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get infocenterDueToday;

  /// No description provided for @infocenterDueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Due tomorrow'**
  String get infocenterDueTomorrow;

  /// No description provided for @infocenterDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get infocenterDuration;

  /// No description provided for @infocenterEditHomework.
  ///
  /// In en, this message translates to:
  /// **'Edit homework'**
  String get infocenterEditHomework;

  /// No description provided for @infocenterEnteredBy.
  ///
  /// In en, this message translates to:
  /// **'Entered by'**
  String get infocenterEnteredBy;

  /// No description provided for @infocenterErrorNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection.'**
  String get infocenterErrorNoConnection;

  /// No description provided for @infocenterErrorNoRight.
  ///
  /// In en, this message translates to:
  /// **'Your school doesn\'t allow this for your account.'**
  String get infocenterErrorNoRight;

  /// No description provided for @infocenterErrorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server didn\'t respond.'**
  String get infocenterErrorTimeout;

  /// No description provided for @infocenterErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong: {error}'**
  String infocenterErrorUnknown(String error);

  /// No description provided for @infocenterExam.
  ///
  /// In en, this message translates to:
  /// **'Exam'**
  String get infocenterExam;

  /// No description provided for @infocenterExamDetails.
  ///
  /// In en, this message translates to:
  /// **'Exam details'**
  String get infocenterExamDetails;

  /// No description provided for @infocenterExamsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load exams'**
  String get infocenterExamsLoadFailed;

  /// Section title: exams that are over.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get infocenterExamsPast;

  /// No description provided for @infocenterExamsPastCount.
  ///
  /// In en, this message translates to:
  /// **'Past ({count})'**
  String infocenterExamsPastCount(int count);

  /// Section title: exams still to come.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get infocenterExamsUpcoming;

  /// Label: the excuse status of an absence (noun).
  ///
  /// In en, this message translates to:
  /// **'Excuse'**
  String get infocenterExcuse;

  /// No description provided for @infocenterExcuseValue.
  ///
  /// In en, this message translates to:
  /// **'Excuse: {status}'**
  String infocenterExcuseValue(String status);

  /// No description provided for @infocenterExcused.
  ///
  /// In en, this message translates to:
  /// **'Excused'**
  String get infocenterExcused;

  /// No description provided for @infocenterGrade.
  ///
  /// In en, this message translates to:
  /// **'Grade: {grade}'**
  String infocenterGrade(String grade);

  /// No description provided for @infocenterHasAttachments.
  ///
  /// In en, this message translates to:
  /// **'Has attachments'**
  String get infocenterHasAttachments;

  /// Title of one homework card without a subject (singular).
  ///
  /// In en, this message translates to:
  /// **'Homework'**
  String get infocenterHomeworkItem;

  /// No description provided for @infocenterHomeworkLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load homework'**
  String get infocenterHomeworkLoadFailed;

  /// No description provided for @infocenterHomeworkNext2Weeks.
  ///
  /// In en, this message translates to:
  /// **'Next 2 weeks'**
  String get infocenterHomeworkNext2Weeks;

  /// No description provided for @infocenterHomeworkPast4Weeks.
  ///
  /// In en, this message translates to:
  /// **'Past 4 weeks'**
  String get infocenterHomeworkPast4Weeks;

  /// No description provided for @infocenterHomeworkThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get infocenterHomeworkThisWeek;

  /// A duration in hours, short.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String infocenterHours(String hours);

  /// Countdown to an exam (count is 2 or more).
  ///
  /// In en, this message translates to:
  /// **'in {count} days'**
  String infocenterInDays(int count);

  /// Countdown to an exam (count is 2 or more).
  ///
  /// In en, this message translates to:
  /// **'in {count} weeks'**
  String infocenterInWeeks(int count);

  /// No description provided for @infocenterInbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get infocenterInbox;

  /// No description provided for @infocenterInboxEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your inbox is empty'**
  String get infocenterInboxEmpty;

  /// No description provided for @infocenterInboxLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the inbox'**
  String get infocenterInboxLoadFailed;

  /// No description provided for @infocenterLastChangedBy.
  ///
  /// In en, this message translates to:
  /// **'Last changed by'**
  String get infocenterLastChangedBy;

  /// No description provided for @infocenterLessonCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 lesson} other{{count} lessons}}'**
  String infocenterLessonCount(int count);

  /// No description provided for @infocenterLinkOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the link'**
  String get infocenterLinkOpenFailed;

  /// Screen-reader label of the loading placeholder.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get infocenterLoading;

  /// No description provided for @infocenterMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get infocenterMessage;

  /// No description provided for @infocenterMessageLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the message'**
  String get infocenterMessageLoadFailed;

  /// Title of the messages screen for anonymous (school-only) accounts.
  ///
  /// In en, this message translates to:
  /// **'Messages of the day'**
  String get infocenterMessagesOfTheDay;

  /// No description provided for @infocenterMissedLessons.
  ///
  /// In en, this message translates to:
  /// **'Missed lessons'**
  String get infocenterMissedLessons;

  /// No description provided for @infocenterMotdLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load messages of the day'**
  String get infocenterMotdLoadFailed;

  /// No description provided for @infocenterNewestFirst.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get infocenterNewestFirst;

  /// No description provided for @infocenterNextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get infocenterNextDay;

  /// No description provided for @infocenterNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get infocenterNo;

  /// No description provided for @infocenterNoAbsences.
  ///
  /// In en, this message translates to:
  /// **'No absences'**
  String get infocenterNoAbsences;

  /// No description provided for @infocenterNoAbsencesInRange.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded in this time range.'**
  String get infocenterNoAbsencesInRange;

  /// No description provided for @infocenterNoAccountMessage.
  ///
  /// In en, this message translates to:
  /// **'Add an account to see its messages.'**
  String get infocenterNoAccountMessage;

  /// No description provided for @infocenterNoAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'No account'**
  String get infocenterNoAccountTitle;

  /// No description provided for @infocenterNoExamsNext8Weeks.
  ///
  /// In en, this message translates to:
  /// **'Nothing scheduled in the next 8 weeks.'**
  String get infocenterNoExamsNext8Weeks;

  /// No description provided for @infocenterNoHomework.
  ///
  /// In en, this message translates to:
  /// **'No homework'**
  String get infocenterNoHomework;

  /// No description provided for @infocenterNoHomeworkCheer.
  ///
  /// In en, this message translates to:
  /// **'No homework 🎉'**
  String get infocenterNoHomeworkCheer;

  /// No description provided for @infocenterNoHomeworkPast4Weeks.
  ///
  /// In en, this message translates to:
  /// **'No homework in the past four weeks.'**
  String get infocenterNoHomeworkPast4Weeks;

  /// No description provided for @infocenterNoLessonsInRange.
  ///
  /// In en, this message translates to:
  /// **'No lessons in this time range'**
  String get infocenterNoLessonsInRange;

  /// No description provided for @infocenterNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get infocenterNoMatches;

  /// No description provided for @infocenterNoMatchesMessage.
  ///
  /// In en, this message translates to:
  /// **'No teacher or room matches your search.'**
  String get infocenterNoMatchesMessage;

  /// No description provided for @infocenterNoMessagesOnDay.
  ///
  /// In en, this message translates to:
  /// **'No messages on this day'**
  String get infocenterNoMessagesOnDay;

  /// No description provided for @infocenterNoMessagesToday.
  ///
  /// In en, this message translates to:
  /// **'No messages today'**
  String get infocenterNoMessagesToday;

  /// No description provided for @infocenterNoOfficeHours.
  ///
  /// In en, this message translates to:
  /// **'No office hours'**
  String get infocenterNoOfficeHours;

  /// No description provided for @infocenterNoOfficeHoursAll.
  ///
  /// In en, this message translates to:
  /// **'None in the next two weeks.'**
  String get infocenterNoOfficeHoursAll;

  /// No description provided for @infocenterNoOfficeHoursForClass.
  ///
  /// In en, this message translates to:
  /// **'None for your class in the next two weeks.'**
  String get infocenterNoOfficeHoursForClass;

  /// No description provided for @infocenterNoPastExams.
  ///
  /// In en, this message translates to:
  /// **'No exams in the past 8 weeks.'**
  String get infocenterNoPastExams;

  /// A message without a subject line (email subject, not a school subject).
  ///
  /// In en, this message translates to:
  /// **'(No subject)'**
  String get infocenterNoSubject;

  /// No description provided for @infocenterNoUnexcusedAbsences.
  ///
  /// In en, this message translates to:
  /// **'No unexcused absences'**
  String get infocenterNoUnexcusedAbsences;

  /// No description provided for @infocenterNoUpcomingExams.
  ///
  /// In en, this message translates to:
  /// **'No upcoming exams'**
  String get infocenterNoUpcomingExams;

  /// No description provided for @infocenterNotAvailableMessage.
  ///
  /// In en, this message translates to:
  /// **'Your school doesn\'t offer this for your account.'**
  String get infocenterNotAvailableMessage;

  /// No description provided for @infocenterNotAvailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get infocenterNotAvailableTitle;

  /// No description provided for @infocenterNotCompleted.
  ///
  /// In en, this message translates to:
  /// **'Not completed'**
  String get infocenterNotCompleted;

  /// No description provided for @infocenterNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get infocenterNote;

  /// No description provided for @infocenterNothingDueNext2Weeks.
  ///
  /// In en, this message translates to:
  /// **'Nothing is due in the next two weeks.'**
  String get infocenterNothingDueNext2Weeks;

  /// No description provided for @infocenterNothingDueThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Nothing is due this week.'**
  String get infocenterNothingDueThisWeek;

  /// No description provided for @infocenterOfficeHoursLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load office hours'**
  String get infocenterOfficeHoursLoadFailed;

  /// No description provided for @infocenterOldestFirst.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get infocenterOldestFirst;

  /// No description provided for @infocenterOnlyMyClass.
  ///
  /// In en, this message translates to:
  /// **'Only my class'**
  String get infocenterOnlyMyClass;

  /// Filter chip: show only unexcused absences.
  ///
  /// In en, this message translates to:
  /// **'Only unexcused'**
  String get infocenterOnlyUnexcused;

  /// No description provided for @infocenterOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get infocenterOverdue;

  /// Chip on an absence that covers only some lessons of the day.
  ///
  /// In en, this message translates to:
  /// **'{lessons, plural, =1{Partial · {affected} of 1 lesson} other{Partial · {affected} of {lessons} lessons}}'**
  String infocenterPartialDay(int affected, int lessons);

  /// No description provided for @infocenterPastExamsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load past exams'**
  String get infocenterPastExamsLoadFailed;

  /// intl DateFormat pattern (not text): weekday, day and month, e.g. 'Fri, 14 Nov'.
  ///
  /// In en, this message translates to:
  /// **'EEE, d MMM'**
  String get infocenterPatternDay;

  /// intl DateFormat pattern (not text): day and month, e.g. '14 Nov'.
  ///
  /// In en, this message translates to:
  /// **'d MMM'**
  String get infocenterPatternDayMonth;

  /// intl DateFormat pattern (not text): day, month and year.
  ///
  /// In en, this message translates to:
  /// **'d MMM yyyy'**
  String get infocenterPatternDayMonthYear;

  /// intl DateFormat pattern (not text): weekday, date and time.
  ///
  /// In en, this message translates to:
  /// **'EEE, d MMM yyyy, HH:mm'**
  String get infocenterPatternDayStamp;

  /// intl DateFormat pattern (not text): weekday, day, month and year.
  ///
  /// In en, this message translates to:
  /// **'EEE, d MMM yyyy'**
  String get infocenterPatternDayYear;

  /// intl DateFormat pattern (not text): date and time.
  ///
  /// In en, this message translates to:
  /// **'d MMM yyyy, HH:mm'**
  String get infocenterPatternStamp;

  /// No description provided for @infocenterPercent.
  ///
  /// In en, this message translates to:
  /// **'{value} %'**
  String infocenterPercent(String value);

  /// No description provided for @infocenterPreviousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get infocenterPreviousDay;

  /// Time range of the absences list: the last N days.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day} other{{days} days}}'**
  String infocenterRangeDays(int days);

  /// No description provided for @infocenterRangeSchoolYear.
  ///
  /// In en, this message translates to:
  /// **'School year'**
  String get infocenterRangeSchoolYear;

  /// No description provided for @infocenterRangeUpToToday.
  ///
  /// In en, this message translates to:
  /// **'{range}, up to today'**
  String infocenterRangeUpToToday(String range);

  /// No description provided for @infocenterReason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get infocenterReason;

  /// No description provided for @infocenterRecordLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load who entered this absence.'**
  String get infocenterRecordLoadFailed;

  /// The user is signed up for this office hour.
  ///
  /// In en, this message translates to:
  /// **'Registered'**
  String get infocenterRegistered;

  /// No description provided for @infocenterRegistrationPossible.
  ///
  /// In en, this message translates to:
  /// **'Registration possible'**
  String get infocenterRegistrationPossible;

  /// Button and screen title: report an absence to the school.
  ///
  /// In en, this message translates to:
  /// **'Report absence'**
  String get infocenterReportAbsence;

  /// No description provided for @infocenterReportBlocked.
  ///
  /// In en, this message translates to:
  /// **'Your school doesn\'t allow reporting absences for this account. Please contact the school directly.'**
  String get infocenterReportBlocked;

  /// No description provided for @infocenterReportChild.
  ///
  /// In en, this message translates to:
  /// **'Child'**
  String get infocenterReportChild;

  /// No description provided for @infocenterReportChooseChild.
  ///
  /// In en, this message translates to:
  /// **'Choose a child.'**
  String get infocenterReportChooseChild;

  /// No description provided for @infocenterReportChooseReason.
  ///
  /// In en, this message translates to:
  /// **'Choose a reason.'**
  String get infocenterReportChooseReason;

  /// No description provided for @infocenterReportEndBeforeStart.
  ///
  /// In en, this message translates to:
  /// **'The end must be after the start.'**
  String get infocenterReportEndBeforeStart;

  /// No description provided for @infocenterReportErrorNoRight.
  ///
  /// In en, this message translates to:
  /// **'Your school doesn\'t allow reporting absences for this account.'**
  String get infocenterReportErrorNoRight;

  /// No description provided for @infocenterReportErrorOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Please try again when online.'**
  String get infocenterReportErrorOffline;

  /// No description provided for @infocenterReportErrorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server didn\'t respond. Please try again.'**
  String get infocenterReportErrorTimeout;

  /// No description provided for @infocenterReportFooter.
  ///
  /// In en, this message translates to:
  /// **'The school sees the absence right away; whether it is excused is decided by the school.'**
  String get infocenterReportFooter;

  /// No description provided for @infocenterReportFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get infocenterReportFrom;

  /// No description provided for @infocenterReportNoReasons.
  ///
  /// In en, this message translates to:
  /// **'The school offers no absence reasons; the absence is sent without one.'**
  String get infocenterReportNoReasons;

  /// No description provided for @infocenterReportNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. ill with a fever'**
  String get infocenterReportNoteHint;

  /// No description provided for @infocenterReportNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get infocenterReportNoteLabel;

  /// No description provided for @infocenterReportNoteTooLong.
  ///
  /// In en, this message translates to:
  /// **'The note is too long (max. {max} characters).'**
  String infocenterReportNoteTooLong(int max);

  /// No description provided for @infocenterReportReasonsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the absence reasons: {error}'**
  String infocenterReportReasonsFailed(String error);

  /// No description provided for @infocenterReportReasonsNotice.
  ///
  /// In en, this message translates to:
  /// **'Reasons from the school data are shown ({notice}).'**
  String infocenterReportReasonsNotice(String notice);

  /// No description provided for @infocenterReportSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get infocenterReportSend;

  /// No description provided for @infocenterReportTooLong.
  ///
  /// In en, this message translates to:
  /// **'An absence can last at most a year.'**
  String get infocenterReportTooLong;

  /// No description provided for @infocenterReportUntil.
  ///
  /// In en, this message translates to:
  /// **'Until'**
  String get infocenterReportUntil;

  /// No description provided for @infocenterReportWholeDay.
  ///
  /// In en, this message translates to:
  /// **'Whole school day'**
  String get infocenterReportWholeDay;

  /// No description provided for @infocenterRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get infocenterRetry;

  /// No description provided for @infocenterSearchTeachersRooms.
  ///
  /// In en, this message translates to:
  /// **'Search teachers or rooms'**
  String get infocenterSearchTeachersRooms;

  /// Banner when a refresh failed but cached data is shown; {error} is a full sentence.
  ///
  /// In en, this message translates to:
  /// **'{error} Showing saved data.'**
  String infocenterShowingSavedData(String error);

  /// No description provided for @infocenterStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get infocenterStatus;

  /// No description provided for @infocenterSubjectMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed {missed} of {lessons} lessons'**
  String infocenterSubjectMissed(int missed, int lessons);

  /// No description provided for @infocenterSubjectNoAbsences.
  ///
  /// In en, this message translates to:
  /// **'{lessons, plural, =1{No absences · 1 lesson} other{No absences · {lessons} lessons}}'**
  String infocenterSubjectNoAbsences(int lessons);

  /// Number of missed lessons of a subject that are unexcused.
  ///
  /// In en, this message translates to:
  /// **'{count} unexcused'**
  String infocenterSubjectUnexcused(int count);

  /// Label under the number of absences in the summary card.
  ///
  /// In en, this message translates to:
  /// **'Absences'**
  String get infocenterSummaryAbsences;

  /// Label under the total hours of absence in the summary card.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get infocenterSummaryTotal;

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

  /// Fallback name of a teacher without a name.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get infocenterTeacher;

  /// No description provided for @infocenterTimeRange.
  ///
  /// In en, this message translates to:
  /// **'Time range'**
  String get infocenterTimeRange;

  /// No description provided for @infocenterTimetableLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the timetable'**
  String get infocenterTimetableLoadFailed;

  /// No description provided for @infocenterTimetableNeeded.
  ///
  /// In en, this message translates to:
  /// **'The lessons are needed to work out the attendance.'**
  String get infocenterTimetableNeeded;

  /// No description provided for @infocenterToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get infocenterToday;

  /// No description provided for @infocenterTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get infocenterTomorrow;

  /// Status of an absence (chip, summary label).
  ///
  /// In en, this message translates to:
  /// **'Unexcused'**
  String get infocenterUnexcused;

  /// No description provided for @infocenterUnknownSender.
  ///
  /// In en, this message translates to:
  /// **'Unknown sender'**
  String get infocenterUnknownSender;

  /// Status of an absence that lies in the future.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get infocenterUpcoming;

  /// No description provided for @infocenterUserParent.
  ///
  /// In en, this message translates to:
  /// **'Parent ({user})'**
  String infocenterUserParent(String user);

  /// No description provided for @infocenterUserTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher ({user})'**
  String infocenterUserTeacher(String user);

  /// Who entered an absence: this account.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get infocenterUserYou;

  /// No description provided for @infocenterWasDueOn.
  ///
  /// In en, this message translates to:
  /// **'Was due {date}'**
  String infocenterWasDueOn(String date);

  /// No description provided for @infocenterWasDueYesterday.
  ///
  /// In en, this message translates to:
  /// **'Was due yesterday'**
  String get infocenterWasDueYesterday;

  /// No description provided for @infocenterWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get infocenterWhen;

  /// No description provided for @infocenterWholeDay.
  ///
  /// In en, this message translates to:
  /// **'Whole day'**
  String get infocenterWholeDay;

  /// No description provided for @infocenterYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get infocenterYes;

  /// No description provided for @infocenterYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get infocenterYesterday;

  /// Screen-reader label of the icon on homework the user added.
  ///
  /// In en, this message translates to:
  /// **'Your homework'**
  String get infocenterYourHomework;

  /// No description provided for @loginAccountNotSaved.
  ///
  /// In en, this message translates to:
  /// **'Logged in, but the account couldn\'t be saved on this device. Please try again.'**
  String get loginAccountNotSaved;

  /// No description provided for @loginAddAnotherBody.
  ///
  /// In en, this message translates to:
  /// **'Same school or a different one — switch between them anytime.'**
  String get loginAddAnotherBody;

  /// No description provided for @loginAddAnotherTitle.
  ///
  /// In en, this message translates to:
  /// **'Add another account'**
  String get loginAddAnotherTitle;

  /// Expandable section of the login form with the server field.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get loginAdvanced;

  /// No description provided for @loginAlreadyAddedBody.
  ///
  /// In en, this message translates to:
  /// **'{account} at {school} is already on this device.'**
  String loginAlreadyAddedBody(String account, String school);

  /// No description provided for @loginAlreadyAddedTitle.
  ///
  /// In en, this message translates to:
  /// **'Already added'**
  String get loginAlreadyAddedTitle;

  /// No description provided for @loginAnonymous.
  ///
  /// In en, this message translates to:
  /// **'Log in anonymously'**
  String get loginAnonymous;

  /// No description provided for @loginAnonymousBody.
  ///
  /// In en, this message translates to:
  /// **'View the school\'s public timetable without an account (if your school allows it).'**
  String get loginAnonymousBody;

  /// Button on the school card of the login form: go back and pick another school.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get loginChangeSchool;

  /// Tooltip of the button that clears the school search field.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get loginClearSearch;

  /// Snack bar when the demo login failed; message is the login error.
  ///
  /// In en, this message translates to:
  /// **'The demo isn\'t available right now. {message}'**
  String loginDemoUnavailable(String message);

  /// No description provided for @loginDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'BetterBetterUntis is an independent app. It is not affiliated with, endorsed by or connected to Untis GmbH in any way. WebUntis is a trademark of Untis GmbH.'**
  String get loginDisclaimer;

  /// No description provided for @loginEnterManually.
  ///
  /// In en, this message translates to:
  /// **'Enter details manually'**
  String get loginEnterManually;

  /// No description provided for @loginErrorClientTime.
  ///
  /// In en, this message translates to:
  /// **'Your device clock seems off. Turn on automatic date & time in your device settings, then try again.'**
  String get loginErrorClientTime;

  /// No description provided for @loginErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get loginErrorGeneric;

  /// No description provided for @loginErrorLocked.
  ///
  /// In en, this message translates to:
  /// **'This account is temporarily locked after too many attempts. Wait a bit, then try again.'**
  String get loginErrorLocked;

  /// No description provided for @loginErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the server. Check your internet connection and try again.'**
  String get loginErrorNetwork;

  /// No description provided for @loginErrorNoPublicAccess.
  ///
  /// In en, this message translates to:
  /// **'This school doesn\'t offer a public timetable. Log in with your own account instead.'**
  String get loginErrorNoPublicAccess;

  /// No description provided for @loginErrorNoRight.
  ///
  /// In en, this message translates to:
  /// **'Your account isn\'t allowed to use the mobile app. Ask your school\'s WebUntis admin.'**
  String get loginErrorNoRight;

  /// Unknown login error: Untis error code and the server's (untranslated) message.
  ///
  /// In en, this message translates to:
  /// **'Login failed ({code}). {message}'**
  String loginErrorOther(String code, String message);

  /// No description provided for @loginErrorPassword.
  ///
  /// In en, this message translates to:
  /// **'That username and password don\'t match. Check them and try again.'**
  String get loginErrorPassword;

  /// No description provided for @loginErrorSchool.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find that school on the server. Check the school name.'**
  String get loginErrorSchool;

  /// No description provided for @loginErrorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server didn\'t answer in time. If you just mistyped your password, Untis may be slowing down repeated attempts. Wait a minute, check your password, and try again.'**
  String get loginErrorTimeout;

  /// No description provided for @loginErrorTooManyResults.
  ///
  /// In en, this message translates to:
  /// **'Too many schools match. Be more specific.'**
  String get loginErrorTooManyResults;

  /// No description provided for @loginErrorTwoFactor.
  ///
  /// In en, this message translates to:
  /// **'This account needs a two-factor code.'**
  String get loginErrorTwoFactor;

  /// No description provided for @loginFindSchoolBody.
  ///
  /// In en, this message translates to:
  /// **'Type its name or city, e.g. \"Goethe Gymnasium Berlin\". Add as many schools and accounts as you like.'**
  String get loginFindSchoolBody;

  /// No description provided for @loginFindSchoolTitle.
  ///
  /// In en, this message translates to:
  /// **'Find your school'**
  String get loginFindSchoolTitle;

  /// No description provided for @loginFormManualTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter details'**
  String get loginFormManualTitle;

  /// No description provided for @loginHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get loginHidePassword;

  /// No description provided for @loginIdAustriaIntro.
  ///
  /// In en, this message translates to:
  /// **'Untis apps can\'t log in with ID Austria directly. Instead, log in once on the web and scan the code WebUntis shows you.'**
  String get loginIdAustriaIntro;

  /// No description provided for @loginIdAustriaIntroNote.
  ///
  /// In en, this message translates to:
  /// **'Easiest on a computer or a second device, so you can scan the screen with this phone.'**
  String get loginIdAustriaIntroNote;

  /// No description provided for @loginIdAustriaOpenPortal.
  ///
  /// In en, this message translates to:
  /// **'Open bildung.gv.at'**
  String get loginIdAustriaOpenPortal;

  /// No description provided for @loginIdAustriaRequired.
  ///
  /// In en, this message translates to:
  /// **'My school requires parents\' accounts to log in with ID Austria'**
  String get loginIdAustriaRequired;

  /// No description provided for @loginIdAustriaStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Open bildung.gv.at in a browser, choose \"Login\" and sign in with ID Austria.'**
  String get loginIdAustriaStep1Body;

  /// No description provided for @loginIdAustriaStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Log in to bildung.gv.at with ID Austria'**
  String get loginIdAustriaStep1Title;

  /// No description provided for @loginIdAustriaStep2Body.
  ///
  /// In en, this message translates to:
  /// **'In the portal, open your child\'s school\'s WebUntis (the WebUntis tile or link).'**
  String get loginIdAustriaStep2Body;

  /// No description provided for @loginIdAustriaStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Open WebUntis'**
  String get loginIdAustriaStep2Title;

  /// No description provided for @loginIdAustriaStep3Body.
  ///
  /// In en, this message translates to:
  /// **'In WebUntis, click your name / profile picture to open your profile, then the tab \"Freigaben\" (Sharing). Next to \"Zugriff über Untis Mobile\" (Access via Untis Mobile) click \"Anzeigen\" (Display).'**
  String get loginIdAustriaStep3Body;

  /// No description provided for @loginIdAustriaStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Show the QR code'**
  String get loginIdAustriaStep3Title;

  /// No description provided for @loginIdAustriaStep4Body.
  ///
  /// In en, this message translates to:
  /// **'Tap the button below and point the camera at the code. If WebUntis is open on this phone, use \"Paste link instead\" on the scanner screen.'**
  String get loginIdAustriaStep4Body;

  /// No description provided for @loginIdAustriaStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Scan it with this app'**
  String get loginIdAustriaStep4Title;

  /// No description provided for @loginIdAustriaTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in with ID Austria'**
  String get loginIdAustriaTitle;

  /// Title of the credentials form and its submit button.
  ///
  /// In en, this message translates to:
  /// **'Log in'**
  String get loginLogIn;

  /// No description provided for @loginNoSchoolsBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches \"{query}\". Check the spelling, try the city, or scan the QR code from your WebUntis profile.'**
  String loginNoSchoolsBody(String query);

  /// No description provided for @loginNoSchoolsTitle.
  ///
  /// In en, this message translates to:
  /// **'No schools found'**
  String get loginNoSchoolsTitle;

  /// No description provided for @loginNotListed.
  ///
  /// In en, this message translates to:
  /// **'Not listed? Enter details manually'**
  String get loginNotListed;

  /// No description provided for @loginOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get loginOk;

  /// Divider between the school search and the other ways to log in.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get loginOr;

  /// No description provided for @loginPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPassword;

  /// No description provided for @loginPasswordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get loginPasswordEmpty;

  /// No description provided for @loginPasswordNote.
  ///
  /// In en, this message translates to:
  /// **'Your password is only used to sign in and is never stored. The app keeps a secure key on this device.'**
  String get loginPasswordNote;

  /// No description provided for @loginProfileName.
  ///
  /// In en, this message translates to:
  /// **'Profile name (optional)'**
  String get loginProfileName;

  /// No description provided for @loginProfileNameHelper.
  ///
  /// In en, this message translates to:
  /// **'Shown in the account switcher, e.g. \"Me\" or \"Little sister\"'**
  String get loginProfileNameHelper;

  /// No description provided for @loginQrCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off. Allow it in Settings, or paste the link instead.'**
  String get loginQrCameraDenied;

  /// No description provided for @loginQrCameraFailed.
  ///
  /// In en, this message translates to:
  /// **'The camera couldn\'t start. You can paste the link instead.'**
  String get loginQrCameraFailed;

  /// No description provided for @loginQrFlashlight.
  ///
  /// In en, this message translates to:
  /// **'Flashlight'**
  String get loginQrFlashlight;

  /// No description provided for @loginQrInstructions.
  ///
  /// In en, this message translates to:
  /// **'Open WebUntis in a browser, go to your profile → \"Data access\" and point the camera at the QR code.'**
  String get loginQrInstructions;

  /// No description provided for @loginQrInvalid.
  ///
  /// In en, this message translates to:
  /// **'That\'s not a WebUntis login code. In WebUntis, open your profile → \"Data access\" to show the right one.'**
  String get loginQrInvalid;

  /// No description provided for @loginQrPasteLink.
  ///
  /// In en, this message translates to:
  /// **'Paste link instead'**
  String get loginQrPasteLink;

  /// No description provided for @loginQrPasteTitle.
  ///
  /// In en, this message translates to:
  /// **'Paste login link'**
  String get loginQrPasteTitle;

  /// No description provided for @loginQrSchoolNotFound.
  ///
  /// In en, this message translates to:
  /// **'The school \"{school}\" from this code couldn\'t be found.'**
  String loginQrSchoolNotFound(String school);

  /// No description provided for @loginQrSigningIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get loginQrSigningIn;

  /// No description provided for @loginQrTip.
  ///
  /// In en, this message translates to:
  /// **'Tip: in WebUntis on the web, open your profile → \"Freigaben\" (Sharing) to show a login QR code.'**
  String get loginQrTip;

  /// No description provided for @loginQrUseLink.
  ///
  /// In en, this message translates to:
  /// **'Use link'**
  String get loginQrUseLink;

  /// No description provided for @loginRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get loginRetry;

  /// No description provided for @loginScanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get loginScanQr;

  /// No description provided for @loginSchoolField.
  ///
  /// In en, this message translates to:
  /// **'School name or ID'**
  String get loginSchoolField;

  /// No description provided for @loginSchoolFieldEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your school'**
  String get loginSchoolFieldEmpty;

  /// No description provided for @loginSchoolFieldHelper.
  ///
  /// In en, this message translates to:
  /// **'As shown on your WebUntis login page, e.g. \"gym-musterstadt\"'**
  String get loginSchoolFieldHelper;

  /// No description provided for @loginSchoolNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find a school called \"{name}\". Use the exact school name from the WebUntis login page, or set the server under Advanced.'**
  String loginSchoolNotFound(String name);

  /// No description provided for @loginSearchFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t search'**
  String get loginSearchFailed;

  /// No description provided for @loginSearchHint.
  ///
  /// In en, this message translates to:
  /// **'School name or city'**
  String get loginSearchHint;

  /// No description provided for @loginSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching schools…'**
  String get loginSearching;

  /// No description provided for @loginServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get loginServer;

  /// No description provided for @loginServerHelper.
  ///
  /// In en, this message translates to:
  /// **'Only change this if your school uses its own server.'**
  String get loginServerHelper;

  /// No description provided for @loginServerHelperManual.
  ///
  /// In en, this message translates to:
  /// **'Optional. Skips the school lookup.'**
  String get loginServerHelperManual;

  /// No description provided for @loginServerInvalid.
  ///
  /// In en, this message translates to:
  /// **'That doesn\'t look like a server address'**
  String get loginServerInvalid;

  /// No description provided for @loginShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get loginShowPassword;

  /// No description provided for @loginSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String loginSignedInAs(String name);

  /// Dialog button: switch to the account that is already on this device.
  ///
  /// In en, this message translates to:
  /// **'Switch to it'**
  String get loginSwitchToIt;

  /// No description provided for @loginTagline.
  ///
  /// In en, this message translates to:
  /// **'Your timetable — fast, clear and available offline.'**
  String get loginTagline;

  /// No description provided for @loginTooManyBody.
  ///
  /// In en, this message translates to:
  /// **'Lots of schools match. Add the city or more of the name, e.g. \"Humboldt Köln\".'**
  String get loginTooManyBody;

  /// No description provided for @loginTooManyTitle.
  ///
  /// In en, this message translates to:
  /// **'Too many results — be more specific'**
  String get loginTooManyTitle;

  /// No description provided for @loginTryDemo.
  ///
  /// In en, this message translates to:
  /// **'Try the demo'**
  String get loginTryDemo;

  /// No description provided for @loginTwoFactorBody.
  ///
  /// In en, this message translates to:
  /// **'Your account is protected with two-factor authentication. Enter the 6-digit code from your authenticator app.'**
  String get loginTwoFactorBody;

  /// No description provided for @loginTwoFactorTitle.
  ///
  /// In en, this message translates to:
  /// **'Two-factor code'**
  String get loginTwoFactorTitle;

  /// No description provided for @loginTwoFactorVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get loginTwoFactorVerify;

  /// No description provided for @loginTwoFactorWrongCode.
  ///
  /// In en, this message translates to:
  /// **'That code didn\'t work. Codes change every 30 seconds — try the current one.'**
  String get loginTwoFactorWrongCode;

  /// No description provided for @loginUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get loginUsername;

  /// No description provided for @loginUsernameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter your username'**
  String get loginUsernameEmpty;

  /// Welcome screen, line above the app name "BetterBetterUntis".
  ///
  /// In en, this message translates to:
  /// **'Welcome to'**
  String get loginWelcomeTo;

  /// A cancellation/substitution was withdrawn
  ///
  /// In en, this message translates to:
  /// **'{lesson} takes place as planned'**
  String notificationsAsPlanned(String lesson);

  /// No description provided for @notificationsAsPlannedBody.
  ///
  /// In en, this message translates to:
  /// **'Your timetable is as planned.'**
  String get notificationsAsPlannedBody;

  /// No description provided for @notificationsCancelled.
  ///
  /// In en, this message translates to:
  /// **'{lesson} cancelled'**
  String notificationsCancelled(String lesson);

  /// No description provided for @notificationsChangeCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change} other{{count} changes}}'**
  String notificationsChangeCount(int count);

  /// No description provided for @notificationsChanged.
  ///
  /// In en, this message translates to:
  /// **'{lesson} changed'**
  String notificationsChanged(String lesson);

  /// Android notification channel name
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get notificationsChannelChanges;

  /// No description provided for @notificationsChannelChangesDescription.
  ///
  /// In en, this message translates to:
  /// **'Substitutions, cancellations, room changes and new messages'**
  String get notificationsChannelChangesDescription;

  /// Android notification channel name
  ///
  /// In en, this message translates to:
  /// **'Daily summary and reminders'**
  String get notificationsChannelDaily;

  /// No description provided for @notificationsChannelDailyDescription.
  ///
  /// In en, this message translates to:
  /// **'Today\'s changes and tests, and reminders about tests and homework, at the time you chose'**
  String get notificationsChannelDailyDescription;

  /// Title of the reminders notification (upcoming tests and homework)
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get notificationsComingUp;

  /// No description provided for @notificationsElementClass.
  ///
  /// In en, this message translates to:
  /// **'class'**
  String get notificationsElementClass;

  /// A teacher/room/… was removed from a lesson
  ///
  /// In en, this message translates to:
  /// **'no {element} {name}'**
  String notificationsElementRemoved(String element, String name);

  /// No description provided for @notificationsElementRoom.
  ///
  /// In en, this message translates to:
  /// **'room'**
  String get notificationsElementRoom;

  /// No description provided for @notificationsElementSubject.
  ///
  /// In en, this message translates to:
  /// **'subject'**
  String get notificationsElementSubject;

  /// Kind of element in a change line, e.g. "teacher MUE → HUB"
  ///
  /// In en, this message translates to:
  /// **'teacher'**
  String get notificationsElementTeacher;

  /// No description provided for @notificationsExtraLesson.
  ///
  /// In en, this message translates to:
  /// **'{lesson}: extra lesson ({details})'**
  String notificationsExtraLesson(String lesson, String details);

  /// A homework without subject or text
  ///
  /// In en, this message translates to:
  /// **'Homework'**
  String get notificationsHomework;

  /// Name of a lesson without subject or title in a notification
  ///
  /// In en, this message translates to:
  /// **'Lesson'**
  String get notificationsLesson;

  /// No description provided for @notificationsMessagesTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{New message} other{{count} new messages}}'**
  String notificationsMessagesTitle(int count);

  /// Last line of a notification when lines were left out
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String notificationsMore(int count);

  /// No description provided for @notificationsNoChanges.
  ///
  /// In en, this message translates to:
  /// **'no changes'**
  String get notificationsNoChanges;

  /// An inbox message without a subject line
  ///
  /// In en, this message translates to:
  /// **'(no subject)'**
  String get notificationsNoSubject;

  /// A test or homework the user added themselves
  ///
  /// In en, this message translates to:
  /// **'{label} (own)'**
  String notificationsOwn(String label);

  /// No description provided for @notificationsReminderHomework.
  ///
  /// In en, this message translates to:
  /// **'Homework for {day}: {label}'**
  String notificationsReminderHomework(String day, String label);

  /// No description provided for @notificationsReminderTest.
  ///
  /// In en, this message translates to:
  /// **'Test {day} {time}: {label}'**
  String notificationsReminderTest(String day, String time, String label);

  /// No description provided for @notificationsSummaryTest.
  ///
  /// In en, this message translates to:
  /// **'Test {time}: {label}'**
  String notificationsSummaryTest(String time, String label);

  /// An exam without subject or name
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get notificationsTest;

  /// No description provided for @notificationsTestCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 test} other{{count} tests}}'**
  String notificationsTestCount(int count);

  /// No description provided for @notificationsTimetableTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Timetable change} other{Timetable changes}}'**
  String notificationsTimetableTitle(int count);

  /// No description provided for @settingsBoldSubject.
  ///
  /// In en, this message translates to:
  /// **'Bold subject'**
  String get settingsBoldSubject;

  /// No description provided for @settingsCenterText.
  ///
  /// In en, this message translates to:
  /// **'Center text'**
  String get settingsCenterText;

  /// No description provided for @settingsCenterTextHint.
  ///
  /// In en, this message translates to:
  /// **'Center lesson text horizontally and vertically'**
  String get settingsCenterTextHint;

  /// Slider: font size of teacher and room on lesson cards.
  ///
  /// In en, this message translates to:
  /// **'Teacher & room size'**
  String get settingsDetailSize;

  /// Lesson state label (colour setting and preview label).
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get settingsKindCancelled;

  /// No description provided for @settingsKindExam.
  ///
  /// In en, this message translates to:
  /// **'Exam'**
  String get settingsKindExam;

  /// Title of the colour picker for one lesson state.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, regular{Regular lessons} irregular{Substitution lessons} cancelled{Cancelled lessons} exam{Exam lessons} other{Lessons}}'**
  String settingsKindLessons(String kind);

  /// Lesson state: a normal lesson (colour setting and preview label).
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get settingsKindRegular;

  /// Tooltip of the reset button of one lesson state's colour.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, regular{Reset regular color} irregular{Reset substitution color} cancelled{Reset cancelled color} exam{Reset exam color} other{Reset color}}'**
  String settingsKindResetColor(String kind);

  /// Preview label: a lesson in the colour the school set for its subject.
  ///
  /// In en, this message translates to:
  /// **'School color'**
  String get settingsKindSchoolColor;

  /// No description provided for @settingsKindSubstitution.
  ///
  /// In en, this message translates to:
  /// **'Substitution'**
  String get settingsKindSubstitution;

  /// Settings entry (web version only) to pick the app's language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// Language option: follow the web browser's language (default).
  ///
  /// In en, this message translates to:
  /// **'Browser language'**
  String get settingsLanguageBrowser;

  /// Note in the language dialog: the choice is synced to other web versions (not to the Android/iOS app).
  ///
  /// In en, this message translates to:
  /// **'With sync on, your other web versions use it too.'**
  String get settingsLanguageSynced;

  /// Segmented button: colour only the lesson card's border.
  ///
  /// In en, this message translates to:
  /// **'Border'**
  String get settingsModeBorder;

  /// No description provided for @settingsModeBorderTooltip.
  ///
  /// In en, this message translates to:
  /// **'Color only the border'**
  String get settingsModeBorderTooltip;

  /// Segmented button: colour the whole lesson card.
  ///
  /// In en, this message translates to:
  /// **'Fill'**
  String get settingsModeFill;

  /// No description provided for @settingsModeFillTooltip.
  ///
  /// In en, this message translates to:
  /// **'Color the whole lesson'**
  String get settingsModeFillTooltip;

  /// No description provided for @settingsNotifDailySummary.
  ///
  /// In en, this message translates to:
  /// **'Daily summary'**
  String get settingsNotifDailySummary;

  /// No description provided for @settingsNotifDailySummaryHint.
  ///
  /// In en, this message translates to:
  /// **'Today\'s changes and tests (also your own) at {time}. Changes found after that are notified right away.'**
  String settingsNotifDailySummaryHint(String time);

  /// No description provided for @settingsNotifDaysAhead.
  ///
  /// In en, this message translates to:
  /// **'Days ahead'**
  String get settingsNotifDaysAhead;

  /// For which days timetable changes are notified.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Today only} =1{Today and the next school day} other{Today and the next {count} school days}}'**
  String settingsNotifDaysAheadValue(int count);

  /// No description provided for @settingsNotifEnabled.
  ///
  /// In en, this message translates to:
  /// **'Notify about changes'**
  String get settingsNotifEnabled;

  /// No description provided for @settingsNotifEnabledHint.
  ///
  /// In en, this message translates to:
  /// **'Changes, new messages, the daily summary and reminders'**
  String get settingsNotifEnabledHint;

  /// Section heading: the daily summary and reminders.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get settingsNotifEveryDay;

  /// No description provided for @settingsNotifExactTime.
  ///
  /// In en, this message translates to:
  /// **'Allow exact time'**
  String get settingsNotifExactTime;

  /// “Alarms & reminders” is the name of the Android permission in the system settings.
  ///
  /// In en, this message translates to:
  /// **'Without “Alarms & reminders”, Android shows the daily notifications some minutes late.'**
  String get settingsNotifExactTimeHint;

  /// Heading: the notification settings apply to this account.
  ///
  /// In en, this message translates to:
  /// **'For {account}'**
  String settingsNotifForAccount(String account);

  /// Reminder before homework is due.
  ///
  /// In en, this message translates to:
  /// **'Homework'**
  String get settingsNotifHomework;

  /// No description provided for @settingsNotifHowAndroid.
  ///
  /// In en, this message translates to:
  /// **'The app checks when you open it, every 15 minutes while it is open, and in the background every 15 minutes on school days from an hour before the daily time until 18:00, else about every 45 minutes (Android decides the exact time, e.g. later in battery saver).'**
  String get settingsNotifHowAndroid;

  /// How notifications work on platforms without background checks.
  ///
  /// In en, this message translates to:
  /// **'The app checks when you open it and every 15 minutes while it is open. The daily notifications come at their time also when the app is closed, with what the app knew when it last checked; changes are only found while the app is open.'**
  String get settingsNotifHowForeground;

  /// No description provided for @settingsNotifHowIos.
  ///
  /// In en, this message translates to:
  /// **'The app checks when you open it, every 15 minutes while it is open, and in the background when iOS lets it: at most every 15 minutes, usually less often (iOS decides, depending on how often you use the app). Background checks need Background App Refresh, don\'t run after you swipe the app away, and only start once the phone has been unlocked after turning it on.'**
  String get settingsNotifHowIos;

  /// No description provided for @settingsNotifHowWeb.
  ///
  /// In en, this message translates to:
  /// **'In the browser, changes are shown inside the app while it is open (no notifications while the page is closed).'**
  String get settingsNotifHowWeb;

  /// No description provided for @settingsNotifMessages.
  ///
  /// In en, this message translates to:
  /// **'New messages'**
  String get settingsNotifMessages;

  /// No description provided for @settingsNotifMessagesHint.
  ///
  /// In en, this message translates to:
  /// **'Unread messages in the inbox'**
  String get settingsNotifMessagesHint;

  /// No description provided for @settingsNotifNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No account selected'**
  String get settingsNotifNoAccount;

  /// No description provided for @settingsNotifNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Notifications are not allowed for this app. Allow them in the system settings, then turn them on here.'**
  String get settingsNotifNotAllowed;

  /// Dropdown item: no reminder.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsNotifOff;

  /// No description provided for @settingsNotifPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Everything stays on this device: the app asks WebUntis itself with your login, nothing goes through another server. Each change is notified once; the first check only remembers what is there already. With sync on, these options (not the switch at the top) reach your other devices.'**
  String get settingsNotifPrivacy;

  /// When a reminder before a test or homework comes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day before} other{{count} days before}}'**
  String settingsNotifReminder(int count);

  /// No description provided for @settingsNotifSummaryWebNote.
  ///
  /// In en, this message translates to:
  /// **'In the browser, the summary shows when the app is open at or after that time.'**
  String get settingsNotifSummaryWebNote;

  /// Reminder before tests/exams.
  ///
  /// In en, this message translates to:
  /// **'Tests'**
  String get settingsNotifTests;

  /// Time of day of the daily summary and reminders.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get settingsNotifTime;

  /// No description provided for @settingsNotifTimeHint.
  ///
  /// In en, this message translates to:
  /// **'Of the summary and the reminders'**
  String get settingsNotifTimeHint;

  /// Title of the time picker for the daily summary and reminders.
  ///
  /// In en, this message translates to:
  /// **'Daily notifications at'**
  String get settingsNotifTimePickerTitle;

  /// No description provided for @settingsNotifTimetable.
  ///
  /// In en, this message translates to:
  /// **'Timetable changes'**
  String get settingsNotifTimetable;

  /// No description provided for @settingsNotifTimetableHint.
  ///
  /// In en, this message translates to:
  /// **'In your own timetable'**
  String get settingsNotifTimetableHint;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// Subtitle of the Notifications entry when they are off: what they are about.
  ///
  /// In en, this message translates to:
  /// **'Substitutions, cancellations, new messages'**
  String get settingsNotificationsOffHint;

  /// Subtitle of the Notifications entry when they are turned on.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingsNotificationsOn;

  /// No description provided for @settingsPickerHexError.
  ///
  /// In en, this message translates to:
  /// **'Use #RGB, #RRGGBB or #AARRGGBB'**
  String get settingsPickerHexError;

  /// No description provided for @settingsPickerHexLabel.
  ///
  /// In en, this message translates to:
  /// **'Hex code'**
  String get settingsPickerHexLabel;

  /// No description provided for @settingsPickerHue.
  ///
  /// In en, this message translates to:
  /// **'Hue'**
  String get settingsPickerHue;

  /// No description provided for @settingsPickerResetToDefault.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get settingsPickerResetToDefault;

  /// Screen reader label of a preset colour.
  ///
  /// In en, this message translates to:
  /// **'Color {hex}'**
  String settingsPickerSwatch(String hex);

  /// Heading above the sample lessons at the top of the settings screen.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get settingsPreview;

  /// App bar button: reset every setting on this screen.
  ///
  /// In en, this message translates to:
  /// **'Reset all'**
  String get settingsResetAll;

  /// Snack bar after Reset all (past participle: the settings were reset).
  ///
  /// In en, this message translates to:
  /// **'Settings reset'**
  String get settingsResetDone;

  /// No description provided for @settingsSchoolColors.
  ///
  /// In en, this message translates to:
  /// **'School colors'**
  String get settingsSchoolColors;

  /// No description provided for @settingsSchoolColorsHint.
  ///
  /// In en, this message translates to:
  /// **'Use the subject colors set by your school for regular lessons and substitutions'**
  String get settingsSchoolColorsHint;

  /// No description provided for @settingsSectionLessonColors.
  ///
  /// In en, this message translates to:
  /// **'Lesson colors'**
  String get settingsSectionLessonColors;

  /// No description provided for @settingsSectionLessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get settingsSectionLessons;

  /// Section heading: font size, bold, centering of the lesson text.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get settingsSectionText;

  /// No description provided for @settingsShowCancelled.
  ///
  /// In en, this message translates to:
  /// **'Show cancelled lessons'**
  String get settingsShowCancelled;

  /// Subtitle of a subject without its own colour.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get settingsSubjectColorDefault;

  /// No description provided for @settingsSubjectColors.
  ///
  /// In en, this message translates to:
  /// **'Subject colors'**
  String get settingsSubjectColors;

  /// Subtitle of Subject colors: how many subjects have their own colour.
  ///
  /// In en, this message translates to:
  /// **'{count} custom'**
  String settingsSubjectColorsCount(int count);

  /// No description provided for @settingsSubjectColorsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No subjects known yet. Open a timetable first.'**
  String get settingsSubjectColorsEmpty;

  /// No description provided for @settingsSubjectColorsHint.
  ///
  /// In en, this message translates to:
  /// **'Own colors for single subjects'**
  String get settingsSubjectColorsHint;

  /// No description provided for @settingsSubjectColorsResetDone.
  ///
  /// In en, this message translates to:
  /// **'Subject colors reset'**
  String get settingsSubjectColorsResetDone;

  /// No description provided for @settingsSubjectColorsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search subjects'**
  String get settingsSubjectColorsSearch;

  /// Tooltip of the reset button of one subject's colour.
  ///
  /// In en, this message translates to:
  /// **'Reset {subject} color'**
  String settingsSubjectResetColor(String subject);

  /// Slider: font size of the subject on lesson cards.
  ///
  /// In en, this message translates to:
  /// **'Subject size'**
  String get settingsSubjectSize;

  /// Subtitle of a lesson colour that is not customised (the app theme's colour).
  ///
  /// In en, this message translates to:
  /// **'Theme default'**
  String get settingsThemeDefault;

  /// Title of the settings screen (lesson colors, text, notifications).
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get settingsUndo;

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

  /// No description provided for @syncAccountHint.
  ///
  /// In en, this message translates to:
  /// **'This identifies you if you ask for your data to be deleted.'**
  String get syncAccountHint;

  /// No description provided for @syncAccountId.
  ///
  /// In en, this message translates to:
  /// **'Sync account: {id}'**
  String syncAccountId(String id);

  /// Label above the sync identity (school · user id · server).
  ///
  /// In en, this message translates to:
  /// **'Sync account'**
  String get syncAccountLabel;

  /// No description provided for @syncAgree.
  ///
  /// In en, this message translates to:
  /// **'I agree'**
  String get syncAgree;

  /// No description provided for @syncAlreadySyncsBody.
  ///
  /// In en, this message translates to:
  /// **'Sync is already set up for this account (without a passphrase), e.g. on another device. Turn it on here too? Your notes on this device and the synced ones are merged.'**
  String get syncAlreadySyncsBody;

  /// No description provided for @syncAlreadySyncsTitle.
  ///
  /// In en, this message translates to:
  /// **'This account already syncs'**
  String get syncAlreadySyncsTitle;

  /// No description provided for @syncAnonymousBody.
  ///
  /// In en, this message translates to:
  /// **'Public timetable logins can\'t sync: sync needs a personal WebUntis login. Your notes for this account are only stored on this device.'**
  String get syncAnonymousBody;

  /// No description provided for @syncAnonymousTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync isn\'t available'**
  String get syncAnonymousTitle;

  /// No description provided for @syncAtLeastChars.
  ///
  /// In en, this message translates to:
  /// **'At least {min} characters'**
  String syncAtLeastChars(int min);

  /// No description provided for @syncChangePassphrase.
  ///
  /// In en, this message translates to:
  /// **'Change passphrase'**
  String get syncChangePassphrase;

  /// Button (verb) confirming the new passphrase.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get syncChangePassphraseConfirm;

  /// No description provided for @syncChangePassphraseIntro.
  ///
  /// In en, this message translates to:
  /// **'Your other devices stay unlocked. Use the new passphrase on new devices.'**
  String get syncChangePassphraseIntro;

  /// No description provided for @syncChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking for an existing sync'**
  String get syncChecking;

  /// No description provided for @syncCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get syncCopied;

  /// No description provided for @syncCopyRecovery.
  ///
  /// In en, this message translates to:
  /// **'Copy recovery code'**
  String get syncCopyRecovery;

  /// No description provided for @syncCreateRecoveryCode.
  ///
  /// In en, this message translates to:
  /// **'Create recovery code'**
  String get syncCreateRecoveryCode;

  /// No description provided for @syncCreatingRecovery.
  ///
  /// In en, this message translates to:
  /// **'Creating a recovery code'**
  String get syncCreatingRecovery;

  /// No description provided for @syncDisclaimerAge.
  ///
  /// In en, this message translates to:
  /// **'If you are under 14, ask a parent or guardian before turning sync on.'**
  String get syncDisclaimerAge;

  /// No description provided for @syncDisclaimerDelete.
  ///
  /// In en, this message translates to:
  /// **'Turning sync off deletes them on the server. The notes on your devices stay.'**
  String get syncDisclaimerDelete;

  /// Opt-in notice (legal-ish): what is stored where. Translate faithfully.
  ///
  /// In en, this message translates to:
  /// **'Your custom exams, homework and lesson details, and your settings (lesson and subject colours, text, accessibility, side menu), are then stored on the BetterBetterUntis server (hosted by Cloudflare), under your WebUntis school and user id. That is how your other devices find them. Accounts, passwords and calendar sync are not synced.'**
  String get syncDisclaimerStored;

  /// No description provided for @syncDisclaimerTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on sync?'**
  String get syncDisclaimerTitle;

  /// No description provided for @syncDoesntMatch.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t match'**
  String get syncDoesntMatch;

  /// No description provided for @syncE2eIsOff.
  ///
  /// In en, this message translates to:
  /// **'End-to-end encryption is off'**
  String get syncE2eIsOff;

  /// No description provided for @syncE2eIsOn.
  ///
  /// In en, this message translates to:
  /// **'End-to-end encryption is on'**
  String get syncE2eIsOn;

  /// No description provided for @syncE2eOffBody.
  ///
  /// In en, this message translates to:
  /// **'Your notes on the server are replaced by an unencrypted copy that the server can read. Your other devices stay signed in and switch to unencrypted sync by themselves (also devices that are still locked).'**
  String get syncE2eOffBody;

  /// No description provided for @syncE2eOffInfo.
  ///
  /// In en, this message translates to:
  /// **'The server can read your synced notes. With encryption, it only stores a copy it can\'t read.'**
  String get syncE2eOffInfo;

  /// No description provided for @syncE2eOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn off encryption?'**
  String get syncE2eOffTitle;

  /// No description provided for @syncE2eOnConfirm.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get syncE2eOnConfirm;

  /// No description provided for @syncE2eOnInfo.
  ///
  /// In en, this message translates to:
  /// **'The server only stores encrypted notes that it can\'t read.'**
  String get syncE2eOnInfo;

  /// No description provided for @syncE2eOnIntro.
  ///
  /// In en, this message translates to:
  /// **'Your notes on the server are replaced by an encrypted copy. Your other devices then need this passphrase once.'**
  String get syncE2eOnIntro;

  /// No description provided for @syncE2eTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off encryption'**
  String get syncE2eTurnOff;

  /// Button and dialog title: turn on end-to-end encryption of the synced notes.
  ///
  /// In en, this message translates to:
  /// **'Turn on encryption'**
  String get syncE2eTurnOn;

  /// No description provided for @syncEncryptE2eSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The server only stores encrypted notes that it can\'t read. You enter the passphrase once on each device.'**
  String get syncEncryptE2eSubtitle;

  /// No description provided for @syncEncryptE2eTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypt with a passphrase (recommended)'**
  String get syncEncryptE2eTitle;

  /// No description provided for @syncEncryptGoodToKnow.
  ///
  /// In en, this message translates to:
  /// **'Good to know: if you forget the passphrase and have no recovery code, nobody can get the synced copy back. Only that copy is lost; the notes on your devices stay and can be synced again with a new passphrase.\n\nIn the web version the app itself is loaded from the server, so encryption there protects less than in the phone apps. It still protects the stored data.'**
  String get syncEncryptGoodToKnow;

  /// No description provided for @syncEncryptPlainSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Simpler, but the server (and anyone with access to it) can read your notes.'**
  String get syncEncryptPlainSubtitle;

  /// No description provided for @syncEncryptPlainTitle.
  ///
  /// In en, this message translates to:
  /// **'No encryption'**
  String get syncEncryptPlainTitle;

  /// No description provided for @syncEncryptTitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypt your notes?'**
  String get syncEncryptTitle;

  /// Button on the locked sync card: opens the unlock dialog.
  ///
  /// In en, this message translates to:
  /// **'Enter passphrase'**
  String get syncEnterPassphrase;

  /// No description provided for @syncEnterYourPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Enter your passphrase'**
  String get syncEnterYourPassphrase;

  /// No description provided for @syncEnterYourRecoveryCode.
  ///
  /// In en, this message translates to:
  /// **'Enter your recovery code'**
  String get syncEnterYourRecoveryCode;

  /// No description provided for @syncForgetBody.
  ///
  /// In en, this message translates to:
  /// **'This device forgets its sync session and encryption key. Your notes on this device stay, and nothing on the server is deleted (turn sync on again and then off to delete it there).'**
  String get syncForgetBody;

  /// No description provided for @syncForgetButton.
  ///
  /// In en, this message translates to:
  /// **'Forget sync on this device'**
  String get syncForgetButton;

  /// No description provided for @syncForgetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Forget'**
  String get syncForgetConfirm;

  /// No description provided for @syncForgetTitle.
  ///
  /// In en, this message translates to:
  /// **'Forget sync on this device?'**
  String get syncForgetTitle;

  /// No description provided for @syncForgetting.
  ///
  /// In en, this message translates to:
  /// **'Forgetting sync'**
  String get syncForgetting;

  /// No description provided for @syncGetApps.
  ///
  /// In en, this message translates to:
  /// **'Get the Android / iOS app'**
  String get syncGetApps;

  /// No description provided for @syncHidePassphrase.
  ///
  /// In en, this message translates to:
  /// **'Hide passphrase'**
  String get syncHidePassphrase;

  /// No description provided for @syncIntro.
  ///
  /// In en, this message translates to:
  /// **'Keep your custom exams, homework, lesson details and settings (colours, text, accessibility, side menu) the same on all your devices (also the web version).'**
  String get syncIntro;

  /// No description provided for @syncIsOff.
  ///
  /// In en, this message translates to:
  /// **'Sync is off'**
  String get syncIsOff;

  /// No description provided for @syncIsOn.
  ///
  /// In en, this message translates to:
  /// **'Sync is on'**
  String get syncIsOn;

  /// No description provided for @syncKeyRetentionHelp.
  ///
  /// In en, this message translates to:
  /// **'Shorter is safer if others use this browser or you have browser extensions; longer means entering the passphrase less often.'**
  String get syncKeyRetentionHelp;

  /// No description provided for @syncKeyRetentionLabel.
  ///
  /// In en, this message translates to:
  /// **'Remember key in this browser'**
  String get syncKeyRetentionLabel;

  /// No description provided for @syncLastSync.
  ///
  /// In en, this message translates to:
  /// **'Last sync: {time}'**
  String syncLastSync(String time);

  /// No description provided for @syncLockedBody.
  ///
  /// In en, this message translates to:
  /// **'Your synced notes are end-to-end encrypted. Enter your sync passphrase or recovery code to sync on this device.'**
  String get syncLockedBody;

  /// No description provided for @syncLockedHelp.
  ///
  /// In en, this message translates to:
  /// **'Forgot the passphrase and lost the recovery code? Turn sync off (this deletes the synced copy on the server) and turn it on again with a new passphrase. The notes on your devices stay.'**
  String get syncLockedHelp;

  /// No description provided for @syncLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync is locked on this device'**
  String get syncLockedTitle;

  /// No description provided for @syncLogInFirst.
  ///
  /// In en, this message translates to:
  /// **'Log in first to sync your notes.'**
  String get syncLogInFirst;

  /// No description provided for @syncMsgAccountGone.
  ///
  /// In en, this message translates to:
  /// **'This account no longer exists.'**
  String get syncMsgAccountGone;

  /// No description provided for @syncMsgAlreadyOff.
  ///
  /// In en, this message translates to:
  /// **'Sync had already been turned off or reset on another device, so nothing was deleted on the server. Sync is now off on this device; your notes here were kept.'**
  String get syncMsgAlreadyOff;

  /// No description provided for @syncMsgAnonymous.
  ///
  /// In en, this message translates to:
  /// **'Public timetable logins can\'t sync: sync needs a personal WebUntis login.'**
  String get syncMsgAnonymous;

  /// No description provided for @syncMsgClockSkew.
  ///
  /// In en, this message translates to:
  /// **'Your device\'s clock is ahead. Set the correct time and sync again.'**
  String get syncMsgClockSkew;

  /// No description provided for @syncMsgCorrupt.
  ///
  /// In en, this message translates to:
  /// **'The encryption settings on the sync server are damaged. Reset sync to start over.'**
  String get syncMsgCorrupt;

  /// No description provided for @syncMsgDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'Daily sync limit reached, continues tomorrow.'**
  String get syncMsgDailyLimit;

  /// No description provided for @syncMsgE2eAlreadyOn.
  ///
  /// In en, this message translates to:
  /// **'End-to-end encryption is already on.'**
  String get syncMsgE2eAlreadyOn;

  /// No description provided for @syncMsgE2eExists.
  ///
  /// In en, this message translates to:
  /// **'End-to-end encryption was already set up on another device.'**
  String get syncMsgE2eExists;

  /// No description provided for @syncMsgE2eNotOn.
  ///
  /// In en, this message translates to:
  /// **'End-to-end encryption is not on.'**
  String get syncMsgE2eNotOn;

  /// No description provided for @syncMsgE2eNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'End-to-end encryption is not set up for this account.'**
  String get syncMsgE2eNotSetUp;

  /// No description provided for @syncMsgE2eNotUnlocked.
  ///
  /// In en, this message translates to:
  /// **'End-to-end encryption is not on (or not unlocked) on this device.'**
  String get syncMsgE2eNotUnlocked;

  /// No description provided for @syncMsgE2ePending.
  ///
  /// In en, this message translates to:
  /// **'Encryption is being turned on; this finishes at the next sync. Until then nothing is uploaded unencrypted.'**
  String get syncMsgE2ePending;

  /// No description provided for @syncMsgE2eRequired.
  ///
  /// In en, this message translates to:
  /// **'End-to-end encryption was turned on on another device.'**
  String get syncMsgE2eRequired;

  /// No description provided for @syncMsgE2eTurnedOffElsewhere.
  ///
  /// In en, this message translates to:
  /// **'End-to-end encryption was turned off on another device.'**
  String get syncMsgE2eTurnedOffElsewhere;

  /// No description provided for @syncMsgE2eUnfinished.
  ///
  /// In en, this message translates to:
  /// **'Turning on encryption did not finish. Nothing was uploaded unencrypted since. Turn on encryption again to finish it.'**
  String get syncMsgE2eUnfinished;

  /// No description provided for @syncMsgFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed: {error}'**
  String syncMsgFailed(String error);

  /// No description provided for @syncMsgHostNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Sync is not available for this WebUntis server.'**
  String get syncMsgHostNotAllowed;

  /// No description provided for @syncMsgKeyChanged.
  ///
  /// In en, this message translates to:
  /// **'The encryption key changed on another device. Unlock again.'**
  String get syncMsgKeyChanged;

  /// No description provided for @syncMsgLoginUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'The sync server could not confirm your WebUntis login. Try again later.'**
  String get syncMsgLoginUnconfirmed;

  /// No description provided for @syncMsgLostPassphrase.
  ///
  /// In en, this message translates to:
  /// **'The connection was lost while changing the passphrase, so it is not known whether it changed: the old or the new one works now. Change it again when you are online.'**
  String get syncMsgLostPassphrase;

  /// No description provided for @syncMsgLostRecovery.
  ///
  /// In en, this message translates to:
  /// **'The connection was lost while creating the recovery code. Your old recovery code may have stopped working: create a new recovery code when you are online again.'**
  String get syncMsgLostRecovery;

  /// No description provided for @syncMsgModeChanging.
  ///
  /// In en, this message translates to:
  /// **'The sync mode keeps changing.'**
  String get syncMsgModeChanging;

  /// No description provided for @syncMsgNoToken.
  ///
  /// In en, this message translates to:
  /// **'The sync server sent no session token.'**
  String get syncMsgNoToken;

  /// No description provided for @syncMsgNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Sync is not available in this build.'**
  String get syncMsgNotAvailable;

  /// No description provided for @syncMsgNotOn.
  ///
  /// In en, this message translates to:
  /// **'Sync is not on for this account.'**
  String get syncMsgNotOn;

  /// No description provided for @syncMsgNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The synced notes could not be saved on this device (storage full?). Sync tries again later.'**
  String get syncMsgNotSaved;

  /// No description provided for @syncMsgNotTurnedOff.
  ///
  /// In en, this message translates to:
  /// **'Sync was not turned off: this account now signs in as another WebUntis user ({now}) than the one sync was set up with ({stored}). Nothing was deleted on the server.'**
  String syncMsgNotTurnedOff(String now, String stored);

  /// No description provided for @syncMsgOtherAccount.
  ///
  /// In en, this message translates to:
  /// **'The sync server answered for another account ({account}). Sync stopped; your notes on this device were kept.'**
  String syncMsgOtherAccount(String account);

  /// No description provided for @syncMsgOtherAccountWeb.
  ///
  /// In en, this message translates to:
  /// **'This browser is now signed in to sync with another account (another tab or window). Sync stopped for this account; your notes here were kept.'**
  String get syncMsgOtherAccountWeb;

  /// No description provided for @syncMsgOtherUser.
  ///
  /// In en, this message translates to:
  /// **'This account now signs in to sync as a different WebUntis user ({user}). Sync stopped; your notes on this device were kept.'**
  String syncMsgOtherUser(String user);

  /// No description provided for @syncMsgPassphraseMin.
  ///
  /// In en, this message translates to:
  /// **'The passphrase must have at least {min} characters.'**
  String syncMsgPassphraseMin(String min);

  /// No description provided for @syncMsgPending.
  ///
  /// In en, this message translates to:
  /// **'Turning on encryption could not be confirmed (no answer from the sync server). It is finished automatically at the next sync; until then nothing is uploaded unencrypted. Create a new recovery code afterwards.'**
  String get syncMsgPending;

  /// No description provided for @syncMsgRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many sync requests. Try again in a minute.'**
  String get syncMsgRateLimited;

  /// No description provided for @syncMsgRecoveryMayNotWork.
  ///
  /// In en, this message translates to:
  /// **'Your recovery code may not work: create a new recovery code.'**
  String get syncMsgRecoveryMayNotWork;

  /// No description provided for @syncMsgRecoveryUnseen.
  ///
  /// In en, this message translates to:
  /// **'Your recovery code may not have been saved. If you don\'t have it, create a new recovery code.'**
  String get syncMsgRecoveryUnseen;

  /// No description provided for @syncMsgRejected.
  ///
  /// In en, this message translates to:
  /// **'The sync server rejected the request.'**
  String get syncMsgRejected;

  /// No description provided for @syncMsgReloginFailed.
  ///
  /// In en, this message translates to:
  /// **'Signed out of sync (the session expired or sync was turned off on another device), and signing in again failed: {error}'**
  String syncMsgReloginFailed(String error);

  /// No description provided for @syncMsgReloginLater.
  ///
  /// In en, this message translates to:
  /// **'The sync session expired and signing in again failed: {error} Sync tries again later.'**
  String syncMsgReloginLater(String error);

  /// No description provided for @syncMsgReset.
  ///
  /// In en, this message translates to:
  /// **'Sync was turned off or reset on another device. Your notes on this device were kept; turn sync on again to continue.'**
  String get syncMsgReset;

  /// No description provided for @syncMsgSchoolUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'The sync server could not confirm this school with WebUntis.'**
  String get syncMsgSchoolUnconfirmed;

  /// No description provided for @syncMsgServerError.
  ///
  /// In en, this message translates to:
  /// **'The sync server had a problem (HTTP {status}). Try again later.'**
  String syncMsgServerError(String status);

  /// No description provided for @syncMsgSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Signed out of sync (the session expired or sync was turned off on another device).'**
  String get syncMsgSignedOut;

  /// No description provided for @syncMsgSignedOutDevice.
  ///
  /// In en, this message translates to:
  /// **'Signed out of sync on this device.'**
  String get syncMsgSignedOutDevice;

  /// No description provided for @syncMsgSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 note or setting could not be synced (too long or not readable with this key).} other{{count} notes or settings could not be synced (too long or not readable with this key).}}'**
  String syncMsgSkipped(int count);

  /// No description provided for @syncMsgStopped.
  ///
  /// In en, this message translates to:
  /// **'Sync stopped.'**
  String get syncMsgStopped;

  /// No description provided for @syncMsgStorageQuota.
  ///
  /// In en, this message translates to:
  /// **'Your synced notes take up too much space on the server (at most 5 MB per account). Delete some long lesson details.'**
  String get syncMsgStorageQuota;

  /// No description provided for @syncMsgTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The sync request was too large.'**
  String get syncMsgTooLarge;

  /// No description provided for @syncMsgTooManyNotes.
  ///
  /// In en, this message translates to:
  /// **'Too many notes to sync (at most 5 000 per account).'**
  String get syncMsgTooManyNotes;

  /// syncMsg*: messages of the sync engine/client (lib/sync), translated where shown. English must equal the engine's text exactly.
  ///
  /// In en, this message translates to:
  /// **'Sync isn\'t available in this build.'**
  String get syncMsgUnavailable;

  /// No description provided for @syncMsgUnexpected.
  ///
  /// In en, this message translates to:
  /// **'The sync server sent an unexpected answer.'**
  String get syncMsgUnexpected;

  /// No description provided for @syncMsgUnlockFirst.
  ///
  /// In en, this message translates to:
  /// **'Unlock sync on this device first.'**
  String get syncMsgUnlockFirst;

  /// No description provided for @syncMsgUnlockFirstPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Unlock sync on this device first (enter the passphrase).'**
  String get syncMsgUnlockFirstPassphrase;

  /// No description provided for @syncMsgUnreachable.
  ///
  /// In en, this message translates to:
  /// **'The sync server could not be reached. Check your connection.'**
  String get syncMsgUnreachable;

  /// No description provided for @syncMsgUnsupported.
  ///
  /// In en, this message translates to:
  /// **'The encryption settings on the sync server are not supported by this app version.'**
  String get syncMsgUnsupported;

  /// No description provided for @syncMsgUnsupportedUpdate.
  ///
  /// In en, this message translates to:
  /// **'The encryption settings on the sync server are not supported by this app version. Update the app.'**
  String get syncMsgUnsupportedUpdate;

  /// No description provided for @syncMsgUntisLogin.
  ///
  /// In en, this message translates to:
  /// **'Could not log in to WebUntis for sync: {error}'**
  String syncMsgUntisLogin(String error);

  /// No description provided for @syncMsgUntisUnreachable.
  ///
  /// In en, this message translates to:
  /// **'The sync server could not reach WebUntis. Try again later.'**
  String get syncMsgUntisUnreachable;

  /// No description provided for @syncMsgWebSingleAccount.
  ///
  /// In en, this message translates to:
  /// **'The web version of BetterBetterUntis only supports one synced account. To sync more accounts, use the Android or iOS app ({url}).'**
  String syncMsgWebSingleAccount(String url);

  /// No description provided for @syncMsgWrongSecret.
  ///
  /// In en, this message translates to:
  /// **'Wrong passphrase or recovery code.'**
  String get syncMsgWrongSecret;

  /// No description provided for @syncNewRecoveryBody.
  ///
  /// In en, this message translates to:
  /// **'Your old recovery code stops working.'**
  String get syncNewRecoveryBody;

  /// No description provided for @syncNewRecoveryCode.
  ///
  /// In en, this message translates to:
  /// **'New recovery code'**
  String get syncNewRecoveryCode;

  /// No description provided for @syncNewRecoveryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get syncNewRecoveryConfirm;

  /// No description provided for @syncNewRecoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a new recovery code?'**
  String get syncNewRecoveryTitle;

  /// No description provided for @syncNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get syncNotYet;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncOffBody.
  ///
  /// In en, this message translates to:
  /// **'Your notes are only stored on this device. With sync, they and your settings (colours, text, accessibility, side menu) are also stored on the BetterBetterUntis server, optionally end-to-end encrypted.'**
  String get syncOffBody;

  /// No description provided for @syncPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Passphrase'**
  String get syncPassphrase;

  /// Screen reader label of a progress indicator.
  ///
  /// In en, this message translates to:
  /// **'Please wait'**
  String get syncPleaseWait;

  /// No description provided for @syncPleaseWaitEllipsis.
  ///
  /// In en, this message translates to:
  /// **'Please wait…'**
  String get syncPleaseWaitEllipsis;

  /// No description provided for @syncPrivacyNotice.
  ///
  /// In en, this message translates to:
  /// **'Privacy notice'**
  String get syncPrivacyNotice;

  /// No description provided for @syncRecoveryCode.
  ///
  /// In en, this message translates to:
  /// **'Recovery code'**
  String get syncRecoveryCode;

  /// No description provided for @syncRecoveryIntro.
  ///
  /// In en, this message translates to:
  /// **'If you forget your passphrase, this code unlocks sync. Write it down or save it in a password manager.'**
  String get syncRecoveryIntro;

  /// No description provided for @syncRecoveryOnce.
  ///
  /// In en, this message translates to:
  /// **'It won\'t be shown again. You can create a new one later in the sync settings (the old one then stops working).'**
  String get syncRecoveryOnce;

  /// No description provided for @syncRecoverySaved.
  ///
  /// In en, this message translates to:
  /// **'I saved the recovery code'**
  String get syncRecoverySaved;

  /// No description provided for @syncRecoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Your recovery code'**
  String get syncRecoveryTitle;

  /// No description provided for @syncRepeatPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Repeat passphrase'**
  String get syncRepeatPassphrase;

  /// No description provided for @syncRetentionDay.
  ///
  /// In en, this message translates to:
  /// **'1 day'**
  String get syncRetentionDay;

  /// No description provided for @syncRetentionMonth.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get syncRetentionMonth;

  /// No description provided for @syncRetentionTab.
  ///
  /// In en, this message translates to:
  /// **'Only while this tab is open'**
  String get syncRetentionTab;

  /// No description provided for @syncRetentionUntilSignOut.
  ///
  /// In en, this message translates to:
  /// **'Until I turn off sync or sign out on this device'**
  String get syncRetentionUntilSignOut;

  /// No description provided for @syncRetentionWeek.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get syncRetentionWeek;

  /// No description provided for @syncSetPassphraseIntro.
  ///
  /// In en, this message translates to:
  /// **'You need this passphrase on every device that syncs. Nobody, not even the developer, can recover it for you.'**
  String get syncSetPassphraseIntro;

  /// No description provided for @syncSetPassphraseTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a sync passphrase'**
  String get syncSetPassphraseTitle;

  /// No description provided for @syncShowPassphrase.
  ///
  /// In en, this message translates to:
  /// **'Show passphrase'**
  String get syncShowPassphrase;

  /// No description provided for @syncSomethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong: {error}'**
  String syncSomethingWentWrong(String error);

  /// No description provided for @syncStoppedBody.
  ///
  /// In en, this message translates to:
  /// **'This device no longer syncs: the session ended (and signing in again did not work), or sync was turned off or reset on another device. Your notes on this device were kept.'**
  String get syncStoppedBody;

  /// No description provided for @syncStoppedTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync stopped'**
  String get syncStoppedTitle;

  /// Passphrase strength: acceptable.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get syncStrengthOk;

  /// No description provided for @syncStrengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get syncStrengthStrong;

  /// No description provided for @syncStrengthTooShort.
  ///
  /// In en, this message translates to:
  /// **'Too short (at least {min} characters)'**
  String syncStrengthTooShort(int min);

  /// No description provided for @syncStrengthWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak: longer or with more kinds of characters is better'**
  String get syncStrengthWeak;

  /// No description provided for @syncSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncSyncing;

  /// Title of the sync screen (sync notes and settings between the user's devices).
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncTitle;

  /// No description provided for @syncTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off sync'**
  String get syncTurnOff;

  /// No description provided for @syncTurnOffBody.
  ///
  /// In en, this message translates to:
  /// **'Everything stored about you on the BetterBetterUntis server is deleted: your synced notes, the encryption data and the sessions of all your devices. Other devices stop syncing.\n\nThe notes on this device (and on your other devices) stay.'**
  String get syncTurnOffBody;

  /// No description provided for @syncTurnOffConfirm.
  ///
  /// In en, this message translates to:
  /// **'Turn off and delete'**
  String get syncTurnOffConfirm;

  /// No description provided for @syncTurnOffHint.
  ///
  /// In en, this message translates to:
  /// **'Turning sync off deletes your data on the server. The notes on your devices stay.'**
  String get syncTurnOffHint;

  /// No description provided for @syncTurnOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn off sync?'**
  String get syncTurnOffTitle;

  /// No description provided for @syncTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on sync'**
  String get syncTurnOn;

  /// No description provided for @syncTurnOnAgain.
  ///
  /// In en, this message translates to:
  /// **'Turn on again'**
  String get syncTurnOnAgain;

  /// No description provided for @syncTurnedOff.
  ///
  /// In en, this message translates to:
  /// **'Sync is off. The data on the server was deleted.'**
  String get syncTurnedOff;

  /// Title of the progress dialog while sync is turned off.
  ///
  /// In en, this message translates to:
  /// **'Turning off sync'**
  String get syncTurningOff;

  /// No description provided for @syncTurningOffE2e.
  ///
  /// In en, this message translates to:
  /// **'Turning off encryption'**
  String get syncTurningOffE2e;

  /// No description provided for @syncTurningOn.
  ///
  /// In en, this message translates to:
  /// **'Turning on sync'**
  String get syncTurningOn;

  /// No description provided for @syncTurningOnE2e.
  ///
  /// In en, this message translates to:
  /// **'Turning on encryption…'**
  String get syncTurningOnE2e;

  /// No description provided for @syncUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'This version of the app was built without a sync server. Your notes are only stored on this device.'**
  String get syncUnavailableBody;

  /// No description provided for @syncUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync isn\'t available in this build'**
  String get syncUnavailableTitle;

  /// No description provided for @syncUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get syncUnlock;

  /// No description provided for @syncUnlockAlreadyEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Sync for this account is already end-to-end encrypted (set up on another device). Enter the sync passphrase to use it here.'**
  String get syncUnlockAlreadyEncrypted;

  /// No description provided for @syncUnlockIntro.
  ///
  /// In en, this message translates to:
  /// **'Your synced notes are end-to-end encrypted. Enter your sync passphrase to use them on this device.'**
  String get syncUnlockIntro;

  /// No description provided for @syncUnlockRecoveryIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter the recovery code you saved when you turned on encryption.'**
  String get syncUnlockRecoveryIntro;

  /// No description provided for @syncUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock sync'**
  String get syncUnlockTitle;

  /// No description provided for @syncUsePassphrase.
  ///
  /// In en, this message translates to:
  /// **'Use the passphrase instead'**
  String get syncUsePassphrase;

  /// No description provided for @syncUseRecoveryCode.
  ///
  /// In en, this message translates to:
  /// **'Use a recovery code instead'**
  String get syncUseRecoveryCode;

  /// No description provided for @syncWebSingleAccountBody.
  ///
  /// In en, this message translates to:
  /// **'The web version of BetterBetterUntis only supports one synced account. To sync more accounts, use the Android or iOS app.'**
  String get syncWebSingleAccountBody;

  /// No description provided for @syncWithRecoverySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlocks sync if you forget the passphrase.'**
  String get syncWithRecoverySubtitle;

  /// No description provided for @syncWithRecoveryTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a recovery code (recommended)'**
  String get syncWithRecoveryTitle;

  /// No description provided for @teacherColleagueLessons.
  ///
  /// In en, this message translates to:
  /// **'Colleagues\' lessons of my classes'**
  String get teacherColleagueLessons;

  /// No description provided for @teacherColleagueLessonsHint.
  ///
  /// In en, this message translates to:
  /// **'In your timetable, show lessons that other teachers give in the classes and subjects you teach (faded)'**
  String get teacherColleagueLessonsHint;

  /// No description provided for @teacherConfirmReading.
  ///
  /// In en, this message translates to:
  /// **'Confirm reading'**
  String get teacherConfirmReading;

  /// No description provided for @teacherConfirmReadingRequest.
  ///
  /// In en, this message translates to:
  /// **'The sender asks you to confirm that you have read this message.'**
  String get teacherConfirmReadingRequest;

  /// No description provided for @teacherConfirmedReadingOn.
  ///
  /// In en, this message translates to:
  /// **'You confirmed reading on {date}'**
  String teacherConfirmedReadingOn(String date);

  /// No description provided for @teacherCouldNotConfirm.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm: {error}'**
  String teacherCouldNotConfirm(String error);

  /// No description provided for @teacherDetailsClassRegister.
  ///
  /// In en, this message translates to:
  /// **'Absences & lesson topic'**
  String get teacherDetailsClassRegister;

  /// No description provided for @teacherDetailsCreateExam.
  ///
  /// In en, this message translates to:
  /// **'Create exam'**
  String get teacherDetailsCreateExam;

  /// No description provided for @teacherDetailsExamLocked.
  ///
  /// In en, this message translates to:
  /// **'Exams can be created until the lesson starts.'**
  String get teacherDetailsExamLocked;

  /// No description provided for @teacherDetailsGrades.
  ///
  /// In en, this message translates to:
  /// **'Grades'**
  String get teacherDetailsGrades;

  /// No description provided for @teacherDrawerBookRoom.
  ///
  /// In en, this message translates to:
  /// **'Book a room'**
  String get teacherDrawerBookRoom;

  /// No description provided for @teacherDrawerBookRoomSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A free room without a lesson'**
  String get teacherDrawerBookRoomSubtitle;

  /// No description provided for @teacherDrawerClassRegister.
  ///
  /// In en, this message translates to:
  /// **'Class register'**
  String get teacherDrawerClassRegister;

  /// No description provided for @teacherDrawerClassRegisterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s and past lessons'**
  String get teacherDrawerClassRegisterSubtitle;

  /// No description provided for @teacherDrawerExams.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get teacherDrawerExams;

  /// No description provided for @teacherDrawerExamsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your exams, create new ones'**
  String get teacherDrawerExamsSubtitle;

  /// No description provided for @teacherDrawerExcuses.
  ///
  /// In en, this message translates to:
  /// **'Excuses'**
  String get teacherDrawerExcuses;

  /// No description provided for @teacherDrawerExcusesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Excuse your class\'s absences'**
  String get teacherDrawerExcusesSubtitle;

  /// No description provided for @teacherDrawerMyAbsences.
  ///
  /// In en, this message translates to:
  /// **'My absences'**
  String get teacherDrawerMyAbsences;

  /// No description provided for @teacherDrawerMyAbsencesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Report yourself absent'**
  String get teacherDrawerMyAbsencesSubtitle;

  /// No description provided for @teacherDrawerMyClass.
  ///
  /// In en, this message translates to:
  /// **'My class'**
  String get teacherDrawerMyClass;

  /// No description provided for @teacherDrawerMyClassSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Class teacher overview'**
  String get teacherDrawerMyClassSubtitle;

  /// No description provided for @teacherDrawerSubstitutionRequests.
  ///
  /// In en, this message translates to:
  /// **'Substitution requests'**
  String get teacherDrawerSubstitutionRequests;

  /// No description provided for @teacherDrawerSubstitutionRequestsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Accept or decline covering a lesson'**
  String get teacherDrawerSubstitutionRequestsSubtitle;

  /// No description provided for @teacherExamCreated.
  ///
  /// In en, this message translates to:
  /// **'Exam created.'**
  String get teacherExamCreated;

  /// No description provided for @teacherFreeAllRooms.
  ///
  /// In en, this message translates to:
  /// **'All rooms'**
  String get teacherFreeAllRooms;

  /// No description provided for @teacherFreeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom…'**
  String get teacherFreeCustom;

  /// No description provided for @teacherFreeLessonNumbers.
  ///
  /// In en, this message translates to:
  /// **'lesson {numbers}'**
  String teacherFreeLessonNumbers(String numbers);

  /// No description provided for @teacherFreeLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the free rooms: {error}'**
  String teacherFreeLoadError(String error);

  /// No description provided for @teacherFreeNextLesson.
  ///
  /// In en, this message translates to:
  /// **'Next lesson'**
  String get teacherFreeNextLesson;

  /// No description provided for @teacherFreeNoLessonNow.
  ///
  /// In en, this message translates to:
  /// **'No lesson is running right now.'**
  String get teacherFreeNoLessonNow;

  /// No description provided for @teacherFreeNoMoreLessons.
  ///
  /// In en, this message translates to:
  /// **'No more lessons today.'**
  String get teacherFreeNoMoreLessons;

  /// No description provided for @teacherFreeRooms.
  ///
  /// In en, this message translates to:
  /// **'Free rooms'**
  String get teacherFreeRooms;

  /// No description provided for @teacherFreeShow.
  ///
  /// In en, this message translates to:
  /// **'Show free rooms'**
  String get teacherFreeShow;

  /// No description provided for @teacherFreeSummary.
  ///
  /// In en, this message translates to:
  /// **'Free {when}: {count, plural, =1{1 room} other{{count} rooms}}'**
  String teacherFreeSummary(String when, int count);

  /// No description provided for @teacherFreeThisLesson.
  ///
  /// In en, this message translates to:
  /// **'This lesson'**
  String get teacherFreeThisLesson;

  /// No description provided for @teacherFreeWhenTitle.
  ///
  /// In en, this message translates to:
  /// **'Free rooms when?'**
  String get teacherFreeWhenTitle;

  /// Substitution request notification: the absent teacher
  ///
  /// In en, this message translates to:
  /// **'instead of {teacher}'**
  String teacherInsteadOf(String teacher);

  /// No description provided for @teacherNewMessage.
  ///
  /// In en, this message translates to:
  /// **'New message'**
  String get teacherNewMessage;

  /// No description provided for @teacherNoRoom.
  ///
  /// In en, this message translates to:
  /// **'No room'**
  String get teacherNoRoom;

  /// No description provided for @teacherNotOwnColleague.
  ///
  /// In en, this message translates to:
  /// **'{teacher} teaches this lesson. It shows in your timetable because you teach this subject in this class.'**
  String teacherNotOwnColleague(String teacher);

  /// No description provided for @teacherNotOwnColleagueUnknown.
  ///
  /// In en, this message translates to:
  /// **'Another teacher teaches this lesson. It shows in your timetable because you teach this subject in this class.'**
  String get teacherNotOwnColleagueUnknown;

  /// No description provided for @teacherNotOwnNone.
  ///
  /// In en, this message translates to:
  /// **'You don\'t give this lesson.'**
  String get teacherNotOwnNone;

  /// No description provided for @teacherNotOwnSubstitute.
  ///
  /// In en, this message translates to:
  /// **'{teacher} holds this lesson instead of you.'**
  String teacherNotOwnSubstitute(String teacher);

  /// No description provided for @teacherNotesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get teacherNotesAdd;

  /// No description provided for @teacherNotesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get teacherNotesEdit;

  /// No description provided for @teacherNotesForPupils.
  ///
  /// In en, this message translates to:
  /// **'Notes for pupils'**
  String get teacherNotesForPupils;

  /// No notes in a notes section
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get teacherNotesNone;

  /// No description provided for @teacherNotesSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the notes: {error}'**
  String teacherNotesSaveError(String error);

  /// No description provided for @teacherOfficeHourBook.
  ///
  /// In en, this message translates to:
  /// **'Book a time'**
  String get teacherOfficeHourBook;

  /// No description provided for @teacherOfficeHourRegistrations.
  ///
  /// In en, this message translates to:
  /// **'Registrations for my office hours'**
  String get teacherOfficeHourRegistrations;

  /// No description provided for @teacherOfficeHourYourBooking.
  ///
  /// In en, this message translates to:
  /// **'Your booking'**
  String get teacherOfficeHourYourBooking;

  /// Date pattern (intl DateFormat) for a day in the free-room filter; don't translate the letters
  ///
  /// In en, this message translates to:
  /// **'EEE d MMM'**
  String get teacherPatternDayShort;

  /// No description provided for @teacherPupilNotesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add notes for pupils'**
  String get teacherPupilNotesAdd;

  /// No description provided for @teacherPupilNotesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit notes for pupils'**
  String get teacherPupilNotesEdit;

  /// No description provided for @teacherPupilNotesHelper.
  ///
  /// In en, this message translates to:
  /// **'Pupils, parents and teachers see these notes.'**
  String get teacherPupilNotesHelper;

  /// No description provided for @teacherPupilNotesRemoved.
  ///
  /// In en, this message translates to:
  /// **'Notes for pupils removed.'**
  String get teacherPupilNotesRemoved;

  /// No description provided for @teacherPupilNotesSaved.
  ///
  /// In en, this message translates to:
  /// **'Notes for pupils saved.'**
  String get teacherPupilNotesSaved;

  /// No description provided for @teacherReadConfirmationSent.
  ///
  /// In en, this message translates to:
  /// **'Read confirmation sent'**
  String get teacherReadConfirmationSent;

  /// Button: reply to a message (verb)
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get teacherReply;

  /// No description provided for @teacherRoomAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a room'**
  String get teacherRoomAdd;

  /// A booked room without a class (lesson kind, chip)
  ///
  /// In en, this message translates to:
  /// **'Room booking'**
  String get teacherRoomBooking;

  /// No description provided for @teacherRoomBookingHint.
  ///
  /// In en, this message translates to:
  /// **'A booked room without a class'**
  String get teacherRoomBookingHint;

  /// No description provided for @teacherRoomLocked.
  ///
  /// In en, this message translates to:
  /// **'Rooms can be changed until the lesson starts.'**
  String get teacherRoomLocked;

  /// No description provided for @teacherRoomRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove {room}'**
  String teacherRoomRemove(String room);

  /// No description provided for @teacherRoomReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace {room}'**
  String teacherRoomReplace(String room);

  /// No description provided for @teacherSentMessages.
  ///
  /// In en, this message translates to:
  /// **'Sent messages'**
  String get teacherSentMessages;

  /// No description provided for @teacherStaffNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes for teachers'**
  String get teacherStaffNotes;

  /// No description provided for @teacherStaffNotesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add notes for teachers'**
  String get teacherStaffNotesAdd;

  /// No description provided for @teacherStaffNotesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit notes for teachers'**
  String get teacherStaffNotesEdit;

  /// No description provided for @teacherStaffNotesHelper.
  ///
  /// In en, this message translates to:
  /// **'Only teachers see these notes, not pupils or parents.'**
  String get teacherStaffNotesHelper;

  /// No description provided for @teacherStaffNotesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. seating plan, what to watch out for'**
  String get teacherStaffNotesHint;

  /// No description provided for @teacherStaffNotesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load them: {error}'**
  String teacherStaffNotesLoadError(String error);

  /// No description provided for @teacherStaffNotesReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Your school doesn\'t let you edit them.'**
  String get teacherStaffNotesReadOnly;

  /// No description provided for @teacherSubstitutionRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Substitution request} other{{count} substitution requests}}'**
  String teacherSubstitutionRequestTitle(int count);

  /// A break/corridor supervision duty (lesson kind, chip, notification)
  ///
  /// In en, this message translates to:
  /// **'Supervision'**
  String get teacherSupervision;

  /// No description provided for @teacherSupervisionHint.
  ///
  /// In en, this message translates to:
  /// **'Break / corridor supervision'**
  String get teacherSupervisionHint;

  /// No description provided for @teacherYourDetailsDeviceOnly.
  ///
  /// In en, this message translates to:
  /// **'Your details · only on this device'**
  String get teacherYourDetailsDeviceOnly;

  /// No description provided for @timetableAbsenceDeleted.
  ///
  /// In en, this message translates to:
  /// **'Absence deleted'**
  String get timetableAbsenceDeleted;

  /// No description provided for @timetableAbsenceExcused.
  ///
  /// In en, this message translates to:
  /// **'Excused'**
  String get timetableAbsenceExcused;

  /// Screen reader label of an absence strip beside the lessons.
  ///
  /// In en, this message translates to:
  /// **'{label}, excused'**
  String timetableAbsenceStripExcused(String label);

  /// No description provided for @timetableAbsenceStripUnexcused.
  ///
  /// In en, this message translates to:
  /// **'{label}, unexcused'**
  String timetableAbsenceStripUnexcused(String label);

  /// No description provided for @timetableAbsenceUnexcused.
  ///
  /// In en, this message translates to:
  /// **'Unexcused'**
  String get timetableAbsenceUnexcused;

  /// No description provided for @timetableAbsent.
  ///
  /// In en, this message translates to:
  /// **'Absent'**
  String get timetableAbsent;

  /// No description provided for @timetableAbsentWithReason.
  ///
  /// In en, this message translates to:
  /// **'Absent · {reason}'**
  String timetableAbsentWithReason(String reason);

  /// No description provided for @timetableAddDetails.
  ///
  /// In en, this message translates to:
  /// **'Add details'**
  String get timetableAddDetails;

  /// No description provided for @timetableAddFavourite.
  ///
  /// In en, this message translates to:
  /// **'Add to favourites'**
  String get timetableAddFavourite;

  /// No description provided for @timetableAddHomework.
  ///
  /// In en, this message translates to:
  /// **'Add homework'**
  String get timetableAddHomework;

  /// No description provided for @timetableAddLessonDetails.
  ///
  /// In en, this message translates to:
  /// **'Add lesson details'**
  String get timetableAddLessonDetails;

  /// Screen reader hint of the day title in the day view (tapping it goes back to the week).
  ///
  /// In en, this message translates to:
  /// **'Back to week overview'**
  String get timetableBackToWeek;

  /// No description provided for @timetableCheckConnection.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get timetableCheckConnection;

  /// Status chip in the lesson details.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get timetableChipCancelled;

  /// Status chip: the user marked this lesson as an exam themselves.
  ///
  /// In en, this message translates to:
  /// **'Custom exam'**
  String get timetableChipCustomExam;

  /// No description provided for @timetableChipExam.
  ///
  /// In en, this message translates to:
  /// **'Exam'**
  String get timetableChipExam;

  /// No description provided for @timetableChipSubstitution.
  ///
  /// In en, this message translates to:
  /// **'Substitution'**
  String get timetableChipSubstitution;

  /// No description provided for @timetableDetailsClasses.
  ///
  /// In en, this message translates to:
  /// **'Classes'**
  String get timetableDetailsClasses;

  /// No description provided for @timetableDetailsDue.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String timetableDetailsDue(String date);

  /// Lesson details: heading of the school's homework list.
  ///
  /// In en, this message translates to:
  /// **'Homework'**
  String get timetableDetailsHomework;

  /// No description provided for @timetableDetailsJoinOnline.
  ///
  /// In en, this message translates to:
  /// **'Join online lesson'**
  String get timetableDetailsJoinOnline;

  /// Lesson details: title of a lesson without a subject.
  ///
  /// In en, this message translates to:
  /// **'Lesson'**
  String get timetableDetailsLesson;

  /// Lesson details: the lesson number(s) of the school day.
  ///
  /// In en, this message translates to:
  /// **'Lesson {numbers}'**
  String timetableDetailsLessonNumbers(String numbers);

  /// No description provided for @timetableDetailsOnline.
  ///
  /// In en, this message translates to:
  /// **'Online lesson'**
  String get timetableDetailsOnline;

  /// No description provided for @timetableDetailsRooms.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get timetableDetailsRooms;

  /// No description provided for @timetableDetailsTeachers.
  ///
  /// In en, this message translates to:
  /// **'Teachers'**
  String get timetableDetailsTeachers;

  /// No description provided for @timetableDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get timetableDismiss;

  /// No description provided for @timetableEditDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get timetableEditDetails;

  /// No description provided for @timetableEditHomework.
  ///
  /// In en, this message translates to:
  /// **'Edit homework'**
  String get timetableEditHomework;

  /// No description provided for @timetableEditLessonDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit lesson details'**
  String get timetableEditLessonDetails;

  /// No description provided for @timetableErrorOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection. Showing saved timetable.'**
  String get timetableErrorOffline;

  /// No description provided for @timetableErrorTimeout.
  ///
  /// In en, this message translates to:
  /// **'Server didn\'t respond. Showing saved timetable.'**
  String get timetableErrorTimeout;

  /// No description provided for @timetableErrorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong: {error}'**
  String timetableErrorUnknown(String error);

  /// No description provided for @timetableExamDetails.
  ///
  /// In en, this message translates to:
  /// **'Exam details'**
  String get timetableExamDetails;

  /// Tooltip of the app bar button that opens the export sheet (verb).
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get timetableExport;

  /// No description provided for @timetableHomeworkHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. p. 12, exercises 3–5'**
  String get timetableHomeworkHint;

  /// Screen reader label of the small homework icon on a lesson card (one homework).
  ///
  /// In en, this message translates to:
  /// **'Homework'**
  String get timetableHomeworkMark;

  /// No description provided for @timetableJumpToDate.
  ///
  /// In en, this message translates to:
  /// **'Jump to date'**
  String get timetableJumpToDate;

  /// No description provided for @timetableLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the timetable'**
  String get timetableLoadFailed;

  /// No description provided for @timetableMarkAsExam.
  ///
  /// In en, this message translates to:
  /// **'Mark as exam'**
  String get timetableMarkAsExam;

  /// No description provided for @timetableNextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day (→)'**
  String get timetableNextDay;

  /// No description provided for @timetableNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week (→)'**
  String get timetableNextWeek;

  /// No description provided for @timetableNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No account selected'**
  String get timetableNoAccount;

  /// No description provided for @timetableNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get timetableNoConnection;

  /// Day view: a day without lessons.
  ///
  /// In en, this message translates to:
  /// **'No lessons'**
  String get timetableNoLessons;

  /// No description provided for @timetableNoPersonalBody.
  ///
  /// In en, this message translates to:
  /// **'This account doesn\'t have a timetable of its own, and no children are linked to it. Parent accounts: if you added this account before, remove it and log in again to load your children.\n\nYou can still open any class, teacher or room.'**
  String get timetableNoPersonalBody;

  /// No description provided for @timetableNoPersonalTitle.
  ///
  /// In en, this message translates to:
  /// **'No personal timetable'**
  String get timetableNoPersonalTitle;

  /// No description provided for @timetableNotUpdatedYet.
  ///
  /// In en, this message translates to:
  /// **'Not updated yet'**
  String get timetableNotUpdatedYet;

  /// Hint of the lesson details text field (the user's own notes on a lesson). "mündliche Wiederholung" is an example from German-speaking schools.
  ///
  /// In en, this message translates to:
  /// **'e.g. mündliche Wiederholung, topics, pages'**
  String get timetableNoteHint;

  /// No description provided for @timetableNotePrivate.
  ///
  /// In en, this message translates to:
  /// **'Only for you, not sent to the school.'**
  String get timetableNotePrivate;

  /// Tooltip; (←) is the keyboard shortcut.
  ///
  /// In en, this message translates to:
  /// **'Previous day (←)'**
  String get timetablePreviousDay;

  /// No description provided for @timetablePreviousWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week (←)'**
  String get timetablePreviousWeek;

  /// No description provided for @timetableReadAloud.
  ///
  /// In en, this message translates to:
  /// **'Read this day aloud'**
  String get timetableReadAloud;

  /// No description provided for @timetableRemoveCustomExam.
  ///
  /// In en, this message translates to:
  /// **'Remove custom exam'**
  String get timetableRemoveCustomExam;

  /// No description provided for @timetableRemoveDetails.
  ///
  /// In en, this message translates to:
  /// **'Remove details'**
  String get timetableRemoveDetails;

  /// No description provided for @timetableRemoveFavourite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get timetableRemoveFavourite;

  /// No description provided for @timetableRemoveHomework.
  ///
  /// In en, this message translates to:
  /// **'Remove homework'**
  String get timetableRemoveHomework;

  /// No description provided for @timetableRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get timetableRetry;

  /// No description provided for @timetableSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get timetableSave;

  /// No description provided for @timetableSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get timetableSkip;

  /// No description provided for @timetableSlowFirstLoad.
  ///
  /// In en, this message translates to:
  /// **'The first load of a teacher or room timetable might take a while.'**
  String get timetableSlowFirstLoad;

  /// No description provided for @timetableSpeechCancelled.
  ///
  /// In en, this message translates to:
  /// **'cancelled'**
  String get timetableSpeechCancelled;

  /// Read aloud (in the speech language): first sentence, the date.
  ///
  /// In en, this message translates to:
  /// **'{weekday}, {day} {month}.'**
  String timetableSpeechDate(String weekday, int day, String month);

  /// No description provided for @timetableSpeechExam.
  ///
  /// In en, this message translates to:
  /// **'exam'**
  String get timetableSpeechExam;

  /// No description provided for @timetableSpeechHoliday.
  ///
  /// In en, this message translates to:
  /// **'Holiday: {name}.'**
  String timetableSpeechHoliday(String name);

  /// No description provided for @timetableSpeechHomework.
  ///
  /// In en, this message translates to:
  /// **'homework'**
  String get timetableSpeechHomework;

  /// No description provided for @timetableSpeechInRooms.
  ///
  /// In en, this message translates to:
  /// **'{what} in room {rooms}'**
  String timetableSpeechInRooms(String what, String rooms);

  /// Read aloud: "first lesson", "first and second lesson" (the first letter is capitalised by the app).
  ///
  /// In en, this message translates to:
  /// **'{ordinal} lesson'**
  String timetableSpeechLesson(String ordinal);

  /// No description provided for @timetableSpeechLessonsRange.
  ///
  /// In en, this message translates to:
  /// **'lessons {from} to {to}'**
  String timetableSpeechLessonsRange(int from, int to);

  /// Read aloud: the end of a list ("Maths, English and German").
  ///
  /// In en, this message translates to:
  /// **'{rest} and {last}'**
  String timetableSpeechList(String rest, String last);

  /// No description provided for @timetableSpeechNoLessons.
  ///
  /// In en, this message translates to:
  /// **'No lessons.'**
  String get timetableSpeechNoLessons;

  /// Read aloud: the ordinals 1 to 15, lower case, separated by ", " (in the form used before "lesson").
  ///
  /// In en, this message translates to:
  /// **'first, second, third, fourth, fifth, sixth, seventh, eighth, ninth, tenth, eleventh, twelfth, thirteenth, fourteenth, fifteenth'**
  String get timetableSpeechOrdinals;

  /// No description provided for @timetableSpeechSentence.
  ///
  /// In en, this message translates to:
  /// **'{when}: {details}.'**
  String timetableSpeechSentence(String when, String details);

  /// No description provided for @timetableSpeechSubstitution.
  ///
  /// In en, this message translates to:
  /// **'substitution'**
  String get timetableSpeechSubstitution;

  /// No description provided for @timetableSpeechWithTeachers.
  ///
  /// In en, this message translates to:
  /// **'{what} with {teachers}'**
  String timetableSpeechWithTeachers(String what, String teachers);

  /// No description provided for @timetableStopReading.
  ///
  /// In en, this message translates to:
  /// **'Stop reading'**
  String get timetableStopReading;

  /// App bar title of the timetable screen when no date can be shown yet.
  ///
  /// In en, this message translates to:
  /// **'Timetable'**
  String get timetableTitle;

  /// Tooltip; T is the keyboard shortcut and stays T in every language.
  ///
  /// In en, this message translates to:
  /// **'Today (T)'**
  String get timetableToday;

  /// No description provided for @timetableUpdatedHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'Updated {hours} h ago'**
  String timetableUpdatedHoursAgo(int hours);

  /// No description provided for @timetableUpdatedJustNow.
  ///
  /// In en, this message translates to:
  /// **'Updated just now'**
  String get timetableUpdatedJustNow;

  /// No description provided for @timetableUpdatedMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'Updated {minutes} min ago'**
  String timetableUpdatedMinutesAgo(int minutes);

  /// No description provided for @timetableUpdatedOn.
  ///
  /// In en, this message translates to:
  /// **'Updated on {date}'**
  String timetableUpdatedOn(String date);

  /// Lesson details: subtitle of the user's own note on the lesson.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get timetableYourDetails;

  /// No description provided for @timetableYourHomework.
  ///
  /// In en, this message translates to:
  /// **'Your homework'**
  String get timetableYourHomework;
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
