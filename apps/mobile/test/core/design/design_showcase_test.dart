import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/tokens.dart';
import 'package:sunbula/core/design/widgets/arched_header.dart';
import 'package:sunbula/core/design/widgets/lifted_card.dart';
import 'package:sunbula/core/design/widgets/mihrab_tab_bar.dart';
import 'package:sunbula/core/design/widgets/monogram_avatar.dart';
import 'package:sunbula/core/design/widgets/offline_pill.dart';
import 'package:sunbula/core/design/widgets/outline_button.dart';
import 'package:sunbula/core/design/widgets/primary_button.dart';
import 'package:sunbula/core/design/widgets/section_header.dart';

import '../../helpers/golden_harness.dart';

const _goldens = '../../goldens';

/// The approved class screen (premium-nav.html, option B) composed from the
/// design system, at the mockup's 320 x 690 phone. Screen-specific parts (the
/// attendance and recitation steps) are drawn here only for comparison.
Widget _classScreen() {
  return Scaffold(
    extendBody: true,
    body: ListView(
      padding: EdgeInsets.zero,
      children: [
        ArchedHeader(
          title: 'حلقة الفجر',
          subtitle: 'الثلاثاء، ١٠ نوفمبر',
          trailing: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(SunbulaRadius.tile),
              border: Border.all(
                color: SunbulaColors.goldPale.withValues(alpha: 0.35),
              ),
            ),
            child: const Icon(
              Icons.menu,
              size: 18,
              color: SunbulaColors.goldPale,
            ),
          ),
          children: const [
            OfflinePill(unsentCount: 0, online: false),
            SizedBox(height: SunbulaSpace.lg),
            Row(
              children: [
                Expanded(child: _Step('الحضور', '٩ حاضرين', current: false)),
                SizedBox(width: SunbulaSpace.sm),
                Expanded(child: _Step('التسميع', '٣ من ٩', current: true)),
              ],
            ),
          ],
        ),
        LiftedCard(
          child: Row(
            children: [
              const MonogramAvatar('أحمد خالد', emphasized: true, large: true),
              const SizedBox(width: SunbulaSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _line('التالي', _mute(SunbulaType.caption)),
                    _line('أحمد خالد', SunbulaType.nameLarge),
                    _line(
                      'آخر مرة: النبأ، صفحة ٥٨٢',
                      _mute(SunbulaType.caption),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: SunbulaSpace.md),
              PrimaryButton(label: 'ابدأ التسميع', onPressed: () {}),
            ],
          ),
        ),
        const SectionHeader(title: 'لم يسمّعوا بعد', trailing: '٥'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: SunbulaSpace.gutter),
          child: Column(
            children: [
              _row('يوسف سامر', 'آخر مرة: عبس، صفحة ٥٨٥'),
              const Divider(),
              _row('مصطفى علي', 'آخر مرة: النازعات، يُعاد'),
            ],
          ),
        ),
      ],
    ),
    bottomNavigationBar: MihrabTabBar(
      tabs: const [
        MihrabTab(icon: Icons.group_outlined, label: 'الطلاب'),
        MihrabTab(icon: Icons.mosque_outlined, label: 'الحلقة'),
        MihrabTab(icon: Icons.person_outline, label: 'حسابي'),
      ],
      centerIndex: 1,
      currentIndex: 1,
      onTap: (_) {},
    ),
  );
}

TextStyle _mute(TextStyle style) => style.copyWith(color: SunbulaColors.mute);

Widget _line(String text, TextStyle style) =>
    Text(text, style: style, maxLines: 1, overflow: TextOverflow.ellipsis);

// The compact button's 48 pt tap target reaches 9 pt past its outline, so
// 5 pt of vertical padding keeps the mockup's 59 pt row.
Widget _row(String name, String detail) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: SunbulaSpace.xs, vertical: 5),
  child: Row(
    children: [
      MonogramAvatar(name),
      const SizedBox(width: SunbulaSpace.md),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _line(name, SunbulaType.name),
            _line(detail, _mute(SunbulaType.caption)),
          ],
        ),
      ),
      OutlineButton.compact(label: 'تسميع', onPressed: () {}),
    ],
  ),
);

class _Step extends StatelessWidget {
  const _Step(this.label, this.value, {required this.current});

  final String label;
  final String value;
  final bool current;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: current
            ? SunbulaColors.ivory
            : SunbulaColors.ivory.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(SunbulaRadius.tile),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SunbulaType.label.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: current
                      ? SunbulaColors.night
                      : SunbulaColors.ivory.withValues(alpha: 0.75),
                ),
              ),
            ),
            Text(
              value,
              style: SunbulaType.label.copyWith(
                fontSize: 12,
                fontWeight: current ? FontWeight.w600 : FontWeight.w400,
                color: current ? SunbulaColors.emerald : SunbulaColors.gold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void main() {
  for (final scale in kTextScales) {
    testWidgets('class screen at text scale $scale', (tester) async {
      await pumpPhone(
        tester,
        RepaintBoundary(child: _classScreen()),
        textScale: scale,
        height: 690,
        topInset: 28,
      );

      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('$_goldens/class_screen_${scaleTag(scale)}.png'),
      );
    }, tags: 'golden');
  }
}
