import 'package:better_betteruntis/core/models.dart';
import 'package:better_betteruntis/dev/fake_timetable.dart';

const children = [
  AccountChild(id: 1001, displayName: 'Demo Child One', klasseId: 1),
  AccountChild(id: 1002, displayName: 'Demo Child Two', klasseId: 1),
];

Account parentAccount({List<AccountChild> kids = children, int? selected}) {
  final d = demoAccount();
  return Account(
    id: 'parent',
    school: d.school,
    username: 'parent',
    anonymous: false,
    displayName: 'Demo Parent',
    elementType: ElementType.unknown,
    elementId: 2001,
    children: kids,
    selectedChildId: selected,
  );
}

Account pupilAccount({bool anonymous = false}) {
  final d = demoAccount();
  return Account(
    id: 'pupil',
    school: d.school,
    username: 'pupil',
    anonymous: anonymous,
    displayName: 'Demo Pupil',
    elementType: ElementType.student,
    elementId: 1001,
  );
}

/// The demo account (same identity and element as `demoAccount()`) with the
/// given [rights]; [anonymous] makes it the school's anonymous login.
Account demoAccountWith({
  Set<String> rights = const {},
  bool anonymous = false,
}) {
  final d = demoAccount();
  return Account(
    id: d.id,
    school: d.school,
    username: anonymous ? '#anonymous#' : d.username,
    anonymous: anonymous,
    displayName: d.displayName,
    elementType: d.elementType,
    elementId: d.elementId,
    klassenIds: d.klassenIds,
    rights: rights,
  );
}
