import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:sunbula/core/network/dio_factory.dart';
import 'package:sunbula/core/network/session_expiry.dart';
import 'package:sunbula/core/storage/token_store.dart';
import 'package:sunbula/core/time/damascus_clock.dart';
import 'package:sunbula/features/auth/data/auth_repository_impl.dart';
import 'package:sunbula/features/auth/domain/redeem_invite.dart';
import 'package:sunbula/features/auth/domain/refresh_profile.dart';
import 'package:sunbula/features/auth/domain/rename_account.dart';
import 'package:sunbula/features/auth/domain/restore_session.dart';
import 'package:sunbula/features/auth/domain/sign_in.dart';
import 'package:sunbula/features/auth/domain/sign_out.dart';
import 'package:sunbula/features/auth/presentation/auth_bloc.dart';
import 'package:sunbula/features/roles/presentation/l10n_role_copy.dart';
import 'package:sunbula/l10n/app_localizations.dart';

import '../../helpers/fake_http_adapter.dart';
import '../../helpers/memory_profile_store.dart';
import '../../helpers/memory_token_store.dart';

final AppLocalizations arabic = lookupAppLocalizations(const Locale('ar'));

/// The harness's "now": Tuesday 10 November 2026, noon in Damascus.
final DateTime harnessNow = DateTime.utc(2026, 11, 10, 9);

const Map<String, Object?> managerRole = {
  'role': 'MANAGER',
  'mosqueId': 'mosque-1',
  'mosqueName': 'مسجد النور',
  'activeCircleCount': 4,
  'activeStudentCount': 52,
};

const Map<String, Object?> teacherRole = {
  'role': 'TEACHER',
  'circleId': 'circle-1',
  'circleName': 'حلقة الفجر',
  'mosqueId': 'mosque-1',
  'mosqueName': 'مسجد النور',
  // Sunday, Tuesday and Thursday; [harnessNow] is a Tuesday.
  'scheduleDays': [0, 2, 4],
};

const Map<String, Object?> guardianRole = {
  'role': 'GUARDIAN',
  'studentId': 'student-1',
  'studentName': 'أحمد',
  'mosqueName': 'مسجد النور',
};

const Map<String, Object?> adminRole = {'role': 'ADMIN'};

/// A fake API for the auth routes. [roles] is what `GET /me` answers;
/// [redeemError] and [loginError] make `POST /auth/redeem` and
/// `POST /auth/login` fail ([loginStatus] for sign-in, else 401) with that
/// code.
class FakeAuthServer {
  FakeAuthServer({
    List<Map<String, Object?>>? roles,
    this.redeemError,
    this.loginError,
  }) : roles = roles ?? [managerRole, teacherRole];

  List<Map<String, Object?>> roles;
  String? redeemError;
  String? loginError;
  int loginStatus = 401;
  final List<String> calls = [];

  /// The JSON body of each request, in order.
  final List<Object?> bodies = [];

  /// The `Authorization` header of each request, in order.
  final List<String?> authorizations = [];

  /// When set, every route fails on the network.
  bool offline = false;

  /// When set, only `GET /me` fails on the network.
  bool offlineMe = false;

  /// When set, `GET /me` fails (500) with this code.
  String? meError;

  /// The account `GET /me` describes.
  String accountId = 'account-1';

  /// Its name; `PATCH /me` sets it.
  String fullName = 'خالد';

  /// When set, `POST /me/password` fails (401) with this code.
  String? passwordError;

  /// When set, the next `GET /me` waits for it before answering (with the
  /// account and roles of the moment it was asked).
  Completer<void>? holdNextMe;

  int _issued = 0;

  Map<String, Object?> _pair() {
    _issued++;
    return {
      'accessToken': 'access-$_issued',
      'refreshToken': 'refresh-$_issued',
    };
  }

  Future<FakeReply> handle(RequestOptions request) async {
    calls.add('${request.method} ${request.path}');
    bodies.add(request.data);
    authorizations.add(authorizationOf(request));
    if (offline || (offlineMe && request.path == '/api/v1/me')) {
      throw DioException.connectionError(
        requestOptions: request,
        reason: 'offline',
      );
    }
    return switch (request.path) {
      '/api/v1/auth/login' =>
        loginError == null
            ? FakeReply(201, _pair())
            : FakeReply.error(loginStatus, loginError!),
      '/api/v1/auth/redeem' =>
        redeemError == null
            ? FakeReply(201, _pair())
            : FakeReply.error(401, redeemError!),
      '/api/v1/auth/logout' => const FakeReply(204),
      '/api/v1/me/password' =>
        passwordError == null
            ? const FakeReply(204)
            : FakeReply.error(401, passwordError!),
      '/api/v1/me' when request.method == 'PATCH' => _rename(request.data),
      '/api/v1/me' when meError != null => FakeReply.error(500, meError!),
      '/api/v1/me' => await _me(),
      _ => FakeReply.error(404, 'ROUTE_NOT_FOUND'),
    };
  }

  Future<FakeReply> _rename(Object? body) async {
    fullName = (body! as Map)['fullName'] as String;
    return _me();
  }

  Future<FakeReply> _me() async {
    final reply = FakeReply(200, {
      'accountId': accountId,
      'phone': '+963944123456',
      'fullName': fullName,
      'roles': roles,
    });
    final hold = holdNextMe;
    if (hold != null) {
      holdNextMe = null;
      await hold.future;
    }
    return reply;
  }
}

/// The auth feature over a fake server, with stores that outlive a bloc, so
/// a second bloc is the app opening again.
class AuthHarness {
  AuthHarness({FakeAuthServer? server, this.unsent = 0})
    : server = server ?? FakeAuthServer() {
    final api = createSunbulaApi(
      baseUrl: 'https://api.test',
      tokenStore: tokens,
      onSessionExpired: expiry.notify,
      httpClientAdapter: FakeHttpAdapter(this.server.handle),
    );
    repository = AuthRepositoryImpl(
      api: api,
      tokenStore: tokens,
      profileStore: profiles,
      sessionExpiry: expiry,
    );
  }

  final FakeAuthServer server;
  final MemoryTokenStore tokens = MemoryTokenStore(null);
  final MemoryProfileStore profiles = MemoryProfileStore();
  final SessionExpiry expiry = SessionExpiry();
  late final AuthRepositoryImpl repository;

  /// What the outbox would report.
  int unsent;

  /// The accounts whose local data a sign-out cleared, in order.
  final List<String> cleared = [];

  /// When set, a sign-out waits for it before it counts the unsent records.
  Completer<void>? holdSignOut;

  AuthBloc newBloc() => AuthBloc(
    signIn: SignIn(repository),
    redeemInvite: RedeemInvite(repository),
    restoreSession: RestoreSession(repository),
    refreshProfile: RefreshProfile(repository),
    renameAccount: RenameAccount(repository),
    signOut: SignOut(
      repository,
      unsentCount: () async {
        await holdSignOut?.future;
        return unsent;
      },
      clearAccountData: (accountId) async => cleared.add(accountId),
    ),
    sessionEnded: repository.sessionEnded,
    roleCopy: L10nRoleCopy(arabic),
    clock: DamascusClock(now: () => harnessNow),
  );

  AuthTokens? get storedTokens => tokens.tokens;
}
