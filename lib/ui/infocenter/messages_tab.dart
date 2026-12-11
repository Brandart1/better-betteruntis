import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/info.dart';
import '../../core/interfaces.dart';
import '../../core/messaging.dart';
import '../../core/models.dart';
import '../../core/providers.dart';
import '../../l10n/l10n.dart';
import '../timetable/timetable_utils.dart';
import 'html_text.dart';
import 'info_common.dart';
import 'info_providers.dart';
import 'message_compose_screen.dart';

/// Day shown in the "Today" section (session-scoped offset from today).
final motdDayOffsetProvider = NotifierProvider<SessionValue<int>, int>(
  () => SessionValue(0),
);

/// Messages of the day (with day stepping) and, for non-anonymous accounts,
/// the inbox.
class MessagesTab extends ConsumerWidget {
  const MessagesTab({super.key, required this.account});
  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final offset = ref.watch(motdDayOffsetProvider);
    final day = addDays(dateOnly(now), offset);
    final motdQ = InfoQuery(account, start: day);
    final inboxQ = InfoQuery(account);
    final motdP = messagesOfDayProvider(motdQ);
    final inboxP = inboxProvider(inboxQ);
    final motd = ref.watch(motdP);
    final showInbox = !account.anonymous;
    final inbox = showInbox ? ref.watch(inboxP) : null;

    Future<void> refresh() => Future.wait([
      forceRefresh(ref, #motd, motdP, motdQ),
      if (showInbox) forceRefresh(ref, #inbox, inboxP, inboxQ),
    ]);

    final perms = showInbox
        ? watchMessagePermissions(ref, account)
        : MessagePermissions.none;

    final motdStatus = InfoStatus.of(motd);
    final inboxStatus = inbox == null ? null : InfoStatus.of(inbox);
    final dayLabel = formatDay(context, day, now);
    final l = context.l10n;

    return InfoFrame(
      statuses: [motdStatus, ?inboxStatus],
      onRefresh: refresh,
      slivers: [
        SliverToBoxAdapter(
          child: InfoSectionHeader(
            offset == 0 ? l.infocenterToday : dayLabel,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (offset != 0)
                  TextButton(
                    onPressed: () =>
                        ref.read(motdDayOffsetProvider.notifier).set(0),
                    child: Text(l.infocenterToday),
                  ),
                IconButton(
                  tooltip: l.infocenterPreviousDay,
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () =>
                      ref.read(motdDayOffsetProvider.notifier).set(offset - 1),
                ),
                IconButton(
                  tooltip: l.infocenterNextDay,
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () =>
                      ref.read(motdDayOffsetProvider.notifier).set(offset + 1),
                ),
              ],
            ),
          ),
        ),
        ..._section<List<Message>>(
          context,
          value: motd,
          errorText: l.infocenterMotdLoadFailed,
          onRetry: () => forceRefresh(ref, #motd, motdP, motdQ),
          empty: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
            child: Text(
              offset == 0
                  ? l.infocenterNoMessagesToday
                  : l.infocenterNoMessagesOnDay,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          build: (list) => [
            SliverList.list(
              children: [for (final m in list) MessageOfDayCard(message: m)],
            ),
          ],
        ),
        if (inbox != null) ...[
          SliverToBoxAdapter(
            child: InfoSectionHeader(
              l.infocenterInbox,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (perms.hasSentBox)
                    IconButton(
                      key: const ValueKey('inbox-sent'),
                      tooltip: l.teacherSentMessages,
                      icon: const Icon(Icons.outbox_outlined),
                      onPressed: () => context.push('/info/messages/sent'),
                    ),
                  if (perms.canCompose)
                    IconButton(
                      key: const ValueKey('inbox-compose'),
                      tooltip: l.teacherNewMessage,
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => context.push('/info/messages/new'),
                    ),
                ],
              ),
            ),
          ),
          ..._section<List<InboxMessage>>(
            context,
            value: inbox,
            errorText: l.infocenterInboxLoadFailed,
            onRetry: () => forceRefresh(ref, #inbox, inboxP, inboxQ),
            empty: InfoEmptyState(
              icon: Icons.inbox_outlined,
              title: l.infocenterInboxEmpty,
            ),
            build: (list) {
              final sorted = [...list]
                ..sort(
                  (a, b) => (b.sentAt ?? DateTime(0)).compareTo(
                    a.sentAt ?? DateTime(0),
                  ),
                );
              return [
                SliverList.separated(
                  itemCount: sorted.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: 1, indent: 56),
                  itemBuilder: (context, i) =>
                      InboxTile(message: sorted[i], now: now),
                ),
              ];
            },
          ),
        ],
      ],
    );
  }

  /// Inline loading / error / empty / content slivers of one section.
  List<Widget> _section<T extends List<Object?>>(
    BuildContext context, {
    required AsyncValue<Cached<T>> value,
    required String errorText,
    required VoidCallback onRetry,
    required Widget empty,
    required List<Widget> Function(T data) build,
  }) {
    final status = InfoStatus.of(value);
    final data = value.value?.data;
    if (data == null) {
      if (status.failed) {
        return [
          SliverToBoxAdapter(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              leading: Icon(
                Icons.error_outline,
                color: Theme.of(context).colorScheme.error,
              ),
              title: Text(errorText),
              subtitle: Text(describeInfoError(context.l10n, status.error)),
              trailing: TextButton(
                onPressed: onRetry,
                child: Text(context.l10n.infocenterRetry),
              ),
            ),
          ),
        ];
      }
      return const [
        SliverToBoxAdapter(child: InfoSkeleton(count: 2, shrinkWrap: true)),
      ];
    }
    if (data.isEmpty) return [SliverToBoxAdapter(child: empty)];
    return build(data);
  }
}

