import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/di.dart';
import '../../../core/design/feedback/arch_veil.dart';
import '../../../core/design/feedback/sunbula_snackbar.dart';
import '../../../core/design/icons.dart';
import '../../../core/design/motion/sunbula_reveal.dart';
import '../../../core/design/navigation/open_once.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/arched_header.dart';
import '../../../core/design/widgets/monogram_avatar.dart';
import '../../../core/design/widgets/outline_button.dart';
import '../../../core/design/widgets/raised_by.dart';
import '../../../core/format/arabic_format.dart';
import '../../../core/format/phone_format.dart';
import '../../../core/network/api_failure_message.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/auth_error.dart';
import '../../roles/domain/role_set.dart';
import '../../roles/presentation/role_labels.dart';
import '../domain/unsent_records.dart';
import 'account_bloc.dart';
import 'change_password_screen.dart';
import 'edit_name_screen.dart';

/// حسابي (m-last.html "Account, with unsent records"): who is signed in,
/// the records still on the phone with "إرسال الآن" and the refused ones
/// with their reason and a retry, then the name, switching role, the
/// password, the mosque, and signing out, which waits until nothing is left
/// on the phone.
///
/// [bloc] is for tests; the app builds its own.
class AccountScreen extends StatelessWidget {
  const AccountScreen({
    super.key,
    required this.name,
    required this.phone,
    required this.entry,
    required this.mosqueName,
    required this.canSwitchRole,
    required this.onSwitchRole,
    required this.onSignOut,
    required this.onRename,
    required this.onChangePassword,
    this.bloc,
  });

  /// Null until the account is named.
  final String? name;

  /// As stored (+963…).
  final String phone;
  final RoleEntry entry;

  /// The mosque of the role in use, when known.
  final String? mosqueName;
  final bool canSwitchRole;
  final VoidCallback onSwitchRole;

  /// Signs out; completes once that is done, or refused because records
  /// are unsent. The arch veil shows meanwhile.
  final Future<void> Function() onSignOut;

  /// Renames the account; why it failed, or null.
  final Future<AuthError?> Function(String fullName) onRename;

  /// Changes the password; why it failed, or null.
  final Future<AuthError?> Function({
    required String current,
    required String next,
  })
  onChangePassword;

  final AccountBloc? bloc;

  @override
  Widget build(BuildContext context) {
    final view = _AccountView(screen: this);
    final given = bloc;
    if (given != null) {
      return BlocProvider.value(value: given, child: view);
    }
    return BlocProvider(
      create: (_) =>
          AccountBloc(sl<UnsentRecords>())..add(const AccountStarted()),
      child: view,
    );
  }
}

class _AccountView extends StatelessWidget {
  const _AccountView({required this.screen});

  final AccountScreen screen;

  Future<void> _sendNow(BuildContext context) {
    final done = Completer<void>();
    context.read<AccountBloc>().add(SendNowPressed(done: done));
    return ArchVeil.run(
      context,
      done.future,
      AppLocalizations.of(context).accountSending,
    );
  }

  Future<void> _retry(BuildContext context, String id) {
    final done = Completer<void>();
    context.read<AccountBloc>().add(RetryPressed(id, done: done));
    return ArchVeil.run(
      context,
      done.future,
      AppLocalizations.of(context).accountSending,
    );
  }

