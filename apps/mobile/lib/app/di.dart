import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:sunbula_api/sunbula_api.dart';

import '../core/config/api_base_url.dart';
import '../core/db/app_database.dart';
import '../core/db/ended_sessions_store.dart';
import '../core/db/offline_cache.dart';
import '../core/network/dio_factory.dart';
import '../core/network/session_alive.dart';
import '../core/network/session_expiry.dart';
import '../core/platform/external_links.dart';
import '../core/storage/token_store.dart';
import '../core/sync/connectivity_watcher.dart';
import '../core/sync/outbox_repository.dart';
import '../core/sync/outbox_sender.dart';
import '../core/sync/signed_in_account.dart';
import '../core/sync/sync_engine.dart';
import '../core/sync/sync_errors.dart';
import '../core/sync/sync_triggers.dart';
import '../core/time/damascus_clock.dart';
import '../features/account/data/outbox_unsent_records.dart';
import '../features/account/domain/unsent_records.dart';
import '../features/auth/data/auth_repository_impl.dart';
import '../features/auth/data/profile_store.dart';
import '../features/auth/domain/auth_repository.dart';
import '../features/auth/domain/change_password.dart';
import '../features/auth/domain/profile.dart';
import '../features/auth/domain/redeem_invite.dart';
import '../features/auth/domain/refresh_profile.dart';
import '../features/auth/domain/rename_account.dart';
import '../features/auth/domain/restore_session.dart';
import '../features/auth/domain/sign_in.dart';
import '../features/auth/domain/sign_out.dart';
import '../features/auth/presentation/auth_bloc.dart';
import '../features/class_session/data/class_session_repository_impl.dart';
import '../features/class_session/data/prefetch_service.dart';
import '../features/class_session/domain/class_session_repository.dart';
import '../features/manager/data/manager_repository_impl.dart';
import '../features/manager/data/prefetch_circle_following.dart';
import '../features/manager/domain/circle_following.dart';
import '../features/manager/domain/manager_repository.dart';
import '../features/mushaf/data/asset_mushaf_repository.dart';
import '../features/mushaf/domain/mushaf_repository.dart';
import '../features/mushaf/presentation/renderer/mushaf_page_renderer.dart';
import '../features/mushaf/presentation/renderer/mushaf_renderers.dart';
import '../features/mushaf/presentation/renderer/page_font_loader.dart';
import '../features/mushaf/presentation/renderer/renderer_config.dart';
import '../features/notifications/data/api_device_registry.dart';
import '../features/notifications/data/firebase_push_messaging.dart';
import '../features/notifications/data/no_push_messaging.dart';
import '../features/notifications/domain/device_registration.dart';
import '../features/notifications/domain/push_ports.dart';
import '../features/notifications/domain/push_target.dart';
import '../features/recitation/data/recitation_repository_impl.dart';
import '../features/recitation/domain/recitation_repository.dart';
import '../features/roles/presentation/l10n_role_copy.dart';
import '../features/student_record/data/student_record_repository_impl.dart';
import '../features/student_record/domain/student_record_repository.dart';
import '../l10n/app_localizations.dart';

/// The app's service locator.
final GetIt sl = GetIt.instance;

