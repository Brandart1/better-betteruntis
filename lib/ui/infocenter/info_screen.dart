import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import 'absence_report_screen.dart';
import 'absences_tab.dart';
import 'exams_tab.dart';
import 'homework_tab.dart';
import 'info_common.dart';
import 'info_providers.dart';
import 'message_compose_screen.dart';
import 'messages_tab.dart';
import 'office_hours_tab.dart';
import 'sent_messages_screen.dart';

/// Title, icon and route of each info screen (one drawer entry each).
extension InfoTabUi on InfoTab {
  String get label => switch (this) {
    InfoTab.messages => 'Messages',
    InfoTab.homework => 'Homework',
    InfoTab.exams => 'Exams',
    InfoTab.absences => 'Absences',
    InfoTab.officeHours => 'Office hours',
  };

  IconData get icon => switch (this) {
    InfoTab.messages => Icons.mail_outline,
    InfoTab.homework => Icons.assignment_outlined,
    InfoTab.exams => Icons.quiz_outlined,
    InfoTab.absences => Icons.event_busy_outlined,
    InfoTab.officeHours => Icons.support_agent_outlined,
  };

  /// Last path segment: `/info/<slug>`.
  String get slug => switch (this) {
    InfoTab.messages => 'messages',
    InfoTab.homework => 'homework',
    InfoTab.exams => 'exams',
    InfoTab.absences => 'absences',
    InfoTab.officeHours => 'office-hours',
  };

  String get route => '/info/$slug';
}

/// Routes of the info screens: `/info/messages`, `/info/homework`,
/// `/info/exams`, `/info/absences`, `/info/office-hours`, one message at
/// `/info/message/:id` (reply: `/info/message/:id/reply`), writing at
/// `/info/messages/new`, sent messages at `/info/messages/sent[/:id]`, and
/// `/info` (older links, notifications) redirecting to the messages.
List<RouteBase> infoRoutes() => [
  GoRoute(path: '/info', redirect: (_, _) => InfoTab.messages.route),
  for (final t in InfoTab.values)
    GoRoute(
      path: t.route,
      builder: (_, _) => InfoScreen(tab: t),
    ),
  GoRoute(
    path: '/info/message/:id',
    builder: (_, s) => MessageDetailScreen(messageId: _id(s)),
    routes: [
      GoRoute(
        path: 'reply',
        builder: (_, s) => ComposeMessageScreen(replyTo: _id(s)),
      ),
    ],
  ),
  GoRoute(
    path: '/info/messages/new',
    builder: (_, _) => const ComposeMessageScreen(),
  ),
  GoRoute(
    path: '/info/messages/sent',
    builder: (_, _) => const SentMessagesScreen(),
    routes: [
      GoRoute(
        path: ':id',
        builder: (_, s) => SentMessageDetailScreen(messageId: _id(s)),
      ),
    ],
  ),
];

int _id(GoRouterState s) => int.tryParse(s.pathParameters['id'] ?? '') ?? 0;

/// One info screen ([tab]) of the active account.
class InfoScreen extends ConsumerWidget {
  const InfoScreen({super.key, required this.tab});

  final InfoTab tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountAsync = ref.watch(activeAccountProvider);
    final account = accountAsync.value;
    if (account == null) {
      return Scaffold(
        appBar: AppBar(title: Text(tab.label)),
        body: accountAsync.isLoading
            ? const Center(child: CircularProgressIndicator())
            : const InfoEmptyState(
                icon: Icons.person_off_outlined,
                title: 'No account',
                message: 'Add an account to see its messages.',
              ),
      );
    }

    final title = account.anonymous && tab == InfoTab.messages
        ? 'Messages of the day'
        : tab.label;
    if (!visibleInfoTabs(account).contains(tab)) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: const InfoEmptyState(
          icon: Icons.block_outlined,
          title: 'Not available',
          message: "Your school doesn't offer this for your account.",
        ),
      );
    }

    final body = KeyedSubtree(
      key: ValueKey('info-tab-${tab.name}-${account.id}'),
      child: switch (tab) {
        InfoTab.messages => MessagesTab(account: account),
        InfoTab.homework => HomeworkTab(account: account),
        InfoTab.exams => ExamsTab(account: account),
        InfoTab.absences => AbsencesTab(account: account),
        InfoTab.officeHours => OfficeHoursTab(account: account),
      },
    );

    final reportFab =
        tab == InfoTab.absences && showsReportAbsence(ref, account)
        ? FloatingActionButton.extended(
            key: const ValueKey('absences-report'),
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              if (await showAbsenceReportScreen(context, account)) {
                ref.invalidate(absencesProvider);
                messenger.showSnackBar(
                  const SnackBar(content: Text('Absence reported')),
                );
              }
            },
            icon: const Icon(Icons.edit_calendar_outlined),
            label: const Text('Report absence'),
          )
        : null;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      floatingActionButton: reportFab,
      body: body,
    );
  }
}
