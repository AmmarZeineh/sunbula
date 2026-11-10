import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/widgets/mihrab_tab_bar.dart';
import 'package:sunbula/features/class_session/domain/class_session.dart';
import 'package:sunbula/features/class_session/presentation/class_session_bloc.dart';
import 'package:sunbula/features/class_session/presentation/class_session_screen.dart';

import '../../../helpers/golden_harness.dart';
import 'class_session_fakes.dart';

/// The class screen on a 320 x 690 phone under a tab bar like the shell's.
class ScreenHarness {
  final repository = FakeClassSessionRepository();
  late final ClassSessionBloc bloc;
  List<SessionStudent> started = [];

  /// Pumps the class screen on a phone, under a tab bar like the shell's.
  Future<void> pump(
    WidgetTester tester,
    ClassSession? session, {
    double textScale = 1.0,
  }) async {
    repository.emit(session);
    bloc = ClassSessionBloc(
      repository: repository,
      circleId: 'circle-1',
      unsentCount: const Stream<int>.empty(),
      connectivity: const Stream<bool>.empty(),
      initiallyOnline: true,
      mushaf: Future.value(FakeMushaf()),
    )..add(const ClassSessionStarted());
    // Not closed: the bloc lives in the test's fake-async zone, which only a
    // pump runs, and the test ends with it.
    await pumpPhone(
      tester,
      Scaffold(
        extendBody: true,
        body: ClassSessionScreen(
          circleId: 'circle-1',
          circleName: 'حلقة الفجر',
          bloc: bloc,
          onStartRecitation: started.add,
        ),
        bottomNavigationBar: MihrabTabBar(
          tabs: const [
            MihrabTab(icon: Icons.circle, label: 'الطلاب'),
            MihrabTab(icon: Icons.circle, label: 'الحلقة'),
            MihrabTab(icon: Icons.circle, label: 'حسابي'),
          ],
          centerIndex: 1,
          currentIndex: 1,
          onTap: (_) {},
        ),
      ),
      textScale: textScale,
      height: 690,
      topInset: 28,
      bottomInset: 20,
      settleFor: const Duration(milliseconds: 50),
    );
    await tester.pumpAndSettle();
  }
}
