import 'package:flutter/material.dart';

import '../core/design/tokens.dart';
import '../core/design/widgets/arched_header.dart';
import '../core/design/widgets/lifted_card.dart';
import '../core/design/widgets/mihrab_tab_bar.dart';
import '../l10n/app_localizations.dart';

/// A stand-in home that shows the design system until sign-in and the role
/// homes replace it.
class PlaceholderHome extends StatefulWidget {
  const PlaceholderHome({super.key});

  @override
  State<PlaceholderHome> createState() => _PlaceholderHomeState();
}

class _PlaceholderHomeState extends State<PlaceholderHome> {
  static const int _centerIndex = 1;

  int _currentIndex = _centerIndex;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      extendBody: true,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          ArchedHeader(
            title: l10n.appTitle,
            subtitle: l10n.placeholderSubtitle,
          ),
          LiftedCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.placeholderCardTitle, style: SunbulaType.nameLarge),
                const SizedBox(height: SunbulaSpace.xxs),
                Text(
                  l10n.placeholderCardBody,
                  style: SunbulaType.caption.copyWith(
                    color: SunbulaColors.mute,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: MihrabTabBar(
        tabs: [
          MihrabTab(icon: Icons.group_outlined, label: l10n.tabStudents),
          MihrabTab(icon: Icons.mosque_outlined, label: l10n.tabCircle),
          MihrabTab(icon: Icons.person_outline, label: l10n.tabAccount),
        ],
        centerIndex: _centerIndex,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
      ),
    );
  }
}
