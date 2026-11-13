import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'feedback_host.dart';

/// Action loading (owner, L3): while an action waits for the server, such as
/// signing in or saving a recitation, the deep-green veil covers the app with
/// the arch drawing itself and the action's "جارٍ …" [label].
///
/// Use it as a wrapper around a screen whose state says it is [busy], or
/// with [ArchVeil.run] around one future. Either way the veil takes every
/// tap, the keyboard goes, and back navigation is refused until the wait
/// ends. Only one veil shows at a time, however many waits want it. A wait
/// never hangs: every request has its own timeout, whose failure goes to the
/// snackbar.
class ArchVeil extends StatefulWidget {
  const ArchVeil({
    super.key,
    required this.busy,
    required this.label,
    required this.child,
  });

  final bool busy;
  final String label;
  final Widget child;

  /// Whether the veil is up, from the moment a wait asks for it (it is drawn
  /// a frame later). An action that waits under the veil checks this first,
  /// so a second tap in that frame does not start it twice.
  static bool isUp(BuildContext context) =>
      SunbulaFeedbackHost.of(context).veilShown;

  /// Shows the veil with [label] while [future] runs, and returns its result
  /// (or throws its error). Back navigation from [context]'s route is refused
  /// meanwhile.
  static Future<T> run<T>(
    BuildContext context,
    Future<T> future,
    String label,
  ) async {
    final host = SunbulaFeedbackHost.of(context);
    final route = ModalRoute.of(context);
    // No typing under the veil: the keyboard goes.
    FocusManager.instance.primaryFocus?.unfocus();
    final entry = _RefusePop();
    route?.registerPopEntry(entry);
    final hold = host.holdVeil(label);
    try {
      return await future;
    } finally {
      host.releaseVeil(hold);
      if (route != null && route.isActive) {
        route.unregisterPopEntry(entry);
      }
      entry.dispose();
    }
  }

  @override
  State<ArchVeil> createState() => _ArchVeilState();
}

class _ArchVeilState extends State<ArchVeil> {
  SunbulaFeedbackHostState? _host;
  Object? _hold;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _host = SunbulaFeedbackHost.of(context);
    _sync();
  }

  @override
  void didUpdateWidget(ArchVeil oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.label != widget.label) {
      _release();
    }
    _sync();
  }

  @override
  void dispose() {
    _release();
    super.dispose();
  }

  void _sync() {
    if (widget.busy) {
      _hold ??= _host?.holdVeil(widget.label);
    } else {
      _release();
    }
  }

  void _release() {
    final hold = _hold;
    if (hold != null) {
      _host?.releaseVeil(hold);
      _hold = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    // The host's veil shows from the next frame; the screen refuses taps,
    // typing (its fields lose focus, so the keyboard goes) and back
    // navigation from this one.
    return PopScope(
      canPop: !widget.busy,
      child: AbsorbPointer(
        absorbing: widget.busy,
        child: ExcludeFocus(excluding: widget.busy, child: widget.child),
      ),
    );
  }
}

/// Refuses back navigation from its route while registered.
class _RefusePop extends PopEntry<Object?> {
  final ValueNotifier<bool> _canPop = ValueNotifier<bool>(false);

  @override
  ValueListenable<bool> get canPopNotifier => _canPop;

  @override
  void onPopInvokedWithResult(bool didPop, Object? result) {}

  void dispose() => _canPop.dispose();
}
