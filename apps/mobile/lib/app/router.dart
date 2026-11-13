import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/design/feedback/sunbula_snackbar.dart';
import '../core/design/navigation/open_once.dart';
import '../features/account/presentation/account_screen.dart';
import '../features/auth/domain/auth_error.dart';
import '../features/auth/domain/change_password.dart';
import '../features/auth/domain/profile.dart';
import '../features/auth/presentation/auth_bloc.dart';
import '../features/auth/presentation/auth_error_message.dart';
import '../features/auth/presentation/redeem_invite_screen.dart';
import '../features/auth/presentation/sign_in_screen.dart';
import '../features/parent/presentation/child_screen.dart';
import '../features/roles/domain/role_set.dart';
import '../features/roles/presentation/no_role_screen.dart';
import '../features/roles/presentation/role_chooser_screen.dart';
import '../features/roles/presentation/role_shell.dart';
import '../features/roles/presentation/sign_out_refused_listener.dart';
import '../features/student_record/presentation/recitation_detail_screen.dart';
import '../features/student_record/presentation/student_record_screen.dart';
import '../l10n/app_localizations.dart';
import 'di.dart';
import 'launch_screen.dart';

/// The app's top-level locations.
abstract final class AppRoutes {
  static const String launch = '/';
  static const String signIn = '/sign-in';
  static const String invite = '/invite';
  static const String chooseRole = '/choose-role';

  /// Signed in, but the account has no role in the app.
  static const String noRole = '/no-role';

  /// The home of the role in use.
  static const String home = '/home';

  /// A student's page: the record, or the child's page for their parent.
  /// Under [home], so back returns to it.
  static String student(String studentId) =>
      '$home/student/${Uri.encodeComponent(studentId)}';

  /// A student's recitation, as a notification opens it.
  static String studentRecitation(String studentId, String recitationId) =>
      '${student(studentId)}/recitation/${Uri.encodeComponent(recitationId)}';

  /// A student's attendance, as an absence notification opens it: the
  /// child's page, which shows this month's attendance.
  static String studentAttendance(String studentId) =>
      '${student(studentId)}/attendance';
}

/// Where the session [state] sends someone who is at [location], or null to
/// stay.
///
/// Owner rule: after sign-in, or when the app opens on a stored session, more
/// than one role goes to the role chooser and exactly one goes straight to
/// that role's home. An account with none goes to the no-role screen.
String? authRedirect(AuthState state, String location) {
  String? goTo(String target) => location == target ? null : target;
  return switch (state) {
    AuthRestoring() => goTo(AppRoutes.launch),
    AuthSignedOut() =>
      location == AppRoutes.signIn || location == AppRoutes.invite
          ? null
          : AppRoutes.signIn,
    AuthSignedIn(:final roles) when roles.entries.isEmpty => goTo(
      AppRoutes.noRole,
    ),
    AuthSignedIn(active: null) => goTo(AppRoutes.chooseRole),
    AuthSignedIn() =>
      const {
            AppRoutes.launch,
            AppRoutes.signIn,
            AppRoutes.invite,
            AppRoutes.chooseRole,
            AppRoutes.noRole,
          }.contains(location)
          ? AppRoutes.home
          : null,
  };
}

/// The app's router, following [bloc]'s session. [refresh] must fire on each
/// of the bloc's states (see [StreamListenable]); the caller disposes it.
GoRouter createRouter(AuthBloc bloc, {required Listenable refresh}) => GoRouter(
  initialLocation: AppRoutes.launch,
  refreshListenable: refresh,
  redirect: (context, state) => authRedirect(bloc.state, state.matchedLocation),
  routes: [
    _page(AppRoutes.launch, (context, state) => const LaunchScreen()),
    _page(
      AppRoutes.signIn,
      (context, state) => SignInScreen(
        onOpenInvite: () async =>
            openOnce(context, () => context.push<void>(AppRoutes.invite)),
      ),
    ),
    _page(AppRoutes.invite, (context, state) => const RedeemInviteScreen()),
    _page(AppRoutes.chooseRole, (context, state) => const _ChooseRolePage()),
    _page(AppRoutes.noRole, (context, state) => const _NoRolePage()),
    _page(
      AppRoutes.home,
      (context, state) => const _HomePage(),
      // Siblings, not nested in each other: each is one page above the home.
      routes: [
        _page(
          'student/:id',
          (context, state) => _StudentPage(
            studentId: state.pathParameters['id']!,
            studentName: state.extra as String?,
          ),
        ),
        _page(
          'student/:id/attendance',
          (context, state) => _StudentPage(
            studentId: state.pathParameters['id']!,
            studentName: state.extra as String?,
          ),
        ),
        _page(
          'student/:id/recitation/:rid',
          (context, state) => _RecitationPage(
            studentId: state.pathParameters['id']!,
            recitationId: state.pathParameters['rid']!,
          ),
        ),
      ],
    ),
  ],
);

