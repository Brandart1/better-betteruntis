/// ProviderScope overrides wiring the data layer into lib/core/providers.dart.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../core/absence_summary.dart';
import '../core/class_lead.dart';
import '../core/class_register.dart';
import '../core/excuses.dart';
import '../core/grades.dart';
import '../core/info.dart';
import '../core/interfaces.dart';
import '../core/messaging.dart';
import '../core/office_hour_booking.dart';
import '../core/providers.dart';
import '../core/pupil_photos.dart';
import '../core/substitution_planning.dart';
import '../core/teacher_tools.dart';
import 'absence_summary_repository_impl.dart';
import 'account_repository_impl.dart';
import 'class_lead_repository_impl.dart';
import 'class_register_repository_impl.dart';
import 'db/database.dart';
import 'excuse_repository_impl.dart';
import 'grades_repository_impl.dart';
import 'info_center_repository_impl.dart';
import 'messaging_repository_impl.dart';
import 'office_hour_booking_repository_impl.dart';
import 'pupil_photo_repository_impl.dart';
import 'secret_store.dart';
import 'substitution_planning_repository_impl.dart';
import 'teacher_tools_repository_impl.dart';
import 'timetable_repository_impl.dart';

/// The app database. Overridden by [dataOverrides]; tests may override it with
/// `AppDatabase(NativeDatabase.memory())`.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
});

final secretStoreProvider = Provider<SecretStore>((ref) => SecureSecretStore());

/// Overrides for [accountRepositoryProvider], [timetableRepositoryProvider]
/// and [infoCenterRepositoryProvider] (the latter needs an API that also
/// implements [InfoCenterApi]; reading it otherwise throws).
///
/// [api] defaults to whatever [untisApiProvider] resolves to (main.dart
/// overrides that). [database], [secrets] and [clock] are for tests/demo.
List<Override> dataOverrides({
  UntisApi? api,
  AppDatabase? database,
  SecretStore? secrets,
  DateTime Function()? clock,
}) => [
  if (database != null) appDatabaseProvider.overrideWithValue(database),
  if (secrets != null) secretStoreProvider.overrideWithValue(secrets),
  accountRepositoryProvider.overrideWith(
    (ref) => AccountRepositoryImpl(
      ref.watch(appDatabaseProvider),
      ref.watch(secretStoreProvider),
    ),
  ),
  timetableRepositoryProvider.overrideWith((ref) {
    final repo = TimetableRepositoryImpl(
      api: api ?? ref.watch(untisApiProvider),
      db: ref.watch(appDatabaseProvider),
      accounts: ref.watch(accountRepositoryProvider),
      clock: clock,
    );
    ref.onDispose(repo.dispose);
    return repo;
  }),
  infoCenterRepositoryProvider.overrideWith(
    (ref) => InfoCenterRepositoryImpl(
      api: api ?? ref.watch(untisApiProvider),
      db: ref.watch(appDatabaseProvider),
      accounts: ref.watch(accountRepositoryProvider),
      clock: clock,
    ),
  ),
  classRegisterRepositoryProvider.overrideWith(
    (ref) => ClassRegisterRepositoryImpl(
      api: api ?? ref.watch(untisApiProvider),
      accounts: ref.watch(accountRepositoryProvider),
      timetables: ref.watch(timetableRepositoryProvider),
      clock: clock,
    ),
  ),
  absenceSummaryRepositoryProvider.overrideWith(
    (ref) => AbsenceSummaryRepositoryImpl(
      api: api ?? ref.watch(untisApiProvider),
      accounts: ref.watch(accountRepositoryProvider),
      timetables: ref.watch(timetableRepositoryProvider),
      clock: clock,
    ),
  ),
  excuseRepositoryProvider.overrideWith(
    (ref) => ExcuseRepositoryImpl(
      api: api ?? ref.watch(untisApiProvider),
      accounts: ref.watch(accountRepositoryProvider),
      timetables: ref.watch(timetableRepositoryProvider),
      clock: clock,
    ),
  ),
  gradesRepositoryProvider.overrideWith(
    (ref) => GradesRepositoryImpl(
      api: api ?? ref.watch(untisApiProvider),
      accounts: ref.watch(accountRepositoryProvider),
    ),
  ),
  classLeadRepositoryProvider.overrideWith(
    (ref) => ClassLeadRepositoryImpl(
      api: api ?? ref.watch(untisApiProvider),
      accounts: ref.watch(accountRepositoryProvider),
      timetables: ref.watch(timetableRepositoryProvider),
      excuses: ref.watch(excuseRepositoryProvider),
      classRegister: ref.watch(classRegisterRepositoryProvider),
    ),
  ),
  substitutionPlanningRepositoryProvider.overrideWith(
    (ref) => SubstitutionPlanningRepositoryImpl(
      api: api ?? ref.watch(untisApiProvider),
      accounts: ref.watch(accountRepositoryProvider),
      timetables: ref.watch(timetableRepositoryProvider),
      clock: clock,
    ),
  ),
  messagingRepositoryProvider.overrideWith(
    (ref) => MessagingRepositoryImpl(
      api: api ?? ref.watch(untisApiProvider),
      accounts: ref.watch(accountRepositoryProvider),
    ),
  ),
  teacherToolsRepositoryProvider.overrideWith(
    (ref) => TeacherToolsRepositoryImpl(
      api: api ?? ref.watch(untisApiProvider),
      accounts: ref.watch(accountRepositoryProvider),
      timetables: ref.watch(timetableRepositoryProvider),
      clock: clock,
    ),
  ),
  pupilPhotoRepositoryProvider.overrideWith(
    (ref) => PupilPhotoRepositoryImpl(
      api: api ?? ref.watch(untisApiProvider),
      accounts: ref.watch(accountRepositoryProvider),
    ),
  ),
  officeHourBookingRepositoryProvider.overrideWith(
    (ref) => OfficeHourBookingRepositoryImpl(
      api: api ?? ref.watch(untisApiProvider),
      accounts: ref.watch(accountRepositoryProvider),
    ),
  ),
];
