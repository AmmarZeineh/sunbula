import 'dart:async';

import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../errors/failure_kind.dart';
import '../icons.dart';
import '../tokens.dart';
import 'feedback_host.dart';

/// Whether a snackbar reports a failure (rose) or a success (emerald).
enum SnackbarTone { failure, success }

/// What a snackbar says, and its optional action.
@immutable
class SnackbarContent {
  const SnackbarContent({
    required this.title,
    this.detail,
    this.tone = SnackbarTone.failure,
    this.icon,
    this.actionLabel,
    this.onAction,
  }) : assert(
         (actionLabel == null) == (onAction == null),
         'An action needs both its label and its callback.',
       );

  final String title;
  final String? detail;
  final SnackbarTone tone;

  /// The icon in the tile; by default a check for a success and an alert
  /// for a failure.
  final IconData? icon;

  final String? actionLabel;
  final VoidCallback? onAction;
}

/// The snackbar (owner, F2 in `m-feedback.html`): a white card that drops
/// from the top over the header, with a rose leading edge for a failure or an
/// emerald one for a success, an icon tile, a bold [SnackbarContent.title],
/// one line of detail and ✕.
///
/// Shown with [SunbulaSnackbar.show], from any screen. It leaves by itself
/// after [duration], or stays while it offers an action. Only one shows at a
/// time; a new one replaces it. With reduced motion it appears without the
/// drop.
class SunbulaSnackbar extends StatelessWidget {
  const SunbulaSnackbar({super.key, required this.content, this.onClose});

  /// How long a snackbar without an action stays.
  static const Duration duration = Duration(seconds: 4);

  /// The leading edge, keyed for tests of its color.
  static const Key edgeKey = ValueKey<String>('sunbula-snackbar-edge');

  final SnackbarContent content;
  final VoidCallback? onClose;

  /// Drops a snackbar with [title] and [detail] from the top of the app.
  static void show(
    BuildContext context, {
    required String title,
    String? detail,
    SnackbarTone tone = SnackbarTone.failure,
    IconData? icon,
    String? actionLabel,
    VoidCallback? onAction,
  }) => SunbulaFeedbackHost.of(context).showSnackbar(
    SnackbarContent(
      title: title,
      detail: detail,
      tone: tone,
      icon: icon,
      actionLabel: actionLabel,
      onAction: onAction,
    ),
  );

  /// Drops the failure snackbar for an action that failed with [kind]:
  /// without a connection the approved no-connection copy, otherwise
  /// [message] (the Arabic message of the error code).
  static void showFailure(
    BuildContext context, {
    required FailureKind kind,
    required String message,
  }) {
    final l10n = AppLocalizations.of(context);
    if (kind == FailureKind.connection) {
      show(
        context,
        title: l10n.feedbackNoConnectionTitle,
        detail: l10n.feedbackNoConnectionDetail,
        icon: SunbulaIcons.noSignal,
      );
    } else {
      show(context, title: message);
    }
  }

