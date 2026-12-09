import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models.dart';
import '../../core/office_hour_booking.dart';
import 'info_common.dart';

/// "Registrations for my office hours" (teachers): who booked which time,
/// grouped by day.
class OfficeHourRegistrationsScreen extends ConsumerStatefulWidget {
  const OfficeHourRegistrationsScreen({super.key, required this.account});
  final Account account;

  @override
  ConsumerState<OfficeHourRegistrationsScreen> createState() =>
      _OfficeHourRegistrationsScreenState();
}

class _OfficeHourRegistrationsScreenState
    extends ConsumerState<OfficeHourRegistrationsScreen> {
  late Future<List<OfficeHourRegistration>> _future = _load();

  Future<List<OfficeHourRegistration>> _load() => ref
      .read(officeHourBookingRepositoryProvider)
      .registrations(widget.account);

  void _reload() {
    setState(() {
      _future = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrations')),
      body: FutureBuilder<List<OfficeHourRegistration>>(
        future: _future,
        builder: (context, snap) {
          if (snap.hasError) {
            return InfoErrorState(
              title: 'Could not load registrations',
              error: snap.error!,
              onRetry: _reload,
            );
          }
          final list = snap.data;
          if (list == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (list.isEmpty) {
            return const InfoEmptyState(
              icon: Icons.event_available_outlined,
              title: 'No registrations',
              message: 'Nobody has registered for your office hours yet.',
            );
          }
          final now = DateTime.now();
          final theme = Theme.of(context);
          return RefreshIndicator(
            onRefresh: () async {
              _reload();
              await _future.catchError((_) => <OfficeHourRegistration>[]);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                for (final MapEntry(key: day, value: items)
                    in groupRegistrationsByDay(list).entries) ...[
                  InfoSectionHeader(formatDay(context, day, now)),
                  for (final r in items)
                    Card.outlined(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        title: Text(r.who.isEmpty ? 'Someone' : r.who),
                        subtitle: Text(
                          [
                            formatTimeRange(context, r.start, r.end),
                            if (r.text.isNotEmpty) r.text,
                          ].join('\n'),
                          style: theme.textTheme.bodyMedium,
                        ),
                        isThreeLine: r.text.isNotEmpty,
                      ),
                    ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
