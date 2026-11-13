import 'package:flutter/material.dart';

import '../../../core/design/feedback/stale_data_banner.dart';
import '../../../core/design/motion/sunbula_reveal.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/raised_by.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/role_set.dart';
import 'role_labels.dart';
import 'widgets/role_card.dart';
import 'widgets/welcome_header.dart';

/// Asks someone with more than one role which one to use now: one large card
/// per role (owner rule: every time the app opens).
///
/// The roles are the ones saved on the phone; when they could not be checked
/// with the server for lack of a connection ([stale]), a card above them says
/// so and offers [onRefresh].
class RoleChooserScreen extends StatelessWidget {
  const RoleChooserScreen({
    super.key,
    required this.name,
    required this.entries,
    required this.onChosen,
    this.stale = false,
    this.onRefresh,
  }) : assert(!stale || onRefresh != null, 'A stale chooser can refresh.');

  final String? name;
  final List<RoleEntry> entries;
  final ValueChanged<RoleEntry> onChosen;
  final bool stale;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      // One Column, not a ListView: a list wraps each child in a repaint
      // boundary whose bounds would cut off taps on the raised part.
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom + SunbulaSpace.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            WelcomeHeader(
              greeting: l10n.roleChooserGreeting,
              name: name,
              question: l10n.roleChooserQuestion,
            ),
            RaisedBy(
              overlap: WelcomeHeader.overlap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: SunbulaSpace.gutter,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Goes smoothly once a refresh brings the roles back.
                    SunbulaReveal(
                      child: stale
                          ? Padding(
                              padding: const EdgeInsets.only(
                                bottom: SunbulaSpace.md,
                              ),
                              child: StaleDataBanner(onRefresh: onRefresh!),
                            )
                          : null,
                    ),
                    for (final (i, entry) in entries.indexed) ...[
                      if (i > 0) const SizedBox(height: SunbulaSpace.md),
                      RoleCard(
                        icon: roleIcon(entry.role),
                        roleLabel: roleLabel(l10n, entry.role),
                        entry: entry,
                        onTap: () => onChosen(entry),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
