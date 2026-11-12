import 'package:freezed_annotation/freezed_annotation.dart';

part 'sync_status.freezed.dart';

/// Where sending stands, for the offline pill and the account screen.
///
/// Counts are records of the signed-in account: each attendance record and
/// each recitation counts once.
@freezed
abstract class SyncStatus with _$SyncStatus {
  const factory SyncStatus({
    /// The phone has a network connection.
    required bool online,

    /// Records waiting to be sent (or on the wire).
    required int pendingCount,

    /// Records the server refused; kept until a retry.
    required int failedCount,

    /// Records are being sent right now.
    required bool syncing,
  }) = _SyncStatus;

  const SyncStatus._();

  /// Records not yet accepted by the server, refused ones included.
  int get unsentCount => pendingCount + failedCount;

  /// The offline pill shows while the phone is offline or anything is
  /// unsent.
  bool get showsOfflinePill => !online || unsentCount > 0;
}
