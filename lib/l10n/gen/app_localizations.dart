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
