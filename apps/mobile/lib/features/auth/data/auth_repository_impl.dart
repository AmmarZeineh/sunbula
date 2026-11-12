import 'package:dio/dio.dart';
import 'package:sunbula_api/sunbula_api.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/network/session_expiry.dart';
import '../../../core/storage/token_store.dart';
import '../domain/auth_error.dart';
import '../domain/auth_outcome.dart';
import '../domain/auth_repository.dart';
import '../domain/profile.dart';
import 'profile_mapper.dart';
import 'profile_store.dart';

/// [AuthRepository] over the API, the keystore tokens and the saved profile.
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required SunbulaApi api,
    required TokenStore tokenStore,
    required ProfileStore profileStore,
    required SessionExpiry sessionExpiry,
  }) : _auth = api.getAuthApi(),
       _me = api.getMeApi(),
       _tokens = tokenStore,
       _profiles = profileStore,
       _expiry = sessionExpiry;

  final AuthApi _auth;
  final MeApi _me;
  final TokenStore _tokens;
  final ProfileStore _profiles;
  final SessionExpiry _expiry;

  /// Bumped whenever a session starts or ends. A profile load writes its
  /// result only if no session started or ended while it was on the wire, so
  /// a late answer for an account that has signed out can never become the
  /// profile of the next one.
  int _generation = 0;

  @override
  Future<AuthOutcome> signIn({
    required String phone,
    required String password,
  }) => _startSession(
    () => _auth.authControllerLoginRoute(
      loginDto: LoginDto(
        (b) => b
          ..phone = phone
          ..password = password,
      ),
    ),
  );

  @override
  Future<AuthOutcome> redeemInvite({
    required String phone,
    required String code,
    required String password,
  }) => _startSession(
    () => _auth.authControllerRedeemRoute(
      redeemInviteDto: RedeemInviteDto(
        (b) => b
          ..phone = phone
          ..code = code
          ..password = password,
      ),
    ),
  );

  /// Stores the pair [request] returns, then loads the profile. If either
  /// step fails, the session is dropped again.
  Future<AuthOutcome> _startSession(
    Future<Response<TokenPairDto>> Function() request,
  ) async {
    _generation++;
    final AuthOutcome outcome = await _guard(() async {
      final pair = _body(await request());
      await _tokens.write(
        AuthTokens(
          accessToken: pair.accessToken,
          refreshToken: pair.refreshToken,
        ),
      );
      return refreshProfile();
    });
    if (outcome is AuthFailed) {
      await _forget();
    }
    return outcome;
  }

  @override
  Future<bool> hasSession() async => await _tokens.read() != null;

  @override
  Future<Profile?> cachedProfile() => _profiles.read();

  @override
  Future<AuthOutcome> refreshProfile() {
    final generation = _generation;
    return _guard(() async {
      final profile = profileFromMe(_body(await _me.meControllerMe()));
      if (generation != _generation) {
        return const AuthFailed(AuthSessionChanged());
      }
      await _profiles.write(profile);
      return AuthSucceeded(profile);
    });
  }

  @override
  Future<AuthOutcome> rename(String fullName) {
    final generation = _generation;
    return _guard(() async {
      final profile = profileFromMe(
        _body(
          await _me.meControllerUpdate(
            updateMeDto: UpdateMeDto((b) => b..fullName = fullName),
          ),
        ),
      );
      if (generation != _generation) {
        return const AuthFailed(AuthSessionChanged());
      }
      await _profiles.write(profile);
      return AuthSucceeded(profile);
    });
  }

  @override
  Future<AuthOutcome> changePassword({
    required String current,
    required String next,
  }) {
    final generation = _generation;
    return _guard(() async {
      final profile = await _profiles.read();
      if (profile == null) {
        return const AuthFailed(AuthSessionChanged());
      }
      await _me.meControllerPassword(
        changePasswordDto: ChangePasswordDto(
          (b) => b
            ..currentPassword = current
            ..newPassword = next,
        ),
      );
      // Every session of the account has just ended on the server: a new
      // one keeps this phone signed in, as the same account.
      try {
        final pair = _body(
          await _auth.authControllerLoginRoute(
            loginDto: LoginDto(
              (b) => b
                ..phone = profile.phone
                ..password = next,
            ),
          ),
        );
        if (generation == _generation) {
          await _tokens.write(
            AuthTokens(
              accessToken: pair.accessToken,
              refreshToken: pair.refreshToken,
            ),
          );
        }
      } on DioException {
        // The password is changed all the same; the old session ends when
        // its access expires, and the new password signs in.
      }
      return AuthSucceeded(profile);
    });
  }

  @override
  Future<void> signOut() async {
    final tokens = await _tokens.read();
    await _forget();
    if (tokens != null) {
      // Revokes the session on the server when online. Offline, the
      // refresh token simply expires there.
      _auth
          .authControllerLogoutRoute(
            logoutDto: LogoutDto((b) => b.refreshToken = tokens.refreshToken),
          )
          .ignore();
    }
  }

  @override
  Stream<void> get sessionEnded => _expiry.expired.asyncMap((_) {
    // The session is over: a profile load still on the wire must not save
    // the ended account's profile.
    _generation++;
    return _profiles.clear();
  });

  Future<void> _forget() async {
    _generation++;
    await _tokens.clear();
    await _profiles.clear();
  }

  static T _body<T>(Response<T> response) {
    final body = response.data;
    if (body == null) {
      throw const _EmptyBody();
    }
    return body;
  }

  /// Runs [action], turning what can go wrong on the way into an [AuthError].
  static Future<AuthOutcome> _guard(
    Future<AuthOutcome> Function() action,
  ) async {
    try {
      return await action();
    } on DioException catch (e) {
      return AuthFailed(_errorOf(ApiFailure.fromDioException(e)));
    } on Exception {
      // A keystore that refused a write, or a body the app cannot read.
      return const AuthFailed(AuthUnexpected());
    }
  }

  static AuthError _errorOf(ApiFailure failure) => switch (failure) {
    NetworkFailure() => const AuthOffline(),
    ServerFailure(:final code) => AuthRefused(code),
    UnexpectedFailure() => const AuthUnexpected(),
  };
}

class _EmptyBody implements Exception {
  const _EmptyBody();
}
