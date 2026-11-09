import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/roles/domain/role_set.dart';
import 'package:sunbula/features/roles/presentation/role_chooser_screen.dart';
import 'package:sunbula/features/roles/presentation/widgets/role_card.dart';

import '../../../helpers/golden_harness.dart';

const _entries = [
  RoleEntry(
    role: AppRole.manager,
    scopeId: 'm1',
    title: 'مسجد عبد الرحمن بن عوف الكبير في حي الميدان',
    hint: '',
  ),
  RoleEntry(
    role: AppRole.teacher,
    scopeId: 'c1',
    title: 'حلقة الفجر',
    hint: 'مسجد عبد الرحمن بن عوف الكبير في حي الميدان',
  ),
  RoleEntry(
    role: AppRole.guardian,
    scopeId: 'a1',
    title: 'أبنائي',
    hint: 'أحمد، سارة، عبد الله، فاطمة الزهراء',
  ),
];

void main() {
  for (final scale in kTextScales) {
    testWidgets('lays out right-to-left at text scale $scale on a narrow '
        'phone, with long names', (tester) async {
      final chosen = <RoleEntry>[];
      await pumpPhone(
        tester,
        RoleChooserScreen(
          name: 'خالد عبد الرحمن',
          entries: _entries,
          onChosen: chosen.add,
        ),
        textScale: scale,
        height: 690,
        topInset: 24,
      );

      expect(tester.takeException(), isNull);
      final context = tester.element(find.byType(RoleChooserScreen));
      expect(Directionality.of(context), TextDirection.rtl);
      expect(find.byType(RoleCard), findsNWidgets(3));
      expect(find.text('السلام عليكم'), findsOneWidget);
      expect(find.text('خالد عبد الرحمن'), findsOneWidget);
      expect(find.text('بأي صفة تريد الدخول اليوم؟'), findsOneWidget);
      expect(find.text('مدير'), findsOneWidget);
      expect(find.text('أستاذ'), findsOneWidget);
      expect(find.text('ولي أمر'), findsOneWidget);

      // Right-to-left: the role's text starts on the right, after the arch.
      final card = tester.getRect(find.byType(RoleCard).at(1));
      final label = tester.getRect(find.text('أستاذ'));
      expect(label.right, lessThan(card.right - 52));
      expect(card.right - label.right, lessThan(card.width / 2));

      await tester.tap(find.text('حلقة الفجر'));
      expect(chosen, [_entries[1]]);
    });
  }

  testWidgets('the cards rise over the header', (tester) async {
    await pumpPhone(
      tester,
      RoleChooserScreen(name: null, entries: _entries, onChosen: (_) {}),
      textScale: 1,
      height: 690,
    );

    expect(find.text('بأي صفة تريد الدخول اليوم؟'), findsOneWidget);
    final question = tester.getRect(find.text('بأي صفة تريد الدخول اليوم؟'));
    final firstCard = tester.getRect(find.byType(RoleCard).first);
    // 70 pt of header below the question, minus the 46 pt rise.
    expect(firstCard.top - question.bottom, closeTo(70 - 46, 0.5));
  });

  testWidgets('a tap on the raised part of the first card chooses it', (
    tester,
  ) async {
    final chosen = <RoleEntry>[];
    await pumpPhone(
      tester,
      RoleChooserScreen(name: null, entries: _entries, onChosen: chosen.add),
      textScale: 1,
      height: 690,
    );
    final card = tester.getRect(find.byType(RoleCard).first);

    // 10 pt into the card: over the header's arch, inside the 46 pt rise.
    await tester.tapAt(Offset(card.center.dx, card.top + 10));

    expect(chosen, [_entries.first]);
  });

  testWidgets('each card reads as one button', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpPhone(
      tester,
      RoleChooserScreen(name: null, entries: _entries, onChosen: (_) {}),
      textScale: 1,
      height: 690,
    );

    expect(
      tester.getSemantics(find.byType(RoleCard).at(1)),
      isSemantics(
        isButton: true,
        label: 'أستاذ\nحلقة الفجر\n${_entries[1].hint}',
      ),
    );
    // No hint, no trailing line break.
    expect(
      tester.getSemantics(find.byType(RoleCard).first),
      isSemantics(isButton: true, label: 'مدير\n${_entries.first.title}'),
    );
    semantics.dispose();
  });
}
