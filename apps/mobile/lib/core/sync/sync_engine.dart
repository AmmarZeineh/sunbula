import 'dart:async';

import '../db/offline_cache.dart';
import '../domain/local_date.dart';
import '../network/api_failure.dart';
import 'connectivity_watcher.dart';
import 'outbox_item.dart';
import 'outbox_repository.dart';
import 'outbox_sender.dart';
import 'signed_in_account.dart';
import 'sync_status.dart';
import 'sync_triggers.dart';

/// Sends the outbox to the server, in the main isolate.
///
/// [drain] sends the signed-in account's items one at a time, oldest
/// first. Each ends one of four ways:
/// - accepted: it leaves the queue (an attendance request's refused records
///   stay as refused items);
/// - refused for good ([ApiFailure.isPermanent]): kept as failed, counted as
///   unsent, until a retry;
/// - session ended (a 401 the auth interceptor could not refresh): it waits,
///   and the queue pauses until the account signs in again;
/// - not answered (offline, a timeout, a server error): it waits 5 s ×
///   2^attempts, at most 15 min, and the items after it wait with it, so
///   records still reach the server in the order they were made.
///
/// Once [start]ed, it drains when the account signs in, the app returns to
/// the foreground, the connection comes back (without waiting out the
/// backoff), something is queued, and every [pollInterval] while items
/// wait.
class SyncEngine {
  SyncEngine({
    required this._outbox,
    required this._sender,
    required this._cache,
    required this._account,
    required this._connectivity,
    DateTime Function()? now,
    this.pollInterval = const Duration(seconds: 60),
  }) : _now = now ?? DateTime.now;

  static const Duration firstBackoff = Duration(seconds: 5);
  static const Duration maxBackoff = Duration(minutes: 15);

  /// How long an item waits after its [attempts]-th failed attempt (0 for
  /// the first): 5 s × 2^attempts, at most 15 min.
  static Duration backoffAfter(int attempts) {
    // 5 s × 2^8 is past the cap already.
    if (attempts >= 8) {
      return maxBackoff;
    }
    final backoff = firstBackoff * (1 << attempts);
    return backoff > maxBackoff ? maxBackoff : backoff;
  }

  final OutboxRepository _outbox;
  final OutboxSender _sender;
  final OfflineCache _cache;
  final SignedInAccount _account;
  final ConnectivityWatcher _connectivity;
  final DateTime Function() _now;

  /// How often waiting items are tried again.
  final Duration pollInterval;

  Future<void>? _draining;
  bool _drainAgain = false;
  bool _disposed = false;

  /// The account whose session ended mid-send; its queue waits for it to
  /// sign in again.
  String? _pausedFor;

  final List<StreamSubscription<Object?>> _subscriptions = [];
  Timer? _poll;
  Timer? _wake;

  bool _syncing = false;
  final StreamController<bool> _syncingChanges =
      StreamController<bool>.broadcast();

  /// Puts items a crash left on the wire back in the queue, then follows
  /// [triggers], [OutboxRepository.queued] and the clock.
  Future<void> start(Stream<SyncTrigger> triggers) async {
    await _outbox.releaseSending();
    _subscriptions.addAll([
      triggers.listen(_onTrigger),
      _outbox.queued.listen((_) => drain()),
      _outbox.watchCounts().listen(_followCounts),
    ]);
    unawaited(drain());
  }

  /// Sends the signed-in account's due items, oldest first, until the queue
  /// is empty or an item must wait. A call during a drain makes it look
  /// again once done, and completes with it.
  Future<void> drain() {
    final running = _draining;
    if (running != null) {
      _drainAgain = true;
      return running;
    }
    return _draining = _drainUntilQuiet().whenComplete(() => _draining = null);
  }

  /// Where sending stands, now and on each change.
  Stream<SyncStatus> watchStatus() {
    late final StreamController<SyncStatus> controller;
    final subscriptions = <StreamSubscription<Object?>>[];
    var counts = OutboxCounts.none;
    var countsKnown = false;
    void emit() {
      if (!countsKnown) {
        return;
      }
      controller.add(
        SyncStatus(
          online: _connectivity.isOnline,
          pendingCount: counts.pending,
          failedCount: counts.failed,
          syncing: _syncing,
        ),
      );
    }

    controller = StreamController<SyncStatus>(
      onListen: () => subscriptions.addAll([
        _outbox.watchCounts().listen((next) {
          counts = next;
          countsKnown = true;
          emit();
        }),
        _connectivity.changes.listen((_) => emit()),
        _syncingChanges.stream.listen((_) => emit()),
      ]),
      onCancel: () => Future.wait([for (final s in subscriptions) s.cancel()]),
    );
    return controller.stream.distinct();
  }

