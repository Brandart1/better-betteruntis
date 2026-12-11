import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/info.dart';
import '../../core/interfaces.dart';
import '../../core/models.dart';
import '../../l10n/l10n.dart';

/// Key of one info stream. Equality uses the account id (not the instance)
/// so re-emitted accounts don't resubscribe; the selected child counts too,
/// because a parent's data is that child's.
class InfoQuery {
  const InfoQuery(this.account, {this.start, this.end, this.onlyMine = false});

  final Account account;
  final DateTime? start;
  final DateTime? end;

  /// Office hours: only teachers of the account's class.
  final bool onlyMine;

  @override
  bool operator ==(Object other) =>
      other is InfoQuery &&
      other.account.id == account.id &&
      other.account.selectedChildId == account.selectedChildId &&
      other.start == start &&
      other.end == end &&
      other.onlyMine == onlyMine;

  @override
  int get hashCode =>
      Object.hash(account.id, account.selectedChildId, start, end, onlyMine);
}

/// Queries whose next subscription should bypass the freshness window
/// (pull-to-refresh). Consumed by the stream providers.
final _forceNextProvider = Provider<Set<(Symbol, InfoQuery)>>((ref) => {});

bool _takeForce(Ref ref, Symbol kind, InfoQuery q) =>
    ref.read(_forceNextProvider).remove((kind, q));

