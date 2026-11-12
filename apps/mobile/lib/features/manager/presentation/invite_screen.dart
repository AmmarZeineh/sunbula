import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/di.dart';
import '../../../core/design/feedback/sunbula_snackbar.dart';
import '../../../core/design/icons.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/arched_band.dart';
import '../../../core/design/widgets/outline_button.dart';
import '../../../core/design/widgets/primary_button.dart';
import '../../../core/design/widgets/raised_by.dart';
import '../../../core/format/arabic_format.dart';
import '../../../core/format/phone_format.dart';
import '../../../core/platform/external_links.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/manager_models.dart';

/// Someone just added, and the answer about their invite.
final class InviteFor {
  const InviteFor({
    required this.name,
    required this.phone,
    required this.invite,
  });

  final String name;

  /// As typed or stored; shown formatted.
  final String phone;
  final Invite invite;
}

/// Who the invites are for: a teacher, or a student's guardians.
enum InviteAudience { teacher, guardians }

/// The invite screen (m-manager1.html, "Send the invite"), shown right
/// after adding someone new: the code once, its validity, "إرسال عبر
/// واتساب" (the server's ready message) and "نسخ الرسالة". With several
/// new people it steps through them; someone who has an account already
/// gets no code and is told so. "تم" closes it.
class InviteScreen extends StatefulWidget {
  const InviteScreen({
    super.key,
    required this.title,
    required this.audience,
    required this.invites,
    this.now,
    this.links,
  });

  /// Such as "أُضيف ياسر".
  final String title;
  final InviteAudience audience;
  final List<InviteFor> invites;

  /// For the days left; the clock by default.
  final DateTime Function()? now;

  /// The app's by default.
  final ExternalLinks? links;

  @override
  State<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends State<InviteScreen> {
  int _index = 0;

  bool get _last => _index >= widget.invites.length - 1;

  Future<void> _sendOnWhatsApp(IssuedInvite invite) async {
    final links = widget.links ?? sl<ExternalLinks>();
    final opened = await links.open(Uri.parse(invite.whatsappUrl));
    if (!opened && mounted) {
      SunbulaSnackbar.show(
        context,
        title: AppLocalizations.of(context).inviteNoWhatsApp,
      );
    }
  }

  Future<void> _copy(IssuedInvite invite) async {
    await Clipboard.setData(ClipboardData(text: invite.message));
    if (mounted) {
      SunbulaSnackbar.show(
        context,
        title: AppLocalizations.of(context).inviteCopied,
        tone: SnackbarTone.success,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final current = widget.invites[_index];
    final total = widget.invites.length;
    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom + SunbulaSpace.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ArchedBand(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  SunbulaSpace.headerGutter,
                  MediaQuery.paddingOf(context).top + SunbulaSpace.xl,
                  SunbulaSpace.headerGutter,
                  52,
                ),
                child: Column(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: SunbulaColors.gold),
                      ),
                      child: const Icon(
                        SunbulaIcons.done,
                        color: SunbulaColors.goldPale,
                        size: 24,
                      ),
                    ),
                    const SizedBox(height: SunbulaSpace.md),
                    Semantics(
                      header: true,
                      child: Text(
                        widget.title,
                        style: SunbulaType.headerTitle.copyWith(
                          color: SunbulaColors.ivory,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Text(
                      widget.audience == InviteAudience.teacher
                          ? l10n.inviteToTeacher
                          : l10n.inviteToGuardian,
                      style: SunbulaType.label.copyWith(
                        color: SunbulaColors.goldPale,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (total > 1) ...[
                      const SizedBox(height: SunbulaSpace.xs),
                      Text(
                        l10n.inviteStep(
                          formatInt(_index + 1),
                          formatInt(total),
                        ),
                        style: SunbulaType.caption.copyWith(
                          color: SunbulaColors.goldPale,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            // Raised over the band; its buttons take taps there too.
            RaisedBy(
              overlap: 28,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: SunbulaSpace.gutter,
                ),
                child: _CodeCard(
                  invite: current,
                  audience: widget.audience,
                  now: (widget.now ?? DateTime.now)(),
                  onWhatsApp: _sendOnWhatsApp,
                  onCopy: _copy,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: SunbulaSpace.gutter,
              ),
              child: _last
                  ? OutlineButton(
                      label: l10n.inviteDone,
                      onPressed: () => Navigator.of(context).pop(true),
                      expanded: true,
                    )
                  : OutlineButton(
                      label: l10n.inviteNext,
                      onPressed: () => setState(() => _index++),
                      expanded: true,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CodeCard extends StatelessWidget {
  const _CodeCard({
    required this.invite,
    required this.audience,
    required this.now,
    required this.onWhatsApp,
    required this.onCopy,
  });

  final InviteFor invite;
  final InviteAudience audience;
  final DateTime now;
  final ValueChanged<IssuedInvite> onWhatsApp;
  final ValueChanged<IssuedInvite> onCopy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final issued = invite.invite;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SunbulaColors.surface,
        borderRadius: BorderRadius.circular(SunbulaRadius.card),
        border: Border.all(color: SunbulaColors.rule),
        boxShadow: SunbulaShadows.lifted,
      ),
      child: Padding(
        padding: const EdgeInsets.all(SunbulaSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    invite.name,
                    style: SunbulaType.name.copyWith(color: SunbulaColors.ink),
                  ),
                ),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    formatPhone(invite.phone),
                    style: SunbulaType.caption.copyWith(
                      color: SunbulaColors.mute,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: SunbulaSpace.md),
            ...switch (issued) {
              InviteWithheld() => [
                Text(
                  l10n.inviteWithheld(invite.name),
                  key: const ValueKey('invite-withheld'),
                  style: SunbulaType.body.copyWith(color: SunbulaColors.night),
                ),
              ],
              final IssuedInvite code => [
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: SelectableText(
                    code.code.split('').join(' '),
                    key: const ValueKey('invite-code'),
                    textAlign: TextAlign.center,
                    style: SunbulaType.number.copyWith(
                      color: SunbulaColors.night,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                const SizedBox(height: SunbulaSpace.xs),
                Text(
                  _validity(l10n, code.expiresAt),
                  textAlign: TextAlign.center,
                  style: SunbulaType.caption.copyWith(
                    color: SunbulaColors.mute,
                  ),
                ),
                const SizedBox(height: SunbulaSpace.lg),
                PrimaryButton(
                  label: l10n.inviteWhatsApp,
                  onPressed: () => onWhatsApp(code),
                  expanded: true,
                ),
                const SizedBox(height: SunbulaSpace.sm),
                OutlineButton(
                  label: l10n.inviteCopy,
                  onPressed: () => onCopy(code),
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
                      audience == InviteAudience.teacher
                          ? l10n.inviteOnceTeacher
                          : l10n.inviteOnce,
                      style: SunbulaType.small.copyWith(
                        color: SunbulaColors.ink,
                      ),
                    ),
                  ),
                ),
              ],
            },
          ],
        ),
      ),
    );
  }

  /// "صالح لمدة ٧ أيام": the whole days left, at least one.
  String _validity(AppLocalizations l10n, DateTime expiresAt) {
    final hours = expiresAt.difference(now).inHours;
    final days = hours <= 0 ? 1 : (hours / 24).round().clamp(1, 365);
    return l10n.inviteValidDays(days, formatInt(days));
  }
}
