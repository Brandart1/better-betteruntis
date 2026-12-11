import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/models.dart';
import '../../core/providers.dart';
import '../../l10n/l10n.dart';
import '../../sync/sync_controller.dart';
import 'sync_dialogs.dart';
import 'sync_messages.dart';

/// Drawer → "Sync": optional sync of the user's lesson notes (custom exams,
/// lesson details) through the BetterBetterUntis server, per account.
class SyncScreen extends ConsumerWidget {
  const SyncScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(accountsProvider);
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.syncTitle)),
      body: switch (accounts) {
        AsyncData(value: final list) when list.isEmpty => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l.syncLogInFirst),
          ),
        ),
        AsyncData(value: final list) => ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Text(l.syncIntro),
            ),
            for (final a in list)
              SyncAccountSection(
                key: ValueKey('sync-account-${a.id}'),
                account: a,
                showHeader: list.length > 1,
              ),
          ],
        ),
        AsyncError(:final error) => Center(child: Text('$error')),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

/// Sync status and actions for one account.
class SyncAccountSection extends ConsumerStatefulWidget {
  const SyncAccountSection({
    super.key,
    required this.account,
    this.showHeader = false,
  });

  final Account account;

  /// Shows the account's name (only when there are several accounts).
  final bool showHeader;

  @override
  ConsumerState<SyncAccountSection> createState() => _SyncAccountSectionState();
}

class _SyncAccountSectionState extends ConsumerState<SyncAccountSection> {
  /// "Sync now" is running (in addition to the engine's own flag).
  var _syncing = false;

  String get _id => widget.account.id;
  SyncController get _sync => ref.read(syncControllerProvider.notifier);
  AppLocalizations get _l => context.l10n;

