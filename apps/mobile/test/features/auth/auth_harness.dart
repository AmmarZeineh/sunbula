import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:sunbula/core/network/dio_factory.dart';
import 'package:sunbula/core/network/session_expiry.dart';
import 'package:sunbula/core/storage/token_store.dart';
import 'package:sunbula/features/auth/data/auth_repository_impl.dart';
import 'package:sunbula/features/auth/domain/redeem_invite.dart';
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

const Map<String, Object?> managerRole = {
  'role': 'MANAGER',
  'mosqueId': 'mosque-1',
  'mosqueName': 'مسجد النور',
};

const Map<String, Object?> teacherRole = {
  'role': 'TEACHER',
  'circleId': 'circle-1',
  'circleName': 'حلقة الفجر',
  'mosqueId': 'mosque-1',
  'mosqueName': 'مسجد النور',
};

const Map<String, Object?> guardianRole = {
  'role': 'GUARDIAN',
  'studentId': 'student-1',
  'studentName': 'أحمد',
  'mosqueName': 'مسجد النور',
};

const Map<String, Object?> adminRole = {'role': 'ADMIN'};

/// A fake API for the auth routes. [roles] is what `GET /me` answers;
/// [redeemError] makes `POST /auth/redeem` fail with that code.
class FakeAuthServer {
  FakeAuthServer({List<Map<String, Object?>>? roles, this.redeemError})
    : roles = roles ?? [managerRole, teacherRole];

  List<Map<String, Object?>> roles;
  String? redeemError;
  final List<String> calls = [];

  /// The JSON body of each request, in order.
  final List<Object?> bodies = [];

  /// The `Authorization` header of each request, in order.
  final List<String?> authorizations = [];

  /// When set, every route fails on the network.
  bool offline = false;

  /// When set, only `GET /me` fails on the network.
  bool offlineMe = false;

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
      '/api/v1/auth/login' => FakeReply(201, _pair()),
      '/api/v1/auth/redeem' =>
        redeemError == null
            ? FakeReply(201, _pair())
            : FakeReply.error(401, redeemError!),
      '/api/v1/auth/logout' => const FakeReply(204),
      '/api/v1/me' => FakeReply(200, {
        'accountId': 'account-1',
        'phone': '+963944123456',
        'fullName': 'خالد',
        'roles': roles,
      }),
      _ => FakeReply.error(404, 'ROUTE_NOT_FOUND'),
    };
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

  AuthBloc newBloc() => AuthBloc(
    signIn: SignIn(repository),
    redeemInvite: RedeemInvite(repository),
    restoreSession: RestoreSession(repository),
    signOut: SignOut(repository, unsentCount: () async => unsent),
    sessionEnded: repository.sessionEnded,
    roleCopy: L10nRoleCopy(arabic),
  );

  AuthTokens? get storedTokens => tokens.tokens;
}