/// Messages of the day; [InfoQuery.start] is the day.
final messagesOfDayProvider = StreamProvider.autoDispose
    .family<Cached<List<Message>>, InfoQuery>(
      (ref, q) => ref
          .watch(infoCenterRepositoryProvider)
          .messagesOfDay(q.account, q.start!, force: _takeForce(ref, #motd, q)),
      retry: (_, _) => null,
    );

final inboxProvider = StreamProvider.autoDispose
    .family<Cached<List<InboxMessage>>, InfoQuery>(
      (ref, q) => ref
          .watch(infoCenterRepositoryProvider)
          .inbox(q.account, force: _takeForce(ref, #inbox, q)),
      retry: (_, _) => null,
    );

final homeworkProvider = StreamProvider.autoDispose
    .family<Cached<List<HomeworkItem>>, InfoQuery>(
      (ref, q) => ref
          .watch(infoCenterRepositoryProvider)
          .homework(
            q.account,
            q.start!,
            q.end!,
            force: _takeForce(ref, #homework, q),
          ),
      retry: (_, _) => null,
    );

final examsProvider = StreamProvider.autoDispose
    .family<Cached<List<ExamItem>>, InfoQuery>(
      (ref, q) => ref
          .watch(infoCenterRepositoryProvider)
          .exams(
            q.account,
            q.start!,
            q.end!,
            force: _takeForce(ref, #exams, q),
          ),
      retry: (_, _) => null,
    );

final absencesProvider = StreamProvider.autoDispose
    .family<Cached<List<AbsenceItem>>, InfoQuery>(
      (ref, q) => ref
          .watch(infoCenterRepositoryProvider)
          .absences(
            q.account,
            q.start!,
            q.end!,
            force: _takeForce(ref, #absences, q),
          ),
      retry: (_, _) => null,
    );

final officeHoursProvider = StreamProvider.autoDispose
    .family<Cached<List<OfficeHourItem>>, InfoQuery>(
      (ref, q) => ref
          .watch(infoCenterRepositoryProvider)
          .officeHours(
            q.account,
            q.start!,
            force: _takeForce(ref, #officeHours, q),
            onlyMyClass: q.onlyMine,
          ),
      retry: (_, _) => null,
    );

/// Full inbox message, keyed by (account id, message id).
final inboxMessageProvider = FutureProvider.autoDispose
    .family<InboxMessageDetail, (Account, int)>(
      (ref, k) =>
          ref.watch(infoCenterRepositoryProvider).inboxMessage(k.$1, k.$2),
      retry: (_, _) => null,
    );

/// Pull-to-refresh: resubscribes [provider] (built from query [q]) with
/// `force: true` and completes once the refresh finished (or failed). [kind]
/// is the provider's symbol: #motd, #inbox, #homework, #exams, #absences or
/// #officeHours.
Future<void> forceRefresh<T>(
  WidgetRef ref,
  Symbol kind,
  StreamProvider<Cached<T>> provider,
  InfoQuery q,
) async {
  ref.read(_forceNextProvider).add((kind, q));
  ref.invalidate(provider);
  final done = Completer<void>();
  final sub = ref.listenManual<AsyncValue<Cached<T>>>(provider, (_, next) {
    final settled =
        next.hasError ||
        (!next.isLoading && next.hasValue && !next.requireValue.refreshing);
    if (settled && !done.isCompleted) done.complete();
  });
  try {
    await done.future.timeout(const Duration(seconds: 30), onTimeout: () {});
  } finally {
    sub.close();
  }
}

/// Opens a URL (attachments, links, mailto, tel). Overridable in tests.
final urlOpenerProvider = Provider<Future<bool> Function(Uri uri)>(
  (ref) => (uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  },
);

/// A tiny session-scoped value (tab, range and filter selections).
class SessionValue<T> extends Notifier<T> {
  SessionValue(this._initial);
  final T _initial;

  @override
  T build() => _initial;

  void set(T value) => state = value;
}

/// The info screens (`/info/...`, one drawer entry each).
enum InfoTab { messages, homework, exams, absences, officeHours }

/// Info screens available to [a]. Rights only hide screens when the set is
/// known (non-empty); anonymous accounts get messages of the day only.
List<InfoTab> visibleInfoTabs(Account a) {
  if (a.anonymous) return const [InfoTab.messages];
  final r = a.rights;
  bool has(String right) => r.isEmpty || r.contains(right);
  return [
    InfoTab.messages,
    InfoTab.homework,
    InfoTab.exams,
    if (has('R_MY_ABSENCES')) InfoTab.absences,
    if (has('R_OFFICEHOURS')) InfoTab.officeHours,
  ];
}

/// Whether [a]'s school offers office hours: the right when rights are
/// known; otherwise only once the office hours actually loaded without a
/// "no right" error (false while loading and on errors).
final officeHoursOfferedProvider = Provider.autoDispose.family<bool, Account>((
  ref,
  a,
) {
  if (a.anonymous) return false;
  if (a.rights.isNotEmpty) return a.rights.contains('R_OFFICEHOURS');
  final now = DateTime.now();
  // Same query as the office hours screen's default: one cache entry.
  final v = ref.watch(
    officeHoursProvider(
      InfoQuery(a, start: DateTime(now.year, now.month, now.day)),
    ),
  );
  final c = v.value;
  if (v.hasError || c == null || c.data == null) return false;
  final e = c.error;
  return !(e is UntisException && e.code == UntisException.noRight);
});

/// User-facing text for an info center error.
String describeInfoError(AppLocalizations l, Object? e) {
  if (e is UntisException) {
    if (e.isTimeout) return l.infocenterErrorTimeout;
    if (e.isNetwork) return l.infocenterErrorNoConnection;
    if (e.code == UntisException.noRight) return l.infocenterErrorNoRight;
    return e.message;
  }
  return l.infocenterErrorUnknown('$e');
}

/// What the school lets a pupil account do with absences (one
/// `absences/meta` request per account and session, cached by the
/// repository). Nothing is asked for other accounts; "none" while loading
/// and on errors.
final absenceRightsProvider = FutureProvider.autoDispose
    .family<AbsenceRights, Account>((ref, account) async {
      if (!isPupilAccount(account)) return AbsenceRights.none;
      try {
        return await ref
            .watch(infoCenterRepositoryProvider)
            .absenceRights(account);
      } catch (_) {
        return AbsenceRights.none;
      }
    });
