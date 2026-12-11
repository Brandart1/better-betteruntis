/// Dialogs of the sync settings: opt-in flow (disclaimer, encryption choice,
/// passphrase, recovery code), unlock, confirmations and a progress dialog;
/// the web version's choice how long the browser remembers the key.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/l10n.dart';
import '../../sync/sync_controller.dart';
import 'sync_messages.dart';

/// The privacy notice on GitHub.
final kSyncPrivacyUrl = Uri.parse(
  'https://github.com/Brandart1/better-betteruntis/blob/main/docs/PRIVACY.md',
);

/// Minimum passphrase length (see docs/SYNC-PLAN.md).
const kMinPassphraseLength = 8;

/// A finished action's result (also for `void` actions, where "null" would
/// not tell success from cancel).
typedef SyncDone<T> = ({T value});

/// User-facing text for an error thrown by the sync controller, in the
/// language of [l].
String syncErrorText(AppLocalizations l, Object e) => e is SyncException
    ? syncMessageText(l, e.message)
    : l.syncSomethingWentWrong('$e');

/// User-facing name of a [WebKeyRetention].
extension WebKeyRetentionLabel on WebKeyRetention {
  String labelOf(AppLocalizations l) => switch (this) {
    WebKeyRetention.tab => l.syncRetentionTab,
    WebKeyRetention.day => l.syncRetentionDay,
    WebKeyRetention.week => l.syncRetentionWeek,
    WebKeyRetention.month => l.syncRetentionMonth,
    WebKeyRetention.untilSignOut => l.syncRetentionUntilSignOut,
  };
}

/// The whole opt-in flow for [accountId]: disclaimer, then a check whether
/// the account already syncs. If it does, the user only confirms (no
/// passphrase) or enters the existing passphrase / recovery code; otherwise
/// the encryption choice, passphrase and the recovery code (once).
Future<void> turnOnSync(
  BuildContext context,
  SyncController sync,
  String accountId,
) async {
  // The recovery code goes through the root navigator: it must be shown
  // even if the screen that started the flow is gone by then.
  final root = Navigator.of(context, rootNavigator: true);
  final agreed = await showDialog<bool>(
    context: context,
    builder: (_) => const SyncDisclaimerDialog(),
  );
  if (agreed != true || !context.mounted) return;
  final l = context.l10n;
  final check = (await runSyncAction(
    context,
    title: l.syncChecking,
    action: () => sync.checkServer(accountId),
  ))?.value;
  if (check == null) return;
  if (!context.mounted) {
    await sync.discardCheck(accountId);
    return;
  }
  if (check.existing) {
    await _joinExistingSync(context, sync, accountId, encrypted: check.e2e);
    return;
  }
  final encrypt = await showDialog<bool>(
    context: context,
    builder: (_) => const SyncEncryptionChoiceDialog(),
  );
  if (encrypt == null || !context.mounted) {
    await sync.discardCheck(accountId);
    return;
  }
  final SyncDone<SyncEnableResult>? done;
  if (encrypt) {
    done = await showDialog<SyncDone<SyncEnableResult>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PassphraseDialog<SyncEnableResult>(
        title: l.syncSetPassphraseTitle,
        intro: l.syncSetPassphraseIntro,
        confirmLabel: l.syncTurnOn,
        offerRecoveryCode: true,
        offerWebKeyRetention: sync.webKeyChoice,
        action: (pass, recovery, retention) => sync.enable(
          accountId,
          SyncEnableOptions(
            passphrase: pass,
            withRecoveryCode: recovery,
            webKeyRetention: retention,
          ),
        ),
      ),
    );
  } else {
    done = await runSyncAction(
      context,
      title: l.syncTurningOn,
      action: () => sync.enable(accountId, const SyncEnableOptions()),
    );
  }
  final result = done?.value;
  if (result == null) {
    await sync.discardCheck(accountId);
    return;
  }
  if (result.recoveryCode case final code?) {
    if (root.mounted) {
      await showRecoveryCode(
        root.context,
        code,
        onSaved: () => sync.acknowledgeRecoveryCode(accountId),
      );
    }
  }
  if (!context.mounted) return;
  if (result.state.phase == SyncPhase.locked) {
    await unlockSync(context, sync, accountId, alreadyEncrypted: true);
  }
}