/// A location of the app at [path], whose page [build] builds, moving in
/// and out with the app's page transition like a page pushed by hand:
/// signing in, choosing or switching a role, signing out and opening a
/// student all cross from one page to the next instead of snapping.
///
/// The page is built here, not left to go_router: it looks for the
/// `MaterialApp` of the separate material_ui package, does not find the
/// app's own, and falls back to pages with no transition at all. [build]
/// gets a context under the page's own route, as with a `builder`.
GoRoute _page(
  String path,
  GoRouterWidgetBuilder build, {
  List<RouteBase> routes = const [],
}) => GoRoute(
  path: path,
  pageBuilder: (context, state) => MaterialPage<void>(
    key: state.pageKey,
    name: state.name ?? state.path,
    arguments: {...state.pathParameters, ...state.uri.queryParameters},
    restorationId: state.pageKey.value,
    child: Builder(builder: (context) => build(context, state)),
  ),
  routes: routes,
);

/// Whether a signed-in page follows [current]. Once the session has ended,
/// the redirect takes the page away with the page transition, and for that
/// moment it keeps what it showed instead of going blank under the page
/// that arrives.
bool _staysWhileLeaving(AuthState previous, AuthState current) =>
    current is AuthSignedIn;

class _NoRolePage extends StatelessWidget {
  const _NoRolePage();

  @override
  Widget build(BuildContext context) {
    return SignOutRefusedListener(
      child: BlocBuilder<AuthBloc, AuthState>(
        buildWhen: _staysWhileLeaving,
        builder: (context, state) => switch (state) {
          AuthSignedIn(:final profile, :final signOutBlockedBy) => NoRoleScreen(
            name: profile.fullName,
            signOutBlocked: signOutBlockedBy != null,
            onSignOut: () => _signOut(context),
          ),
          _ => const LaunchScreen(),
        },
      ),
    );
  }
}

class _ChooseRolePage extends StatelessWidget {
  const _ChooseRolePage();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      buildWhen: _staysWhileLeaving,
      builder: (context, state) => switch (state) {
        AuthSignedIn(:final profile, :final roles, :final profileStale) =>
          RoleChooserScreen(
            name: profile.fullName,
            entries: roles.entries,
            onChosen: (entry) =>
                context.read<AuthBloc>().add(RoleChosen(entry)),
            stale: profileStale,
            onRefresh: () => _refresh(context),
          ),
        // Never shown once signed in (see _staysWhileLeaving).
        _ => const LaunchScreen(),
      },
    );
  }
}

/// Checks the saved roles with the server again; when that fails, the
/// snackbar says why. A refresh overtaken by the session ending (signed out,
/// or ended by the server) says nothing: the person is on their way to
/// sign-in, and its answer belongs to the ended session.
Future<void> _refresh(BuildContext context) async {
  final done = Completer<AuthError?>();
  context.read<AuthBloc>().add(ProfileRefreshRequested(done: done));
  final error = await done.future;
  if (error != null && error is! AuthSessionChanged && context.mounted) {
    SunbulaSnackbar.showFailure(
      context,
      kind: authFailureKind(error),
      message: authErrorMessage(AppLocalizations.of(context), error),
    );
  }
}

/// Asks the session to sign out; completes once it is signed out, or
/// refused because records are unsent (the [SignOutRefusedListener] then
/// says so).
Future<void> _signOut(BuildContext context) {
  final done = Completer<void>();
  context.read<AuthBloc>().add(SignOutRequested(done: done));
  return done.future;
}

