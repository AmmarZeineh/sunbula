import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/auth_bloc.dart';
import '../features/auth/presentation/redeem_invite_screen.dart';
import '../features/auth/presentation/sign_in_screen.dart';
import '../features/roles/presentation/role_chooser_screen.dart';
import '../features/roles/presentation/role_shell.dart';
import 'launch_screen.dart';

/// The app's top-level locations.
abstract final class AppRoutes {
  static const String launch = '/';
  static const String signIn = '/sign-in';
  static const String invite = '/invite';
  static const String chooseRole = '/choose-role';

  /// The home of the role in use.
  static const String home = '/home';
}

/// Where the session [state] sends someone who is at [location], or null to
/// stay.
///
/// Owner rule: after sign-in, or when the app opens on a stored session, more
/// than one role goes to the role chooser and exactly one goes straight to
/// that role's home.
String? authRedirect(AuthState state, String location) {
  String? goTo(String target) => location == target ? null : target;
  return switch (state) {
    AuthRestoring() => goTo(AppRoutes.launch),
    AuthSignedOut() =>
      location == AppRoutes.signIn || location == AppRoutes.invite
          ? null
          : AppRoutes.signIn,
    AuthSignedIn(active: null) => goTo(AppRoutes.chooseRole),
    AuthSignedIn() =>
      const {
            AppRoutes.launch,
            AppRoutes.signIn,
            AppRoutes.invite,
            AppRoutes.chooseRole,
          }.contains(location)
          ? AppRoutes.home
          : null,
  };
}

/// The app's router, following [bloc]'s session.
GoRouter createRouter(AuthBloc bloc) => GoRouter(
  initialLocation: AppRoutes.launch,
  refreshListenable: _StreamListenable(bloc.stream),
  redirect: (context, state) => authRedirect(bloc.state, state.matchedLocation),
  routes: [
    GoRoute(
      path: AppRoutes.launch,
      builder: (context, state) => const LaunchScreen(),
    ),
    GoRoute(
      path: AppRoutes.signIn,
      builder: (context, state) => SignInScreen(
        onOpenInvite: () => context.push<void>(AppRoutes.invite),
      ),
    ),
    GoRoute(
      path: AppRoutes.invite,
      builder: (context, state) => const RedeemInviteScreen(),
    ),
    GoRoute(
      path: AppRoutes.chooseRole,
      builder: (context, state) => const _ChooseRolePage(),
    ),
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => const _HomePage(),
    ),
  ],
);

class _ChooseRolePage extends StatelessWidget {
  const _ChooseRolePage();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) => switch (state) {
        AuthSignedIn(:final profile, :final roles) => RoleChooserScreen(
          name: profile.fullName,
          entries: roles.entries,
          onChosen: (entry) => context.read<AuthBloc>().add(RoleChosen(entry)),
        ),
        // Only for the frame before the redirect leaves this page.
        _ => const LaunchScreen(),
      },
    );
  }
}

class _HomePage extends StatelessWidget {
  const _HomePage();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) => switch (state) {
        AuthSignedIn(
          :final profile,
          :final roles,
          :final active?,
          :final signOutBlockedBy,
        ) =>
          RoleShell(
            // A new role starts again on its home tab.
            key: ValueKey(active),
            entry: active,
            name: profile.fullName,
            canSwitchRole: roles.needsChoice,
            signOutBlocked: signOutBlockedBy != null,
            onSwitchRole: () =>
                context.read<AuthBloc>().add(const RoleSwitchRequested()),
            onSignOut: () =>
                context.read<AuthBloc>().add(const SignOutRequested()),
          ),
        _ => const LaunchScreen(),
      },
    );
  }
}

/// Notifies the router each time [stream] emits.
class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
