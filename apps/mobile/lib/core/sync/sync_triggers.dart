import 'dart:async';

import 'connectivity_watcher.dart';
import 'signed_in_account.dart';

/// A moment worth sending what is queued and fetching what is new.
enum SyncTrigger {
  /// An account signed in (or the app opened on a stored session).
  signedIn,

  /// The app came back to the foreground.
  resumed,

  /// The phone was offline and has a connection again.
  reconnected,
}

/// The [SyncTrigger]s of the app's life: [account] gaining an id, [resumed]
/// firing, and [connectivity] going from offline to online.
Stream<SyncTrigger> syncTriggers({
  required SignedInAccount account,
  required ConnectivityWatcher connectivity,
  required Stream<void> resumed,
}) {
  final subscriptions = <StreamSubscription<Object?>>[];
  late final StreamController<SyncTrigger> controller;
  controller = StreamController<SyncTrigger>.broadcast(
    onListen: () => subscriptions.addAll([
      account.changes
          .where((id) => id != null)
          .listen((_) => controller.add(SyncTrigger.signedIn)),
      resumed.listen((_) => controller.add(SyncTrigger.resumed)),
      connectivity.changes
          .where((online) => online)
          .listen((_) => controller.add(SyncTrigger.reconnected)),
    ]),
    onCancel: () async {
      final cancelling = [for (final s in subscriptions) s.cancel()];
      subscriptions.clear();
      await Future.wait(cancelling);
    },
  );
  return controller.stream;
}