/// The account already syncs: without a passphrase the user only confirms;
/// with one, sync is turned on and must be unlocked right away (cancelling
/// the unlock turns sync off on this device again, the server keeps
/// everything).
Future<void> _joinExistingSync(
  BuildContext context,
  SyncController sync,
  String accountId, {
  required bool encrypted,
}) async {
  final l = context.l10n;
  if (!encrypted) {
    final ok = await confirmSync(
      context,
      title: l.syncAlreadySyncsTitle,
      body: l.syncAlreadySyncsBody,
      confirmLabel: l.syncTurnOn,
    );
    if (!ok || !context.mounted) {
      await sync.discardCheck(accountId);
      return;
    }
  }
  final done = await runSyncAction(
    context,
    title: l.syncTurningOn,
    action: () => sync.enable(accountId, const SyncEnableOptions()),
  );
  final result = done?.value;
  if (result == null) {
    await sync.discardCheck(accountId);
    return;
  }
  if (result.state.phase != SyncPhase.locked || !context.mounted) return;
  final unlocked = await unlockSync(
    context,
    sync,
    accountId,
    alreadyEncrypted: true,
  );
  if (!unlocked && sync.stateOf(accountId).phase == SyncPhase.locked) {
    await sync.signOutDevice(accountId);
  }
}

/// Asks for the passphrase or recovery code (web: also how long the
/// browser remembers the key) and unlocks [accountId]. Returns whether it
/// worked.
Future<bool> unlockSync(
  BuildContext context,
  SyncController sync,
  String accountId, {
  bool alreadyEncrypted = false,
}) async {
  final choice = sync.webKeyChoice;
  final done = await showDialog<SyncDone<SyncAccountState>>(
    context: context,
    barrierDismissible: false,
    builder: (_) => UnlockDialog(
      alreadyEncrypted: alreadyEncrypted,
      webKeyRetention: choice ? sync.stateOf(accountId).webKeyRetention : null,
      action: (secret, retention) => sync.unlock(
        accountId,
        secret,
        webKeyRetention: choice ? retention : null,
      ),
    ),
  );
  return done != null;
}

/// Shows [code] once with a copy button; closes only after "I saved it",
/// then calls [onSaved] (the engine stops reminding about the code; pass
/// `SyncController.acknowledgeRecoveryCode`). Uses the root navigator of
/// [context].
Future<void> showRecoveryCode(
  BuildContext context,
  String code, {
  Future<void> Function()? onSaved,
}) async {
  final saved = await showDialog<bool>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: false,
    builder: (_) => RecoveryCodeDialog(code: code),
  );
  // The dialog can only close once "I saved it" is ticked.
  if (saved ?? true) {
    try {
      await onSaved?.call();
    } catch (_) {}
  }
}

/// A yes/no question; [destructive] colors the confirm button red.
Future<bool> confirmSync(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) {
      final scheme = Theme.of(context).colorScheme;
      return AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(child: Text(body)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(context.l10n.commonCancel),
          ),
          FilledButton(
            key: const ValueKey('sync-confirm'),
            style: destructive
                ? FilledButton.styleFrom(
                    backgroundColor: scheme.error,
                    foregroundColor: scheme.onError,
                  )
                : null,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );
  return ok == true;
}

/// Runs [action] behind a progress dialog. On failure the dialog shows the
/// error with "Try again" / "Close"; returns null when closed that way.
Future<SyncDone<T>?> runSyncAction<T>(
  BuildContext context, {
  required String title,
  required Future<T> Function() action,
}) => showDialog<SyncDone<T>>(
  context: context,
  barrierDismissible: false,
  builder: (_) => _ActionDialog<T>(title: title, action: action),
);

class _ActionDialog<T> extends StatefulWidget {
  const _ActionDialog({required this.title, required this.action});
  final String title;
  final Future<T> Function() action;