  /// Signs out under the veil (owner: a sign-out that shows nothing looks
  /// like a dead button). Signed out, the router takes the app to sign-in
  /// as the veil lifts; refused, the snackbar says why.
  Future<void> _signOut(BuildContext context, AccountState state) async {
    final l10n = AppLocalizations.of(context);
    if (!state.canSignOut) {
      SunbulaSnackbar.show(context, title: l10n.accountSignOutBlocked);
      return;
    }
    if (ArchVeil.isUp(context)) {
      return;
    }
    await ArchVeil.run(context, screen.onSignOut(), l10n.accountSigningOut);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = screen.name;
    final mosque = screen.mosqueName;
    return BlocBuilder<AccountBloc, AccountState>(
      builder: (context, state) {
        final unsent = state.unsent;
        final hasUnsent = unsent != null && !unsent.isEmpty;
        // A Column, not a ListView: the raised card's taps over the header
        // must reach it (see LiftedCard).
        return SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom + SunbulaSpace.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ArchedHeader(
                leading: MonogramAvatar(name ?? l10n.tabAccount, large: true),
                title: name ?? l10n.tabAccount,
                subtitle: formatPhone(screen.phone),
              ),
              // Once everything is sent the card goes smoothly, the menu
              // rising into its place.
              RaisedBy(
                overlap: SunbulaSpace.liftOverlap,
                child: SunbulaReveal(
                  child: hasUnsent
                      ? _UnsentCard(
                          summary: unsent,
                          onSendNow: () => _sendNow(context),
                          onRetry: (id) => _retry(context, id),
                        )
                      : null,
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  SunbulaSpace.gutter,
                  SunbulaSpace.md,
                  SunbulaSpace.gutter,
                  0,
                ),
                child: _Menu(
                  rows: [
                    _MenuRow(
                      label: l10n.accountName,
                      trailing: name ?? l10n.accountNameUnset,
                      chevron: true,
                      onTap: () => pushPage<void>(
                        context,
                        (_) =>
                            EditNameScreen(name: name, onSave: screen.onRename),
                      ),
                    ),
                    if (screen.canSwitchRole)
                      _MenuRow(
                        label: l10n.accountSwitchRole,
                        trailing: l10n.accountCurrentRole(
                          roleLabel(l10n, screen.entry.role),
                          screen.entry.title,
                        ),
                        onTap: screen.onSwitchRole,
                      ),
                    _MenuRow(
                      label: l10n.accountChangePassword,
                      chevron: true,
                      onTap: () => pushPage<void>(
                        context,
                        (_) => ChangePasswordScreen(
                          onSave: screen.onChangePassword,
                        ),
                      ),
                    ),
                    if (mosque != null)
                      _MenuRow(label: l10n.accountMosque, trailing: mosque),
                    _MenuRow(
                      label: l10n.accountSignOut,
                      labelColor: state.canSignOut
                          ? SunbulaColors.rose
                          : SunbulaColors.mute,
                      trailing: state.canSignOut
                          ? null
                          : l10n.accountSignOutBlocked,
                      trailingColor: SunbulaColors.rose,
                      onTap: () => _signOut(context, state),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The gold-edged card of records still on the phone.
class _UnsentCard extends StatelessWidget {
  const _UnsentCard({
    required this.summary,
    required this.onSendNow,
    required this.onRetry,
  });

  final UnsentSummary summary;
  final VoidCallback onSendNow;
  final ValueChanged<String> onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SunbulaSpace.gutter),
      child: DecoratedBox(
        key: const ValueKey('unsent-card'),
        decoration: BoxDecoration(
          color: SunbulaColors.surface,
          borderRadius: BorderRadius.circular(SunbulaRadius.card),
          border: Border.all(color: SunbulaColors.gold, width: 1.5),
          boxShadow: SunbulaShadows.lifted,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.accountUnsentCount(
                        summary.count,
                        formatInt(summary.count),
                      ),
                      style: SunbulaType.labelStrong.copyWith(
                        color: SunbulaColors.ink,
                      ),
                    ),
                  ),
                  OutlineButton.compact(
                    label: l10n.accountSendNow,
                    onPressed: onSendNow,
                  ),
                ],
              ),
              const SizedBox(height: SunbulaSpace.xxs),
              Text(
                l10n.accountSendsAutomatically,
                style: SunbulaType.small.copyWith(color: SunbulaColors.mute),
              ),
              for (final record in summary.refused)
                Padding(
                  padding: const EdgeInsets.only(top: SunbulaSpace.sm),
                  child: _RefusedRow(
                    record: record,
                    onRetry: () => onRetry(record.id),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RefusedRow extends StatelessWidget {
  const _RefusedRow({required this.record, required this.onRetry});

  final RefusedRecord record;
  final VoidCallback onRetry;

  String _what(AppLocalizations l10n) {
    switch (record.kind) {
      case RecordKind.recitation:
        final name = record.studentName;
        return name == null
            ? l10n.accountRefusedRecitationUnnamed
            : l10n.accountRefusedRecitation(name);
      case RecordKind.attendance:
        final date = record.date;
        return date == null
            ? l10n.accountRefusedAttendanceUndated
            : l10n.accountRefusedAttendance(formatWeekdayDate(date));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SunbulaColors.roseTint,
        borderRadius: BorderRadius.circular(SunbulaRadius.tile),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.accountRefusedTitle(_what(l10n)),
              style: SunbulaType.small.copyWith(
                color: SunbulaColors.rose,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              errorCodeMessage(l10n, record.code),
              style: SunbulaType.small.copyWith(color: SunbulaColors.rose),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: onRetry,
                style: TextButton.styleFrom(
                  foregroundColor: SunbulaColors.night,
                  minimumSize: const Size(48, 40),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                ),
                child: Text(
                  l10n.accountRetry,
                  style: SunbulaType.small.copyWith(
                    color: SunbulaColors.night,
                    fontWeight: FontWeight.w500,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  const _Menu({required this.rows});

  final List<_MenuRow> rows;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SunbulaColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(SunbulaRadius.menu)),
        side: BorderSide(color: SunbulaColors.rule),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (i, row) in rows.indexed) ...[
            if (i > 0) const Divider(),
            row,
          ],
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.label,
    this.onTap,
    this.trailing,
    this.chevron = false,
    this.labelColor = SunbulaColors.ink,
    this.trailingColor = SunbulaColors.mute,
  });

  final String label;
  final String? trailing;
  final bool chevron;
  final Color labelColor;
  final Color trailingColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Text(label, style: SunbulaType.body.copyWith(color: labelColor)),
              const SizedBox(width: SunbulaSpace.md),
              Expanded(
                child: trailing == null
                    ? const SizedBox.shrink()
                    : Text(
                        trailing,
                        style: SunbulaType.caption.copyWith(
                          color: trailingColor,
                        ),
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
              ),
              if (chevron) ...[
                const SizedBox(width: SunbulaSpace.xs),
                const Icon(
                  SunbulaIcons.forward,
                  size: 16,
                  color: SunbulaColors.mute,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