  Future<void> _syncNow() async {
    final messenger = ScaffoldMessenger.of(context);
    final l = _l;
    setState(() => _syncing = true);
    try {
      await _sync.syncNow(_id);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(syncErrorText(l, e))));
    } finally {
      if (mounted) setState(() => _syncing = false);
    }
  }

  Future<void> _turnOff() async {
    final ok = await confirmSync(
      context,
      title: _l.syncTurnOffTitle,
      body: _l.syncTurnOffBody,
      confirmLabel: _l.syncTurnOffConfirm,
      destructive: true,
    );
    if (!ok || !mounted) return;
    final done = await runSyncAction(
      context,
      title: _l.syncTurningOff,
      action: () => _sync.disable(_id),
    );
    if (done != null && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_l.syncTurnedOff)));
    }
  }

  Future<void> _turnOnE2e() async {
    final root = Navigator.of(context, rootNavigator: true);
    // Kept: this section may be gone when the code is confirmed.
    final sync = _sync;
    final id = _id;
    final done = await showDialog<SyncDone<SyncEnableResult>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PassphraseDialog<SyncEnableResult>(
        title: _l.syncE2eTurnOn,
        intro: _l.syncE2eOnIntro,
        confirmLabel: _l.syncE2eOnConfirm,
        offerRecoveryCode: true,
        offerWebKeyRetention: _sync.webKeyChoice,
        action: (pass, recovery, retention) => _sync.enableE2e(
          _id,
          pass,
          withRecoveryCode: recovery,
          webKeyRetention: _sync.webKeyChoice ? retention : null,
        ),
      ),
    );
    final code = done?.value.recoveryCode;
    if (code != null && root.mounted) {
      await showRecoveryCode(
        root.context,
        code,
        onSaved: () => sync.acknowledgeRecoveryCode(id),
      );
    }
  }

  Future<void> _changePassphrase() => showDialog<SyncDone<void>>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PassphraseDialog<void>(
      title: _l.syncChangePassphrase,
      intro: _l.syncChangePassphraseIntro,
      confirmLabel: _l.syncChangePassphraseConfirm,
      action: (pass, _, _) => _sync.changePassphrase(_id, pass),
    ),
  );

  Future<void> _newRecoveryCode() async {
    // Only replacing an existing code needs a confirmation.
    if (ref
        .read(syncControllerProvider.notifier)
        .stateOf(_id)
        .hasRecoveryCode) {
      final ok = await confirmSync(
        context,
        title: _l.syncNewRecoveryTitle,
        body: _l.syncNewRecoveryBody,
        confirmLabel: _l.syncNewRecoveryConfirm,
      );
      if (!ok || !mounted) return;
    }
    final root = Navigator.of(context, rootNavigator: true);
    final sync = _sync;
    final id = _id;
    final done = await runSyncAction(
      context,
      title: _l.syncCreatingRecovery,
      action: () => _sync.regenerateRecoveryCode(_id),
    );
    if (done != null && root.mounted) {
      await showRecoveryCode(
        root.context,
        done.value,
        onSaved: () => sync.acknowledgeRecoveryCode(id),
      );
    }
  }

  Future<void> _forget() async {
    final ok = await confirmSync(
      context,
      title: _l.syncForgetTitle,
      body: _l.syncForgetBody,
      confirmLabel: _l.syncForgetConfirm,
    );
    if (!ok || !mounted) return;
    await runSyncAction(
      context,
      title: _l.syncForgetting,
      action: () => _sync.signOutDevice(_id),
    );
  }

  /// Web: changes how long the browser remembers the key.
  /// Bumped when changing the retention fails, so the dropdown (which only
  /// reads its initial value) shows the stored choice again.
  var _retentionReset = 0;

  Future<void> _setRetention(WebKeyRetention r) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = _l;
    try {
      await _sync.setWebKeyRetention(_id, r);
    } catch (e) {
      if (mounted) setState(() => _retentionReset++);
      messenger.showSnackBar(SnackBar(content: Text(syncErrorText(l, e))));
    }
  }

  Future<void> _turnOffE2e() async {
    final ok = await confirmSync(
      context,
      title: _l.syncE2eOffTitle,
      body: _l.syncE2eOffBody,
      confirmLabel: _l.syncE2eTurnOff,
      destructive: true,
    );
    if (!ok || !mounted) return;
    await runSyncAction(
      context,
      title: _l.syncTurningOffE2e,
      action: () => _sync.disableE2e(_id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(
      syncControllerProvider.select(
        (m) => m[_id] ?? SyncAccountState(accountId: _id),
      ),
    );
    final theme = Theme.of(context);
    final a = widget.account;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.showHeader)
            Semantics(
              header: true,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  '${a.label} · ${a.school.displayName}',
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ),
          Card.outlined(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: switch (s.phase) {
                  _ when a.anonymous => _anonymous(),
                  SyncPhase.off when !_sync.available => _unavailable(),
                  SyncPhase.off when _otherAccountSyncs() =>
                    _webSecondAccount(),
                  SyncPhase.off => _off(),
                  SyncPhase.on => _on(s),
                  SyncPhase.locked => _locked(s),
                  SyncPhase.signedOut => _signedOut(s),
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _status(IconData icon, String title, {Color? color}) => Row(
    children: [
      Icon(icon, color: color),
      const SizedBox(width: 12),
      Expanded(
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      ),
    ],
  );

  Widget _buttons(List<Widget> children) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Wrap(spacing: 8, runSpacing: 8, children: children),
  );

  Widget _turnOffButton() {
    final scheme = Theme.of(context).colorScheme;
    return OutlinedButton.icon(
      key: const ValueKey('sync-turn-off'),
      style: OutlinedButton.styleFrom(
        foregroundColor: scheme.error,
        side: BorderSide(color: scheme.error),
      ),
      icon: const Icon(Icons.cloud_off),
      label: Text(_l.syncTurnOff),
      onPressed: _turnOff,
    );
  }

  Widget? _errorText(SyncAccountState s) => s.error == null
      ? null
      : Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            syncMessageText(_l, s.error!),
            key: const ValueKey('sync-error'),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        );

  List<Widget> _unavailable() => [
    _status(Icons.cloud_off, _l.syncUnavailableTitle),
    const SizedBox(height: 8),
    Text(_l.syncUnavailableBody, key: const ValueKey('sync-unavailable')),
  ];

  /// Anonymous (public timetable) accounts never sync.
  List<Widget> _anonymous() => [
    _status(Icons.cloud_off, _l.syncAnonymousTitle),
    const SizedBox(height: 8),
    Text(_l.syncAnonymousBody, key: const ValueKey('sync-anonymous')),
  ];

  /// Web version: another account already syncs (one browser cookie).
  /// Leftover state of an anonymous account doesn't count (it never syncs).
  bool _otherAccountSyncs() {
    if (!_sync.singleAccountOnly) return false;
    final anonymous = {
      for (final a in ref.watch(accountsProvider).value ?? const <Account>[])
        if (a.anonymous) a.id,
    };
    return ref
        .watch(syncControllerProvider)
        .values
        .any(
          (o) =>
              o.accountId != _id &&
              o.enabled &&
              !anonymous.contains(o.accountId),
        );
  }

  List<Widget> _webSecondAccount() => [
    _status(Icons.cloud_off, _l.syncIsOff),
    const SizedBox(height: 8),
    Text(
      _l.syncWebSingleAccountBody,
      key: const ValueKey('sync-web-single-account'),
    ),
    _buttons([
      OutlinedButton.icon(
        key: const ValueKey('sync-get-apps'),
        icon: const Icon(Icons.open_in_new),
        label: Text(_l.syncGetApps),
        onPressed: () => launchUrl(
          Uri.parse(kLatestReleaseUrl),
          mode: LaunchMode.externalApplication,
        ),
      ),
    ]),
  ];

  List<Widget> _off() => [
    _status(Icons.cloud_outlined, _l.syncIsOff),
    const SizedBox(height: 8),
    Text(_l.syncOffBody),
    _buttons([
      FilledButton.icon(
        key: const ValueKey('sync-turn-on'),
        icon: const Icon(Icons.cloud_upload_outlined),
        label: Text(_l.syncTurnOn),
        onPressed: () => turnOnSync(context, _sync, _id),
      ),
    ]),
  ];

  List<Widget> _on(SyncAccountState s) {
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final busy = _syncing || s.syncing;
    final last = s.lastSync;
    final l = _l;
    return [
      _status(Icons.cloud_done_outlined, l.syncIsOn),
      const SizedBox(height: 12),
      if (s.identity case final id?) ...[
        Text(l.syncAccountLabel, style: theme.textTheme.labelLarge),
        SelectableText(id.toString(), key: const ValueKey('sync-identity')),
        Text(l.syncAccountHint, style: small),
        const SizedBox(height: 12),
      ],
      if (busy)
        Semantics(
          liveRegion: true,
          child: Row(
            key: const ValueKey('sync-progress-inline'),
            children: [
              const SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(l.syncSyncing)),
            ],
          ),
        )
      else
        Text(
          last == null
              ? l.syncNotYet
              : l.syncLastSync(DateFormat.yMd().add_Hm().format(last)),
          key: const ValueKey('sync-last'),
        ),
      ?_errorText(s),
      _buttons([
        FilledButton.tonalIcon(
          key: const ValueKey('sync-now'),
          icon: const Icon(Icons.sync),
          label: Text(l.syncNow),
          onPressed: busy ? null : _syncNow,
        ),
      ]),
      const Divider(height: 32),
      _status(
        s.e2e ? Icons.lock_outline : Icons.lock_open,
        s.e2e ? l.syncE2eIsOn : l.syncE2eIsOff,
      ),
      const SizedBox(height: 8),
      Text(s.e2e ? l.syncE2eOnInfo : l.syncE2eOffInfo),
      if (s.e2e && _sync.webKeyChoice) ...[
        const SizedBox(height: 8),
        KeyedSubtree(
          key: ValueKey('${s.webKeyRetention.name}-$_retentionReset'),
          child: WebKeyRetentionField(
            value: s.webKeyRetention,
            onChanged: _setRetention,
          ),
        ),
      ],
      _buttons(
        s.e2e
            ? [
                OutlinedButton(
                  key: const ValueKey('sync-change-passphrase'),
                  onPressed: _changePassphrase,
                  child: Text(l.syncChangePassphrase),
                ),
                OutlinedButton(
                  key: const ValueKey('sync-new-recovery'),
                  onPressed: _newRecoveryCode,
                  child: Text(
                    s.hasRecoveryCode
                        ? l.syncNewRecoveryCode
                        : l.syncCreateRecoveryCode,
                  ),
                ),
                TextButton(
                  key: const ValueKey('sync-e2e-off'),
                  onPressed: _turnOffE2e,
                  child: Text(l.syncE2eTurnOff),
                ),
              ]
            : [
                OutlinedButton.icon(
                  key: const ValueKey('sync-e2e-on'),
                  icon: const Icon(Icons.lock_outline),
                  // A setup started on this device finishes at the next
                  // sync; a second one can't be started meanwhile.
                  label: Text(
                    s.e2eSetupPending ? l.syncTurningOnE2e : l.syncE2eTurnOn,
                  ),
                  onPressed: s.e2eSetupPending ? null : _turnOnE2e,
                ),
              ],
      ),
      const Divider(height: 32),
      Text(l.syncTurnOffHint, style: small),
      _buttons([_turnOffButton()]),
    ];
  }

  List<Widget> _locked(SyncAccountState s) {
    final theme = Theme.of(context);
    final l = _l;
    return [
      _status(Icons.lock_outline, l.syncLockedTitle),
      const SizedBox(height: 8),
      Text(l.syncLockedBody),
      if (s.identity case final id?)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(l.syncAccountId('$id'), style: theme.textTheme.bodySmall),
        ),
      ?_errorText(s),
      _buttons([
        FilledButton.icon(
          key: const ValueKey('sync-unlock'),
          icon: const Icon(Icons.key),
          label: Text(l.syncEnterPassphrase),
          onPressed: () => unlockSync(context, _sync, _id),
        ),
      ]),
      const Divider(height: 32),
      Text(l.syncLockedHelp, style: theme.textTheme.bodySmall),
      _buttons([_turnOffButton()]),
    ];
  }

  List<Widget> _signedOut(SyncAccountState s) => [
    _status(
      Icons.cloud_off,
      _l.syncStoppedTitle,
      color: Theme.of(context).colorScheme.error,
    ),
    const SizedBox(height: 8),
    Text(_l.syncStoppedBody),
    ?_errorText(s),
    _buttons([
      FilledButton.icon(
        key: const ValueKey('sync-turn-on-again'),
        icon: const Icon(Icons.cloud_upload_outlined),
        label: Text(_l.syncTurnOnAgain),
        onPressed: () => turnOnSync(context, _sync, _id),
      ),
      OutlinedButton.icon(
        key: const ValueKey('sync-forget'),
        icon: const Icon(Icons.phonelink_erase),
        label: Text(_l.syncForgetButton),
        onPressed: _forget,
      ),
    ]),
  ];
}
