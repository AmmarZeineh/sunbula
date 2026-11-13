import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/di.dart';
import '../../../core/design/feedback/arch_veil.dart';
import '../../../core/design/feedback/failure_view.dart';
import '../../../core/design/feedback/shimmer.dart';
import '../../../core/design/feedback/shimmer_layouts.dart';
import '../../../core/design/feedback/sunbula_snackbar.dart';
import '../../../core/design/icons.dart';
import '../../../core/design/motion/sunbula_page_route.dart';
import '../../../core/design/motion/sunbula_switcher.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/form_layout.dart';
import '../../../core/design/widgets/monogram_avatar.dart';
import '../../../core/format/phone_format.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/manager_models.dart';
import '../domain/manager_repository.dart';
import 'invite_screen.dart';
import 'manager_error_message.dart';

/// A new invite for one of [student]'s guardians (when the first code was
/// lost): their guardians, and tapping one issues a code and shows the
/// invite screen.
class GuardianInviteScreen extends StatefulWidget {
  const GuardianInviteScreen({
    super.key,
    required this.student,
    this.repository,
  });

  final MosqueStudent student;

  /// The app's by default.
  final ManagerRepository? repository;

  @override
  State<GuardianInviteScreen> createState() => _GuardianInviteScreenState();
}

class _GuardianInviteScreenState extends State<GuardianInviteScreen> {
  ManagerRepository get _repository =>
      widget.repository ?? sl<ManagerRepository>();

  late Future<List<StudentGuardian>> _guardians = _repository.guardiansOf(
    widget.student.id,
  );

  Future<void> _retry() {
    setState(() => _guardians = _repository.guardiansOf(widget.student.id));
    return _guardians.then((_) {});
  }

  Future<void> _invite(StudentGuardian guardian) async {
    // A second tap before the veil's first frame: already saving.
    if (ArchVeil.isUp(context)) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    try {
      final invite = await ArchVeil.run(
        context,
        _repository.inviteGuardian(widget.student.id, guardian.accountId),
        l10n.accountSaving,
      );
      if (!mounted) {
        return;
      }
      await Navigator.of(context).pushReplacement<bool, void>(
        SunbulaPageRoute(
          builder: (_) => InviteScreen(
            title: l10n.inviteNewCode,
            audience: InviteAudience.guardians,
            invites: [
              InviteFor(
                name: guardian.name ?? '',
                phone: guardian.phone,
                invite: invite,
              ),
            ],
          ),
        ),
      );
    } on ManagerError catch (error) {
      if (mounted) {
        SunbulaSnackbar.showFailure(
          context,
          kind: managerFailureKind(error),
          message: managerErrorMessage(l10n, error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder<List<StudentGuardian>>(
      future: _guardians,
      builder: (context, snapshot) {
        final guardians = snapshot.data;
        final error = snapshot.error;
        final Widget form;
        if (guardians != null) {
          form = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.guardianPickTitle,
                style: SunbulaType.labelStrong.copyWith(
                  color: SunbulaColors.ink,
                ),
              ),
              for (final guardian in guardians)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: MonogramAvatar(guardian.name ?? ''),
                  title: Text(
                    guardian.name ?? formatPhone(guardian.phone),
                    style: SunbulaType.name.copyWith(color: SunbulaColors.ink),
                  ),
                  subtitle: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      formatPhone(guardian.phone),
                      textAlign: TextAlign.end,
                      style: SunbulaType.caption.copyWith(
                        color: SunbulaColors.mute,
                      ),
                    ),
                  ),
                  trailing: const Icon(
                    SunbulaIcons.forward,
                    size: 14,
                    color: SunbulaColors.mute,
                  ),
                  onTap: () => _invite(guardian),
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
          title: l10n.studentActionInvite,
          subtitle: widget.student.fullName,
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
