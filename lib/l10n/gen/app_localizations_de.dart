// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get accountsActive => 'Aktiv';

  @override
  String get accountsAdd => 'Konto hinzufügen';

  @override
  String get accountsAddFirst => 'Erstes Konto hinzufügen';

  @override
  String get accountsAddSubtitle => 'Andere Person oder andere Schule';

  @override
  String get accountsChildLabel => 'Mein Stundenplan zeigt';

  @override
  String get accountsLoadFailed => 'Konten konnten nicht geladen werden.';

  @override
  String get accountsManage => 'Konten verwalten';

  @override
  String get accountsManageEmpty => 'Noch keine Konten';

  @override
  String get accountsManageIntro =>
      'Konten von beliebig vielen Schulen hinzufügen. Zum Wechseln auf ein Konto tippen.';

  @override
  String get accountsNoAccount => 'Kein Konto';

  @override
  String get accountsOptions => 'Kontooptionen';

  @override
  String get accountsProfileName => 'Profilname';

  @override
  String get accountsPublicTimetable => 'Öffentlicher Stundenplan';

  @override
  String get accountsRemove => 'Entfernen';

  @override
  String accountsRemoveBody(String account, String school) {
    return '$account ($school) wird von diesem Gerät entfernt, einschließlich des Offline-Stundenplans. Das Konto lässt sich jederzeit wieder hinzufügen.';
  }

  @override
  String get accountsRemoveSyncNote =>
      'Synchronisierte Notizen bleiben auf dem Sync-Server. Um sie dort zu löschen, zuerst den Sync für dieses Konto ausschalten.';

  @override
  String get accountsRemoveTitle => 'Konto entfernen?';

  @override
  String get accountsRename => 'Umbenennen';

  @override
  String accountsRenameHelper(String name) {
    return 'Leer lassen, um „$name“ zu verwenden';
  }

  @override
  String get accountsRenameTitle => 'Profil umbenennen';

  @override
  String get accountsSave => 'Speichern';

  @override
  String get accountsSheetEmpty => 'Noch keine Konten.';

  @override
  String get accountsTapToAdd => 'Tippen zum Hinzufügen';

  @override
  String get accountsTitle => 'Konten';

  @override
  String get appUpdateAlreadyRunning => 'Ein Update läuft bereits.';

  @override
  String get appUpdateChecksumMismatch =>
      'Der Download ist beschädigt (Prüfsumme stimmt nicht).';

  @override
  String get appUpdateDownloadFailed =>
      'Download fehlgeschlagen. Verbindung prüfen und erneut versuchen.';

  @override
  String get appUpdateFailed => 'Update fehlgeschlagen.';

  @override
  String appUpdateFailedDetail(String detail) {
    return 'Update fehlgeschlagen: $detail.';
  }

  @override
  String get appUpdateInstallFailed => 'Installation fehlgeschlagen.';

  @override
  String appUpdateInstallFailedDetail(String detail) {
    return 'Installation fehlgeschlagen: $detail.';
  }

  @override
  String get appUpdateNoChecksum =>
      'Diese Version hat keine Prüfsumme und kann deshalb nicht sicher aus der App installiert werden. Stattdessen von GitHub herunterladen.';

  @override
  String get commonCancel => 'Abbrechen';

  @override
  String get commonClose => 'Schließen';

  @override
  String get commonContinue => 'Weiter';

  @override
  String get commonDone => 'Fertig';

  @override
  String get commonOpen => 'Öffnen';

  @override
  String get commonReset => 'Zurücksetzen';

  @override
  String get commonTryAgain => 'Erneut versuchen';

  @override
  String get exportAddToCalendar => 'Zum Kalender hinzufügen';

  @override
  String get exportButton => 'Exportieren';

  @override
  String exportCellReplaced(String status, String names) {
    return '$status (statt $names)';
  }

  @override
  String get exportColorsSubtitle =>
      'Stundenfarben aus den Stundenplan-Einstellungen';

  @override
  String get exportColorsTitle => 'Mit Farben';

  @override
  String get exportColumnClasses => 'Klassen';

  @override
  String get exportColumnDate => 'Datum';

  @override
  String get exportColumnDay => 'Tag';

  @override
  String get exportColumnEnd => 'Ende';

  @override
  String get exportColumnInfo => 'Info';

  @override
  String get exportColumnLesson => 'Stunde';

  @override
  String get exportColumnRooms => 'Räume';

  @override
  String get exportColumnStart => 'Beginn';

  @override
  String get exportColumnStatus => 'Status';

  @override
  String get exportColumnSubject => 'Fach';

  @override
  String get exportColumnSubjectLong => 'Fach (lang)';

  @override
  String get exportColumnTeachers => 'Lehrkräfte';

  @override
  String get exportDownloadIcs => '.ics herunterladen';

  @override
  String exportErrorFailed(String error) {
    return 'Export fehlgeschlagen: $error';
  }

  @override
  String get exportErrorLoad => 'Stundenplan konnte nicht geladen werden';

  @override
  String get exportErrorNoConnection =>
      'Keine Verbindung – Stundenplan konnte nicht geladen werden.';

  @override
  String get exportErrorNoLessons => 'Keine Stunden zum Exportieren';

  @override
  String exportEventCancelled(String title) {
    return 'Entfällt: $title';
  }

  @override
  String exportEventClasses(String names) {
    return 'Klassen: $names';
  }

  @override
  String exportEventExam(String title) {
    return 'Prüfung: $title';
  }

  @override
  String exportEventInsteadOf(String names) {
    return 'Statt: $names';
  }

  @override
  String exportEventLessonNumbers(String numbers) {
    return 'Stunde $numbers';
  }

  @override
  String exportEventSubject(String subject) {
    return 'Fach: $subject';
  }

  @override
  String exportEventTeachers(String names) {
    return 'Lehrkräfte: $names';
  }

  @override
  String get exportEventUntitled => 'Stunde';

  @override
  String get exportFormatCalendar => 'Kalender (.ics)';

  @override
  String get exportIcsRegularHint =>
      'Wöchentlich wiederholte Termine bis zum Ende des Schuljahres, ohne Ferien.';

  @override
  String get exportIcsWeekHint =>
      'Ein Termin pro Stunde; entfallende Stunden sind als abgesagt markiert.';

  @override
  String get exportLandscapeSubtitle => 'A4, eine Seite';

  @override
  String get exportLandscapeTitle => 'Querformat';

  @override
  String get exportNextWeek => 'Nächste Woche';

  @override
  String exportPdfFooter(String date) {
    return 'Exportiert mit better-betteruntis · $date';
  }

  @override
  String get exportPickWeekHelp => 'Tag der Woche wählen';

  @override
  String get exportPreviousWeek => 'Vorherige Woche';

  @override
  String get exportProgressBuildingRegular =>
      'Regulärer Stundenplan wird erstellt …';

  @override
  String exportProgressCreating(String format) {
    return '$format wird erstellt …';
  }

  @override
  String get exportProgressDownloading => 'Wird heruntergeladen …';

  @override
  String get exportProgressExporting => 'Wird exportiert …';

  @override
  String get exportProgressLoadingWeek => 'Woche wird geladen …';

  @override
  String exportProgressLoadingWeekOf(int current, int total) {
    return 'Woche $current von $total wird geladen …';
  }

  @override
  String get exportProgressPreparing => 'Wird vorbereitet …';

  @override
  String get exportProgressSharing => 'Wird geteilt …';

  @override
  String exportRegularHint(int weeks) {
    return 'Der übliche Wochenplan ohne Vertretungen und Entfälle, ermittelt aus den nächsten $weeks Wochen.';
  }

  @override
  String get exportRegularTimetable => 'Regulärer Stundenplan';

  @override
  String get exportSectionFormat => 'Format';

  @override
  String get exportSectionSeparator => 'Trennzeichen';

  @override
  String get exportSectionWhat => 'Was';

  @override
  String get exportSeparatorComma => 'Komma ( , )';

  @override
  String get exportSeparatorSemicolon => 'Semikolon ( ; )';

  @override
  String get exportSheetLessons => 'Stunden';

  @override
  String get exportSheetTimetable => 'Stundenplan';

  @override
  String get exportSpecificWeek => 'Bestimmte Woche';

  @override
  String get exportStatusCancelled => 'Entfällt';

  @override
  String get exportStatusExam => 'Prüfung';

  @override
  String get exportStatusRegular => 'Regulär';

  @override
  String get exportStatusSubstitution => 'Vertretung';

  @override
  String get exportTextSubtitle =>
      'Schriftgrößen, fettes Fach und Zentrierung aus den Stundenplan-Einstellungen';

  @override
  String get exportTextTitle => 'Texteinstellungen verwenden';

  @override
  String get exportTitle => 'Stundenplan exportieren';

  @override
  String get infocenterTabAbsences => 'Abwesenheiten';

  @override
  String get infocenterTabExams => 'Prüfungen';

  @override
  String get infocenterTabHomework => 'Hausaufgaben';

  @override
  String get infocenterTabMessages => 'Nachrichten';

  @override
  String get infocenterTabOfficeHours => 'Sprechstunden';

  @override
  String get loginAccountNotSaved =>
      'Angemeldet, aber das Konto konnte auf diesem Gerät nicht gespeichert werden. Bitte erneut versuchen.';

  @override
  String get loginAddAnotherBody =>
      'Gleiche oder andere Schule – jederzeit zwischen den Konten wechseln.';

  @override
  String get loginAddAnotherTitle => 'Weiteres Konto hinzufügen';

  @override
  String get loginAdvanced => 'Erweitert';

  @override
  String loginAlreadyAddedBody(String account, String school) {
    return '$account ($school) ist bereits auf diesem Gerät.';
  }

  @override
  String get loginAlreadyAddedTitle => 'Bereits hinzugefügt';

  @override
  String get loginAnonymous => 'Anonym anmelden';

  @override
  String get loginAnonymousBody =>
      'Den öffentlichen Stundenplan der Schule ohne Konto ansehen (wenn die Schule das erlaubt).';

  @override
  String get loginChangeSchool => 'Ändern';

  @override
  String get loginClearSearch => 'Löschen';

  @override
  String loginDemoUnavailable(String message) {
    return 'Die Demo ist gerade nicht verfügbar. $message';
  }

  @override
  String get loginDisclaimer =>
      'BetterBetterUntis ist eine unabhängige App. Sie steht in keiner Verbindung zur Untis GmbH und wird von ihr weder unterstützt noch empfohlen. WebUntis ist eine Marke der Untis GmbH.';

  @override
  String get loginEnterManually => 'Daten manuell eingeben';

  @override
  String get loginErrorClientTime =>
      'Die Uhrzeit des Geräts scheint falsch zu sein. In den Geräteeinstellungen automatisches Datum und Uhrzeit einschalten, dann erneut versuchen.';

  @override
  String get loginErrorGeneric =>
      'Etwas ist schiefgelaufen. Bitte erneut versuchen.';

  @override
  String get loginErrorLocked =>
      'Dieses Konto ist nach zu vielen Versuchen vorübergehend gesperrt. Etwas warten, dann erneut versuchen.';

  @override
  String get loginErrorNetwork =>
      'Server nicht erreichbar. Internetverbindung prüfen und erneut versuchen.';

  @override
  String get loginErrorNoPublicAccess =>
      'Diese Schule bietet keinen öffentlichen Stundenplan an. Stattdessen mit dem eigenen Konto anmelden.';

  @override
  String get loginErrorNoRight =>
      'Dieses Konto darf die mobile App nicht verwenden. Bitte an die WebUntis-Verwaltung der Schule wenden.';

  @override
  String loginErrorOther(String code, String message) {
    return 'Anmeldung fehlgeschlagen ($code). $message';
  }

  @override
  String get loginErrorPassword =>
      'Benutzername und Passwort passen nicht zusammen. Bitte prüfen und erneut versuchen.';

  @override
  String get loginErrorSchool =>
      'Die Schule wurde auf dem Server nicht gefunden. Bitte den Schulnamen prüfen.';

  @override
  String get loginErrorTimeout =>
      'Der Server hat nicht rechtzeitig geantwortet. Nach einem falsch eingegebenen Passwort bremst Untis wiederholte Versuche eventuell aus. Eine Minute warten, das Passwort prüfen und erneut versuchen.';

  @override
  String get loginErrorTooManyResults =>
      'Zu viele Schulen passen. Bitte genauer suchen.';

  @override
  String get loginErrorTwoFactor =>
      'Dieses Konto benötigt einen Zwei-Faktor-Code.';

  @override
  String get loginFindSchoolBody =>
      'Namen oder Ort der Schule eingeben, z. B. „Goethe-Gymnasium Berlin“. Beliebig viele Schulen und Konten lassen sich hinzufügen.';

  @override
  String get loginFindSchoolTitle => 'Schule finden';

  @override
  String get loginFormManualTitle => 'Daten eingeben';

  @override
  String get loginHidePassword => 'Passwort ausblenden';

  @override
  String get loginIdAustriaIntro =>
      'Untis-Apps können sich nicht direkt mit ID Austria anmelden. Stattdessen einmal im Web anmelden und den Code scannen, den WebUntis anzeigt.';

  @override
  String get loginIdAustriaIntroNote =>
      'Am einfachsten auf einem Computer oder einem zweiten Gerät, damit sich der Bildschirm mit diesem Handy scannen lässt.';

  @override
  String get loginIdAustriaOpenPortal => 'bildung.gv.at öffnen';

  @override
  String get loginIdAustriaRequired =>
      'Meine Schule verlangt für Elternkonten die Anmeldung mit ID Austria';

  @override
  String get loginIdAustriaStep1Body =>
      'bildung.gv.at im Browser öffnen, „Login“ wählen und mit ID Austria anmelden.';

  @override
  String get loginIdAustriaStep1Title =>
      'Bei bildung.gv.at mit ID Austria anmelden';

  @override
  String get loginIdAustriaStep2Body =>
      'Im Portal das WebUntis der Schule des Kindes öffnen (die WebUntis-Kachel oder der Link).';

  @override
  String get loginIdAustriaStep2Title => 'WebUntis öffnen';

  @override
  String get loginIdAustriaStep3Body =>
      'In WebUntis auf den eigenen Namen bzw. das Profilbild klicken, um das Profil zu öffnen, dann den Reiter „Freigaben“. Neben „Zugriff über Untis Mobile“ auf „Anzeigen“ klicken.';

  @override
  String get loginIdAustriaStep3Title => 'QR-Code anzeigen';

  @override
  String get loginIdAustriaStep4Body =>
      'Auf den Button unten tippen und die Kamera auf den Code richten. Ist WebUntis auf diesem Handy geöffnet, auf dem Scanner-Bildschirm „Stattdessen Link einfügen“ verwenden.';

  @override
  String get loginIdAustriaStep4Title => 'Mit dieser App scannen';

  @override
  String get loginIdAustriaTitle => 'Mit ID Austria anmelden';

  @override
  String get loginLogIn => 'Anmelden';

  @override
  String loginNoSchoolsBody(String query) {
    return 'Nichts passt zu „$query“. Schreibweise prüfen, den Ort versuchen oder den QR-Code aus dem WebUntis-Profil scannen.';
  }

  @override
  String get loginNoSchoolsTitle => 'Keine Schulen gefunden';

  @override
  String get loginNotListed => 'Nicht dabei? Daten manuell eingeben';

  @override
  String get loginOk => 'OK';

  @override
  String get loginOr => 'oder';

  @override
  String get loginPassword => 'Passwort';

  @override
  String get loginPasswordEmpty => 'Passwort eingeben';

  @override
  String get loginPasswordNote =>
      'Das Passwort wird nur zum Anmelden verwendet und nie gespeichert. Die App bewahrt einen sicheren Schlüssel auf diesem Gerät auf.';

  @override
  String get loginProfileName => 'Profilname (optional)';

  @override
  String get loginProfileNameHelper =>
      'Wird in der Kontoauswahl angezeigt, z. B. „Ich“ oder „Kleine Schwester“';

  @override
  String get loginQrCameraDenied =>
      'Der Kamerazugriff ist aus. In den Einstellungen erlauben oder stattdessen den Link einfügen.';

  @override
  String get loginQrCameraFailed =>
      'Die Kamera konnte nicht starten. Stattdessen lässt sich der Link einfügen.';

  @override
  String get loginQrFlashlight => 'Taschenlampe';

  @override
  String get loginQrInstructions =>
      'WebUntis im Browser öffnen, im Profil „Freigaben“ wählen und die Kamera auf den QR-Code richten.';

  @override
  String get loginQrInvalid =>
      'Das ist kein WebUntis-Anmeldecode. In WebUntis das Profil → „Freigaben“ öffnen, um den richtigen anzuzeigen.';

  @override
  String get loginQrPasteLink => 'Stattdessen Link einfügen';

  @override
  String get loginQrPasteTitle => 'Anmeldelink einfügen';

  @override
  String loginQrSchoolNotFound(String school) {
    return 'Die Schule „$school“ aus diesem Code wurde nicht gefunden.';
  }

  @override
  String get loginQrSigningIn => 'Anmeldung läuft …';

  @override
  String get loginQrTip =>
      'Tipp: In WebUntis im Browser das Profil → „Freigaben“ öffnen, um einen Anmelde-QR-Code anzuzeigen.';

  @override
  String get loginQrUseLink => 'Link verwenden';

  @override
  String get loginRetry => 'Erneut versuchen';

  @override
  String get loginScanQr => 'QR-Code scannen';

  @override
  String get loginSchoolField => 'Schulname oder -ID';

  @override
  String get loginSchoolFieldEmpty => 'Schule eingeben';

  @override
  String get loginSchoolFieldHelper =>
      'Wie auf der WebUntis-Anmeldeseite, z. B. „gym-musterstadt“';

  @override
  String loginSchoolNotFound(String name) {
    return 'Keine Schule namens „$name“ gefunden. Den genauen Schulnamen von der WebUntis-Anmeldeseite verwenden oder den Server unter „Erweitert“ angeben.';
  }

  @override
  String get loginSearchFailed => 'Suche fehlgeschlagen';

  @override
  String get loginSearchHint => 'Schulname oder Ort';

  @override
  String get loginSearching => 'Schulen werden gesucht …';

  @override
  String get loginServer => 'Server';

  @override
  String get loginServerHelper =>
      'Nur ändern, wenn die Schule einen eigenen Server verwendet.';

  @override
  String get loginServerHelperManual => 'Optional. Überspringt die Schulsuche.';

  @override
  String get loginServerInvalid =>
      'Das sieht nicht nach einer Serveradresse aus';

  @override
  String get loginShowPassword => 'Passwort anzeigen';

  @override
  String loginSignedInAs(String name) {
    return 'Angemeldet als $name';
  }

  @override
  String get loginSwitchToIt => 'Wechseln';

  @override
  String get loginTagline =>
      'Dein Stundenplan – schnell, übersichtlich und offline verfügbar.';

  @override
  String get loginTooManyBody =>
      'Viele Schulen passen. Den Ort oder mehr vom Namen ergänzen, z. B. „Humboldt Köln“.';

  @override
  String get loginTooManyTitle => 'Zu viele Treffer – bitte genauer suchen';

  @override
  String get loginTryDemo => 'Demo ausprobieren';

  @override
  String get loginTwoFactorBody =>
      'Dieses Konto ist mit Zwei-Faktor-Authentifizierung geschützt. Den 6-stelligen Code aus der Authenticator-App eingeben.';

  @override
  String get loginTwoFactorTitle => 'Zwei-Faktor-Code';

  @override
  String get loginTwoFactorVerify => 'Bestätigen';

  @override
  String get loginTwoFactorWrongCode =>
      'Der Code hat nicht funktioniert. Codes ändern sich alle 30 Sekunden – den aktuellen verwenden.';

  @override
  String get loginUsername => 'Benutzername';

  @override
  String get loginUsernameEmpty => 'Benutzernamen eingeben';

  @override
  String get loginWelcomeTo => 'Willkommen bei';

  @override
  String notificationsAsPlanned(String lesson) {
    return '$lesson findet wie geplant statt';
  }

  @override
  String get notificationsAsPlannedBody => 'Der Stundenplan ist unverändert.';

  @override
  String notificationsCancelled(String lesson) {
    return '$lesson entfällt';
  }

  @override
  String notificationsChangeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Änderungen',
      one: '1 Änderung',
    );
    return '$_temp0';
  }

  @override
  String notificationsChanged(String lesson) {
    return '$lesson geändert';
  }

  @override
  String get notificationsChannelChanges => 'Änderungen';

  @override
  String get notificationsChannelChangesDescription =>
      'Vertretungen, Entfälle, Raumänderungen und neue Nachrichten';

  @override
  String get notificationsChannelDaily => 'Tägliche Übersicht und Erinnerungen';

  @override
  String get notificationsChannelDailyDescription =>
      'Heutige Änderungen und Prüfungen sowie Erinnerungen an Prüfungen und Hausaufgaben zur gewählten Uhrzeit';

  @override
  String get notificationsComingUp => 'Demnächst';

  @override
  String get notificationsElementClass => 'Klasse';

  @override
  String notificationsElementRemoved(String element, String name) {
    return 'ohne $element $name';
  }

  @override
  String get notificationsElementRoom => 'Raum';

  @override
  String get notificationsElementSubject => 'Fach';

  @override
  String get notificationsElementTeacher => 'Lehrkraft';

  @override
  String notificationsExtraLesson(String lesson, String details) {
    return '$lesson: Zusatzstunde ($details)';
  }

  @override
  String get notificationsHomework => 'Hausaufgabe';

  @override
  String get notificationsLesson => 'Stunde';

  @override
  String notificationsMessagesTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Nachrichten',
      one: 'Neue Nachricht',
    );
    return '$_temp0';
  }

  @override
  String notificationsMore(int count) {
    return '+$count weitere';
  }

  @override
  String get notificationsNoChanges => 'keine Änderungen';

  @override
  String get notificationsNoSubject => '(kein Betreff)';

  @override
  String notificationsOwn(String label) {
    return '$label (eigene)';
  }

  @override
  String notificationsReminderHomework(String day, String label) {
    return 'Hausaufgabe für $day: $label';
  }

  @override
  String notificationsReminderTest(String day, String time, String label) {
    return 'Prüfung $day $time: $label';
  }

  @override
  String notificationsSummaryTest(String time, String label) {
    return 'Prüfung $time: $label';
  }

  @override
  String get notificationsTest => 'Prüfung';

  @override
  String notificationsTestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Prüfungen',
      one: '1 Prüfung',
    );
    return '$_temp0';
  }

  @override
  String notificationsTimetableTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Stundenplanänderungen',
      one: 'Stundenplanänderung',
    );
    return '$_temp0';
  }

  @override
  String get shellAccessibility => 'Barrierefreiheit';

  @override
  String get shellBrowseAddFavourite => 'Zu Favoriten hinzufügen';

  @override
  String get shellBrowseAllClasses => 'Alle Klassen';

  @override
  String get shellBrowseAllRooms => 'Alle Räume';

  @override
  String get shellBrowseAllTeachers => 'Alle Lehrkräfte';

  @override
  String get shellBrowseBuiltFromClasses =>
      'Aus den Klassenstundenplänen erstellt – Stunden ohne Klasse können fehlen.';

  @override
  String get shellBrowseClasses => 'Klassen';

  @override
  String get shellBrowseDiscoverHint =>
      'Die Schule gibt die Lehrkräfte für Schülerinnen und Schüler nicht frei. Die Klassenstundenpläne dieser Woche durchsuchen, um sie zu finden.';

  @override
  String get shellBrowseFavourites => 'Favoriten';

  @override
  String get shellBrowseListEmpty =>
      'Nichts gefunden – die Schule gibt diese Liste vielleicht nicht frei.';

  @override
  String get shellBrowseNoConnection =>
      'Keine Verbindung. Später erneut versuchen.';

  @override
  String get shellBrowseNothingYet => 'Noch nichts da.';

  @override
  String get shellBrowseRemoveFavourite => 'Aus Favoriten entfernen';

  @override
  String get shellBrowseRooms => 'Räume';

  @override
  String get shellBrowseScan => 'Klassen durchsuchen';

  @override
  String get shellBrowseScanAgain => 'Erneut durchsuchen';

  @override
  String shellBrowseScanFailed(String message) {
    return 'Suche fehlgeschlagen: $message';
  }

  @override
  String get shellBrowseScanning => 'Klassen werden durchsucht …';

  @override
  String shellBrowseScanningProgress(int done, int total) {
    return '$done / $total Klassen durchsucht …';
  }

  @override
  String get shellBrowseSearchHint => 'Klassen, Lehrkräfte, Räume suchen';

  @override
  String get shellBrowseTeachers => 'Lehrkräfte';

  @override
  String get shellBrowseTimetables => 'Stundenpläne durchsuchen';

  @override
  String get shellBrowseTimetablesSubtitle => 'Klassen, Lehrkräfte, Räume';

  @override
  String get shellCalendarSync => 'Kalender-Sync';

  @override
  String get shellDebugRawApi => 'Debug: API-Rohdaten';

  @override
  String shellDragToMove(String item) {
    return 'Ziehen, um $item zu verschieben';
  }

  @override
  String get shellEditMenu => 'Menü bearbeiten';

  @override
  String get shellEditMenuHint =>
      'Auswählen, was das Menü zeigt. Der Rest steht unter „Mehr“. Zum Umsortieren ziehen.';

  @override
  String get shellGetApp => 'App herunterladen';

  @override
  String get shellGetAppSubtitle => 'Android und iOS';

  @override
  String get shellManageAccounts => 'Konten verwalten';

  @override
  String get shellMore => 'Mehr';

  @override
  String get shellMyTimetable => 'Mein Stundenplan';

  @override
  String get shellSettings => 'Einstellungen';

  @override
  String get shellSync => 'Sync';

  @override
  String get shellSyncSubtitle => 'Notizen auf allen Geräten';

  @override
  String get shellTeacherNoticeIntro =>
      'Diese App kann die Stundenpläne von Lehrkräften zeigen. Bitte nicht dazu verwenden, eine Freistunde zu suchen, um eine Lehrkraft anzurufen oder aufzusuchen: Diese Zeit gehört zu ihrer Arbeit.';

  @override
  String get shellTeacherNoticeNotFree =>
      'Eine scheinbar freie Stunde ist oft keine: Gangaufsicht, Bereitschaft, Besprechungen und andere schulische Aufgaben stehen meist nicht im Stundenplan, weil Stundenpläne so erstellt werden.';

  @override
  String get shellTeacherNoticeOfficeHours =>
      'Für ein Gespräch mit einer Lehrkraft die Sprechstunden nutzen (Seitenmenü → Sprechstunden) oder über die Schule Kontakt aufnehmen.';

  @override
  String get shellTeacherNoticeOpenOfficeHours => 'Sprechstunden öffnen';

  @override
  String get shellTeacherNoticePromise =>
      'Ich verwende die Stundenpläne von Lehrkräften nicht, um sie in ihren Freistunden zu kontaktieren.';

  @override
  String get shellTeacherNoticeTitle =>
      'Hinweis zu Stundenplänen von Lehrkräften';

  @override
  String get shellUnderMore => 'Unter „Mehr“';

  @override
  String get shellUpdateDownloading => 'Wird heruntergeladen …';

  @override
  String shellUpdateDownloadingPercent(int percent) {
    return 'Wird heruntergeladen … $percent %';
  }

  @override
  String shellUpdateErrorGitHub(String error) {
    return '$error Das Update gibt es auch auf GitHub.';
  }

  @override
  String get shellUpdateFailed => 'Update fehlgeschlagen.';

  @override
  String get shellUpdateInstalling =>
      'Wird installiert … Im Systemdialog bestätigen. Meldet Android, dass diese App keine unbekannten Apps installieren darf, das in den angebotenen Einstellungen erlauben und danach erneut auf „Jetzt aktualisieren“ tippen.';

  @override
  String get shellUpdateLater => 'Später';

  @override
  String get shellUpdateNeedsPermission =>
      'BetterBetterUntis erlauben, Apps zu installieren („Unbekannte Apps installieren“ in den Einstellungen), dann zurückkommen und erneut auf „Jetzt aktualisieren“ tippen.';

  @override
  String get shellUpdateNow => 'Jetzt aktualisieren';

  @override
  String get shellUpdateOpenGitHub => 'GitHub öffnen';

  @override
  String shellUpdateOpenStore(String store) {
    return '$store öffnen';
  }

  @override
  String shellUpdateStoreHint(String store) {
    return '$store öffnen und BetterBetterUntis dort aktualisieren (My Apps). Es kann ein paar Minuten dauern, bis das Update erscheint.';
  }

  @override
  String get shellUpdateTitle => 'Update verfügbar';

  @override
  String shellUpdateVersions(String latest, String current) {
    return 'Version $latest ist verfügbar. Installiert ist $current.';
  }

  @override
  String shellVersionFooter(String version, String channel) {
    return 'Version $version · $channel';
  }

  @override
  String get shellWhatsNew => 'Neuigkeiten';

  @override
  String get shellWhatsNewAllReleases => 'Alle Versionen auf GitHub';

  @override
  String get shellWhatsNewLoadFailed =>
      'Die Versionshinweise konnten nicht geladen werden.';

  @override
  String get shellWhatsNewNone => 'Keine Versionshinweise verfügbar.';

  @override
  String get shellWhatsNewSubtitle => 'Versionshinweise';

  @override
  String shellWhatsNewVersion(String version) {
    return 'Version $version';
  }
}
