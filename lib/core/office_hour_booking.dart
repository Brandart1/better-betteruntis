/// Booking a time slot in a teacher's office hour ("Sprechstunde"), for
/// parents and pupils.
///
/// The calls are the official app 6.8.1's (JSON-RPC
/// getOfficeHourRegistrations2017, submitOfficeHourRegistration2017,
/// deleteOfficeHourRegistration2017); no real answer has been seen yet. When
/// the server refuses those as unknown / not allowed, the website's own
/// officehours calls are used instead (docs/API.md "Office hour booking").
/// Teachers also see who registered. Rendered by
/// lib/ui/infocenter/office_hour_booking_sheet.dart.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'info.dart';
import 'interfaces.dart';
import 'models.dart';

/// Who has a slot: nobody, someone else, or this account.
enum OfficeHourSlotState { free, other, self }

/// One bookable slot of an office hour.
class OfficeHourSlot {
  const OfficeHourSlot({
    required this.start,
    required this.end,
    required this.state,
  });

  final DateTime start;
  final DateTime end;
  final OfficeHourSlotState state;

  bool get isFree => state == OfficeHourSlotState.free;
  bool get isMine => state == OfficeHourSlotState.self;
}

/// The slots of one office hour, with the teacher's note and the note this
/// account left with its booking.
class OfficeHourSlots {
  const OfficeHourSlots({
    this.slots = const [],
    this.teacherText = '',
    this.userText = '',
  });

  final List<OfficeHourSlot> slots;
  final String teacherText;
  final String userText;

  OfficeHourSlot? get mine => slots.where((s) => s.isMine).firstOrNull;
}

/// Someone registered for one of the teacher's office hours
/// (`officehours/teacherRegistrations` of the website).
class OfficeHourRegistration {
  const OfficeHourRegistration({
    required this.start,
    required this.end,
    this.username = '',
    this.students = const [],
    this.text = '',
  });

  final DateTime start;
  final DateTime end;

  /// The account that booked (a parent or a pupil).
  final String username;

  /// The pupils it is about.
  final List<String> students;

  /// What they wrote.
  final String text;

  /// "Anna Berger (for Max, Lea)" style label.
  String get who {
    final kids = students.join(', ');
    if (username.isEmpty) return kids;
    return kids.isEmpty ? username : '$username ($kids)';
  }
}

/// [registrations] by day, days ascending.
Map<DateTime, List<OfficeHourRegistration>> groupRegistrationsByDay(
  Iterable<OfficeHourRegistration> registrations,
) {
  final sorted = [...registrations]..sort((a, b) => a.start.compareTo(b.start));
  final out = <DateTime, List<OfficeHourRegistration>>{};
  for (final r in sorted) {
    out
        .putIfAbsent(
          DateTime(r.start.year, r.start.month, r.start.day),
          () => [],
        )
        .add(r);
  }
  return out;
}

/// Optional API capability.
abstract interface class OfficeHourBookingApi {
  /// Who registered for the signed-in teacher's office hours (website call,
  /// not confirmed). Empty for non-teachers and where the school offers none.
  Future<List<OfficeHourRegistration>> officeHourRegistrations({
    required String host,
    required String school,
    required UntisCredentials auth,
  });

  Future<OfficeHourSlots> officeHourSlots({
    required String host,
    required String school,
    required UntisCredentials auth,
    required OfficeHourItem officeHour,
  });

  /// Books [slot]; returns the slots afterwards.
  Future<OfficeHourSlots> bookOfficeHour({
    required String host,
    required String school,
    required UntisCredentials auth,
    required OfficeHourItem officeHour,
    required OfficeHourSlot slot,
    required String userText,
    String teacherText = '',
  });

  /// Cancels this account's booking.
  Future<void> cancelOfficeHour({
    required String host,
    required String school,
    required UntisCredentials auth,
    required OfficeHourItem officeHour,
    String userText = '',
  });
}

abstract interface class OfficeHourBookingRepository {
  /// Whether [account]'s API can book office hours at all.
  bool supports(Account account);

  Future<OfficeHourSlots> slots(Account account, OfficeHourItem officeHour);

  Future<OfficeHourSlots> book(
    Account account,
    OfficeHourItem officeHour,
    OfficeHourSlot slot, {
    required String userText,
    String teacherText = '',
  });

  Future<void> cancel(
    Account account,
    OfficeHourItem officeHour, {
    String userText = '',
  });

  /// Whether the "who registered" list is offered: a teacher account whose
  /// API has it.
  bool supportsRegistrations(Account account);

  Future<List<OfficeHourRegistration>> registrations(Account account);
}

/// Without a real implementation (tests, unsupported API).
class NoOfficeHourBooking implements OfficeHourBookingRepository {
  const NoOfficeHourBooking();

  static const _unsupported = UntisException(
    -1,
    'Booking office hours is not supported for this account.',
  );

  @override
  bool supports(Account account) => false;

  @override
  Future<OfficeHourSlots> slots(Account account, OfficeHourItem o) =>
      Future.error(_unsupported);

  @override
  Future<OfficeHourSlots> book(
    Account account,
    OfficeHourItem o,
    OfficeHourSlot slot, {
    required String userText,
    String teacherText = '',
  }) => Future.error(_unsupported);

  @override
  Future<void> cancel(
    Account account,
    OfficeHourItem o, {
    String userText = '',
  }) => Future.error(_unsupported);

  @override
  bool supportsRegistrations(Account account) => false;

  @override
  Future<List<OfficeHourRegistration>> registrations(Account account) =>
      Future.error(_unsupported);
}

/// Overridden in lib/data/data_providers.dart.
final officeHourBookingRepositoryProvider =
    Provider<OfficeHourBookingRepository>((ref) => const NoOfficeHourBooking());