  @override
  State<_ActionDialog<T>> createState() => _ActionDialogState<T>();
}

class _ActionDialogState<T> extends State<_ActionDialog<T>> {
  /// The failure, translated in [build].
  Object? _failure;

  @override
  void initState() {
    super.initState();
    // Not during build: the action changes provider state.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _run();
    });
  }

  Future<void> _run() async {
    if (_failure != null) setState(() => _failure = null);
    try {
      final value = await widget.action();
      if (mounted) Navigator.of(context).pop((value: value));
    } catch (e) {
      if (mounted) setState(() => _failure = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final failure = _failure;
    final error = failure == null ? null : syncErrorText(l, failure);
    return PopScope(
      canPop: error != null,
      child: AlertDialog(
        key: const ValueKey('sync-progress'),
        title: Text(widget.title),
        content: error == null
            ? Semantics(
                liveRegion: true,
                label: l.syncPleaseWait,
                child: Row(
                  children: [
                    const SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    ),
                    const SizedBox(width: 16),
                    Expanded(child: Text(l.syncPleaseWaitEllipsis)),
                  ],
                ),
              )
            : SingleChildScrollView(
                child: Text(
                  error,
                  key: const ValueKey('sync-action-error'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
        actions: error == null
            ? null
            : [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l.commonClose),
                ),
                FilledButton(onPressed: _run, child: Text(l.commonTryAgain)),
              ],
      ),
    );
  }
}

/// Step 1 of the opt-in: what is stored where; needs an explicit "I agree".
class SyncDisclaimerDialog extends StatelessWidget {
  const SyncDisclaimerDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      key: const ValueKey('sync-disclaimer'),
      title: Text(l.syncDisclaimerTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.syncDisclaimerStored),
            const SizedBox(height: 12),
            Text(l.syncDisclaimerDelete),
            const SizedBox(height: 12),
            Text(l.syncDisclaimerAge, key: const ValueKey('sync-age-note')),
            const SizedBox(height: 4),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const ValueKey('sync-privacy'),
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                icon: const Icon(Icons.open_in_new, size: 18),
                label: Text(l.syncPrivacyNotice),
                onPressed: () => launchUrl(
                  kSyncPrivacyUrl,
                  mode: LaunchMode.externalApplication,
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l.commonCancel),
        ),
        FilledButton(
          key: const ValueKey('sync-agree'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l.syncAgree),
        ),
      ],
    );
  }
}

/// Step 2 of the opt-in: pops true (encrypt) or false (no encryption).
class SyncEncryptionChoiceDialog extends StatelessWidget {
  const SyncEncryptionChoiceDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    Widget option({
      required Key key,
      required IconData icon,
      required String title,
      required String subtitle,
      required bool value,
    }) => Card.outlined(
      margin: const EdgeInsets.only(top: 8),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        key: key,
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        onTap: () => Navigator.of(context).pop(value),
      ),
    );
    return AlertDialog(
      key: const ValueKey('sync-encryption-choice'),
      title: Text(l.syncEncryptTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            option(
              key: const ValueKey('sync-choose-e2e'),
              icon: Icons.lock_outline,
              title: l.syncEncryptE2eTitle,
              subtitle: l.syncEncryptE2eSubtitle,
              value: true,
            ),
            option(
              key: const ValueKey('sync-choose-plain'),
              icon: Icons.lock_open,
              title: l.syncEncryptPlainTitle,
              subtitle: l.syncEncryptPlainSubtitle,
              value: false,
            ),
            const SizedBox(height: 12),
            Text(l.syncEncryptGoodToKnow, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.commonCancel),
        ),
      ],
    );
  }
}

/// Rough passphrase strength for the hint below the field.
enum PassphraseStrength {
  tooShort,
  weak,
  ok,
  strong;

  /// User-facing name.
  String labelOf(AppLocalizations l) => switch (this) {
    tooShort => l.syncStrengthTooShort(kMinPassphraseLength),
    weak => l.syncStrengthWeak,
    ok => l.syncStrengthOk,
    strong => l.syncStrengthStrong,
  };

