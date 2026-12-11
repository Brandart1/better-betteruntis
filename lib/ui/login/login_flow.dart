/// Shared login logic used by the form, the QR scanner and demo mode:
/// duplicate check, 2FA retry loop, error mapping and account creation.
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/interfaces.dart';
import '../../core/models.dart';
import '../../core/providers.dart';
import '../../l10n/l10n.dart';
import 'two_factor_dialog.dart';

/// Everything needed for one login attempt.
class LoginRequest {
  const LoginRequest({
    required this.school,
    required this.username,
    required this.passwordOrKey,
    this.anonymous = false,
    this.profileName,
    this.hostOverride,
    this.skipAppSecret = false,
  });

  final School school;
  final String username;
  final String passwordOrKey;
  final bool anonymous;
  final String? profileName;
  final String? hostOverride;
  final bool skipAppSecret;
}

sealed class LoginOutcome {
  const LoginOutcome();
}

class LoginSucceeded extends LoginOutcome {
  const LoginSucceeded(this.account);
  final Account account;
}

class LoginFailed extends LoginOutcome {
  const LoginFailed(this.message);
  final String message;
}

/// The same school + username is already on this device.
class LoginDuplicate extends LoginOutcome {
  const LoginDuplicate(this.existing);
  final Account existing;
}

/// The user dismissed the 2FA prompt.
class LoginCancelled extends LoginOutcome {
  const LoginCancelled();
}

/// Username used for anonymous (public timetable) logins.
const anonymousUsername = '#anonymous#';

/// Maps API / transport errors to a sentence a student understands, in the
/// language of [l] (English when omitted). The exception itself keeps its
/// English/server text for the logs; only unknown codes show the server's
/// message.
String friendlyLoginError(Object error, [AppLocalizations? l]) {
  l ??= englishL10n;
  if (error is! UntisException) return l.loginErrorGeneric;
  if (error.isTimeout) return l.loginErrorTimeout;
  if (error.isNetwork) return l.loginErrorNetwork;
  return switch (error.code) {
    UntisException.invalidPassword => l.loginErrorPassword,
    UntisException.invalidSchool => l.loginErrorSchool,
    UntisException.locked => l.loginErrorLocked,
    UntisException.noPublicAccess => l.loginErrorNoPublicAccess,
    UntisException.invalidClientTime => l.loginErrorClientTime,
    UntisException.noRight => l.loginErrorNoRight,
    UntisException.tooManyResults => l.loginErrorTooManyResults,
    UntisException.twoFactorRequired => l.loginErrorTwoFactor,
    _ => l.loginErrorOther('${error.code}', error.message),
  };
}

/// Finds a school by login name, numeric id or free text. Prefers an exact
/// match on loginName/schoolId; otherwise accepts a single search hit.
/// Throws [UntisException] (invalidSchool when nothing fits).
Future<School> resolveSchool(UntisApi api, String query) async {
  final q = query.trim();
  final results = await api.searchSchools(q);
  final id = int.tryParse(q);
  for (final s in results) {
    if (s.loginName.toLowerCase() == q.toLowerCase() ||
        (id != null && s.schoolId == id)) {
      return s;
    }
  }
  if (results.length == 1) return results.single;
  throw UntisException(
    UntisException.invalidSchool,
    results.isEmpty ? 'No school "$q"' : 'Several schools match "$q"',
  );
}

final _random = Random();

/// Unique, time-ordered local account id.
String newAccountId() =>
    '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}-'
    // Two 16-bit halves: on the web `1 << 32` is 0 (32-bit shifts), and
    // nextInt(0) threw, so adding an account failed in the browser.
    '${(_random.nextInt(1 << 16) * 0x10000 + _random.nextInt(1 << 16)).toRadixString(36)}';

bool _sameSchool(School a, School b) =>
    a.loginName.toLowerCase() == b.loginName.toLowerCase() ||
    (a.schoolId != 0 && a.schoolId == b.schoolId);

Account? findDuplicate(Iterable<Account> accounts, LoginRequest r) {
  final user = r.anonymous ? anonymousUsername : r.username.trim();
  for (final a in accounts) {
    if (!_sameSchool(a.school, r.school)) continue;
    if (a.anonymous != r.anonymous) continue;
    if (r.anonymous || a.username.toLowerCase() == user.toLowerCase()) {
      return a;
    }
  }
  return null;
}

