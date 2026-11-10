import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/class_session/domain/class_session.dart';
import 'package:sunbula/features/mushaf/domain/mushaf_repository.dart';
import 'package:sunbula/features/recitation/presentation/recitation_bloc.dart';
import 'package:sunbula/features/recitation/presentation/recitation_screen.dart';
import 'package:sunbula/features/mushaf/presentation/renderer/fallback_renderer.dart';

import '../../../helpers/golden_harness.dart';
import 'recitation_fakes.dart';

/// The text of the screen underneath the recitation, so a test can tell it
/// is back.
const String classScreenText = 'شاشة الحلقة';

const SessionStudent omar = SessionStudent(
  id: 'student-1',
  fullName: 'عمر يوسف',
);

/// The recitation screen pushed above a "class" route on a 320 x 690 phone,
/// with a fake repository and the real mushaf drawn by the fallback renderer.
class RecitationHarness {
  RecitationHarness(MushafRepository mushaf) : mushaf = SteeredMushaf(mushaf) {
    bloc = RecitationBloc(
      repository: repository,
      mushaf: this.mushaf,
      studentId: omar.id,
    );
  }

  final repository = FakeRecitationRepository();
  final SteeredMushaf mushaf;
  late final RecitationBloc bloc;

  /// Pumps the screen. With [page] the recitation has started there; without
  /// it the start-page sheet is open.
  Future<void> pump(
    WidgetTester tester, {
    int? page,
    double textScale = 1.0,
  }) async {
    if (page != null) {
      bloc.add(StartPageChosen(page));
    }
    // Not closed: the bloc lives in the test's fake-async zone, which only a
    // pump runs, and the test ends with it.
    await pumpPhone(
      tester,
      const Scaffold(body: Center(child: Text(classScreenText))),
      textScale: textScale,
      height: 690,
      topInset: 28,
      bottomInset: 20,
    );
    final navigator = Navigator.of(tester.element(find.text(classScreenText)));
    navigator.push<void>(
      MaterialPageRoute(
        builder: (_) => RecitationScreen(
          student: omar,
          bloc: bloc,
          renderer: const FallbackRenderer(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }
}
