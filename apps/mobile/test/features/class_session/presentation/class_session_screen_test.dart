import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/class_session/domain/attendance_status.dart';
import 'package:sunbula/features/class_session/presentation/class_session_bloc.dart';
import 'package:sunbula/features/class_session/domain/class_session.dart';
import 'package:sunbula/features/class_session/presentation/end_session_card.dart';
import 'package:sunbula/features/class_session/presentation/next_student_card.dart';
import 'package:sunbula/features/class_session/presentation/session_summary_screen.dart';

import 'class_session_fakes.dart';
import 'class_session_screen_harness.dart';

const _longName = 'محمد عبد الرحمن بن عبد الله بن سالم الحسني';

Finder _text(String text) => find.text(text);

/// Scrolls the class screen up, so the last rows clear the tab bar.
Future<void> _scrollToEnd(WidgetTester tester) async {
  await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -400));
  await tester.pumpAndSettle();
}

void main() {
  for (final scale in [1.0, 1.3]) {
    group('at 320 wide and text scale $scale', () {
      testWidgets('the attendance step has no overflow', (tester) async {
        final h = ScreenHarness();
        await h.pump(
          tester,
          mixedSession(longName: _longName),
          textScale: scale,
        );

        expect(_text('الحضور'), findsWidgets);
        expect(_text('لم يُحدَّد'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('the recitation step has no overflow', (tester) async {
        final h = ScreenHarness();
        await h.pump(
          tester,
          mixedSession(recited: true, longName: _longName),
          textScale: scale,
        );

        expect(h.bloc.state, isA<ClassSessionReady>());
        expect(_text('إنهاء الجلسة'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('the summary has no overflow', (tester) async {
        final h = ScreenHarness();
        await h.pump(
          tester,
          mixedSession(recited: true, longName: _longName),
          textScale: scale,
        );

        await tester.tap(_text('إنهاء الجلسة'));
        await tester.pumpAndSettle();

        expect(find.byType(SessionSummaryScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    });
  }

  for (final scale in [1.0, 1.3]) {
    testWidgets('a long next-student name fits the lifted card at $scale', (
      tester,
    ) async {
      final h = ScreenHarness();
      final base = mixedSession(recited: true);
      final students = [
        for (final s in base.students)
          if (s.id == 'c')
            SessionStudent(
              id: s.id,
              fullName: _longName,
              status: s.status,
              lastRecitation: s.lastRecitation,
            )
          else
            s,
      ];
      await h.pump(
        tester,
        ClassSession(
          circleId: base.circleId,
          date: base.date,
          students: students,
        ),
        textScale: scale,
      );

      expect(base.next?.id, 'c');
      expect(find.byType(NextStudentCard), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('tapping present on a row saves it', (tester) async {
    final h = ScreenHarness();
    await h.pump(tester, mixedSession());

    await _scrollToEnd(tester);
    await tester.tap(find.byKey(const ValueKey('present-f')));
    await tester.pump();

    expect(h.repository.saves, [
      {'f': AttendanceStatus.present},
    ]);
  });

  testWidgets('the more button offers late and excused', (tester) async {
    final h = ScreenHarness();
    await h.pump(tester, mixedSession());

    await _scrollToEnd(tester);
    await tester.tap(find.byKey(const ValueKey('more-f')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('late-f')));
    await tester.pumpAndSettle();

    expect(h.repository.saves, [
      {'f': AttendanceStatus.late},
    ]);
  });

  testWidgets('all present marks the unmarked student', (tester) async {
    final h = ScreenHarness();
    await h.pump(tester, mixedSession());

    await tester.tap(_text('الكل حاضر'));
    await tester.pump();

    expect(h.repository.saves, [
      {'f': AttendanceStatus.present},
    ]);
  });

  testWidgets('the end card appears only after the first recitation', (
    tester,
  ) async {
    final h = ScreenHarness();
    await h.pump(tester, mixedSession());
    expect(find.byType(EndSessionCard), findsNothing);

    h.repository.emit(mixedSession(recited: true));
    await tester.pumpAndSettle();

    expect(_text('إنهاء الجلسة'), findsOneWidget);
    expect(find.byType(EndSessionCard), findsOneWidget);
  });

  testWidgets('the ready card moves on to recitation once attendance is done', (
    tester,
  ) async {
    final h = ScreenHarness();
    await h.pump(
      tester,
      sessionOf([
        student('a', status: AttendanceStatus.present),
        student('b', status: AttendanceStatus.absent),
      ]),
    );

    await tester.tap(_text('بدء التسميع'));
    await tester.pumpAndSettle();

    expect((h.bloc.state as ClassSessionReady).step, ClassStep.recitation);
  });

  testWidgets('the start button hands the next student on', (tester) async {
    final h = ScreenHarness();
    await h.pump(tester, mixedSession(recited: true));
    // Recited a and b; c is next.

    await tester.tap(_text('ابدأ التسميع'));
    await tester.pump();

    expect([for (final s in h.started) s.id], ['c']);
  });

  testWidgets('back to recitation returns to the recitation step', (
    tester,
  ) async {
    final h = ScreenHarness();
    await h.pump(tester, mixedSession(recited: true));
    h.bloc.add(const ClassStepChosen(ClassStep.attendance));
    await tester.pumpAndSettle();
    expect((h.bloc.state as ClassSessionReady).step, ClassStep.attendance);

    await tester.tap(_text('إنهاء الجلسة'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(_text('العودة إلى التسميع'));
    await tester.tap(_text('العودة إلى التسميع'));
    await tester.pumpAndSettle();

    expect(find.byType(SessionSummaryScreen), findsNothing);
    expect((h.bloc.state as ClassSessionReady).step, ClassStep.recitation);
  });

  testWidgets('done closes the summary and keeps the step', (tester) async {
    final h = ScreenHarness();
    await h.pump(tester, mixedSession(recited: true));
    h.bloc.add(const ClassStepChosen(ClassStep.attendance));
    await tester.pumpAndSettle();

    await tester.tap(_text('إنهاء الجلسة'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(_text('تم'));
    await tester.tap(_text('تم'));
    await tester.pumpAndSettle();

    expect((h.bloc.state as ClassSessionReady).step, ClassStep.attendance);
  });

  testWidgets('a failed save drops the snackbar once', (tester) async {
    final previous = FlutterError.onError;
    FlutterError.onError = (_) {};
    addTearDown(() => FlutterError.onError = previous);
    final h = ScreenHarness();
    await h.pump(tester, mixedSession());
    h.repository.failNext = StateError('disk full');

    await _scrollToEnd(tester);
    await tester.tap(find.byKey(const ValueKey('present-f')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(_text('حدث خطأ غير متوقع. حاول مرة أخرى.'), findsOneWidget);
    expect((h.bloc.state as ClassSessionReady).saveFailure, isNull);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('shows the empty states', (tester) async {
    final h = ScreenHarness();
    await h.pump(tester, null);
    expect(find.textContaining('لم تُحمَّل بيانات الحلقة'), findsOneWidget);

    h.repository.emit(sessionOf([]));
    await tester.pumpAndSettle();
    expect(_text('لا طلاب في الحلقة'), findsOneWidget);
  });
}