  /// Takes the snackbar away, if one is showing.
  static void hide(BuildContext context) =>
      SunbulaFeedbackHost.of(context).hideSnackbar();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final success = content.tone == SnackbarTone.success;
    final accent = success ? SunbulaColors.emerald : SunbulaColors.rose;
    final detail = content.detail;
    final actionLabel = content.actionLabel;
    // Never cut: the lines wrap as far as they need; past [maxHeightShare]
    // of the screen the card scrolls inside.
    final maxHeight = MediaQuery.sizeOf(context).height * maxHeightShare;
    return Semantics(
      liveRegion: true,
      container: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: DecoratedBox(
          decoration: const BoxDecoration(boxShadow: SunbulaShadows.snackbar),
          child: Material(
            color: SunbulaColors.surface,
            borderRadius: BorderRadius.circular(_radius),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: _edge),
                  child: Row(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsetsDirectional.fromSTEB(
                            9,
                            11,
                            0,
                            11,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 30,
                                height: 30,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: success
                                      ? SunbulaColors.leaf
                                      : SunbulaColors.roseTint,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  content.icon ??
                                      (success
                                          ? SunbulaIcons.done
                                          : SunbulaIcons.alert),
                                  size: 16,
                                  color: accent,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      content.title,
                                      style: SunbulaType.body.copyWith(
                                        color: SunbulaColors.ink,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    if (detail != null)
                                      Text(
                                        detail,
                                        style: SunbulaType.small.copyWith(
                                          color: SunbulaColors.mute,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (actionLabel != null)
                                TextButton(
                                  onPressed: content.onAction,
                                  style: TextButton.styleFrom(
                                    foregroundColor: SunbulaColors.emerald,
                                    textStyle: SunbulaType.buttonSmall,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: SunbulaSpace.sm,
                                    ),
                                    minimumSize: const Size(48, 48),
                                  ),
                                  child: Text(actionLabel),
                                ),
                            ],
                          ),
                        ),
                      ),
                      Semantics(
                        container: true,
                        button: true,
                        label: l10n.feedbackClose,
                        child: InkWell(
                          onTap: onClose,
                          child: const SizedBox(
                            width: 44,
                            height: 48,
                            child: ExcludeSemantics(
                              child: Icon(
                                SunbulaIcons.close,
                                size: 16,
                                color: SunbulaColors.mute,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  width: _edge,
                  child: ColoredBox(key: edgeKey, color: accent),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The most of the screen's height a snackbar takes; a longer one scrolls.
  static const double maxHeightShare = 0.4;

  static const double _edge = 4;
  static const double _radius = 18;
}

/// The snackbar layer of `SunbulaFeedbackHost`: drops [content] in from the
/// top (each time [serial] changes) and calls [onDismissed] after
/// [SunbulaSnackbar.duration], or when ✕ is pressed.
class SnackbarLayer extends StatefulWidget {
  const SnackbarLayer({
    super.key,
    required this.content,
    required this.serial,
    required this.onDismissed,
  });

  final SnackbarContent? content;
  final int serial;
  final VoidCallback onDismissed;

  /// The drop: CSS `drop .5s cubic-bezier(.2,.9,.3,1.2)`, a slight overshoot.
  static const Duration drop = Duration(milliseconds: 500);
  static const Duration leave = Duration(milliseconds: 200);

  @override
  State<SnackbarLayer> createState() => _SnackbarLayerState();
}

class _SnackbarLayerState extends State<SnackbarLayer>
    with SingleTickerProviderStateMixin {
  static const Curve _dropCurve = Cubic(0.2, 0.9, 0.3, 1.2);

  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: SnackbarLayer.drop,
    reverseDuration: SnackbarLayer.leave,
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _motion,
    curve: _dropCurve,
    reverseCurve: Curves.easeIn,
  );

  /// The content on screen, kept while it leaves.
  SnackbarContent? _shown;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _motion.addStatusListener((status) {
      // Restarting the drop passes through dismissed too; only a snackbar
      // that has left is cleared.
      if (status == AnimationStatus.dismissed && widget.content == null) {
        setState(() => _shown = null);
      }
    });
    if (widget.content != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _enter());
    }
  }

  @override
  void didUpdateWidget(SnackbarLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.content != null && widget.serial != oldWidget.serial) {
      _enter();
    } else if (widget.content == null && oldWidget.content != null) {
      _leave();
    }
  }

  void _enter() {
    final content = widget.content;
    if (!mounted || content == null) {
      return;
    }
    _shown = content;
    _timer?.cancel();
    _timer = content.actionLabel == null
        ? Timer(SunbulaSnackbar.duration, widget.onDismissed)
        : null;
    if (MediaQuery.disableAnimationsOf(context)) {
      _motion.value = 1;
    } else {
      _motion.forward(from: 0);
    }
  }

  void _leave() {
    _timer?.cancel();
    _timer = null;
    if (MediaQuery.disableAnimationsOf(context)) {
      _motion.value = 0;
    } else {
      _motion.reverse();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _curve.dispose();
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = _shown;
    if (shown == null) {
      return const SizedBox.shrink();
    }
    final top = MediaQuery.viewPaddingOf(context).top;
    return Stack(
      children: [
        Positioned(
          top: top + _topGap,
          left: _sideGap,
          right: _sideGap,
          child: SafeArea(
            top: false,
            bottom: false,
            child: AnimatedBuilder(
              animation: _curve,
              builder: (context, child) => Opacity(
                opacity: _curve.value.clamp(0.0, 1.0),
                child: Transform.translate(
                  offset: Offset(0, (1 - _curve.value) * -30),
                  child: child,
                ),
              ),
              child: SunbulaSnackbar(
                content: shown,
                onClose: widget.onDismissed,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Below the status bar, as in the mockup.
  static const double _topGap = 6;
  static const double _sideGap = 14;
}
