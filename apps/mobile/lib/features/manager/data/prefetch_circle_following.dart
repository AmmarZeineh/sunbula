import '../../../core/network/api_failure.dart';
import '../../class_session/data/prefetch_service.dart';
import '../domain/circle_following.dart';
import '../domain/manager_repository.dart';

/// [CircleFollowing] through the [PrefetchService].
class PrefetchCircleFollowing implements CircleFollowing {
  const PrefetchCircleFollowing(this._prefetch);

  final PrefetchService _prefetch;

  @override
  Future<void> follow(String circleId) async {
    final bool found;
    try {
      found = await _prefetch.follow(circleId);
    } on ApiFailure catch (failure) {
      throw switch (failure) {
        NetworkFailure() => const ManagerOffline(),
        ServerFailure(:final code) => ManagerRefused(code),
        UnexpectedFailure() => const ManagerUnexpected(),
      };
    }
    if (!found) {
      throw const ManagerRefused('CIRCLE_NOT_FOUND');
    }
  }
}