/// Runs a complete login including the 2FA prompt and persists the account.
/// Never throws; the outcome says what happened.
Future<LoginOutcome> performLogin(
  BuildContext context,
  WidgetRef ref,
  LoginRequest r,
) async {
  final api = ref.read(untisApiProvider);
  final repo = ref.read(accountRepositoryProvider);
  // Read while mounted: the texts below are built after awaits.
  final l = context.l10n;

  try {
    final existing = await repo.watchAccounts().first.timeout(
      const Duration(seconds: 3),
      onTimeout: () => const [],
    );
    final dup = findDuplicate(existing, r);
    if (dup != null) return LoginDuplicate(dup);
  } catch (_) {
    // Can't read accounts: don't block the login on it.
  }

  final username = r.anonymous ? anonymousUsername : r.username.trim();
  String? token;
  LoginResult result;
  while (true) {
    try {
      result = await api.login(
        school: r.school,
        username: username,
        passwordOrKey: r.anonymous ? '' : r.passwordOrKey,
        anonymous: r.anonymous,
        twoFactorToken: token,
        skipAppSecret: r.skipAppSecret,
        hostOverride: r.hostOverride,
      );
      break;
    } on UntisException catch (e) {
      if (e.code != UntisException.twoFactorRequired) {
        return LoginFailed(friendlyLoginError(e, l));
      }
      if (!context.mounted) return const LoginCancelled();
      token = await showTwoFactorDialog(
        context,
        errorText: token == null ? null : l.loginTwoFactorWrongCode,
      );
      if (token == null) return const LoginCancelled();
    } catch (e) {
      return LoginFailed(friendlyLoginError(e, l));
    }
  }

  final profile = r.profileName?.trim();
  final account = Account(
    id: newAccountId(),
    school: r.school,
    username: username,
    anonymous: r.anonymous,
    displayName: result.displayName.trim().isEmpty
        ? (r.anonymous ? l.accountsPublicTimetable : username)
        : result.displayName,
    profileName: (profile?.isEmpty ?? true) ? null : profile,
    elementType: result.elementType,
    elementId: result.elementId,
    klassenIds: result.klassenIds,
    rights: result.rights,
    masterDataTimestamp: result.masterData.timestamp,
    hostOverride: r.hostOverride,
    children: result.children,
  );
  try {
    final stored = await repo.add(account, result.secret, result.masterData);
    return LoginSucceeded(stored);
  } catch (e) {
    return LoginFailed(l.loginAccountNotSaved);
  }
}

/// Navigates with go_router when available (no-op in bare test harnesses).
void goSafely(BuildContext context, String location) {
  GoRouter.maybeOf(context)?.go(location);
}

/// Common handling for outcomes that aren't screen-specific. Returns the
/// error message to display, or null when nothing needs to be shown.
Future<String?> handleLoginOutcome(
  BuildContext context,
  WidgetRef ref,
  LoginOutcome outcome,
) async {
  switch (outcome) {
    case LoginSucceeded(:final account):
      if (!context.mounted) return null;
      final messenger = ScaffoldMessenger.maybeOf(context);
      final signedIn = context.l10n.loginSignedInAs(account.label);
      goSafely(context, '/');
      messenger?.showSnackBar(SnackBar(content: Text(signedIn)));
      return null;
    case LoginFailed(:final message):
      return message;
    case LoginCancelled():
      return null;
    case LoginDuplicate(:final existing):
      if (!context.mounted) return null;
      final switchTo = await showDialog<bool>(
        context: context,
        builder: (context) {
          final l = context.l10n;
          return AlertDialog(
            icon: const Icon(Icons.people_alt_outlined),
            title: Text(l.loginAlreadyAddedTitle),
            content: Text(
              l.loginAlreadyAddedBody(
                existing.label,
                existing.school.displayName,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l.loginOk),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l.loginSwitchToIt),
              ),
            ],
          );
        },
      );
      if (switchTo == true) {
        await ref.read(accountRepositoryProvider).setActive(existing.id);
        if (context.mounted) goSafely(context, '/');
      }
      return null;
  }
}

/// Centers [child] and caps its width so screens look good on iPad.
class CenteredContent extends StatelessWidget {
  const CenteredContent({
    super.key,
    required this.child,
    this.maxWidth = 480,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Padding(padding: padding, child: child),
    ),
  );
}