  /// Stops following the triggers and the clock. A send on the wire ends,
  /// and nothing more is sent.
  Future<void> dispose() async {
    _disposed = true;
    _poll?.cancel();
    _wake?.cancel();
    await Future.wait([for (final s in _subscriptions) s.cancel()]);
    _subscriptions.clear();
    await _draining;
    await _syncingChanges.close();
  }

  Future<void> _onTrigger(SyncTrigger trigger) async {
    switch (trigger) {
      case SyncTrigger.signedIn:
        // A queue paused by an ended session goes on once the account is
        // back.
        _pausedFor = null;
      case SyncTrigger.reconnected:
        // The connection is back: what waited for it goes now.
        if (_account.id case final accountId?) {
          await _outbox.clearBackoff(accountId);
        }
      case SyncTrigger.resumed:
        break;
    }
    await drain();
  }

  /// A timer runs while items wait (refused ones wait for a retry, not for
  /// the clock).
  void _followCounts(OutboxCounts counts) {
    if (counts.pending == 0) {
      _poll?.cancel();
      _poll = null;
    } else {
      _poll ??= Timer.periodic(pollInterval, (_) => drain());
    }
  }

  Future<void> _drainUntilQuiet() async {
    do {
      _drainAgain = false;
      await _drainOnce();
    } while (_drainAgain && !_disposed);
  }

  Future<void> _drainOnce() async {
    final accountId = _account.id;
    if (accountId == null || accountId == _pausedFor) {
      return;
    }
    try {
      while (!_disposed && _account.id == accountId) {
        final claim = await _outbox.claimNext(accountId, now: _now());
        final item = claim.item;
        if (item == null) {
          if (claim.notBefore case final notBefore?) {
            _wakeAt(notBefore);
          }
          return;
        }
        _setSyncing(true);
        if (!await _send(item)) {
          return;
        }
      }
    } finally {
      _setSyncing(false);
    }
  }

  /// Sends [item] and records how it ended. False when the queue must stop
  /// here (the item waits, or the session ended).
  Future<bool> _send(OutboxItem item) async {
    final SendOutcome outcome;
    try {
      outcome = await _sender.send(item);
    } catch (error, stack) {
      // A bug, or a keystore that failed: the item waits like an
      // unanswered one, and the error is reported.
      await _retryLater(item, null);
      Zone.current.handleUncaughtError(error, stack);
      return false;
    }
    switch (outcome) {
      case Delivered(:final rejected, :final answer):
        if (answer != null) {
          await _cacheAnswer(item, answer);
        }
        if (rejected.isEmpty) {
          await _outbox.markSent(item);
        } else {
          await _outbox.markPartlyRejected(item, rejected);
        }
        return true;
      case Unsendable():
        await _outbox.markFailed(item, Unsendable.code);
        return true;
      case SendFailed(failure: ServerFailure(status: 401)):
        await _outbox.markPaused(item);
        _pausedFor = item.accountId;
        return false;
      case SendFailed(failure: ServerFailure failure) when failure.isPermanent:
        await _outbox.markFailed(item, failure.code);
        return true;
      case SendFailed(:final failure):
        await _retryLater(item, failure is ServerFailure ? failure.code : null);
        return false;
    }
  }

  Future<void> _retryLater(OutboxItem item, String? code) async {
    final notBefore = _now().add(backoffAfter(item.attempts));
    await _outbox.markRetry(item, notBefore: notBefore, code: code);
    _wakeAt(notBefore);
  }

  /// Keeps the cache in step with what the server now holds, so a screen
  /// reading it shows the records just sent.
  Future<void> _cacheAnswer(OutboxItem item, Map<String, Object?> answer) {
    switch (item.kind) {
      case OutboxKind.attendance:
        final sheet = {...answer}..remove('results');
        return _cache.saveSheet(
          item.accountId,
          item.payload['circleId']! as String,
          LocalDate.parse(item.payload['date']! as String),
          sheet,
          fetchedAt: _now().toUtc(),
        );
      case OutboxKind.recitation:
        return _cache.addRecitation(
          item.accountId,
          item.payload['studentId']! as String,
          answer,
        );
    }
  }

  void _wakeAt(DateTime at) {
    if (_disposed) {
      return;
    }
    _wake?.cancel();
    final delay = at.difference(_now());
    _wake = Timer(delay.isNegative ? Duration.zero : delay, drain);
  }

  void _setSyncing(bool syncing) {
    if (syncing != _syncing && !_syncingChanges.isClosed) {
      _syncing = syncing;
      _syncingChanges.add(syncing);
    }
  }
}