class _HomePage extends StatelessWidget {
  const _HomePage();

  @override
  Widget build(BuildContext context) {
    return SignOutRefusedListener(
      child: BlocBuilder<AuthBloc, AuthState>(
        // A role in use, or the shell stays as it was while the page leaves.
        buildWhen: (previous, current) =>
            current is AuthSignedIn && current.active != null,
        builder: (context, state) => switch (state) {
          AuthSignedIn(:final profile, :final roles, :final active?) =>
            RoleShell(
              // A new role starts again on its home tab.
              key: ValueKey(active),
              entry: active,
              account: AccountScreen(
                name: profile.fullName,
                phone: profile.phone,
                entry: active,
                mosqueName: _mosqueOf(profile, active),
                canSwitchRole: roles.needsChoice,
                onSwitchRole: () =>
                    context.read<AuthBloc>().add(const RoleSwitchRequested()),
                onSignOut: () => _signOut(context),
                onRename: (fullName) {
                  final done = Completer<AuthError?>();
                  context.read<AuthBloc>().add(
                    NameChangeRequested(fullName, done: done),
                  );
                  return done.future;
                },
                onChangePassword: ({required current, required next}) =>
                    sl<ChangePassword>()(current: current, next: next),
              ),
              children: [
                for (final role in profile.roles)
                  if (role is GuardianRole) role,
              ],
              onOpenStudent: (id, name) => openOnce(
                context,
                () => context.push<void>(AppRoutes.student(id), extra: name),
              ),
            ),
          _ => const LaunchScreen(),
        },
      ),
    );
  }
}

/// The mosque of the role in use: the manager's own, the teacher's
/// circle's, or a parent's children's when they share one.
String? _mosqueOf(Profile profile, RoleEntry active) {
  switch (active.role) {
    case AppRole.manager:
      return active.title;
    case AppRole.teacher:
      for (final role in profile.roles) {
        if (role is TeacherRole && role.circleId == active.scopeId) {
          return role.mosqueName;
        }
      }
      return null;
    case AppRole.guardian:
      final mosques = {
        for (final role in profile.roles)
          if (role is GuardianRole) role.mosqueName,
      };
      return mosques.length == 1 ? mosques.single : null;
  }
}

/// The role in use, and the student among the guardian's children with
/// [studentId], if it is a parent and there is one.
({RoleEntry? active, GuardianRole? child}) _viewerOf(
  AuthState state,
  String studentId,
) => switch (state) {
  AuthSignedIn(:final profile, :final active) => (
    active: active,
    child: active?.role == AppRole.guardian
        ? profile.roles
              .whereType<GuardianRole>()
              .where((role) => role.studentId == studentId)
              .firstOrNull
        : null,
  ),
  _ => (active: null, child: null),
};

/// A student's page: their child's page for their parent, otherwise the
/// record the teacher or manager sees.
class _StudentPage extends StatelessWidget {
  const _StudentPage({required this.studentId, required this.studentName});

  final String studentId;
  final String? studentName;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final viewer = _viewerOf(state, studentId);
        if (viewer.child case final child?) {
          return ChildScreen(child: child);
        }
        return StudentRecordScreen(
          studentId: studentId,
          studentName: studentName,
          circleName: viewer.active?.role == AppRole.teacher
              ? viewer.active?.title
              : null,
        );
      },
    );
  }
}

/// A recitation's page with the mistakes, as a notification opens it.
class _RecitationPage extends StatelessWidget {
  const _RecitationPage({required this.studentId, required this.recitationId});

  final String studentId;
  final String recitationId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) => RecitationDetailScreen(
        studentId: studentId,
        recitationId: recitationId,
        // A parent's child is known by name already; for anyone else the
        // screen looks the name up.
        studentName: _viewerOf(state, studentId).child?.studentName,
      ),
    );
  }
}

/// Notifies its listeners each time [stream] emits, such as a router that
/// follows a bloc. Dispose it to stop listening.
class StreamListenable extends ChangeNotifier {
  StreamListenable(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
