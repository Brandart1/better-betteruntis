import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models.dart';
import '../../core/providers.dart';
import '../../sync/sync_controller.dart';
import '../../l10n/l10n.dart';
import 'account_avatar.dart';

/// Returns [a] with [profileName] set, or cleared when null/empty.
/// (Account.copyWith can't clear a field.)
Account withProfileName(Account a, String? profileName) {
  final p = profileName?.trim();
  return Account(
    id: a.id,
    school: a.school,
    username: a.username,
    anonymous: a.anonymous,
    displayName: a.displayName,
    profileName: (p?.isEmpty ?? true) ? null : p,
    elementType: a.elementType,
    elementId: a.elementId,
    klassenIds: a.klassenIds,
    rights: a.rights,
    masterDataTimestamp: a.masterDataTimestamp,
    hostOverride: a.hostOverride,
    children: a.children,
    selectedChildId: a.selectedChildId,
  );
}

String _schoolKey(School s) =>
    '${s.loginName.toLowerCase()}@${s.host.toLowerCase()}';

/// Secondary line under an account's label.
String accountSubtitle(Account a, AppLocalizations l) {
  if (a.anonymous) return l.accountsPublicTimetable;
  final hasProfile = a.profileName?.trim().isNotEmpty ?? false;
  return hasProfile ? '${a.displayName} · ${a.username}' : a.username;
}

/// Accounts grouped by school, with the active one checked. Tapping an
/// account makes it active; the trailing menu renames or deletes it.
class AccountsList extends ConsumerWidget {
  const AccountsList({super.key, this.onSelected, this.empty});

  /// Called after an account was made active (e.g. to close the sheet).
  final ValueChanged<Account>? onSelected;

  /// Shown when there are no accounts.
  final Widget? empty;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(accountsProvider);
    final activeId = ref.watch(activeAccountProvider).value?.id;
    return accounts.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          context.l10n.accountsLoadFailed,
          textAlign: TextAlign.center,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ),
      data: (list) {
        if (list.isEmpty) return empty ?? const SizedBox.shrink();
        final groups = groupBy(list, (Account a) => _schoolKey(a.school));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final group in groups.values) ...[
              _SchoolHeader(school: group.first.school),
              for (final a in group)
                _AccountTile(
                  account: a,
                  active: a.id == activeId,
                  onTap: () async {
                    await ref.read(accountRepositoryProvider).setActive(a.id);
                    onSelected?.call(a);
                  },
                ),
            ],
          ],
        );
      },
    );
  }
}

class _SchoolHeader extends StatelessWidget {
  const _SchoolHeader({required this.school});
  final School school;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Row(
        children: [
          Icon(
            Icons.school_outlined,
            size: 18,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              school.displayName,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _Action { rename, delete }

class _AccountTile extends ConsumerWidget {
  const _AccountTile({
    required this.account,
    required this.active,
    required this.onTap,
  });

  final Account account;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final l = context.l10n;
    return ListTile(
      key: ValueKey('account-${account.id}'),
      selected: active,
      selectedTileColor: scheme.secondaryContainer.withValues(alpha: 0.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      onTap: onTap,
      leading: AccountAvatar(account: account),
      title: Text(account.label, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${accountSubtitle(account, l)}\n${account.school.displayName}',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      isThreeLine: true,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (active)
            Icon(
              Icons.check_circle_rounded,
              color: scheme.primary,
              semanticLabel: l.accountsActive,
            ),
          PopupMenuButton<_Action>(
            tooltip: l.accountsOptions,
            onSelected: (action) => switch (action) {
              _Action.rename => renameAccount(context, ref, account),
              _Action.delete => confirmDeleteAccount(context, ref, account),
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _Action.rename,
                child: ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: Text(l.accountsRename),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                value: _Action.delete,
                child: ListTile(
                  leading: const Icon(Icons.delete_outline_rounded),
                  title: Text(l.accountsRemove),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Prompts for a new profile name and saves it. Empty resets to the
/// display name.
Future<void> renameAccount(
  BuildContext context,
  WidgetRef ref,
  Account account,
) async {
  final repo = ref.read(accountRepositoryProvider);
  final name = await showDialog<String>(
    context: context,
    builder: (_) => _RenameDialog(account: account),
  );
  if (name == null) return;
  await repo.update(withProfileName(account, name));
}

/// Asks for confirmation, then deletes the account. Returns true if deleted.
Future<bool> confirmDeleteAccount(
  BuildContext context,
  WidgetRef ref,
  Account account,
) async {
  final repo = ref.read(accountRepositoryProvider);
  final sync = ref.read(syncControllerProvider.notifier);
  final syncing = sync.stateOf(account.id).enabled;
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) {
      final scheme = Theme.of(context).colorScheme;
      final l = context.l10n;
      return AlertDialog(
        icon: const Icon(Icons.person_remove_outlined),
        title: Text(l.accountsRemoveTitle),
        content: Text(
          [
            l.accountsRemoveBody(account.label, account.school.displayName),
            if (syncing) l.accountsRemoveSyncNote,
          ].join('\n\n'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.accountsRemove),
          ),
        ],
      );
    },
  );
  if (ok != true) return false;
  if (syncing) {
    // Ends this device's sync session and forgets its secrets (server data
    // stays, see the dialog).
    try {
      await sync.signOutDevice(account.id);
    } catch (_) {}
  }
  await repo.delete(account.id);
  // Last account gone: back to the welcome screen (the router's redirect
  // may do this too; going twice is harmless).
  final remaining = await repo.watchAccounts().first.timeout(
    const Duration(seconds: 2),
    onTimeout: () => const [],
  );
  if (remaining.isEmpty && context.mounted) {
    GoRouter.maybeOf(context)?.go('/login');
  }
  return true;
}

class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.account});
  final Account account;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _ctrl = TextEditingController(text: widget.account.profileName);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(context.l10n.accountsRenameTitle),
    content: TextField(
      key: const ValueKey('renameField'),
      controller: _ctrl,
      autofocus: true,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: context.l10n.accountsProfileName,
        hintText: widget.account.displayName,
        helperMaxLines: 3,
        helperText: context.l10n.accountsRenameHelper(
          widget.account.displayName,
        ),
        border: const OutlineInputBorder(),
      ),
      onSubmitted: (v) => Navigator.pop(context, v),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.commonCancel),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _ctrl.text),
        child: Text(context.l10n.accountsSave),
      ),
    ],
  );
}
