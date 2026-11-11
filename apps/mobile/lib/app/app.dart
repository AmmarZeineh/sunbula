import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/design/feedback/feedback_host.dart';
import '../core/design/theme.dart';
import '../features/auth/presentation/auth_bloc.dart';
import '../l10n/app_localizations.dart';
import '../features/notifications/domain/push_target.dart';
import 'push_navigator.dart';
import 'router.dart';

/// The root widget: Arabic, right-to-left, in the Sunbula theme, routed by
/// the session in [authBloc], under the app's feedback host. Each tapped
/// notification in [pushTaps] opens its screen.
class SunbulaApp extends StatefulWidget {
  const SunbulaApp({
    super.key,
    required this.authBloc,
    this.pushTaps = const Stream.empty(),
  });

  final AuthBloc authBloc;
  final Stream<PushTarget> pushTaps;

  @override
  State<SunbulaApp> createState() => _SunbulaAppState();
}

class _SunbulaAppState extends State<SunbulaApp> {
  late final StreamListenable _refresh = StreamListenable(
    widget.authBloc.stream,
  );
  late final GoRouter _router = createRouter(
    widget.authBloc,
    refresh: _refresh,
  );

  late final PushNavigator _push;

  @override
  void initState() {
    super.initState();
    _push = PushNavigator(
      taps: widget.pushTaps,
      auth: widget.authBloc,
      go: _router.go,
    );
  }

  @override
  void dispose() {
    unawaited(_push.dispose());
    _router.dispose();
    _refresh.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: widget.authBloc,
      child: MaterialApp.router(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        theme: sunbulaTheme(),
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        debugShowCheckedModeBanner: false,
        // The veil and the snackbar, above every screen.
        builder: (context, child) =>
            SunbulaFeedbackHost(child: _SessionEndReset(child: child!)),
        routerConfig: _router,
      ),
    );
  }
}

/// When the session ends (signed out, or ended by the server), takes away a
/// snackbar that waits on an action: that action belongs to a screen of the
/// ended session.
class _SessionEndReset extends StatelessWidget {
  const _SessionEndReset({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          previous is AuthSignedIn && current is AuthSignedOut,
      listener: (context, state) =>
          SunbulaFeedbackHost.of(context).hideActionSnackbar(),
      child: child,
    );
  }
}
