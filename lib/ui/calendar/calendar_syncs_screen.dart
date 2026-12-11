import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../calendar/calendar_sync.dart';
import '../../calendar/calendar_sync_service.dart';
import '../../calendar/device_calendar.dart';
import '../../l10n/l10n.dart';
import 'calendar_sync_screen.dart';

/// Drawer → "Calendar sync": every timetable kept in the device calendar.
class CalendarSyncsScreen extends ConsumerStatefulWidget {
  const CalendarSyncsScreen({super.key});

  @override
  ConsumerState<CalendarSyncsScreen> createState() =>
      _CalendarSyncsScreenState();
}

class _CalendarSyncsScreenState extends ConsumerState<CalendarSyncsScreen> {
  final _syncing = <String>{};

  Future<void> _syncNow(CalendarSync s) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    setState(() => _syncing.add(s.id));
    try {
      final counts = await ref.read(calendarSyncsProvider.notifier).run(s.id);
      messenger.showSnackBar(SnackBar(content: Text('${counts.describe(l)}.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(calendarErrorText(e, l))));
    } finally {
      if (mounted) setState(() => _syncing.remove(s.id));
    }
  }

  Future<void> _deleteLocal() async {
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    final List<DeviceCalendarInfo> local;
    try {
      final api = ref.read(deviceCalendarProvider);
      await api.requestAccess();
      local = [
        for (final c in await api.calendars())
          if (c.local) c,
      ];
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(calendarErrorText(e, l))));
      return;
    }
    if (!mounted) return;
    if (local.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l.calendarNoLocal)));
      return;
    }
    final ids = await showDialog<Set<String>>(
      context: context,
      builder: (_) => _DeleteLocalDialog(calendars: local),
    );
    if (ids == null || ids.isEmpty) return;
    try {
      final removed = await ref
          .read(calendarSyncsProvider.notifier)
          .deleteCalendars(ids);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            [
              l.calendarDeletedCount(ids.length),
              if (removed > 0) l.calendarStoppedCount(removed),
            ].join(' '),
          ),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(calendarErrorText(e, l))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final syncs = ref.watch(calendarSyncsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.calendarTitle),
        actions: [
          if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
            IconButton(
              key: const ValueKey('calendar-delete-local'),
              tooltip: l.calendarDeleteLocal,
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: _deleteLocal,
            ),
        ],
      ),
      body: syncs.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l.calendarEmpty, textAlign: TextAlign.center),
              ),
            )
          : ListView(
              children: [
                for (final s in syncs)
                  ListTile(
                    key: ValueKey('calendar-sync-${s.id}'),
                    leading: const Icon(Icons.event_repeat),
                    title: Text(s.elementName),
                    subtitle: Text(
                      s.lastError ??
                          [
                            l.calendarWeeks(s.weeks),
                            if (!s.autoUpdate) l.calendarManual,
                            if (s.lastSync case final t?)
                              l.calendarSyncedAt(
                                DateFormat.yMd().add_Hm().format(t),
                              ),
                          ].join(' · '),
                      style: s.lastError == null
                          ? null
                          : TextStyle(color: theme.colorScheme.error),
                    ),
                    trailing: _syncing.contains(s.id)
                        ? const SizedBox.square(
                            dimension: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : IconButton(
                            tooltip: l.calendarSyncNow,
                            icon: const Icon(Icons.sync),
                            onPressed: () => _syncNow(s),
                          ),
                    onTap: () => context.push(
                      '/calendar/setup',
                      extra: CalendarSetupArgs(
                        accountId: s.accountId,
                        target: s.target,
                        elementName: s.elementName,
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

/// Picks phone-only calendars to delete; all are ticked at first.
class _DeleteLocalDialog extends StatefulWidget {
  const _DeleteLocalDialog({required this.calendars});
  final List<DeviceCalendarInfo> calendars;

  @override
  State<_DeleteLocalDialog> createState() => _DeleteLocalDialogState();
}

class _DeleteLocalDialogState extends State<_DeleteLocalDialog> {
  late final _selected = {for (final c in widget.calendars) c.id};

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.calendarDeleteLocalTitle),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(l.calendarDeleteLocalBody),
            ),
            for (final c in widget.calendars)
              CheckboxListTile(
                key: ValueKey('delete-local-${c.id}'),
                contentPadding: EdgeInsets.zero,
                value: _selected.contains(c.id),
                onChanged: (v) => setState(
                  () =>
                      v == true ? _selected.add(c.id) : _selected.remove(c.id),
                ),
                secondary: c.color == null
                    ? null
                    : CircleAvatar(radius: 8, backgroundColor: Color(c.color!)),
                title: Text(c.name),
                subtitle: c.account == null ? null : Text(c.account!),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.commonCancel),
        ),
        FilledButton(
          key: const ValueKey('delete-local-confirm'),
          onPressed: _selected.isEmpty
              ? null
              : () => Navigator.pop(context, {..._selected}),
          child: Text(l.calendarDeleteCount(_selected.length)),
        ),
      ],
    );
  }
}
