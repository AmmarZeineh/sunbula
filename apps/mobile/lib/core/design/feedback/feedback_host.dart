import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'arch_veil_view.dart';
import 'sunbula_snackbar.dart';

/// The app-wide layers above every screen: the one arch veil and the one
/// snackbar. Placed once around the navigator (`MaterialApp.builder`), so
/// `ArchVeil.run` and `SunbulaSnackbar.show` work from any screen without a
/// Scaffold.
///
/// The snackbar is the top layer: it shows over the veil, also while the
/// veil fades out.
class SunbulaFeedbackHost extends StatefulWidget {
  const SunbulaFeedbackHost({super.key, required this.child});

  final Widget child;

  /// The host above [context]. There is always one in the app.
  static SunbulaFeedbackHostState of(BuildContext context) {
    final host = context.findAncestorStateOfType<SunbulaFeedbackHostState>();
    assert(host != null, 'No SunbulaFeedbackHost above this context.');
    return host!;
  }

  @override
  State<SunbulaFeedbackHost> createState() => SunbulaFeedbackHostState();
}

class SunbulaFeedbackHostState extends State<SunbulaFeedbackHost> {
  /// Each wait that wants the veil, oldest first. One veil shows while any
  /// is held, with the newest label.
  final List<_VeilHold> _holds = [];

  /// The snackbar showing, if any.
  SnackbarContent? _snackbar;

  /// Bumped with each new snackbar, so a replacement drops in afresh.
  int _snackbarSerial = 0;

  /// Shows the veil with [label] until the returned hold is released with
  /// [releaseVeil].
  Object holdVeil(String label) {
    final hold = _VeilHold(label);
    _update(() => _holds.add(hold));
    return hold;
  }

  void releaseVeil(Object hold) {
    if (_holds.contains(hold)) {
      _update(() => _holds.remove(hold));
    }
  }

  /// Whether the veil is showing.
  bool get veilShown => _holds.isNotEmpty;

  /// Shows [content], replacing the snackbar showing, if any.
  void showSnackbar(SnackbarContent content) => _update(() {
    _snackbar = content;
    _snackbarSerial++;
  });

  /// Takes away a snackbar that offers an action (it stays until closed),
  /// such as when the session ends: its action belongs to a screen that is
  /// gone.
  void hideActionSnackbar() {
    if (_snackbar?.actionLabel != null) {
      hideSnackbar();
    }
  }

  /// Takes the snackbar away, if one is showing.
  void hideSnackbar() {
    if (_snackbar != null) {
      _update(() => _snackbar = null);
    }
  }

  /// Applies [change] at once and rebuilds: now, or right after the frame
  /// when called while the tree is building (a screen's veil wrapper turning
  /// on in its build), since an ancestor cannot rebuild then.
  void _update(VoidCallback change) {
    change();
    if (!mounted) {
      return;
    }
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {});
        }
      });
      SchedulerBinding.instance.ensureVisualUpdate();
    } else {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: widget.child),
        Positioned.fill(
          child: ArchVeilLayer(
            label: _holds.isEmpty ? null : _holds.last.label,
          ),
        ),
        Positioned.fill(
          child: SnackbarLayer(
            content: _snackbar,
            serial: _snackbarSerial,
            onDismissed: hideSnackbar,
          ),
        ),
      ],
    );
  }
}

class _VeilHold {
  _VeilHold(this.label);

  final String label;
}
