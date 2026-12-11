/// Translates the sync engine's user-facing messages where they are shown.
///
/// The engine (`lib/sync/`) keeps its messages in English: they are stored in
/// the persisted sync state and compared in a few places. The UI maps the
/// known ones to the current language by matching them against the English
/// `syncMsg*` texts (which must equal the engine's literals); unknown text
/// (server or WebUntis messages) is shown as it is.
library;

import '../../l10n/l10n.dart';

typedef _Message = String Function(AppLocalizations l, List<String> args);

/// Known messages and how many `String` placeholders each has.
final List<(int, _Message)> _messages = [
  (0, (l, _) => l.syncMsgUnavailable),
  (0, (l, _) => l.syncMsgNotAvailable),
  (0, (l, _) => l.syncMsgReset),
  (0, (l, _) => l.syncMsgNotSaved),
  (0, (l, _) => l.syncMsgSignedOutDevice),
  (0, (l, _) => l.syncMsgNoToken),
  (0, (l, _) => l.syncMsgE2ePending),
  (0, (l, _) => l.syncMsgE2eUnfinished),
  (0, (l, _) => l.syncMsgRecoveryUnseen),
  (0, (l, _) => l.syncMsgStopped),
  (0, (l, _) => l.syncMsgOtherAccountWeb),
  (0, (l, _) => l.syncMsgModeChanging),
  (0, (l, _) => l.syncMsgAccountGone),
  (0, (l, _) => l.syncMsgAnonymous),
  (0, (l, _) => l.syncMsgWrongSecret),
  (0, (l, _) => l.syncMsgUnsupportedUpdate),
  (0, (l, _) => l.syncMsgUnsupported),
  (0, (l, _) => l.syncMsgCorrupt),
  (0, (l, _) => l.syncMsgPending),
  (0, (l, _) => l.syncMsgNotOn),
  (0, (l, _) => l.syncMsgAlreadyOff),
  (0, (l, _) => l.syncMsgE2eAlreadyOn),
  (0, (l, _) => l.syncMsgUnlockFirstPassphrase),
  (0, (l, _) => l.syncMsgE2eNotOn),
  (0, (l, _) => l.syncMsgUnlockFirst),
  (0, (l, _) => l.syncMsgE2eNotUnlocked),
  (0, (l, _) => l.syncMsgE2eTurnedOffElsewhere),
  (0, (l, _) => l.syncMsgKeyChanged),
  (0, (l, _) => l.syncMsgLostPassphrase),
  (0, (l, _) => l.syncMsgLostRecovery),
  (0, (l, _) => l.syncMsgRecoveryMayNotWork),
  (0, (l, _) => l.syncMsgUnreachable),
  (0, (l, _) => l.syncMsgSchoolUnconfirmed),
  (0, (l, _) => l.syncMsgLoginUnconfirmed),
  (0, (l, _) => l.syncMsgSignedOut),
  (0, (l, _) => l.syncMsgHostNotAllowed),
  (0, (l, _) => l.syncMsgDailyLimit),
  (0, (l, _) => l.syncMsgRateLimited),
  (0, (l, _) => l.syncMsgClockSkew),
  (0, (l, _) => l.syncMsgTooManyNotes),
  (0, (l, _) => l.syncMsgStorageQuota),
  (0, (l, _) => l.syncMsgTooLarge),
  (0, (l, _) => l.syncMsgE2eRequired),
  (0, (l, _) => l.syncMsgE2eNotSetUp),
  (0, (l, _) => l.syncMsgE2eExists),
  (0, (l, _) => l.syncMsgUntisUnreachable),
  (0, (l, _) => l.syncMsgRejected),
  (0, (l, _) => l.syncMsgUnexpected),
  (1, (l, a) => l.syncMsgServerError(a[0])),
  (1, (l, a) => l.syncMsgPassphraseMin(a[0])),
  (1, (l, a) => l.syncMsgWebSingleAccount(a[0])),
  (1, (l, a) => l.syncMsgOtherAccount(a[0])),
  (1, (l, a) => l.syncMsgOtherUser(a[0])),
  (1, (l, a) => l.syncMsgReloginLater(a[0])),
  (1, (l, a) => l.syncMsgReloginFailed(a[0])),
  (1, (l, a) => l.syncMsgUntisLogin(a[0])),
  (1, (l, a) => l.syncMsgFailed(a[0])),
  (2, (l, a) => l.syncMsgNotTurnedOff(a[0], a[1])),
];

/// The English messages as patterns (placeholders become groups), built once.
final List<(RegExp, _Message)> _patterns = [
  for (final (arity, message) in _messages)
    (
      _pattern(
        message(englishL10n, [for (var i = 0; i < arity; i++) '\u0000$i']),
      ),
      message,
    ),
];

RegExp _pattern(String english) {
  final parts = english.split(RegExp('\u0000[0-9]'));
  return RegExp('^${parts.map(RegExp.escape).join('(.*)')}\$', dotAll: true);
}

/// [message] (from the sync engine: `SyncException.message`,
/// `SyncAccountState.error`) in the language of [l]. Placeholders that are
/// engine messages themselves (e.g. why signing in again failed) are
/// translated too; anything unknown stays as it is.
String syncMessageText(AppLocalizations l, String message) {
  if (l.localeName == englishL10n.localeName) return message;
  final count = int.tryParse(RegExp(r'^\d+').stringMatch(message) ?? '');
  if (count != null && englishL10n.syncMsgSkipped(count) == message) {
    return l.syncMsgSkipped(count);
  }
  for (final (re, translated) in _patterns) {
    final m = re.firstMatch(message);
    if (m == null) continue;
    return translated(l, [
      for (var i = 1; i <= m.groupCount; i++)
        syncMessageText(l, m.group(i) ?? ''),
    ]);
  }
  return message;
}
