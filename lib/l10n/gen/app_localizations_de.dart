// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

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
