import 'package:sunbula/features/auth/data/profile_store.dart';
import 'package:sunbula/features/auth/domain/profile.dart';

/// A [ProfileStore] in memory.
class MemoryProfileStore implements ProfileStore {
  Profile? profile;

  @override
  Future<Profile?> read() async => profile;

  @override
  Future<void> write(Profile profile) async => this.profile = profile;

  @override
  Future<void> clear() async => profile = null;
}