  static PassphraseStrength of(String p) {
    if (p.length < kMinPassphraseLength) return tooShort;
    var kinds = 0;
    for (final re in [
      RegExp('[a-z]'),
      RegExp('[A-Z]'),
      RegExp('[0-9]'),
      RegExp(r'[^a-zA-Z0-9]'),
    ]) {
      if (re.hasMatch(p)) kinds++;
    }
    final score = (p.length >= 12 ? 2 : 0) + (p.length >= 16 ? 1 : 0) + kinds;
    if (score >= 5) return strong;
    if (score >= 3) return ok;
    return weak;
  }
}

/// Sets a new passphrase (entered twice) and runs [action] with it. Stays
/// open with the error if [action] throws; pops the result on success.
class PassphraseDialog<T> extends StatefulWidget {
  const PassphraseDialog({
    super.key,
    required this.title,
    required this.intro,
    required this.confirmLabel,
    required this.action,
    this.offerRecoveryCode = false,
    this.offerWebKeyRetention = false,
  });

  final String title;
  final String intro;
  final String confirmLabel;

  /// Shows "Create a recovery code" (passed to [action]).
  final bool offerRecoveryCode;

  /// Web: shows how long the browser remembers the key (passed to
  /// [action]; [WebKeyRetention.standard] when not shown).
  final bool offerWebKeyRetention;
  final Future<T> Function(
    String passphrase,
    bool withRecoveryCode,
    WebKeyRetention webKeyRetention,
  )
  action;

  @override
  State<PassphraseDialog<T>> createState() => _PassphraseDialogState<T>();
}

class _PassphraseDialogState<T> extends State<PassphraseDialog<T>> {
  final _first = TextEditingController();
  final _second = TextEditingController();
  var _obscure = true;
  var _recovery = true;
  var _retention = WebKeyRetention.standard;
  var _busy = false;
  var _submitted = false;

  /// The failure of [PassphraseDialog.action], translated in [build].
  Object? _failure;

  @override
  void dispose() {
    _first.dispose();
    _second.dispose();
    super.dispose();
  }

  bool get _tooShort => _submitted && _first.text.length < kMinPassphraseLength;
  bool get _mismatch => _submitted && _first.text != _second.text;

  Future<void> _submit() async {
    setState(() {
      _submitted = true;
      _failure = null;
    });
    if (_tooShort || _mismatch) return;
    setState(() => _busy = true);
    try {
      final value = await widget.action(_first.text, _recovery, _retention);
      if (mounted) Navigator.of(context).pop((value: value));
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _failure = e;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final failure = _failure;
    final error = failure == null ? null : syncErrorText(l, failure);
    final strength = PassphraseStrength.of(_first.text);
    final visibility = IconButton(
      tooltip: _obscure ? l.syncShowPassphrase : l.syncHidePassphrase,
      icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
      onPressed: () => setState(() => _obscure = !_obscure),
    );
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        key: const ValueKey('sync-passphrase-dialog'),
        title: Text(widget.title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.intro),
              const SizedBox(height: 16),
              TextField(
                key: const ValueKey('sync-passphrase'),
                controller: _first,
                obscureText: _obscure,
                enabled: !_busy,
                autofocus: true,
                autocorrect: false,
                enableSuggestions: false,
                autofillHints: const [AutofillHints.newPassword],
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l.syncPassphrase,
                  errorText: _tooShort
                      ? l.syncAtLeastChars(kMinPassphraseLength)
                      : null,
                  helperText: _first.text.isEmpty ? null : strength.labelOf(l),
                  helperMaxLines: 3,
                  suffixIcon: visibility,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('sync-passphrase-repeat'),
                controller: _second,
                obscureText: _obscure,
                enabled: !_busy,
                autocorrect: false,
                enableSuggestions: false,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: l.syncRepeatPassphrase,
                  errorText: _mismatch ? l.syncDoesntMatch : null,
                ),
              ),
              if (widget.offerRecoveryCode)
                CheckboxListTile(
                  key: const ValueKey('sync-with-recovery'),
                  contentPadding: EdgeInsets.zero,
                  value: _recovery,
                  onChanged: _busy
                      ? null
                      : (v) => setState(() => _recovery = v ?? true),
                  title: Text(l.syncWithRecoveryTitle),
                  subtitle: Text(l.syncWithRecoverySubtitle),
                ),
              if (widget.offerWebKeyRetention)
                WebKeyRetentionField(
                  value: _retention,
                  onChanged: _busy
                      ? null
                      : (v) => setState(() => _retention = v),
                ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    error,
                    key: const ValueKey('sync-dialog-error'),
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
            child: Text(l.commonCancel),
          ),
          FilledButton(
            key: const ValueKey('sync-passphrase-submit'),
            onPressed: _busy ? null : _submit,
            child: _busy
                ? Semantics(
                    label: l.syncPleaseWait,
                    child: const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : Text(widget.confirmLabel),
          ),
        ],
      ),
    );
  }
}