/// Registers the app's dependencies. Each feature adds its registrations here
/// as it lands.
/// [pushAvailable] is false when Firebase could not start: the app runs
/// without push notifications. [connectivity] replaces the platform's
/// network state (the end-to-end journey switches it off and on).
Future<void> configureDependencies({
  bool pushAvailable = true,
  ConnectivityWatcher? connectivity,
}) async {
  final db = AppDatabase.onDevice();
  final platformConnectivity = connectivity == null
      ? PlatformConnectivityWatcher()
      : null;
  sl
    ..registerSingleton<SessionExpiry>(SessionExpiry())
    ..registerSingleton<SessionAlive>(SessionAlive())
    ..registerSingleton<TokenStore>(SecureTokenStore())
    ..registerSingleton<ProfileStore>(SecureProfileStore())
    ..registerSingleton<SunbulaApi>(
      createSunbulaApi(
        baseUrl: apiBaseUrl(),
        tokenStore: sl(),
        onSessionExpired: sl<SessionExpiry>().notify,
        onAuthenticatedResponse: sl<SessionAlive>().notify,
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
    ..registerSingleton<AppDatabase>(db)
    ..registerSingleton<SignedInAccount>(SignedInAccount())
    ..registerSingleton<ConnectivityWatcher>(
      connectivity ?? platformConnectivity!,
    )
    ..registerSingleton<OutboxRepository>(
      OutboxRepository(db: db, account: sl()),
    )
    ..registerSingleton<OfflineCache>(OfflineCache(db))
    ..registerSingleton<EndedSessionsStore>(EndedSessionsStore(db))
    ..registerSingleton<PushMessaging>(
      pushAvailable
          ? FirebasePushMessaging()
          : NoPushMessaging(
              Platform.isIOS ? DevicePlatform.ios : DevicePlatform.android,
            ),
    )
    ..registerSingleton<DeviceRegistration>(
      DeviceRegistration(
        push: sl(),
        registry: ApiDeviceRegistry(sl()),
        report: reportSyncError,
      ),
    )
    ..registerSingleton<AuthBloc>(
      AuthBloc(
        signIn: SignIn(sl()),
        redeemInvite: RedeemInvite(sl()),
        restoreSession: RestoreSession(sl()),
        refreshProfile: RefreshProfile(sl()),
        renameAccount: RenameAccount(sl()),
        signOut: SignOut(
          sl(),
          unsentCount: sl<OutboxRepository>().unsentCount,
          // Everything the phone holds for the account: what the server
          // said, and the classes ended here.
          clearAccountData: (accountId) async {
            await sl<OfflineCache>().clearAccount(accountId);
            await sl<EndedSessionsStore>().clearAccount(accountId);
          },
          // The server is told while the session still works.
          beforeSignOut: sl<DeviceRegistration>().signingOut,
          // Registered below; looked up when a sign-out runs.
          haltFetching: () => sl<PrefetchService>().halt(),
          resumeFetching: () => sl<PrefetchService>().resume(),
          reportError: (error, stack) => reportSyncError(
            error,
            stack,
            'while clearing the signed-out account\'s cache',
          ),
        ),
        sessionEnded: sl<AuthRepository>().sessionEnded,
        // Only Arabic ships, so the copy is looked up once, outside a widget.
        roleCopy: L10nRoleCopy(lookupAppLocalizations(const Locale('ar'))),
        clock: DamascusClock(),
      ),
    )
    ..registerLazySingleton<ChangePassword>(() => ChangePassword(sl()))
    ..registerSingleton<SyncEngine>(
      SyncEngine(
        outbox: sl(),
        sender: ApiOutboxSender(sl()),
        cache: sl(),
        account: sl(),
        connectivity: sl(),
        sessionValid: () async => await sl<TokenStore>().read() != null,
        sessionAlive: sl<SessionAlive>().confirmed,
      ),
    )
    ..registerLazySingleton<UnsentRecords>(
      () => OutboxUnsentRecords(
        outbox: sl(),
        cache: sl(),
        account: sl(),
        sendNow: sl<SyncEngine>().sendNow,
      ),
    )
    ..registerSingleton<PrefetchService>(
      PrefetchService(
        api: sl(),
        cache: sl(),
        account: sl(),
        profile: sl<AuthRepository>().cachedProfile,
        clock: DamascusClock(),
        sendQueuedFirst: sl<SyncEngine>().drain,
      ),
    )
    // Parsed on first use, off the main isolate.
    ..registerLazySingletonAsync<MushafRepository>(AssetMushafRepository.load)
    ..registerLazySingleton<PageFontLoader>(PageFontLoader.new)
    ..registerLazySingleton<MushafPageRenderer>(
      () => mushafRendererFor(
        MushafRendererKind.fromEnvironment(),
        fonts: sl<PageFontLoader>(),
      ),
    )
    ..registerLazySingleton<ClassSessionRepository>(
      () => ClassSessionRepositoryImpl(
        cache: sl(),
        outbox: sl(),
        ended: sl(),
        account: sl(),
        clock: DamascusClock(),
        mushaf: sl.getAsync<MushafRepository>(),
      ),
    )
    ..registerLazySingleton<RecitationRepository>(
      () => RecitationRepositoryImpl(
        cache: sl(),
        outbox: sl(),
        account: sl(),
        clock: DamascusClock(),
        mushaf: sl.getAsync<MushafRepository>(),
      ),
    )
    ..registerLazySingleton<ExternalLinks>(UrlLauncherLinks.new)
    ..registerLazySingleton<ManagerRepository>(
      () => ManagerRepositoryImpl(sl()),
    )
    ..registerLazySingleton<CircleFollowing>(
      () => PrefetchCircleFollowing(sl()),
    )
    ..registerLazySingleton<StudentRecordRepository>(
      () => StudentRecordRepositoryImpl(
        api: sl(),
        cache: sl(),
        outbox: sl(),
        account: sl(),
        clock: DamascusClock(),
        mushaf: sl.getAsync<MushafRepository>(),
      ),
    );
  await platformConnectivity?.start();
  await _startOfflineSync();
  _startPushRegistration();
}

/// Keeps this phone's push token registered for the signed-in guardian, and
/// tries a failed registration again when the connection comes back or the
/// app returns to the foreground.
void _startPushRegistration() {
  final registration = sl<DeviceRegistration>()..start();
  final auth = sl<AuthBloc>();
  String? guardianAccount(AuthState state) => switch (state) {
    AuthSignedIn(:final profile)
        when profile.roles.any((role) => role is GuardianRole) =>
      profile.accountId,
    _ => null,
  };
  // These subscriptions and the lifecycle listener live as long as the app.
  unawaited(registration.accountChanged(guardianAccount(auth.state)));
  auth.stream
      .map(guardianAccount)
      .distinct()
      .listen((account) => unawaited(registration.accountChanged(account)));
  sl<ConnectivityWatcher>().changes
      .where((online) => online)
      .listen((_) => unawaited(registration.retry()));
  AppLifecycleListener(onResume: () => unawaited(registration.retry()));
}

/// The notifications the user taps, the one that launched the app first,
/// for the app to open (the ones it cannot read are left out).
Stream<PushTarget> pushTaps() async* {
  final push = sl<PushMessaging>();
  try {
    if (await push.launchData() case final data?) {
      if (PushTarget.fromData(data) case final target?) {
        yield target;
      }
    }
  } catch (error, stack) {
    reportSyncError(error, stack, 'while reading the launching notification');
  }
  yield* push.tapped.map(PushTarget.fromData).where((t) => t != null).cast();
}

/// Ties the queue and the cache to the session and the app's life: the
/// signed-in account follows the session, and the outbox is sent (and the
/// cache filled) on sign-in, on return to the foreground and when the
/// connection comes back. All of it runs in the main isolate, where the auth
/// interceptor's single refresh lives.
Future<void> _startOfflineSync() async {
  final account = sl<SignedInAccount>();
  final auth = sl<AuthBloc>();
  void follow(AuthState state) => account.set(switch (state) {
    AuthSignedIn(:final profile) => profile.accountId,
    AuthRestoring() || AuthSignedOut() => null,
  });
  follow(auth.state);
  // These subscriptions and the lifecycle listener live as long as the app.
  auth.stream.listen(follow);
  unawaited(_purgeLeftovers(auth));
  final resumed = StreamController<void>.broadcast();
  AppLifecycleListener(onResume: () => resumed.add(null));

  final triggers = syncTriggers(
    account: account,
    connectivity: sl(),
    resumed: resumed.stream,
  );
  await sl<SyncEngine>().start(triggers);
  sl<PrefetchService>().listen(triggers);
}

/// Once the session is restored, removes what the phone holds for any
/// account but the signed-in one: left by a sign-out whose clear failed.
Future<void> _purgeLeftovers(AuthBloc auth) async {
  try {
    final settled = auth.state is AuthRestoring
        ? await auth.stream.firstWhere((s) => s is! AuthRestoring)
        : auth.state;
    final keep = switch (settled) {
      AuthSignedIn(:final profile) => profile.accountId,
      AuthRestoring() || AuthSignedOut() => null,
    };
    await sl<OfflineCache>().clearAllBut(keep);
    await sl<EndedSessionsStore>().clearAllBut(keep);
  } catch (error, stack) {
    reportSyncError(error, stack, 'while purging a signed-out cache');
  }
}
