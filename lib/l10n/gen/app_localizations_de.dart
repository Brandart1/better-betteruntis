// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get accessibilityContrastDark => 'Weiß auf Schwarz';

  @override
  String get accessibilityContrastDarkSubtitle =>
      'Die ganze App in Weiß und Schwarz';

  @override
  String get accessibilityContrastLight => 'Schwarz auf Weiß';

  @override
  String get accessibilityContrastLightSubtitle =>
      'Die ganze App in Schwarz und Weiß';

  @override
  String get accessibilityContrastOff => 'Aus';

  @override
  String get accessibilityContrastOffSubtitle => 'Normale Farben';

  @override
  String get accessibilityDayView => 'In der Tagesansicht öffnen';

  @override
  String get accessibilityDayViewSubtitle =>
      'Die heutigen Stunden statt der ganzen Woche zeigen';

  @override
  String get accessibilityDeviceLanguage => 'Gerätesprache';

  @override
  String get accessibilityHighContrast => 'Hoher Kontrast';

  @override
  String get accessibilityLargeHeaders => 'Größere Tagesüberschriften';

  @override
  String get accessibilityLargeHeadersSubtitle =>
      'Wochentag und Datum größer; die Tagesansicht schreibt sie aus';

  @override
  String get accessibilityReadAloud => 'Vorlesen';

  @override
  String get accessibilitySpeakButton => 'Lautsprecher-Taste';

  @override
  String get accessibilitySpeakButtonSubtitle =>
      'Liest die Stunden des Tages mit der Stimme des Geräts vor';

  @override
  String get accessibilityTestVoice => 'Stimme testen';

  @override
  String get accessibilityTestVoiceSample =>
      'Erste Stunde: Mathematik bei Frau Müller in Raum 101.';

  @override
  String get accessibilityTextSample =>
      'Erste Stunde: Mathematik bei Anna Müller in Raum R101';

  @override
  String get accessibilityTextSize => 'Textgröße';

  @override
  String get accessibilityTextSizeDefault => 'Standard';

  @override
  String get accessibilityTextSizeLarge => 'Groß';

  @override
  String get accessibilityTextSizeLarger => 'Größer';

  @override
  String get accessibilityTextSizeLargest => 'Am größten';

  @override
  String get accessibilityTextSizeSmall => 'Klein';

  @override
  String get accessibilityTimetable => 'Stundenplan';

  @override
  String get accessibilityTitle => 'Barrierefreiheit';

  @override
  String get accessibilityVoiceLanguage => 'Sprache der Stimme';

  @override
  String get accessibilityVoiceLanguageSubtitle =>
      'Unabhängig von der App-Sprache';

  @override
  String accessibilityVoiceSpeed(String percent) {
    return 'Sprechtempo · $percent';
  }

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
  String get calendarAddToCalendar => 'Zum Kalender hinzufügen';

  @override
  String get calendarChoiceHidden => '· in der Kalender-App ausgeblendet';

  @override
  String calendarChoiceNew(String name) {
    return 'Neuer Kalender „$name“';
  }

  @override
  String get calendarChoiceSkip => 'Nicht hinzufügen';

  @override
  String get calendarChooseOne =>
      'Für mindestens eine Art einen Kalender wählen.';

  @override
  String calendarCountAdded(int count) {
    return '$count hinzugefügt';
  }

  @override
  String calendarCountRemoved(int count) {
    return '$count entfernt';
  }

  @override
  String calendarCountUpdated(int count) {
    return '$count aktualisiert';
  }

  @override
  String calendarDefaultName(String name, String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'regular': '$name – Stundenplan',
      'substitution': '$name – Vertretungen',
      'exam': '$name – Prüfungen',
      'cancelled': '$name – Entfall',
      'other': '$name – Stundenplan',
    });
    return '$_temp0';
  }

  @override
  String calendarDeleteCount(int count) {
    return 'Löschen ($count)';
  }

  @override
  String get calendarDeleteLocal => 'Kalender auf diesem Telefon löschen';

  @override
  String get calendarDeleteLocalBody =>
      'Diese Kalender gibt es nur auf diesem Telefon. Sie werden mit allen Terminen gelöscht. Syncs, die sie verwenden, tragen dort nichts mehr ein.';

  @override
  String get calendarDeleteLocalTitle => 'Kalender auf diesem Telefon löschen?';

  @override
  String calendarDeletedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kalender gelöscht.',
      one: '1 Kalender gelöscht.',
    );
    return '$_temp0';
  }

  @override
  String get calendarEmpty =>
      'Noch wird kein Stundenplan mit deinem Kalender synchronisiert.\n\nEinen Stundenplan öffnen, auf Exportieren tippen, „Kalender (.ics)“ und dann „Zum Kalender hinzufügen“ wählen.';

  @override
  String get calendarErrorAccountRemoved => 'Das Konto wurde entfernt.';

  @override
  String get calendarErrorAppOnly => 'Kalender gibt es nur in der App.';

  @override
  String calendarErrorCreateFailed(String name) {
    return 'Der Kalender „$name“ konnte nicht angelegt werden.';
  }

  @override
  String get calendarErrorLoadFailed =>
      'Der Stundenplan konnte nicht geladen werden.';

  @override
  String get calendarErrorNoAccess =>
      'Kein Zugriff auf den Kalender. In den Systemeinstellungen erlauben.';

  @override
  String get calendarErrorNoConnection => 'Keine Verbindung.';

  @override
  String calendarErrorOther(String error) {
    return 'Kalenderfehler: $error';
  }

  @override
  String get calendarGoogleColours =>
      'Die Farben von Google-Kalendern in Google Kalender festlegen. Die App kann nur selbst angelegte Kalender einfärben.';

  @override
  String get calendarGoogleCreateButton => 'Kalender im Web anlegen';

  @override
  String get calendarGoogleCreateOnWeb =>
      'Synchronisierte Kalender in Google Kalender im Web anlegen (in der Google-Kalender-App geht das nicht), dann zurückkommen und unten auswählen.';

  @override
  String get calendarGooglePhoneOnly =>
      '„Neuer Kalender“ legt nur einen Kalender auf diesem Telefon an. Er wird nicht mit dem Google-Konto oder anderen Geräten synchronisiert. Solche Kalender unter Menü → Kalender-Sync → Papierkorb-Symbol löschen.';

  @override
  String get calendarGoogleSyncOn =>
      'Die Synchronisierung muss eingeschaltet sein: Google-Kalender-App → Einstellungen → Kalender antippen → Synchronisieren.';

  @override
  String get calendarGoogleTitle => 'Mit dem Google-Konto synchronisieren';

  @override
  String get calendarGoogleWait =>
      'Neue Kalender können lange brauchen, bis sie auf dem Telefon ankommen. Fehlt einer, etwa 15 Minuten warten und oben auf ↻ (Aktualisieren) tippen. Dann sollte er erscheinen.';

  @override
  String calendarIntro(String name) {
    return 'Die Stunden von $name werden in deinen Kalender eingetragen. Änderungen wie Vertretungen und Entfälle werden bei jedem Öffnen der App aktualisiert.';
  }

  @override
  String get calendarKeepUpToDate => 'Aktuell halten';

  @override
  String get calendarKeepUpToDateHint =>
      'Kalender beim Öffnen der App aktualisieren';

  @override
  String calendarLastSynced(String date) {
    return 'Zuletzt synchronisiert: $date';
  }

  @override
  String get calendarManual => 'manuell';

  @override
  String calendarNewHintAndroid(String account) {
    return 'Ein neuer Kalender existiert nur auf diesem Telefon (Konto „$account“). Falls er nicht angezeigt wird, in Google Kalender das Menü öffnen und ihn unter „$account“ einschalten.';
  }

  @override
  String get calendarNewHintOther =>
      'Neue Kalender werden in iCloud angelegt, ohne iCloud auf diesem Gerät.';

  @override
  String get calendarNoLocal => 'Auf diesem Telefon gibt es keine Kalender.';

  @override
  String get calendarRefresh => 'Kalender aktualisieren';

  @override
  String get calendarSaveAndSync => 'Speichern und synchronisieren';

  @override
  String calendarSavedGoogleHint(String counts, String account) {
    return '$counts. Falls die neuen Kalender in Google Kalender fehlen, dort im Menü „$account“ einschalten.';
  }

  @override
  String get calendarStateCancelled => 'Entfallene Stunden';

  @override
  String get calendarStateExam => 'Prüfungen';

  @override
  String get calendarStateRegular => 'Reguläre Stunden';

  @override
  String get calendarStateSubstitution => 'Vertretungen';

  @override
  String get calendarStopBody =>
      'Für diesen Stundenplan angelegte Kalender werden gelöscht. In eigene Kalender eingetragene Stunden werden entfernt.';

  @override
  String get calendarStopSync => 'Sync beenden';

  @override
  String get calendarStopTitle => 'Kalender-Sync beenden?';

  @override
  String calendarStoppedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Syncs ohne Kalender beendet.',
      one: '1 Sync ohne Kalender beendet.',
    );
    return '$_temp0';
  }

  @override
  String get calendarSyncNow => 'Jetzt synchronisieren';

  @override
  String calendarSyncedAt(String date) {
    return 'synchronisiert $date';
  }

  @override
  String get calendarTitle => 'Kalender-Sync';

  @override
  String get calendarUpToDate => 'Kalender ist aktuell';

  @override
  String calendarWeeks(int count) {
    return '$count Wochen';
  }

  @override
  String get calendarWeeksAhead => 'Wochen im Voraus';

  @override
  String get commonCancel => 'Abbrechen';

  @override
  String get commonClear => 'Leeren';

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
  String get infocenterAbsence => 'Abwesenheit';

  @override
  String get infocenterAbsenceDeleted => 'Abwesenheit gelöscht';

  @override
  String get infocenterAbsenceReported => 'Abwesenheit gemeldet';

  @override
  String get infocenterAbsencesBySubject => 'Abwesenheiten nach Fach';

  @override
  String get infocenterAbsencesLoadFailed =>
      'Abwesenheiten konnten nicht geladen werden';

  @override
  String get infocenterAllAbsences => 'Alle Abwesenheiten';

  @override
  String get infocenterAttachment => 'Anhang';

  @override
  String infocenterAttachmentsCount(int count) {
    return 'Anhänge ($count)';
  }

  @override
  String get infocenterAttendanceAll => 'Anwesenheit in allen Fächern';

  @override
  String get infocenterAttendanceExplained =>
      'Die Anwesenheit ist der Anteil der Unterrichtszeit ohne Abwesenheit. Entfallene Stunden zählen nicht. Eine Stunde gilt als versäumt, sobald darin eine Abwesenheit liegt – auch bei Verspätung oder früherem Gehen.';

  @override
  String infocenterAttendanceValue(String percent) {
    return 'Anwesenheit $percent';
  }

  @override
  String get infocenterBySubject => 'Nach Fach';

  @override
  String get infocenterCannotChangeAbsence =>
      'Die Schule erlaubt keine Änderung dieser Abwesenheit mehr.';

  @override
  String get infocenterCheckConnection =>
      'Internetverbindung prüfen und erneut versuchen.';

  @override
  String get infocenterCompleted => 'Erledigt';

  @override
  String get infocenterCustom => 'Eigene';

  @override
  String get infocenterDelete => 'Löschen';

  @override
  String get infocenterDeleteAbsence => 'Abwesenheit löschen';

  @override
  String get infocenterDeleteAbsenceBody =>
      'Sie wird aus WebUntis entfernt und ist für die Schule dann nicht mehr sichtbar.';

  @override
  String get infocenterDeleteAbsenceTitle => 'Diese Abwesenheit löschen?';

  @override
  String infocenterDeleteFailed(String error) {
    return 'Löschen fehlgeschlagen: $error';
  }

  @override
  String get infocenterDismiss => 'Ausblenden';

  @override
  String get infocenterDone => 'Erledigt';

  @override
  String infocenterDueOn(String date) {
    return 'Fällig am $date';
  }

  @override
  String get infocenterDueToday => 'Heute fällig';

  @override
  String get infocenterDueTomorrow => 'Morgen fällig';

  @override
  String get infocenterDuration => 'Dauer';

  @override
  String get infocenterEditHomework => 'Hausaufgabe bearbeiten';

  @override
  String get infocenterEnteredBy => 'Eingetragen von';

  @override
  String get infocenterErrorNoConnection => 'Keine Verbindung.';

  @override
  String get infocenterErrorNoRight =>
      'Die Schule erlaubt das für dieses Konto nicht.';

  @override
  String get infocenterErrorTimeout => 'Der Server hat nicht geantwortet.';

  @override
  String infocenterErrorUnknown(String error) {
    return 'Etwas ist schiefgelaufen: $error';
  }

  @override
  String get infocenterExam => 'Prüfung';

  @override
  String get infocenterExamDetails => 'Prüfungsdetails';

  @override
  String get infocenterExamsLoadFailed =>
      'Prüfungen konnten nicht geladen werden';

  @override
  String get infocenterExamsPast => 'Vergangen';

  @override
  String infocenterExamsPastCount(int count) {
    return 'Vergangen ($count)';
  }

  @override
  String get infocenterExamsUpcoming => 'Anstehend';

  @override
  String get infocenterExcuse => 'Entschuldigung';

  @override
  String infocenterExcuseValue(String status) {
    return 'Entschuldigung: $status';
  }

  @override
  String get infocenterExcused => 'Entschuldigt';

  @override
  String infocenterGrade(String grade) {
    return 'Note: $grade';
  }

  @override
  String get infocenterHasAttachments => 'Mit Anhängen';

  @override
  String get infocenterHomeworkItem => 'Hausaufgabe';

  @override
  String get infocenterHomeworkLoadFailed =>
      'Hausaufgaben konnten nicht geladen werden';

  @override
  String get infocenterHomeworkNext2Weeks => 'Nächste 2 Wochen';

  @override
  String get infocenterHomeworkPast4Weeks => 'Letzte 4 Wochen';

  @override
  String get infocenterHomeworkThisWeek => 'Diese Woche';

  @override
  String infocenterHours(String hours) {
    return '$hours h';
  }

  @override
  String infocenterInDays(int count) {
    return 'in $count Tagen';
  }

  @override
  String infocenterInWeeks(int count) {
    return 'in $count Wochen';
  }

  @override
  String get infocenterInbox => 'Posteingang';

  @override
  String get infocenterInboxEmpty => 'Der Posteingang ist leer';

  @override
  String get infocenterInboxLoadFailed =>
      'Der Posteingang konnte nicht geladen werden';

  @override
  String get infocenterLastChangedBy => 'Zuletzt geändert von';

  @override
  String infocenterLessonCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Stunden',
      one: '1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String get infocenterLinkOpenFailed =>
      'Der Link konnte nicht geöffnet werden';

  @override
  String get infocenterLoading => 'Wird geladen';

  @override
  String get infocenterMessage => 'Nachricht';

  @override
  String get infocenterMessageLoadFailed =>
      'Die Nachricht konnte nicht geladen werden';

  @override
  String get infocenterMessagesOfTheDay => 'Nachrichten des Tages';

  @override
  String get infocenterMissedLessons => 'Versäumte Stunden';

  @override
  String get infocenterMotdLoadFailed =>
      'Nachrichten des Tages konnten nicht geladen werden';

  @override
  String get infocenterNewestFirst => 'Neueste zuerst';

  @override
  String get infocenterNextDay => 'Nächster Tag';

  @override
  String get infocenterNo => 'Nein';

  @override
  String get infocenterNoAbsences => 'Keine Abwesenheiten';

  @override
  String get infocenterNoAbsencesInRange =>
      'In diesem Zeitraum ist nichts eingetragen.';

  @override
  String get infocenterNoAccountMessage =>
      'Ein Konto hinzufügen, um seine Nachrichten zu sehen.';

  @override
  String get infocenterNoAccountTitle => 'Kein Konto';

  @override
  String get infocenterNoExamsNext8Weeks =>
      'In den nächsten 8 Wochen ist nichts geplant.';

  @override
  String get infocenterNoHomework => 'Keine Hausaufgaben';

  @override
  String get infocenterNoHomeworkCheer => 'Keine Hausaufgaben 🎉';

  @override
  String get infocenterNoHomeworkPast4Weeks =>
      'Keine Hausaufgaben in den letzten vier Wochen.';

  @override
  String get infocenterNoLessonsInRange => 'Keine Stunden in diesem Zeitraum';

  @override
  String get infocenterNoMatches => 'Keine Treffer';

  @override
  String get infocenterNoMatchesMessage =>
      'Keine Lehrkraft und kein Raum passt zur Suche.';

  @override
  String get infocenterNoMessagesOnDay => 'An diesem Tag keine Nachrichten';

  @override
  String get infocenterNoMessagesToday => 'Heute keine Nachrichten';

  @override
  String get infocenterNoOfficeHours => 'Keine Sprechstunden';

  @override
  String get infocenterNoOfficeHoursAll => 'In den nächsten zwei Wochen keine.';

  @override
  String get infocenterNoOfficeHoursForClass =>
      'In den nächsten zwei Wochen keine für deine Klasse.';

  @override
  String get infocenterNoPastExams =>
      'Keine Prüfungen in den letzten 8 Wochen.';

  @override
  String get infocenterNoSubject => '(Kein Betreff)';

  @override
  String get infocenterNoUnexcusedAbsences =>
      'Keine nicht entschuldigten Abwesenheiten';

  @override
  String get infocenterNoUpcomingExams => 'Keine anstehenden Prüfungen';

  @override
  String get infocenterNotAvailableMessage =>
      'Die Schule bietet das für dieses Konto nicht an.';

  @override
  String get infocenterNotAvailableTitle => 'Nicht verfügbar';

  @override
  String get infocenterNotCompleted => 'Nicht erledigt';

  @override
  String get infocenterNote => 'Notiz';

  @override
  String get infocenterNothingDueNext2Weeks =>
      'In den nächsten zwei Wochen ist nichts fällig.';

  @override
  String get infocenterNothingDueThisWeek => 'Diese Woche ist nichts fällig.';

  @override
  String get infocenterOfficeHoursLoadFailed =>
      'Sprechstunden konnten nicht geladen werden';

  @override
  String get infocenterOldestFirst => 'Älteste zuerst';

  @override
  String get infocenterOnlyMyClass => 'Nur meine Klasse';

  @override
  String get infocenterOnlyUnexcused => 'Nur nicht entschuldigte';

  @override
  String get infocenterOverdue => 'Überfällig';

  @override
  String infocenterPartialDay(int affected, int lessons) {
    String _temp0 = intl.Intl.pluralLogic(
      lessons,
      locale: localeName,
      other: 'Teilweise · $affected von $lessons Stunden',
      one: 'Teilweise · $affected von 1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String get infocenterPastExamsLoadFailed =>
      'Vergangene Prüfungen konnten nicht geladen werden';

  @override
  String get infocenterPatternDay => 'EEE, d. MMM';

  @override
  String get infocenterPatternDayMonth => 'd. MMM';

  @override
  String get infocenterPatternDayMonthYear => 'd. MMM yyyy';

  @override
  String get infocenterPatternDayStamp => 'EEE, d. MMM yyyy, HH:mm';

  @override
  String get infocenterPatternDayYear => 'EEE, d. MMM yyyy';

  @override
  String get infocenterPatternStamp => 'd. MMM yyyy, HH:mm';

  @override
  String infocenterPercent(String value) {
    return '$value %';
  }

  @override
  String get infocenterPreviousDay => 'Vorheriger Tag';

  @override
  String infocenterRangeDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get infocenterRangeSchoolYear => 'Schuljahr';

  @override
  String infocenterRangeUpToToday(String range) {
    return '$range, bis heute';
  }

  @override
  String get infocenterReason => 'Grund';

  @override
  String get infocenterRecordLoadFailed =>
      'Wer diese Abwesenheit eingetragen hat, konnte nicht geladen werden.';

  @override
  String get infocenterRegistered => 'Angemeldet';

  @override
  String get infocenterRegistrationPossible => 'Anmeldung möglich';

  @override
  String get infocenterReportAbsence => 'Abwesenheit melden';

  @override
  String get infocenterReportBlocked =>
      'Die Schule erlaubt für dieses Konto keine Abwesenheitsmeldungen. Bitte direkt an die Schule wenden.';

  @override
  String get infocenterReportChild => 'Kind';

  @override
  String get infocenterReportChooseChild => 'Ein Kind auswählen.';

  @override
  String get infocenterReportChooseReason => 'Einen Grund auswählen.';

  @override
  String get infocenterReportEndBeforeStart =>
      'Das Ende muss nach dem Beginn liegen.';

  @override
  String get infocenterReportErrorNoRight =>
      'Die Schule erlaubt für dieses Konto keine Abwesenheitsmeldungen.';

  @override
  String get infocenterReportErrorOffline =>
      'Keine Verbindung. Bitte erneut versuchen, sobald eine Verbindung besteht.';

  @override
  String get infocenterReportErrorTimeout =>
      'Der Server hat nicht geantwortet. Bitte erneut versuchen.';

  @override
  String get infocenterReportFooter =>
      'Die Schule sieht die Abwesenheit sofort; ob sie entschuldigt ist, entscheidet die Schule.';

  @override
  String get infocenterReportFrom => 'Von';

  @override
  String get infocenterReportNoReasons =>
      'Die Schule bietet keine Abwesenheitsgründe an; die Abwesenheit wird ohne Grund gesendet.';

  @override
  String get infocenterReportNoteHint => 'z. B. krank mit Fieber';

  @override
  String get infocenterReportNoteLabel => 'Notiz (optional)';

  @override
  String infocenterReportNoteTooLong(int max) {
    return 'Die Notiz ist zu lang (max. $max Zeichen).';
  }

  @override
  String infocenterReportReasonsFailed(String error) {
    return 'Die Abwesenheitsgründe konnten nicht geladen werden: $error';
  }

  @override
  String infocenterReportReasonsNotice(String notice) {
    return 'Es werden die Gründe aus den Schuldaten angezeigt ($notice).';
  }

  @override
  String get infocenterReportSend => 'Senden';

  @override
  String get infocenterReportTooLong =>
      'Eine Abwesenheit kann höchstens ein Jahr dauern.';

  @override
  String get infocenterReportUntil => 'Bis';

  @override
  String get infocenterReportWholeDay => 'Ganzer Schultag';

  @override
  String get infocenterRetry => 'Erneut versuchen';

  @override
  String get infocenterSearchTeachersRooms => 'Lehrkräfte oder Räume suchen';

  @override
  String infocenterShowingSavedData(String error) {
    return '$error Gespeicherte Daten werden angezeigt.';
  }

  @override
  String get infocenterStatus => 'Status';

  @override
  String infocenterSubjectMissed(int missed, int lessons) {
    String _temp0 = intl.Intl.pluralLogic(
      lessons,
      locale: localeName,
      other: '$missed von $lessons Stunden versäumt',
      one: '$missed von 1 Stunde versäumt',
    );
    return '$_temp0';
  }

  @override
  String infocenterSubjectNoAbsences(int lessons) {
    String _temp0 = intl.Intl.pluralLogic(
      lessons,
      locale: localeName,
      other: 'Keine Abwesenheiten · $lessons Stunden',
      one: 'Keine Abwesenheiten · 1 Stunde',
    );
    return '$_temp0';
  }

  @override
  String infocenterSubjectUnexcused(int count) {
    return '$count nicht entschuldigt';
  }

  @override
  String get infocenterSummaryAbsences => 'Abwesenheiten';

  @override
  String get infocenterSummaryTotal => 'Gesamt';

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
  String get infocenterTeacher => 'Lehrkraft';

  @override
  String get infocenterTimeRange => 'Zeitraum';

  @override
  String get infocenterTimetableLoadFailed =>
      'Der Stundenplan konnte nicht geladen werden';

  @override
  String get infocenterTimetableNeeded =>
      'Die Stunden werden zur Berechnung der Anwesenheit benötigt.';

  @override
  String get infocenterToday => 'Heute';

  @override
  String get infocenterTomorrow => 'Morgen';

  @override
  String get infocenterUnexcused => 'Nicht entschuldigt';

  @override
  String get infocenterUnknownSender => 'Unbekannter Absender';

  @override
  String get infocenterUpcoming => 'Bevorstehend';

  @override
  String infocenterUserParent(String user) {
    return 'Elternteil ($user)';
  }

  @override
  String infocenterUserTeacher(String user) {
    return 'Lehrkraft ($user)';
  }

  @override
  String get infocenterUserYou => 'Du';

  @override
  String infocenterWasDueOn(String date) {
    return 'War fällig am $date';
  }

  @override
  String get infocenterWasDueYesterday => 'War gestern fällig';

  @override
  String get infocenterWhen => 'Wann';

  @override
  String get infocenterWholeDay => 'Ganzer Tag';

  @override
  String get infocenterYes => 'Ja';

  @override
  String get infocenterYesterday => 'Gestern';

  @override
  String get infocenterYourHomework => 'Eigene Hausaufgabe';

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
  String get settingsBoldSubject => 'Fach fett';

  @override
  String get settingsCenterText => 'Text zentrieren';

  @override
  String get settingsCenterTextHint =>
      'Text der Stunde horizontal und vertikal zentrieren';

  @override
  String get settingsDetailSize => 'Schriftgröße Lehrkraft & Raum';

  @override
  String get settingsKindCancelled => 'Entfall';

  @override
  String get settingsKindExam => 'Prüfung';

  @override
  String settingsKindLessons(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'regular': 'Reguläre Stunden',
      'irregular': 'Stunden mit Vertretung',
      'cancelled': 'Entfallene Stunden',
      'exam': 'Prüfungsstunden',
      'other': 'Alle Stunden',
    });
    return '$_temp0';
  }

  @override
  String get settingsKindRegular => 'Regulär';

  @override
  String settingsKindResetColor(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'regular': 'Farbe für reguläre Stunden zurücksetzen',
      'irregular': 'Farbe für Vertretungen zurücksetzen',
      'cancelled': 'Farbe für Entfall zurücksetzen',
      'exam': 'Farbe für Prüfungen zurücksetzen',
      'other': 'Farbe zurücksetzen',
    });
    return '$_temp0';
  }

  @override
  String get settingsKindSchoolColor => 'Schulfarbe';

  @override
  String get settingsKindSubstitution => 'Vertretung';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get settingsLanguageBrowser => 'Browsersprache';

  @override
  String get settingsLanguageSynced =>
      'Mit eingeschaltetem Sync gilt sie auch in deinen anderen Webversionen.';

  @override
  String get settingsModeBorder => 'Rahmen';

  @override
  String get settingsModeBorderTooltip => 'Nur den Rahmen einfärben';

  @override
  String get settingsModeFill => 'Füllung';

  @override
  String get settingsModeFillTooltip => 'Ganze Stunde einfärben';

  @override
  String get settingsNotifDailySummary => 'Tägliche Zusammenfassung';

  @override
  String settingsNotifDailySummaryHint(String time) {
    return 'Heutige Änderungen und Prüfungen (auch eigene) um $time. Später gefundene Änderungen werden sofort gemeldet.';
  }

  @override
  String get settingsNotifDaysAhead => 'Tage im Voraus';

  @override
  String settingsNotifDaysAheadValue(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Heute und die nächsten $count Schultage',
      one: 'Heute und der nächste Schultag',
      zero: 'Nur heute',
    );
    return '$_temp0';
  }

  @override
  String get settingsNotifEnabled => 'Über Änderungen benachrichtigen';

  @override
  String get settingsNotifEnabledHint =>
      'Änderungen, neue Nachrichten, tägliche Zusammenfassung und Erinnerungen';

  @override
  String get settingsNotifEveryDay => 'Täglich';

  @override
  String get settingsNotifExactTime => 'Genaue Uhrzeit erlauben';

  @override
  String get settingsNotifExactTimeHint =>
      'Ohne „Wecker und Erinnerungen“ zeigt Android die täglichen Benachrichtigungen einige Minuten zu spät an.';

  @override
  String settingsNotifForAccount(String account) {
    return 'Für $account';
  }

  @override
  String get settingsNotifHomework => 'Hausaufgaben';

  @override
  String get settingsNotifHowAndroid =>
      'Die App sucht beim Öffnen nach Änderungen, alle 15 Minuten, solange sie geöffnet ist, und im Hintergrund an Schultagen alle 15 Minuten von einer Stunde vor der täglichen Uhrzeit bis 18:00, sonst etwa alle 45 Minuten (Android bestimmt den genauen Zeitpunkt, z. B. später im Energiesparmodus).';

  @override
  String get settingsNotifHowForeground =>
      'Die App sucht beim Öffnen und alle 15 Minuten, solange sie geöffnet ist, nach Änderungen. Die täglichen Benachrichtigungen kommen auch bei geschlossener App zur eingestellten Uhrzeit, mit dem Stand der letzten Abfrage; Änderungen werden nur bei geöffneter App gefunden.';

  @override
  String get settingsNotifHowIos =>
      'Die App sucht beim Öffnen nach Änderungen, alle 15 Minuten, solange sie geöffnet ist, und im Hintergrund, wenn iOS es zulässt: höchstens alle 15 Minuten, meist seltener (iOS entscheidet, je nachdem, wie oft du die App nutzt). Die Suche im Hintergrund braucht die „Hintergrundaktualisierung“, läuft nicht mehr, nachdem die App weggewischt wurde, und erst, nachdem das iPhone nach dem Einschalten einmal entsperrt wurde.';

  @override
  String get settingsNotifHowWeb =>
      'Im Browser werden Änderungen in der App angezeigt, solange sie geöffnet ist (keine Benachrichtigungen, solange die Seite geschlossen ist).';

  @override
  String get settingsNotifMessages => 'Neue Nachrichten';

  @override
  String get settingsNotifMessagesHint =>
      'Ungelesene Nachrichten im Posteingang';

  @override
  String get settingsNotifNoAccount => 'Kein Konto ausgewählt';

  @override
  String get settingsNotifNotAllowed =>
      'Benachrichtigungen sind für diese App nicht erlaubt. In den Systemeinstellungen erlauben, dann hier einschalten.';

  @override
  String get settingsNotifOff => 'Aus';

  @override
  String get settingsNotifPrivacy =>
      'Alles bleibt auf diesem Gerät: Die App fragt WebUntis selbst mit deinen Anmeldedaten ab, nichts läuft über einen anderen Server. Jede Änderung wird einmal gemeldet; die erste Abfrage merkt sich nur, was schon da ist. Mit eingeschaltetem Sync kommen diese Optionen (nicht der Schalter oben) auf deine anderen Geräte.';

  @override
  String settingsNotifReminder(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage vorher',
      one: '1 Tag vorher',
    );
    return '$_temp0';
  }

  @override
  String get settingsNotifSummaryWebNote =>
      'Im Browser erscheint die Zusammenfassung, wenn die App zu oder nach dieser Uhrzeit geöffnet ist.';

  @override
  String get settingsNotifTests => 'Prüfungen';

  @override
  String get settingsNotifTime => 'Uhrzeit';

  @override
  String get settingsNotifTimeHint =>
      'Für die Zusammenfassung und die Erinnerungen';

  @override
  String get settingsNotifTimePickerTitle => 'Tägliche Benachrichtigungen um';

  @override
  String get settingsNotifTimetable => 'Stundenplanänderungen';

  @override
  String get settingsNotifTimetableHint => 'Im eigenen Stundenplan';

  @override
  String get settingsNotifications => 'Benachrichtigungen';

  @override
  String get settingsNotificationsOffHint =>
      'Vertretungen, Entfälle, neue Nachrichten';

  @override
  String get settingsNotificationsOn => 'An';

  @override
  String get settingsPickerHexError => '#RGB, #RRGGBB oder #AARRGGBB verwenden';

  @override
  String get settingsPickerHexLabel => 'Hex-Code';

  @override
  String get settingsPickerHue => 'Farbton';

  @override
  String get settingsPickerResetToDefault => 'Auf Standard zurücksetzen';

  @override
  String settingsPickerSwatch(String hex) {
    return 'Farbe $hex';
  }

  @override
  String get settingsPreview => 'Vorschau';

  @override
  String get settingsResetAll => 'Alle zurücksetzen';

  @override
  String get settingsResetDone => 'Einstellungen zurückgesetzt';

  @override
  String get settingsSchoolColors => 'Schulfarben';

  @override
  String get settingsSchoolColorsHint =>
      'Von der Schule festgelegte Fachfarben für reguläre Stunden und Vertretungen verwenden';

  @override
  String get settingsSectionLessonColors => 'Stundenfarben';

  @override
  String get settingsSectionLessons => 'Stunden';

  @override
  String get settingsSectionText => 'Text';

  @override
  String get settingsShowCancelled => 'Entfallene Stunden anzeigen';

  @override
  String get settingsSubjectColorDefault => 'Standard';

  @override
  String get settingsSubjectColors => 'Fachfarben';

  @override
  String settingsSubjectColorsCount(int count) {
    return '$count eigene';
  }

  @override
  String get settingsSubjectColorsEmpty =>
      'Noch keine Fächer bekannt. Zuerst einen Stundenplan öffnen.';

  @override
  String get settingsSubjectColorsHint => 'Eigene Farben für einzelne Fächer';

  @override
  String get settingsSubjectColorsResetDone => 'Fachfarben zurückgesetzt';

  @override
  String get settingsSubjectColorsSearch => 'Fächer suchen';

  @override
  String settingsSubjectResetColor(String subject) {
    return 'Farbe von $subject zurücksetzen';
  }

  @override
  String get settingsSubjectSize => 'Schriftgröße Fach';

  @override
  String get settingsThemeDefault => 'Standardfarbe';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsUndo => 'Rückgängig';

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

  @override
  String get syncAccountHint =>
      'Darüber wirst du erkannt, wenn du die Löschung deiner Daten verlangst.';

  @override
  String syncAccountId(String id) {
    return 'Sync-Konto: $id';
  }

  @override
  String get syncAccountLabel => 'Sync-Konto';

  @override
  String get syncAgree => 'Ich stimme zu';

  @override
  String get syncAlreadySyncsBody =>
      'Sync ist für dieses Konto bereits eingerichtet (ohne Passphrase), z. B. auf einem anderen Gerät. Auch hier einschalten? Deine Notizen auf diesem Gerät und die synchronisierten werden zusammengeführt.';

  @override
  String get syncAlreadySyncsTitle => 'Dieses Konto synchronisiert bereits';

  @override
  String get syncAnonymousBody =>
      'Anmeldungen für öffentliche Stundenpläne können nicht synchronisieren: Sync braucht eine persönliche WebUntis-Anmeldung. Deine Notizen für dieses Konto werden nur auf diesem Gerät gespeichert.';

  @override
  String get syncAnonymousTitle => 'Sync ist nicht verfügbar';

  @override
  String syncAtLeastChars(int min) {
    return 'Mindestens $min Zeichen';
  }

  @override
  String get syncChangePassphrase => 'Passphrase ändern';

  @override
  String get syncChangePassphraseConfirm => 'Ändern';

  @override
  String get syncChangePassphraseIntro =>
      'Deine anderen Geräte bleiben entsperrt. Auf neuen Geräten die neue Passphrase verwenden.';

  @override
  String get syncChecking => 'Vorhandener Sync wird gesucht';

  @override
  String get syncCopied => 'Kopiert';

  @override
  String get syncCopyRecovery => 'Wiederherstellungscode kopieren';

  @override
  String get syncCreateRecoveryCode => 'Wiederherstellungscode erstellen';

  @override
  String get syncCreatingRecovery => 'Wiederherstellungscode wird erstellt';

  @override
  String get syncDisclaimerAge =>
      'Wenn du unter 14 bist, frag einen Elternteil oder eine erziehungsberechtigte Person, bevor du Sync einschaltest.';

  @override
  String get syncDisclaimerDelete =>
      'Beim Ausschalten von Sync werden sie auf dem Server gelöscht. Die Notizen auf deinen Geräten bleiben erhalten.';

  @override
  String get syncDisclaimerStored =>
      'Deine eigenen Prüfungen, Hausaufgaben und Stundendetails sowie deine Einstellungen (Stunden- und Fachfarben, Text, Barrierefreiheit, Seitenmenü) werden dann auf dem BetterBetterUntis-Server (gehostet bei Cloudflare) gespeichert, unter deiner WebUntis-Schule und Benutzer-ID. So finden deine anderen Geräte sie. Konten, Passwörter und der Kalender-Sync werden nicht synchronisiert.';

  @override
  String get syncDisclaimerTitle => 'Sync einschalten?';

  @override
  String get syncDoesntMatch => 'Stimmt nicht überein';

  @override
  String get syncE2eIsOff => 'Ende-zu-Ende-Verschlüsselung ist aus';

  @override
  String get syncE2eIsOn => 'Ende-zu-Ende-Verschlüsselung ist an';

  @override
  String get syncE2eOffBody =>
      'Deine Notizen auf dem Server werden durch eine unverschlüsselte Kopie ersetzt, die der Server lesen kann. Deine anderen Geräte bleiben angemeldet und wechseln von selbst zur unverschlüsselten Synchronisierung (auch Geräte, die noch gesperrt sind).';

  @override
  String get syncE2eOffInfo =>
      'Der Server kann deine synchronisierten Notizen lesen. Mit Verschlüsselung speichert er nur eine Kopie, die er nicht lesen kann.';

  @override
  String get syncE2eOffTitle => 'Verschlüsselung ausschalten?';

  @override
  String get syncE2eOnConfirm => 'Einschalten';

  @override
  String get syncE2eOnInfo =>
      'Der Server speichert nur verschlüsselte Notizen, die er nicht lesen kann.';

  @override
  String get syncE2eOnIntro =>
      'Deine Notizen auf dem Server werden durch eine verschlüsselte Kopie ersetzt. Deine anderen Geräte brauchen danach einmal diese Passphrase.';

  @override
  String get syncE2eTurnOff => 'Verschlüsselung ausschalten';

  @override
  String get syncE2eTurnOn => 'Verschlüsselung einschalten';

  @override
  String get syncEncryptE2eSubtitle =>
      'Der Server speichert nur verschlüsselte Notizen, die er nicht lesen kann. Die Passphrase wird auf jedem Gerät einmal eingegeben.';

  @override
  String get syncEncryptE2eTitle => 'Mit Passphrase verschlüsseln (empfohlen)';

  @override
  String get syncEncryptGoodToKnow =>
      'Gut zu wissen: Wenn du die Passphrase vergisst und keinen Wiederherstellungscode hast, kann niemand die synchronisierte Kopie zurückholen. Nur diese Kopie geht verloren; die Notizen auf deinen Geräten bleiben erhalten und können mit einer neuen Passphrase wieder synchronisiert werden.\n\nIn der Web-Version wird die App selbst vom Server geladen, daher schützt die Verschlüsselung dort weniger als in den Handy-Apps. Die gespeicherten Daten schützt sie trotzdem.';

  @override
  String get syncEncryptPlainSubtitle =>
      'Einfacher, aber der Server (und wer Zugriff darauf hat) kann deine Notizen lesen.';

  @override
  String get syncEncryptPlainTitle => 'Keine Verschlüsselung';

  @override
  String get syncEncryptTitle => 'Notizen verschlüsseln?';

  @override
  String get syncEnterPassphrase => 'Passphrase eingeben';

  @override
  String get syncEnterYourPassphrase => 'Passphrase eingeben';

  @override
  String get syncEnterYourRecoveryCode => 'Wiederherstellungscode eingeben';

  @override
  String get syncForgetBody =>
      'Dieses Gerät vergisst seine Sync-Sitzung und seinen Verschlüsselungsschlüssel. Deine Notizen auf diesem Gerät bleiben erhalten, und auf dem Server wird nichts gelöscht (zum Löschen dort Sync wieder ein- und dann ausschalten).';

  @override
  String get syncForgetButton => 'Sync auf diesem Gerät vergessen';

  @override
  String get syncForgetConfirm => 'Vergessen';

  @override
  String get syncForgetTitle => 'Sync auf diesem Gerät vergessen?';

  @override
  String get syncForgetting => 'Sync wird vergessen';

  @override
  String get syncGetApps => 'Android-/iOS-App holen';

  @override
  String get syncHidePassphrase => 'Passphrase verbergen';

  @override
  String get syncIntro =>
      'Eigene Prüfungen, Hausaufgaben, Stundendetails und Einstellungen (Farben, Text, Barrierefreiheit, Seitenmenü) auf allen deinen Geräten gleich halten (auch in der Web-Version).';

  @override
  String get syncIsOff => 'Sync ist aus';

  @override
  String get syncIsOn => 'Sync ist an';

  @override
  String get syncKeyRetentionHelp =>
      'Kürzer ist sicherer, wenn andere diesen Browser nutzen oder Browser-Erweiterungen installiert sind; länger heißt, die Passphrase seltener einzugeben.';

  @override
  String get syncKeyRetentionLabel => 'Schlüssel in diesem Browser merken';

  @override
  String syncLastSync(String time) {
    return 'Zuletzt synchronisiert: $time';
  }

  @override
  String get syncLockedBody =>
      'Deine synchronisierten Notizen sind Ende-zu-Ende-verschlüsselt. Zum Synchronisieren auf diesem Gerät die Sync-Passphrase oder den Wiederherstellungscode eingeben.';

  @override
  String get syncLockedHelp =>
      'Passphrase vergessen und Wiederherstellungscode verloren? Sync ausschalten (das löscht die synchronisierte Kopie auf dem Server) und mit einer neuen Passphrase wieder einschalten. Die Notizen auf deinen Geräten bleiben erhalten.';

  @override
  String get syncLockedTitle => 'Sync ist auf diesem Gerät gesperrt';

  @override
  String get syncLogInFirst =>
      'Zum Synchronisieren der Notizen zuerst anmelden.';

  @override
  String get syncMsgAccountGone => 'Dieses Konto gibt es nicht mehr.';

  @override
  String get syncMsgAlreadyOff =>
      'Sync war auf einem anderen Gerät bereits ausgeschaltet oder zurückgesetzt worden, daher wurde auf dem Server nichts gelöscht. Sync ist jetzt auf diesem Gerät aus; deine Notizen hier wurden behalten.';

  @override
  String get syncMsgAnonymous =>
      'Anmeldungen für öffentliche Stundenpläne können nicht synchronisieren: Sync braucht eine persönliche WebUntis-Anmeldung.';

  @override
  String get syncMsgClockSkew =>
      'Die Uhr deines Geräts geht vor. Die richtige Uhrzeit einstellen und erneut synchronisieren.';

  @override
  String get syncMsgCorrupt =>
      'Die Verschlüsselungseinstellungen auf dem Sync-Server sind beschädigt. Zum Neubeginn Sync zurücksetzen.';

  @override
  String get syncMsgDailyLimit =>
      'Tägliches Sync-Limit erreicht, geht morgen weiter.';

  @override
  String get syncMsgE2eAlreadyOn =>
      'Die Ende-zu-Ende-Verschlüsselung ist bereits an.';

  @override
  String get syncMsgE2eExists =>
      'Die Ende-zu-Ende-Verschlüsselung wurde bereits auf einem anderen Gerät eingerichtet.';

  @override
  String get syncMsgE2eNotOn =>
      'Die Ende-zu-Ende-Verschlüsselung ist nicht an.';

  @override
  String get syncMsgE2eNotSetUp =>
      'Die Ende-zu-Ende-Verschlüsselung ist für dieses Konto nicht eingerichtet.';

  @override
  String get syncMsgE2eNotUnlocked =>
      'Die Ende-zu-Ende-Verschlüsselung ist auf diesem Gerät nicht an (oder nicht entsperrt).';

  @override
  String get syncMsgE2ePending =>
      'Die Verschlüsselung wird eingeschaltet; das wird beim nächsten Sync abgeschlossen. Bis dahin wird nichts unverschlüsselt hochgeladen.';

  @override
  String get syncMsgE2eRequired =>
      'Die Ende-zu-Ende-Verschlüsselung wurde auf einem anderen Gerät eingeschaltet.';

  @override
  String get syncMsgE2eTurnedOffElsewhere =>
      'Die Ende-zu-Ende-Verschlüsselung wurde auf einem anderen Gerät ausgeschaltet.';

  @override
  String get syncMsgE2eUnfinished =>
      'Das Einschalten der Verschlüsselung wurde nicht abgeschlossen. Seitdem wurde nichts unverschlüsselt hochgeladen. Zum Abschließen die Verschlüsselung erneut einschalten.';

  @override
  String syncMsgFailed(String error) {
    return 'Synchronisierung fehlgeschlagen: $error';
  }

  @override
  String get syncMsgHostNotAllowed =>
      'Sync ist für diesen WebUntis-Server nicht verfügbar.';

  @override
  String get syncMsgKeyChanged =>
      'Der Schlüssel wurde auf einem anderen Gerät geändert. Erneut entsperren.';

  @override
  String get syncMsgLoginUnconfirmed =>
      'Der Sync-Server konnte deine WebUntis-Anmeldung nicht bestätigen. Später erneut versuchen.';

  @override
  String get syncMsgLostPassphrase =>
      'Die Verbindung brach beim Ändern der Passphrase ab, daher ist unklar, ob sie geändert wurde: Jetzt funktioniert entweder die alte oder die neue. Sobald wieder eine Verbindung besteht, erneut ändern.';

  @override
  String get syncMsgLostRecovery =>
      'Die Verbindung brach beim Erstellen des Wiederherstellungscodes ab. Dein alter Wiederherstellungscode funktioniert vielleicht nicht mehr: Sobald wieder eine Verbindung besteht, einen neuen erstellen.';

  @override
  String get syncMsgModeChanging => 'Der Sync-Modus ändert sich ständig.';

  @override
  String get syncMsgNoToken =>
      'Der Sync-Server hat kein Sitzungstoken gesendet.';

  @override
  String get syncMsgNotAvailable =>
      'Sync ist in dieser Version nicht verfügbar.';

  @override
  String get syncMsgNotOn => 'Sync ist für dieses Konto nicht eingeschaltet.';

  @override
  String get syncMsgNotSaved =>
      'Die synchronisierten Notizen konnten auf diesem Gerät nicht gespeichert werden (Speicher voll?). Sync versucht es später erneut.';

  @override
  String syncMsgNotTurnedOff(String now, String stored) {
    return 'Sync wurde nicht ausgeschaltet: Dieses Konto meldet sich jetzt als anderer WebUntis-Benutzer an ($now) als der, mit dem Sync eingerichtet wurde ($stored). Auf dem Server wurde nichts gelöscht.';
  }

  @override
  String syncMsgOtherAccount(String account) {
    return 'Der Sync-Server hat für ein anderes Konto geantwortet ($account). Sync wurde gestoppt; deine Notizen auf diesem Gerät wurden behalten.';
  }

  @override
  String get syncMsgOtherAccountWeb =>
      'Dieser Browser ist jetzt mit einem anderen Konto bei Sync angemeldet (anderer Tab oder anderes Fenster). Sync wurde für dieses Konto gestoppt; deine Notizen hier wurden behalten.';

  @override
  String syncMsgOtherUser(String user) {
    return 'Dieses Konto meldet sich bei Sync jetzt als anderer WebUntis-Benutzer an ($user). Sync wurde gestoppt; deine Notizen auf diesem Gerät wurden behalten.';
  }

  @override
  String syncMsgPassphraseMin(String min) {
    return 'Die Passphrase muss mindestens $min Zeichen haben.';
  }

  @override
  String get syncMsgPending =>
      'Das Einschalten der Verschlüsselung konnte nicht bestätigt werden (keine Antwort vom Sync-Server). Es wird beim nächsten Sync automatisch abgeschlossen; bis dahin wird nichts unverschlüsselt hochgeladen. Danach einen neuen Wiederherstellungscode erstellen.';

  @override
  String get syncMsgRateLimited =>
      'Zu viele Sync-Anfragen. In einer Minute erneut versuchen.';

  @override
  String get syncMsgRecoveryMayNotWork =>
      'Dein Wiederherstellungscode funktioniert vielleicht nicht: Einen neuen Wiederherstellungscode erstellen.';

  @override
  String get syncMsgRecoveryUnseen =>
      'Dein Wiederherstellungscode wurde vielleicht nicht gespeichert. Falls er fehlt, einen neuen Wiederherstellungscode erstellen.';

  @override
  String get syncMsgRejected => 'Der Sync-Server hat die Anfrage abgelehnt.';

  @override
  String syncMsgReloginFailed(String error) {
    return 'Von Sync abgemeldet (die Sitzung ist abgelaufen oder Sync wurde auf einem anderen Gerät ausgeschaltet), und die erneute Anmeldung ist fehlgeschlagen: $error';
  }

  @override
  String syncMsgReloginLater(String error) {
    return 'Die Sync-Sitzung ist abgelaufen und die erneute Anmeldung ist fehlgeschlagen: $error Sync versucht es später erneut.';
  }

  @override
  String get syncMsgReset =>
      'Sync wurde auf einem anderen Gerät ausgeschaltet oder zurückgesetzt. Deine Notizen auf diesem Gerät wurden behalten; zum Fortfahren Sync wieder einschalten.';

  @override
  String get syncMsgSchoolUnconfirmed =>
      'Der Sync-Server konnte diese Schule bei WebUntis nicht bestätigen.';

  @override
  String syncMsgServerError(String status) {
    return 'Der Sync-Server hatte ein Problem (HTTP $status). Später erneut versuchen.';
  }

  @override
  String get syncMsgSignedOut =>
      'Von Sync abgemeldet (die Sitzung ist abgelaufen oder Sync wurde auf einem anderen Gerät ausgeschaltet).';

  @override
  String get syncMsgSignedOutDevice => 'Auf diesem Gerät von Sync abgemeldet.';

  @override
  String syncMsgSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Notizen oder Einstellungen konnten nicht synchronisiert werden (zu lang oder mit diesem Schlüssel nicht lesbar).',
      one: '1 Notiz oder Einstellung konnte nicht synchronisiert werden (zu lang oder mit diesem Schlüssel nicht lesbar).',
    );
    return '$_temp0';
  }

  @override
  String get syncMsgStopped => 'Sync gestoppt.';

  @override
  String get syncMsgStorageQuota =>
      'Deine synchronisierten Notizen belegen zu viel Platz auf dem Server (höchstens 5 MB pro Konto). Einige lange Stundendetails löschen.';

  @override
  String get syncMsgTooLarge => 'Die Sync-Anfrage war zu groß.';

  @override
  String get syncMsgTooManyNotes =>
      'Zu viele Notizen zum Synchronisieren (höchstens 5000 pro Konto).';

  @override
  String get syncMsgUnavailable =>
      'Sync ist in dieser Version nicht verfügbar.';

  @override
  String get syncMsgUnexpected =>
      'Der Sync-Server hat eine unerwartete Antwort gesendet.';

  @override
  String get syncMsgUnlockFirst => 'Zuerst Sync auf diesem Gerät entsperren.';

  @override
  String get syncMsgUnlockFirstPassphrase =>
      'Zuerst Sync auf diesem Gerät entsperren (Passphrase eingeben).';

  @override
  String get syncMsgUnreachable =>
      'Der Sync-Server ist nicht erreichbar. Verbindung prüfen.';

  @override
  String get syncMsgUnsupported =>
      'Die Verschlüsselungseinstellungen auf dem Sync-Server werden von dieser App-Version nicht unterstützt.';

  @override
  String get syncMsgUnsupportedUpdate =>
      'Die Verschlüsselungseinstellungen auf dem Sync-Server werden von dieser App-Version nicht unterstützt. App aktualisieren.';

  @override
  String syncMsgUntisLogin(String error) {
    return 'Anmeldung bei WebUntis für Sync fehlgeschlagen: $error';
  }

  @override
  String get syncMsgUntisUnreachable =>
      'Der Sync-Server konnte WebUntis nicht erreichen. Später erneut versuchen.';

  @override
  String syncMsgWebSingleAccount(String url) {
    return 'Die Web-Version von BetterBetterUntis unterstützt nur ein synchronisiertes Konto. Für weitere Konten die Android- oder iOS-App verwenden ($url).';
  }

  @override
  String get syncMsgWrongSecret =>
      'Falsche Passphrase oder falscher Wiederherstellungscode.';

  @override
  String get syncNewRecoveryBody =>
      'Dein alter Wiederherstellungscode funktioniert dann nicht mehr.';

  @override
  String get syncNewRecoveryCode => 'Neuer Wiederherstellungscode';

  @override
  String get syncNewRecoveryConfirm => 'Erstellen';

  @override
  String get syncNewRecoveryTitle => 'Neuen Wiederherstellungscode erstellen?';

  @override
  String get syncNotYet => 'Noch nicht synchronisiert';

  @override
  String get syncNow => 'Jetzt synchronisieren';

  @override
  String get syncOffBody =>
      'Deine Notizen werden nur auf diesem Gerät gespeichert. Mit Sync werden sie und deine Einstellungen (Farben, Text, Barrierefreiheit, Seitenmenü) auch auf dem BetterBetterUntis-Server gespeichert, auf Wunsch Ende-zu-Ende-verschlüsselt.';

  @override
  String get syncPassphrase => 'Passphrase';

  @override
  String get syncPleaseWait => 'Bitte warten';

  @override
  String get syncPleaseWaitEllipsis => 'Bitte warten …';

  @override
  String get syncPrivacyNotice => 'Datenschutzhinweise';

  @override
  String get syncRecoveryCode => 'Wiederherstellungscode';

  @override
  String get syncRecoveryIntro =>
      'Wenn du deine Passphrase vergisst, entsperrt dieser Code Sync. Schreib ihn auf oder speichere ihn in einem Passwortmanager.';

  @override
  String get syncRecoveryOnce =>
      'Er wird nicht noch einmal angezeigt. Später kannst du in den Sync-Einstellungen einen neuen erstellen (der alte funktioniert dann nicht mehr).';

  @override
  String get syncRecoverySaved =>
      'Ich habe den Wiederherstellungscode gespeichert';

  @override
  String get syncRecoveryTitle => 'Dein Wiederherstellungscode';

  @override
  String get syncRepeatPassphrase => 'Passphrase wiederholen';

  @override
  String get syncRetentionDay => '1 Tag';

  @override
  String get syncRetentionMonth => '30 Tage';

  @override
  String get syncRetentionTab => 'Nur solange dieser Tab offen ist';

  @override
  String get syncRetentionUntilSignOut =>
      'Bis ich Sync ausschalte oder mich auf diesem Gerät abmelde';

  @override
  String get syncRetentionWeek => '7 Tage';

  @override
  String get syncSetPassphraseIntro =>
      'Diese Passphrase brauchst du auf jedem Gerät, das synchronisiert. Niemand, auch nicht der Entwickler, kann sie für dich wiederherstellen.';

  @override
  String get syncSetPassphraseTitle => 'Sync-Passphrase festlegen';

  @override
  String get syncShowPassphrase => 'Passphrase anzeigen';

  @override
  String syncSomethingWentWrong(String error) {
    return 'Etwas ist schiefgelaufen: $error';
  }

  @override
  String get syncStoppedBody =>
      'Dieses Gerät synchronisiert nicht mehr: Die Sitzung ist abgelaufen (und die erneute Anmeldung hat nicht funktioniert), oder Sync wurde auf einem anderen Gerät ausgeschaltet oder zurückgesetzt. Deine Notizen auf diesem Gerät wurden behalten.';

  @override
  String get syncStoppedTitle => 'Sync gestoppt';

  @override
  String get syncStrengthOk => 'OK';

  @override
  String get syncStrengthStrong => 'Stark';

  @override
  String syncStrengthTooShort(int min) {
    return 'Zu kurz (mindestens $min Zeichen)';
  }

  @override
  String get syncStrengthWeak =>
      'Schwach: Länger oder mit mehr Zeichenarten ist besser';

  @override
  String get syncSyncing => 'Wird synchronisiert …';

  @override
  String get syncTitle => 'Sync';

  @override
  String get syncTurnOff => 'Sync ausschalten';

  @override
  String get syncTurnOffBody =>
      'Alles, was auf dem BetterBetterUntis-Server über dich gespeichert ist, wird gelöscht: deine synchronisierten Notizen, die Verschlüsselungsdaten und die Sitzungen all deiner Geräte. Andere Geräte synchronisieren nicht mehr.\n\nDie Notizen auf diesem Gerät (und auf deinen anderen Geräten) bleiben erhalten.';

  @override
  String get syncTurnOffConfirm => 'Ausschalten und löschen';

  @override
  String get syncTurnOffHint =>
      'Beim Ausschalten von Sync werden deine Daten auf dem Server gelöscht. Die Notizen auf deinen Geräten bleiben erhalten.';

  @override
  String get syncTurnOffTitle => 'Sync ausschalten?';

  @override
  String get syncTurnOn => 'Sync einschalten';

  @override
  String get syncTurnOnAgain => 'Wieder einschalten';

  @override
  String get syncTurnedOff =>
      'Sync ist aus. Die Daten auf dem Server wurden gelöscht.';

  @override
  String get syncTurningOff => 'Sync wird ausgeschaltet';

  @override
  String get syncTurningOffE2e => 'Verschlüsselung wird ausgeschaltet';

  @override
  String get syncTurningOn => 'Sync wird eingeschaltet';

  @override
  String get syncTurningOnE2e => 'Verschlüsselung wird eingeschaltet …';

  @override
  String get syncUnavailableBody =>
      'Diese Version der App wurde ohne Sync-Server gebaut. Deine Notizen werden nur auf diesem Gerät gespeichert.';

  @override
  String get syncUnavailableTitle =>
      'Sync ist in dieser Version nicht verfügbar';

  @override
  String get syncUnlock => 'Entsperren';

  @override
  String get syncUnlockAlreadyEncrypted =>
      'Sync ist für dieses Konto bereits Ende-zu-Ende-verschlüsselt (auf einem anderen Gerät eingerichtet). Zur Nutzung hier die Sync-Passphrase eingeben.';

  @override
  String get syncUnlockIntro =>
      'Deine synchronisierten Notizen sind Ende-zu-Ende-verschlüsselt. Zur Nutzung auf diesem Gerät die Sync-Passphrase eingeben.';

  @override
  String get syncUnlockRecoveryIntro =>
      'Den Wiederherstellungscode eingeben, den du beim Einschalten der Verschlüsselung gespeichert hast.';

  @override
  String get syncUnlockTitle => 'Sync entsperren';

  @override
  String get syncUsePassphrase => 'Stattdessen Passphrase verwenden';

  @override
  String get syncUseRecoveryCode =>
      'Stattdessen Wiederherstellungscode verwenden';

  @override
  String get syncWebSingleAccountBody =>
      'Die Web-Version von BetterBetterUntis unterstützt nur ein synchronisiertes Konto. Für weitere Konten die Android- oder iOS-App verwenden.';

  @override
  String get syncWithRecoverySubtitle =>
      'Entsperrt Sync, falls du die Passphrase vergisst.';

  @override
  String get syncWithRecoveryTitle =>
      'Wiederherstellungscode erstellen (empfohlen)';

  @override
  String get teacherColleagueLessons =>
      'Stunden anderer Lehrkräfte in meinen Klassen';

  @override
  String get teacherColleagueLessonsHint =>
      'Stunden, die andere Lehrkräfte in den eigenen Klassen und Fächern halten, blass im Stundenplan zeigen';

  @override
  String get teacherConfirmReading => 'Lesen bestätigen';

  @override
  String get teacherConfirmReadingRequest =>
      'Der Absender bittet um eine Lesebestätigung.';

  @override
  String teacherConfirmedReadingOn(String date) {
    return 'Lesen bestätigt am $date';
  }

  @override
  String teacherCouldNotConfirm(String error) {
    return 'Bestätigen fehlgeschlagen: $error';
  }

  @override
  String get teacherDetailsClassRegister => 'Abwesenheiten & Stundeninhalt';

  @override
  String get teacherDetailsCreateExam => 'Prüfung anlegen';

  @override
  String get teacherDetailsExamLocked =>
      'Prüfungen können bis zum Beginn der Stunde angelegt werden.';

  @override
  String get teacherDetailsGrades => 'Noten';

  @override
  String get teacherDrawerBookRoom => 'Raum buchen';

  @override
  String get teacherDrawerBookRoomSubtitle =>
      'Freien Raum ohne Unterricht buchen';

  @override
  String get teacherDrawerClassRegister => 'Klassenbuch';

  @override
  String get teacherDrawerClassRegisterSubtitle =>
      'Heutige und vergangene Stunden';

  @override
  String get teacherDrawerExams => 'Prüfungen';

  @override
  String get teacherDrawerExamsSubtitle => 'Eigene Prüfungen, neue anlegen';

  @override
  String get teacherDrawerExcuses => 'Entschuldigungen';

  @override
  String get teacherDrawerExcusesSubtitle =>
      'Abwesenheiten der Klasse entschuldigen';

  @override
  String get teacherDrawerMyAbsences => 'Meine Abwesenheiten';

  @override
  String get teacherDrawerMyAbsencesSubtitle => 'Eigene Abwesenheit melden';

  @override
  String get teacherDrawerMyClass => 'Meine Klasse';

  @override
  String get teacherDrawerMyClassSubtitle => 'Übersicht für die Klassenleitung';

  @override
  String get teacherDrawerSubstitutionRequests => 'Vertretungsanfragen';

  @override
  String get teacherDrawerSubstitutionRequestsSubtitle =>
      'Vertretungen annehmen oder ablehnen';

  @override
  String get teacherExamCreated => 'Prüfung angelegt.';

  @override
  String get teacherFreeAllRooms => 'Alle Räume';

  @override
  String get teacherFreeCustom => 'Andere Zeit …';

  @override
  String teacherFreeLessonNumbers(String numbers) {
    return '$numbers. Stunde';
  }

  @override
  String teacherFreeLoadError(String error) {
    return 'Freie Räume konnten nicht geladen werden: $error';
  }

  @override
  String get teacherFreeNextLesson => 'Nächste Stunde';

  @override
  String get teacherFreeNoLessonNow => 'Gerade läuft keine Stunde.';

  @override
  String get teacherFreeNoMoreLessons => 'Heute keine Stunden mehr.';

  @override
  String get teacherFreeRooms => 'Freie Räume';

  @override
  String get teacherFreeShow => 'Freie Räume anzeigen';

  @override
  String teacherFreeSummary(String when, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Räume',
      one: '1 Raum',
    );
    return 'Frei $when: $_temp0';
  }

  @override
  String get teacherFreeThisLesson => 'Diese Stunde';

  @override
  String get teacherFreeWhenTitle => 'Freie Räume – wann?';

  @override
  String teacherInsteadOf(String teacher) {
    return 'statt $teacher';
  }

  @override
  String get teacherNewMessage => 'Neue Nachricht';

  @override
  String get teacherNoRoom => 'Kein Raum';

  @override
  String teacherNotOwnColleague(String teacher) {
    return '$teacher unterrichtet diese Stunde. Sie steht im Stundenplan, weil du dieses Fach in dieser Klasse unterrichtest.';
  }

  @override
  String get teacherNotOwnColleagueUnknown =>
      'Eine andere Lehrkraft unterrichtet diese Stunde. Sie steht im Stundenplan, weil du dieses Fach in dieser Klasse unterrichtest.';

  @override
  String get teacherNotOwnNone => 'Diese Stunde hältst du nicht.';

  @override
  String teacherNotOwnSubstitute(String teacher) {
    return '$teacher hält diese Stunde statt dir.';
  }

  @override
  String get teacherNotesAdd => 'Notiz hinzufügen';

  @override
  String get teacherNotesEdit => 'Notiz bearbeiten';

  @override
  String get teacherNotesForPupils => 'Notizen für Schülerinnen und Schüler';

  @override
  String get teacherNotesNone => 'Keine';

  @override
  String teacherNotesSaveError(String error) {
    return 'Notizen konnten nicht gespeichert werden: $error';
  }

  @override
  String get teacherOfficeHourBook => 'Termin buchen';

  @override
  String get teacherOfficeHourRegistrations =>
      'Anmeldungen zu meinen Sprechstunden';

  @override
  String get teacherOfficeHourYourBooking => 'Meine Buchung';

  @override
  String get teacherPatternDayShort => 'EEE, d. MMM';

  @override
  String get teacherPupilNotesAdd =>
      'Notizen für Schülerinnen und Schüler hinzufügen';

  @override
  String get teacherPupilNotesEdit =>
      'Notizen für Schülerinnen und Schüler bearbeiten';

  @override
  String get teacherPupilNotesHelper =>
      'Schülerinnen und Schüler, Eltern und Lehrkräfte sehen diese Notizen.';

  @override
  String get teacherPupilNotesRemoved =>
      'Notizen für Schülerinnen und Schüler entfernt.';

  @override
  String get teacherPupilNotesSaved =>
      'Notizen für Schülerinnen und Schüler gespeichert.';

  @override
  String get teacherReadConfirmationSent => 'Lesebestätigung gesendet';

  @override
  String get teacherReply => 'Antworten';

  @override
  String get teacherRoomAdd => 'Raum hinzufügen';

  @override
  String get teacherRoomBooking => 'Raumbuchung';

  @override
  String get teacherRoomBookingHint => 'Gebuchter Raum ohne Klasse';

  @override
  String get teacherRoomLocked =>
      'Räume können bis zum Beginn der Stunde geändert werden.';

  @override
  String teacherRoomRemove(String room) {
    return '$room entfernen';
  }

  @override
  String teacherRoomReplace(String room) {
    return '$room ersetzen';
  }

  @override
  String get teacherSentMessages => 'Gesendete Nachrichten';

  @override
  String get teacherStaffNotes => 'Notizen für Lehrkräfte';

  @override
  String get teacherStaffNotesAdd => 'Notizen für Lehrkräfte hinzufügen';

  @override
  String get teacherStaffNotesEdit => 'Notizen für Lehrkräfte bearbeiten';

  @override
  String get teacherStaffNotesHelper =>
      'Nur Lehrkräfte sehen diese Notizen, nicht Schülerinnen und Schüler oder Eltern.';

  @override
  String get teacherStaffNotesHint => 'z. B. Sitzplan, worauf zu achten ist';

  @override
  String teacherStaffNotesLoadError(String error) {
    return 'Konnten nicht geladen werden: $error';
  }

  @override
  String get teacherStaffNotesReadOnly => 'Die Schule erlaubt kein Bearbeiten.';

  @override
  String teacherSubstitutionRequestTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Vertretungsanfragen',
      one: 'Vertretungsanfrage',
    );
    return '$_temp0';
  }

  @override
  String get teacherSupervision => 'Aufsicht';

  @override
  String get teacherSupervisionHint => 'Pausen- / Gangaufsicht';

  @override
  String get teacherYourDetailsDeviceOnly =>
      'Eigene Details · nur auf diesem Gerät';

  @override
  String get timetableAbsenceDeleted => 'Abwesenheit gelöscht';

  @override
  String get timetableAbsenceExcused => 'Entschuldigt';

  @override
  String timetableAbsenceStripExcused(String label) {
    return '$label, entschuldigt';
  }

  @override
  String timetableAbsenceStripUnexcused(String label) {
    return '$label, nicht entschuldigt';
  }

  @override
  String get timetableAbsenceUnexcused => 'Nicht entschuldigt';

  @override
  String get timetableAbsent => 'Abwesend';

  @override
  String timetableAbsentWithReason(String reason) {
    return 'Abwesend · $reason';
  }

  @override
  String get timetableAddDetails => 'Details hinzufügen';

  @override
  String get timetableAddFavourite => 'Zu Favoriten hinzufügen';

  @override
  String get timetableAddHomework => 'Hausaufgabe hinzufügen';

  @override
  String get timetableAddLessonDetails => 'Details zur Stunde hinzufügen';

  @override
  String get timetableBackToWeek => 'Zurück zur Wochenansicht';

  @override
  String get timetableCheckConnection =>
      'Internetverbindung prüfen und erneut versuchen.';

  @override
  String get timetableChipCancelled => 'Entfällt';

  @override
  String get timetableChipCustomExam => 'Eigene Prüfung';

  @override
  String get timetableChipExam => 'Prüfung';

  @override
  String get timetableChipSubstitution => 'Vertretung';

  @override
  String get timetableDetailsClasses => 'Klassen';

  @override
  String timetableDetailsDue(String date) {
    return 'Fällig am $date';
  }

  @override
  String get timetableDetailsHomework => 'Hausaufgaben';

  @override
  String get timetableDetailsJoinOnline => 'Online-Stunde beitreten';

  @override
  String get timetableDetailsLesson => 'Stunde';

  @override
  String timetableDetailsLessonNumbers(String numbers) {
    return '$numbers. Stunde';
  }

  @override
  String get timetableDetailsOnline => 'Online-Stunde';

  @override
  String get timetableDetailsRooms => 'Räume';

  @override
  String get timetableDetailsTeachers => 'Lehrkräfte';

  @override
  String get timetableDismiss => 'Ausblenden';

  @override
  String get timetableEditDetails => 'Details bearbeiten';

  @override
  String get timetableEditHomework => 'Hausaufgabe bearbeiten';

  @override
  String get timetableEditLessonDetails => 'Details zur Stunde bearbeiten';

  @override
  String get timetableErrorOffline =>
      'Keine Verbindung. Gespeicherter Stundenplan wird angezeigt.';

  @override
  String get timetableErrorTimeout =>
      'Der Server antwortet nicht. Gespeicherter Stundenplan wird angezeigt.';

  @override
  String timetableErrorUnknown(String error) {
    return 'Etwas ist schiefgelaufen: $error';
  }

  @override
  String get timetableExamDetails => 'Details zur Prüfung';

  @override
  String get timetableExport => 'Exportieren';

  @override
  String get timetableHomeworkHint => 'z. B. S. 12, Aufgaben 3–5';

  @override
  String get timetableHomeworkMark => 'Hausaufgabe';

  @override
  String get timetableJumpToDate => 'Zu Datum springen';

  @override
  String get timetableLoadFailed => 'Stundenplan konnte nicht geladen werden';

  @override
  String get timetableMarkAsExam => 'Als Prüfung markieren';

  @override
  String get timetableNextDay => 'Nächster Tag (→)';

  @override
  String get timetableNextWeek => 'Nächste Woche (→)';

  @override
  String get timetableNoAccount => 'Kein Konto ausgewählt';

  @override
  String get timetableNoConnection => 'Keine Verbindung';

  @override
  String get timetableNoLessons => 'Keine Stunden';

  @override
  String get timetableNoPersonalBody =>
      'Dieses Konto hat keinen eigenen Stundenplan, und es sind keine Kinder damit verknüpft. Eltern-Konten: Wurde dieses Konto früher hinzugefügt, es entfernen und erneut anmelden, um die Kinder zu laden.\n\nJede Klasse, Lehrkraft und jeder Raum lässt sich trotzdem öffnen.';

  @override
  String get timetableNoPersonalTitle => 'Kein eigener Stundenplan';

  @override
  String get timetableNotUpdatedYet => 'Noch nicht aktualisiert';

  @override
  String get timetableNoteHint =>
      'z. B. mündliche Wiederholung, Themen, Seiten';

  @override
  String get timetableNotePrivate =>
      'Nur für dich, wird nicht an die Schule gesendet.';

  @override
  String get timetablePreviousDay => 'Vorheriger Tag (←)';

  @override
  String get timetablePreviousWeek => 'Vorherige Woche (←)';

  @override
  String get timetableReadAloud => 'Diesen Tag vorlesen';

  @override
  String get timetableRemoveCustomExam => 'Eigene Prüfung entfernen';

  @override
  String get timetableRemoveDetails => 'Details entfernen';

  @override
  String get timetableRemoveFavourite => 'Aus Favoriten entfernen';

  @override
  String get timetableRemoveHomework => 'Hausaufgabe entfernen';

  @override
  String get timetableRetry => 'Erneut versuchen';

  @override
  String get timetableSave => 'Speichern';

  @override
  String get timetableSkip => 'Überspringen';

  @override
  String get timetableSlowFirstLoad =>
      'Das erste Laden des Stundenplans einer Lehrkraft oder eines Raums kann etwas dauern.';

  @override
  String get timetableSpeechCancelled => 'entfällt';

  @override
  String timetableSpeechDate(String weekday, int day, String month) {
    return '$weekday, $day. $month.';
  }

  @override
  String get timetableSpeechExam => 'Prüfung';

  @override
  String timetableSpeechHoliday(String name) {
    return 'Frei: $name.';
  }

  @override
  String get timetableSpeechHomework => 'Hausaufgabe';

  @override
  String timetableSpeechInRooms(String what, String rooms) {
    return '$what in Raum $rooms';
  }

  @override
  String timetableSpeechLesson(String ordinal) {
    return '$ordinal Stunde';
  }

  @override
  String timetableSpeechLessonsRange(int from, int to) {
    return 'Stunden $from bis $to';
  }

  @override
  String timetableSpeechList(String rest, String last) {
    return '$rest und $last';
  }

  @override
  String get timetableSpeechNoLessons => 'Keine Stunden.';

  @override
  String get timetableSpeechOrdinals =>
      'erste, zweite, dritte, vierte, fünfte, sechste, siebte, achte, neunte, zehnte, elfte, zwölfte, dreizehnte, vierzehnte, fünfzehnte';

  @override
  String timetableSpeechSentence(String when, String details) {
    return '$when: $details.';
  }

  @override
  String get timetableSpeechSubstitution => 'Vertretung';

  @override
  String timetableSpeechWithTeachers(String what, String teachers) {
    return '$what bei $teachers';
  }

  @override
  String get timetableStopReading => 'Vorlesen beenden';

  @override
  String get timetableTitle => 'Stundenplan';

  @override
  String get timetableToday => 'Heute (T)';

  @override
  String timetableUpdatedHoursAgo(int hours) {
    return 'Vor $hours Std. aktualisiert';
  }

  @override
  String get timetableUpdatedJustNow => 'Gerade aktualisiert';

  @override
  String timetableUpdatedMinutesAgo(int minutes) {
    return 'Vor $minutes Min. aktualisiert';
  }

  @override
  String timetableUpdatedOn(String date) {
    return 'Aktualisiert am $date';
  }

  @override
  String get timetableYourDetails => 'Eigene Details';

  @override
  String get timetableYourHomework => 'Eigene Hausaufgabe';
}