/// Unlocks E2E with the passphrase or (toggle) the recovery code. A wrong
/// secret keeps the dialog open with the error below the field.
class UnlockDialog extends StatefulWidget {
  const UnlockDialog({
    super.key,
    required this.action,
    this.alreadyEncrypted = false,
    this.webKeyRetention,
  });

  /// Runs with the secret and the chosen retention ([webKeyRetention], or
  /// [WebKeyRetention.standard] when not shown).
  final Future<SyncAccountState> Function(
    String secret,
    WebKeyRetention webKeyRetention,
  )
  action;

  /// Web: non-null shows how long the browser remembers the key, starting
  /// with this choice.
  final WebKeyRetention? webKeyRetention;

  /// Shown right after turning sync on: the server already had encryption.
  final bool alreadyEncrypted;

  @override
  State<UnlockDialog> createState() => _UnlockDialogState();
}

class _UnlockDialogState extends State<UnlockDialog> {
  final _field = TextEditingController();
  late var _retention = widget.webKeyRetention ?? WebKeyRetention.standard;
  var _recovery = false;
  var _obscure = true;
  var _busy = false;

  // Errors are kept untranslated and translated in [build].
  String Function(AppLocalizations l)? _fieldError;
  String Function(AppLocalizations l)? _error;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final secret = _field.text.trim();
    if (secret.isEmpty) {
      setState(
        () => _fieldError = _recovery
            ? (l) => l.syncEnterYourRecoveryCode
            : (l) => l.syncEnterYourPassphrase,
      );
      return;
    }
    setState(() {
      _busy = true;
      _fieldError = null;
      _error = null;
    });
    try {
      final state = await widget.action(
        _recovery ? secret : _field.text,
        _retention,
      );
      if (mounted) Navigator.of(context).pop((value: state));
    } on SyncException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        String message(AppLocalizations l) => syncMessageText(l, e.message);
        if (e.wrongSecret) {
          _fieldError = message;
        } else {
          _error = message;
        }
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = (l) => syncErrorText(l, e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final error = _error?.call(l);
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        key: const ValueKey('sync-unlock-dialog'),
        title: Text(l.syncUnlockTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.alreadyEncrypted
                    ? l.syncUnlockAlreadyEncrypted
                    : _recovery
                    ? l.syncUnlockRecoveryIntro
                    : l.syncUnlockIntro,
              ),
              const SizedBox(height: 16),
              TextField(
                key: const ValueKey('sync-unlock-field'),
                controller: _field,
                obscureText: !_recovery && _obscure,
                enabled: !_busy,
                autofocus: true,
                autocorrect: false,
                enableSuggestions: false,
                style: _recovery
                    ? const TextStyle(fontFamily: 'monospace')
                    : null,
                textCapitalization: _recovery
                    ? TextCapitalization.characters
                    : TextCapitalization.none,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: _recovery ? l.syncRecoveryCode : l.syncPassphrase,
                  errorText: _fieldError?.call(l),
                  errorMaxLines: 3,
                  suffixIcon: _recovery
                      ? null
                      : IconButton(
                          tooltip: _obscure
                              ? l.syncShowPassphrase
                              : l.syncHidePassphrase,
                          icon: Icon(
                            _obscure ? Icons.visibility : Icons.visibility_off,
                          ),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  key: const ValueKey('sync-unlock-toggle'),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                          _recovery = !_recovery;
                          _field.clear();
                          _fieldError = null;
                        }),
                  child: Text(
                    _recovery ? l.syncUsePassphrase : l.syncUseRecoveryCode,
                  ),
                ),
              ),
              if (widget.webKeyRetention != null)
                WebKeyRetentionField(
                  value: _retention,
                  onChanged: _busy
                      ? null
                      : (v) => setState(() => _retention = v),
                ),
              if (error != null)
                Text(
                  error,
                  key: const ValueKey('sync-dialog-error'),
                  style: TextStyle(color: theme.colorScheme.error),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
            child: Text(l.commonCancel),
          ),
          FilledButton(
            key: const ValueKey('sync-unlock-submit'),
            onPressed: _busy ? null : _submit,
            child: _busy
                ? Semantics(
                    label: l.syncPleaseWait,
                    child: const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : Text(l.syncUnlock),
          ),
        ],
      ),
    );
  }
}

