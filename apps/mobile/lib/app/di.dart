import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:sunbula_api/sunbula_api.dart';

import '../core/config/api_base_url.dart';
import '../core/network/dio_factory.dart';
import '../core/network/session_expiry.dart';
import '../core/storage/token_store.dart';
import '../core/time/damascus_clock.dart';
import '../features/auth/data/auth_repository_impl.dart';
import '../features/auth/data/profile_store.dart';
import '../features/auth/domain/auth_repository.dart';
import '../features/auth/domain/redeem_invite.dart';
import '../features/auth/domain/refresh_profile.dart';
import '../features/auth/domain/restore_session.dart';
import '../features/auth/domain/sign_in.dart';
import '../features/auth/domain/sign_out.dart';
import '../features/auth/presentation/auth_bloc.dart';
import '../features/roles/presentation/l10n_role_copy.dart';
import '../l10n/app_localizations.dart';

/// The app's service locator.
final GetIt sl = GetIt.instance;

/// Registers the app's dependencies. Each feature adds its registrations here
/// as it lands.
Future<void> configureDependencies() async {
  sl
    ..registerSingleton<SessionExpiry>(SessionExpiry())
    ..registerSingleton<TokenStore>(SecureTokenStore())
    ..registerSingleton<ProfileStore>(SecureProfileStore())
    ..registerSingleton<SunbulaApi>(
      createSunbulaApi(
        baseUrl: apiBaseUrl(),
        tokenStore: sl(),
        onSessionExpired: sl<SessionExpiry>().notify,
      ),
    )
    ..registerSingleton<AuthRepository>(
      AuthRepositoryImpl(
        api: sl(),
        tokenStore: sl(),
        profileStore: sl(),
        sessionExpiry: sl(),
      ),
    )
    ..registerSingleton<AuthBloc>(
      AuthBloc(
        signIn: SignIn(sl()),
        redeemInvite: RedeemInvite(sl()),
        restoreSession: RestoreSession(sl()),
        refreshProfile: RefreshProfile(sl()),
        // Nothing is queued yet; the outbox (Task 8) replaces this count.
        signOut: SignOut(sl(), unsentCount: () async => 0),
        sessionEnded: sl<AuthRepository>().sessionEnded,
        // Only Arabic ships, so the copy is looked up once, outside a widget.
        roleCopy: L10nRoleCopy(lookupAppLocalizations(const Locale('ar'))),
        clock: DamascusClock(),
      ),
    );
}
