import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/di.dart';
import '../../../core/design/feedback/failure_view.dart';
import '../../../core/design/feedback/shimmer.dart';
import '../../../core/design/feedback/shimmer_layouts.dart';
import '../../../core/design/feedback/sunbula_snackbar.dart';
import '../../../core/design/motion/sunbula_switcher.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/form_layout.dart';
import '../../../core/design/widgets/outline_button.dart';
import '../../../core/format/arabic_format.dart';
import '../../../core/time/damascus_clock.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/manager_models.dart';
import '../domain/manager_repository.dart';
import 'manager_error_message.dart';

/// A transfer code for [student], made as the screen opens and shown this
/// once with its expiry; another mosque's manager redeems it. Making a new
/// one voids the old.
class TransferCodeScreen extends StatefulWidget {
  const TransferCodeScreen({super.key, required this.student, this.repository});

  final MosqueStudent student;

  /// The app's by default.
  final ManagerRepository? repository;

  @override
  State<TransferCodeScreen> createState() => _TransferCodeScreenState();
}

class _TransferCodeScreenState extends State<TransferCodeScreen> {
  late Future<TransferCode> _code = _make();

  Future<TransferCode> _make() => (widget.repository ?? sl<ManagerRepository>())
      .transferCode(widget.student.id);

  Future<void> _retry() {
    setState(() => _code = _make());
    return _code.then((_) {});
  }

  Future<void> _copy(TransferCode code) async {
    await Clipboard.setData(ClipboardData(text: code.code));
    if (mounted) {
      SunbulaSnackbar.show(
        context,
        title: AppLocalizations.of(context).transferCopied,
        tone: SnackbarTone.success,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<TransferCode>(
      future: _code,
      builder: (context, snapshot) {
        final code = snapshot.data;
        final error = snapshot.error;
        final Widget form;
        if (code != null) {
          final until = DamascusClock().dateOf(code.expiresAt);
          form = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.transferHint,
                style: SunbulaType.body.copyWith(color: SunbulaColors.ink),
              ),
              const SizedBox(height: SunbulaSpace.lg),
              Directionality(
                textDirection: TextDirection.ltr,
                child: SelectableText(
                  code.code.split('').join(' '),
                  key: const ValueKey('transfer-code'),
                  textAlign: TextAlign.center,
                  style: SunbulaType.number.copyWith(
                    color: SunbulaColors.night,
                    letterSpacing: 2,
                  ),
                ),
              ),
              const SizedBox(height: SunbulaSpace.xs),
              Text(
                l10n.transferValidUntil(
                  '${formatWeekdayDate(until)}، ${formatTime(code.expiresAt)}',
                ),
                key: const ValueKey('transfer-expiry'),
                textAlign: TextAlign.center,
                style: SunbulaType.caption.copyWith(color: SunbulaColors.mute),
              ),
              const SizedBox(height: SunbulaSpace.lg),
              OutlineButton(
                label: l10n.transferCopy,
                onPressed: () => _copy(code),
                expanded: true,
              ),
              const SizedBox(height: SunbulaSpace.md),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: SunbulaColors.goldPale.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(SunbulaRadius.tile),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(SunbulaSpace.md),
                  child: Text(
                    l10n.transferOnce,
                    style: SunbulaType.small.copyWith(color: SunbulaColors.ink),
                  ),
                ),
              ),
            ],
          );
        } else if (error != null) {
          form = FailureView(
            kind: managerFailureKind(error),
            message: managerErrorMessage(l10n, error),
            onRetry: _retry,
          );
        } else {
          form = const Shimmer(child: ShimmerRows(count: 2));
        }
        return FormLayout(
          title: l10n.transferTitle,
          subtitle: l10n.transferFor(widget.student.fullName),
          // The placeholder gives way to the code (or the failure) with a
          // cross-fade, as on every screen that loads.
          form: StateSwitcher(
            kind: snapshot.hasData
                ? 'ready'
                : snapshot.hasError
                ? 'failed'
                : 'loading',
            child: form,
          ),
        );
      },
    );
  }
}