/// Expandable card for one message of the day.
class MessageOfDayCard extends ConsumerStatefulWidget {
  const MessageOfDayCard({super.key, required this.message});
  final Message message;

  @override
  ConsumerState<MessageOfDayCard> createState() => _MessageOfDayCardState();
}

class _MessageOfDayCardState extends ConsumerState<MessageOfDayCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final m = widget.message;
    final theme = Theme.of(context);
    final preview = htmlToPlainText(m.bodyHtml).replaceAll('\n', ' ');
    return Card.filled(
      margin: const EdgeInsets.symmetric(vertical: 4),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() => _expanded = !_expanded),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      m.subject.isEmpty
                          ? context.l10n.infocenterMessage
                          : m.subject,
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  if (m.attachments.isNotEmpty)
                    const Padding(
                      padding: EdgeInsets.only(left: 8),
                      child: Icon(Icons.attach_file, size: 18),
                    ),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(Icons.expand_more),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              if (!_expanded)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    preview,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else ...[
                Padding(
                  padding: const EdgeInsets.only(right: 8, top: 4),
                  child: HtmlBody(
                    m.bodyHtml,
                    onLinkTap: (href) => openLink(context, ref, href),
                  ),
                ),
                AttachmentList(m.attachments),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class InboxTile extends StatelessWidget {
  const InboxTile({super.key, required this.message, required this.now});
  final InboxMessage message;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final m = message;
    final theme = Theme.of(context);
    final unread = !m.isRead;
    final weight = unread ? FontWeight.bold : null;
    final l = context.l10n;
    return ListTile(
      key: ValueKey('inbox-${m.id}'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: SizedBox(
        width: 40,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CircleAvatar(
              backgroundColor: theme.colorScheme.secondaryContainer,
              child: Text(
                m.sender.isEmpty
                    ? '?'
                    : m.sender.characters.first.toUpperCase(),
                style: TextStyle(color: theme.colorScheme.onSecondaryContainer),
              ),
            ),
            if (unread)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  key: const ValueKey('unread-dot'),
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: theme.colorScheme.surface,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      title: Row(
        children: [
          Expanded(
            child: Text(
              m.sender.isEmpty ? l.infocenterUnknownSender : m.sender,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontWeight: weight),
            ),
          ),
          if (m.hasAttachments)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Icon(
                Icons.attach_file,
                size: 16,
                semanticLabel: l.infocenterHasAttachments,
              ),
            ),
          Text(
            formatRelativeDate(context, m.sentAt, now),
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: weight,
              color: unread
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            m.subject.isEmpty ? l.infocenterNoSubject : m.subject,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: weight,
              color: unread ? theme.colorScheme.onSurface : null,
            ),
          ),
          if (m.preview.isNotEmpty)
            Text(m.preview, maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
      onTap: () => context.push('/info/message/${m.id}'),
    );
  }
}

/// `/info/message/:id`: full inbox message.
class MessageDetailScreen extends ConsumerWidget {
  const MessageDetailScreen({super.key, required this.messageId});
  final int messageId;

  Future<void> _confirmRead(
    BuildContext context,
    WidgetRef ref,
    Account account,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    try {
      await ref
          .read(messagingRepositoryProvider)
          .confirmRead(account, messageId);
      ref.invalidate(inboxMessageProvider((account, messageId)));
      messenger.showSnackBar(
        SnackBar(content: Text(l.teacherReadConfirmationSent)),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(l.teacherCouldNotConfirm(describeInfoError(l, e))),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(activeAccountProvider).value;
    final theme = Theme.of(context);
    final perms = watchMessagePermissions(ref, account);
    InboxMessageDetail? loaded;
    final l = context.l10n;
    Widget body;
    if (account == null) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      final p = inboxMessageProvider((account, messageId));
      final detail = ref.watch(p);
      loaded = detail.value;
      body = switch (detail) {
        AsyncValue(value: final d?) => CenteredScrollView(
          slivers: [
            SliverList.list(
              children: [
                SelectableText(
                  d.subject.isEmpty ? l.infocenterNoSubject : d.subject,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        d.sender.isEmpty ? l.infocenterUnknownSender : d.sender,
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    if (d.sentAt != null)
                      Text(
                        dateFormat(
                          context,
                          l.infocenterPatternDayStamp,
                        ).format(d.sentAt!),
                        style: theme.textTheme.bodySmall,
                      ),
                  ],
                ),
                if (d.confirmationRequested)
                  Card.filled(
                    key: const ValueKey('message-confirmation-card'),
                    margin: const EdgeInsets.only(top: 12),
                    color: theme.colorScheme.secondaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.teacherConfirmReadingRequest),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: TextButton(
                              key: const ValueKey('message-confirm-read'),
                              onPressed: () =>
                                  _confirmRead(context, ref, account),
                              child: Text(l.teacherConfirmReading),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (d.confirmedAt != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      l.teacherConfirmedReadingOn(
                        dateFormat(
                          context,
                          l.infocenterPatternStamp,
                        ).format(d.confirmedAt!),
                      ),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                const Divider(height: 32),
                HtmlBody(
                  d.bodyHtml,
                  style: theme.textTheme.bodyLarge,
                  onLinkTap: (href) => openLink(context, ref, href),
                ),
                if (d.attachments.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  InfoSectionHeader(
                    l.infocenterAttachmentsCount(d.attachments.length),
                  ),
                  AttachmentList(d.attachments, dense: false),
                ],
              ],
            ),
          ],
        ),
        AsyncValue(error: final e?) => InfoErrorState(
          title: l.infocenterMessageLoadFailed,
          error: e,
          onRetry: () => ref.invalidate(p),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      };
    }
    final canReply =
        loaded != null &&
        perms.canReply &&
        loaded.replyAllowed &&
        !loaded.isRevoked;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.infocenterMessage),
        actions: [
          if (canReply)
            IconButton(
              key: const ValueKey('message-reply'),
              tooltip: l.teacherReply,
              icon: const Icon(Icons.reply),
              onPressed: () => context.push('/info/message/$messageId/reply'),
            ),
        ],
      ),
      body: body,
    );
  }
}
