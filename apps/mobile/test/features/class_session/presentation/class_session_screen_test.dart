import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/widgets/outline_button.dart';
import 'package:sunbula/core/design/widgets/primary_button.dart';
import 'package:sunbula/features/class_session/domain/attendance_status.dart';
import 'package:sunbula/features/class_session/domain/class_session.dart';
import 'package:sunbula/features/class_session/presentation/class_session_bloc.dart';
import 'package:sunbula/features/class_session/presentation/end_session_card.dart';
import 'package:sunbula/features/class_session/presentation/next_student_card.dart';
import 'package:sunbula/features/class_session/presentation/reopen_session_sheet.dart';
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

  group('ending the session', () {
    /// Ends the class from the recitation step: end session, then done.
    Future<ScreenHarness> ended(WidgetTester tester) async {
      final h = ScreenHarness();
      await h.pump(tester, mixedSession(recited: true));
      await tester.tap(_text('إنهاء الجلسة'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(_text('تم'));
      await tester.tap(_text('تم'));
      await tester.pumpAndSettle();
      return h;
    }

    testWidgets('done on the summary ends it, and the card says so', (
      tester,
    ) async {
      final h = await ended(tester);

      expect(h.repository.endings, [true]);
      expect((h.bloc.state as ClassSessionReady).session.ended, isTrue);
      expect(find.byType(SessionSummaryScreen), findsNothing);
      expect(find.byType(SessionEndedCard), findsOneWidget);
      expect(find.byType(EndSessionCard), findsNothing);
      expect(_text('إنهاء الجلسة'), findsNothing);
      expect(_text('عرض الملخص'), findsOneWidget);
      expect(_text('إعادة فتح الجلسة'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('back to recitation does not end it', (tester) async {
      final h = ScreenHarness();
      await h.pump(tester, mixedSession(recited: true));
      await tester.tap(_text('إنهاء الجلسة'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(_text('العودة إلى التسميع'));
      await tester.tap(_text('العودة إلى التسميع'));
      await tester.pumpAndSettle();

      expect(h.repository.endings, isEmpty);
      expect(find.byType(EndSessionCard), findsOneWidget);
    });

    testWidgets('an ended class is read-only on the recitation step', (
      tester,
    ) async {
      final h = await ended(tester);

      // Nobody is offered as next; those who have not recited wait under
      // buttons that are off.
      expect(find.byType(NextStudentCard), findsNothing);
      expect(_text('ابدأ التسميع'), findsNothing);
      expect(_text('انتهت الجلسة'), findsNWidgets(2));
      final recite = tester.widgetList<OutlineButton>(
        find.widgetWithText(OutlineButton, 'تسميع'),
      );
      expect(recite, hasLength(1));
      expect(recite.single.onPressed, isNull);
      await tester.tap(_text('تسميع'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(h.started, isEmpty);
    });

    testWidgets('an ended class is read-only on the attendance step, each '
        'status still showing', (tester) async {
      final h = await ended(tester);

      // The step tabs still switch.
      await tester.tap(_text('الحضور'));
      await tester.pumpAndSettle();
      expect((h.bloc.state as ClassSessionReady).step, ClassStep.attendance);
      expect(_text('انتهت الجلسة، الحضور للعرض فقط'), findsOneWidget);

      final allPresent = tester.widget<OutlineButton>(
        find.widgetWithText(OutlineButton, 'الكل حاضر'),
      );
      expect(allPresent.onPressed, isNull);
      // Nothing answers: the buttons take no tap at all.
      await tester.tap(
        find.byKey(const ValueKey('absent-a')),
        warnIfMissed: false,
      );
      await tester.tap(
        find.byKey(const ValueKey('absent-b')),
        warnIfMissed: false,
      );
      await tester.tap(
        find.byKey(const ValueKey('more-c')),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();
      expect(h.repository.saves, isEmpty);
      expect(
        _text('متأخر'),
        findsOneWidget,
        reason: 'no sheet, only c\'s chip',
      );
      expect(
        tester.getSemantics(find.byKey(const ValueKey('present-a'))),
        matchesSemantics(
          label: 'حاضر',
          isButton: true,
          isSelected: true,
          hasSelectedState: true,
          hasEnabledState: true,
        ),
      );
      expect(_text('غائب بعذر'), findsOneWidget);
    });

    testWidgets('the summary of an ended class only closes', (tester) async {
      final h = await ended(tester);

      await tester.tap(_text('عرض الملخص'));
      await tester.pumpAndSettle();

      expect(find.byType(SessionSummaryScreen), findsOneWidget);
      expect(_text('العودة إلى التسميع'), findsNothing);
      expect(_text('تم'), findsNothing);
      await tester.tap(find.widgetWithText(PrimaryButton, 'إغلاق'));
      await tester.pumpAndSettle();

      expect(find.byType(SessionSummaryScreen), findsNothing);
      expect(h.repository.endings, [true]);
      expect(find.byType(SessionEndedCard), findsOneWidget);
    });

    testWidgets('reopening asks first; keeping it ended changes nothing', (
      tester,
    ) async {
      final h = await ended(tester);

      await tester.tap(_text('إعادة فتح الجلسة'));
      await tester.pumpAndSettle();
      expect(find.byType(ReopenSessionSheet), findsOneWidget);
      expect(_text('إعادة فتح الجلسة؟'), findsOneWidget);
      await tester.tap(_text('إبقاؤها منتهية'));
      await tester.pumpAndSettle();

      expect(find.byType(ReopenSessionSheet), findsNothing);
      expect(h.repository.endings, [true]);
      expect(find.byType(SessionEndedCard), findsOneWidget);
    });

    testWidgets('reopening makes the class editable, and it can be ended '
        'again', (tester) async {
      final h = await ended(tester);

      await tester.tap(_text('إعادة فتح الجلسة'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PrimaryButton, 'إعادة فتح الجلسة'));
      await tester.pumpAndSettle();

      expect(h.repository.endings, [true, false]);
      expect(find.byType(SessionEndedCard), findsNothing);
      expect(find.byType(EndSessionCard), findsOneWidget);
      expect(find.byType(NextStudentCard), findsOneWidget);
      await tester.tap(_text('ابدأ التسميع'));
      expect(h.started.single.id, 'c');

      await tester.tap(_text('إنهاء الجلسة'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(_text('تم'));
      await tester.tap(_text('تم'));
      await tester.pumpAndSettle();
      expect(h.repository.endings, [true, false, true]);
      expect(find.byType(SessionEndedCard), findsOneWidget);
    });

    testWidgets('a class that was ended before the screen opened shows '
        'ended', (tester) async {
      final h = ScreenHarness();
      await h.pump(tester, mixedSession(recited: true).copyWith(ended: true));

      expect(find.byType(SessionEndedCard), findsOneWidget);
      expect(find.byType(NextStudentCard), findsNothing);
    });

    for (final scale in [1.0, 1.3]) {
      testWidgets('the ended class has no overflow at text scale $scale', (
        tester,
      ) async {
        final h = ScreenHarness();
        await h.pump(
          tester,
          mixedSession(
            recited: true,
            longName: _longName,
          ).copyWith(ended: true),
          textScale: scale,
        );
        expect(tester.takeException(), isNull);

        await tester.tap(_text('الحضور'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(_text('إعادة فتح الجلسة'));
        await tester.pumpAndSettle();
        expect(find.byType(ReopenSessionSheet), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('a student who has recited today', () {
    testWidgets('cannot be marked absent: the button is off and a tap says '
        'why', (tester) async {
      final h = ScreenHarness();
      await h.pump(tester, mixedSession(recited: true));
      await tester.tap(_text('الحضور'));
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.byKey(const ValueKey('absent-a'))),
        matchesSemantics(
          label: 'غائب',
          isButton: true,
          hasSelectedState: true,
          hasEnabledState: true,
        ),
      );
      await tester.tap(find.byKey(const ValueKey('absent-a')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(h.repository.saves, isEmpty);
      expect(_text('سمّع اليوم، فلا يمكن تسجيله غائبًا'), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));
    });

    testWidgets('cannot be excused, but can still be late', (tester) async {
      final h = ScreenHarness();
      await h.pump(tester, mixedSession(recited: true));
      await tester.tap(_text('الحضور'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('more-a')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('excused-a')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(h.repository.saves, isEmpty);
      expect(_text('سمّع اليوم، فلا يمكن تسجيله غائبًا'), findsOneWidget);
      await tester.pump(const Duration(seconds: 6));

      await tester.tap(find.byKey(const ValueKey('more-a')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('late-a')));
      await tester.pumpAndSettle();
      expect(h.repository.saves, [
        {'a': AttendanceStatus.late},
      ]);
    });

    testWidgets('a student who has not recited can be marked absent as '
        'before', (tester) async {
      final h = ScreenHarness();
      await h.pump(tester, mixedSession(recited: true));
      await tester.tap(_text('الحضور'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('absent-c')));
      await tester.pumpAndSettle();

      expect(h.repository.saves, [
        {'c': AttendanceStatus.absent},
      ]);
    });
  });

  // The second tap's handler runs with no frame in between, as when it is
  // already on its way. (A plain second `tester.tap` proves nothing here:
  // between a push and the next frame the navigator swallows pointers.)
  group('double taps', () {
    testWidgets('on end session open one summary', (tester) async {
      final h = ScreenHarness();
      await h.pump(tester, mixedSession(recited: true));

      final card = tester.widget<EndSessionCard>(find.byType(EndSessionCard));
      card.onEnd();
      card.onEnd();
      await tester.pumpAndSettle();
      expect(find.byType(SessionSummaryScreen), findsOneWidget);

      // One route was pushed: done returns straight to the class.
      await tester.ensureVisible(_text('تم'));
      await tester.tap(_text('تم'));
      await tester.pumpAndSettle();
      expect(find.byType(SessionSummaryScreen), findsNothing);
      expect(find.byType(SessionEndedCard), findsOneWidget);
      expect(h.repository.endings, [true]);
    });

    testWidgets('on the more button open one sheet', (tester) async {
      final h = ScreenHarness();
      await h.pump(tester, mixedSession());

      final more = tester.widget<InkResponse>(
        find.byKey(const ValueKey('more-a')),
      );
      more.onTap!();
      more.onTap!();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('late-a')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('late-a')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('late-a')), findsNothing);
      expect(h.repository.saves, hasLength(1));
    });

    testWidgets('on view summary and on reopen open one of each', (
      tester,
    ) async {
      final h = ScreenHarness();
      await h.pump(tester, mixedSession(recited: true).copyWith(ended: true));
      final card = tester.widget<SessionEndedCard>(
        find.byType(SessionEndedCard),
      );

      card.onReopen();
      card.onReopen();
      card.onViewSummary();
      await tester.pumpAndSettle();
      expect(find.byType(ReopenSessionSheet), findsOneWidget);
      expect(find.byType(SessionSummaryScreen), findsNothing);

      await tester.tap(_text('إبقاؤها منتهية'));
      await tester.pumpAndSettle();
      expect(find.byType(ReopenSessionSheet), findsNothing);
      expect(find.byType(SessionEndedCard), findsOneWidget);
    });
  });

  testWidgets('the recitation step never reads more recited than there '
      'are', (tester) async {
    final h = ScreenHarness();
    // b recited, then was marked absent on another phone.
    await h.pump(
      tester,
      sessionOf([
        student('a', status: AttendanceStatus.present, recited: true),
        student('b', status: AttendanceStatus.absent, recited: true),
        student('c', status: AttendanceStatus.present),
      ]),
    );

    expect(_text('٢ من ٣'), findsOneWidget);
    expect(_text('٢ من ٢'), findsNothing);
  });

  testWidgets('with reduced motion the steps and the card swap at once', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final h = ScreenHarness();
    await h.pump(tester, mixedSession(recited: true));

    await tester.tap(_text('الحضور'));
    await tester.pump();
    await tester.pump();

    expect(_text('لم يُحدَّد'), findsOneWidget);
    expect(find.byType(NextStudentCard), findsNothing);
  });
}