/// The recovery code, shown once. "Done" needs the "I saved it" tick.
class RecoveryCodeDialog extends StatefulWidget {
  const RecoveryCodeDialog({super.key, required this.code});
  final String code;

  @override
  State<RecoveryCodeDialog> createState() => _RecoveryCodeDialogState();
}

class _RecoveryCodeDialogState extends State<RecoveryCodeDialog> {
  var _saved = false;
  var _copied = false;

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    if (mounted) setState(() => _copied = true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    return PopScope(
      canPop: _saved,
      child: AlertDialog(
        key: const ValueKey('sync-recovery-dialog'),
        title: Text(l.syncRecoveryTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.syncRecoveryIntro),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: SelectableText(
                        widget.code,
                        key: const ValueKey('sync-recovery-code'),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontFamily: 'monospace',
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('sync-recovery-copy'),
                      tooltip: _copied ? l.syncCopied : l.syncCopyRecovery,
                      icon: Icon(_copied ? Icons.check : Icons.copy),
                      onPressed: _copy,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l.syncRecoveryOnce,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
              CheckboxListTile(
                key: const ValueKey('sync-recovery-saved'),
                contentPadding: EdgeInsets.zero,
                value: _saved,
                onChanged: (v) => setState(() => _saved = v ?? false),
                title: Text(l.syncRecoverySaved),
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            key: const ValueKey('sync-recovery-done'),
            onPressed: _saved ? () => Navigator.of(context).pop(true) : null,
            child: Text(l.commonDone),
          ),
        ],
      ),
    );
  }
}

/// Web version: how long the browser remembers the encryption key
/// ([WebKeyRetention]), with a short explanation. [onChanged] null:
/// disabled.
class WebKeyRetentionField extends StatelessWidget {
  const WebKeyRetentionField({
    super.key = const ValueKey('sync-key-retention'),
    required this.value,
    required this.onChanged,
  });

  final WebKeyRetention value;
  final ValueChanged<WebKeyRetention>? onChanged;

  @override
  Widget build(BuildContext context) {
    final change = onChanged;
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: DropdownButtonFormField<WebKeyRetention>(
        // Rebuilt with the new value when it changes elsewhere.
        key: ValueKey('sync-key-retention-${value.name}'),
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: l.syncKeyRetentionLabel,
          border: const OutlineInputBorder(),
          helperText: l.syncKeyRetentionHelp,
          helperMaxLines: 4,
        ),
        items: [
          for (final r in WebKeyRetention.values)
            DropdownMenuItem(
              value: r,
              child: Text(r.labelOf(l), overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: change == null
            ? null
            : (v) {
                if (v != null && v != value) change(v);
              },
      ),
    );
  }
}
