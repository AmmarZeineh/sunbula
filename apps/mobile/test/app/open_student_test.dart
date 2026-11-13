import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/app/app.dart';
import 'package:sunbula/core/design/motion/sunbula_motion.dart';
import 'package:sunbula/core/design/widgets/mihrab_tab_bar.dart';
import 'package:sunbula/features/auth/presentation/auth_bloc.dart';
import 'package:sunbula/features/manager/presentation/circle_detail_screen.dart';
import 'package:sunbula/features/manager/presentation/mosque_students_tab.dart';
import 'package:sunbula/features/manager/presentation/needs_attention_screen.dart';
import 'package:sunbula/features/parent/presentation/child_screen.dart';
import 'package:sunbula/features/parent/presentation/children_screen.dart';
import 'package:sunbula/features/student_record/presentation/circle_students_tab.dart';
import 'package:sunbula/features/student_record/presentation/student_record_screen.dart';
import 'package:sunbula/features/mushaf/domain/mushaf_repository.dart';

import '../features/account/account_fakes.dart';
import '../features/auth/auth_harness.dart';
import '../features/class_session/presentation/class_session_fakes.dart';
import '../features/manager/manager_fakes.dart';
import '../features/student_record/presentation/student_record_fakes.dart';

/// Opening a student goes through the whole app here: the router, the role
/// shell and the tab, each of which may guard the tap. A screen tested alone
/// with a plain callback cannot show a tap that one guard lets through and
/// the next drops.

const Map<String, Object?> _secondChild = {
  'role': 'GUARDIAN',
  'studentId': 'student-2',
  'studentName': 'سارة',
  'mosqueName': 'مسجد النور',
};

Future<void> _signInAs(
  WidgetTester tester,
  List<Map<String, Object?>> roles,
) async {
  final bloc = AuthHarness(server: FakeAuthServer(roles: roles)).newBloc();
  addTearDown(bloc.close);
  await tester.pumpWidget(SunbulaApp(authBloc: bloc..add(const AuthStarted())));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField).at(0), '0944 123 456');
  await tester.enterText(find.byType(TextField).at(1), 'secret-123');
  await tester.tap(find.text('دخول'));
  await tester.pumpAndSettle();
}

/// The student records the test may open, by id.
FakeStudentRecordRepository _records(Map<String, String> students) {
  final repository = FakeStudentRecordRepository();
  for (final MapEntry(key: id, value: name) in students.entries) {
    repository.records[id] = omarRecord(id: id, name: name);
  }
  return repository;
}

/// [text] inside the widget of type [T]: every tab of the shell stays
/// built, so a name can be on more than one of them.
Finder _inside<T>(String text) =>
    find.descendant(of: find.byType(T), matching: find.text(text));

/// Runs the tap handler of the [InkWell] around [finder] twice with no
/// frame in between, the way a fast double tap reaches it.
void _doubleTap(WidgetTester tester, Finder finder) {
  final onTap = tester
      .widget<InkWell>(
        find.ancestor(of: finder, matching: find.byType(InkWell)).first,
      )
      .onTap!;
  onTap();
  onTap();
}

Future<void> _back(WidgetTester tester) async {
  await tester.state<NavigatorState>(find.byType(Navigator).first).maybePop();
  await tester.pumpAndSettle();
}

void main() {
  // The record screens draw the real mushaf's pages.
  late MushafRepository mushaf;
  setUpAll(() async => mushaf = await loadMushaf());
  setUp(registerAccountFakes);

  group('a teacher', () {
    setUp(() {
      registerClassSessionFakes(session: mixedSession(), mushaf: mushaf);
      registerManagerFakes();
      registerStudentRecordFakes(_records({'a': 'أحمد خالد'}));
    });

    testWidgets('taps a student in الطلاب and the record opens', (
      tester,
    ) async {
      await _signInAs(tester, [teacherRole]);
      await tester.tap(_inside<MihrabTabBar>('الطلاب'));
      await tester.pumpAndSettle();

      await tester.tap(_inside<CircleStudentsTab>('أحمد خالد'));
      await tester.pumpAndSettle();

      expect(find.byType(StudentRecordScreen), findsOneWidget);
      await _back(tester);
      expect(find.byType(StudentRecordScreen), findsNothing);
      expect(_inside<CircleStudentsTab>('أحمد خالد'), findsOneWidget);
    });

    testWidgets('the record moves in over the list, not in one frame', (
      tester,
    ) async {
      await _signInAs(tester, [teacherRole]);
      await tester.tap(_inside<MihrabTabBar>('الطلاب'));
      await tester.pumpAndSettle();

      await tester.tap(_inside<CircleStudentsTab>('أحمد خالد'));
      await tester.pump();
      await tester.pump(SunbulaMotion.slow ~/ 2);

      final record = find.byType(StudentRecordScreen);
      expect(record, findsOneWidget);
      var opacity = 1.0;
      for (final fade in tester.widgetList<FadeTransition>(
        find.ancestor(of: record, matching: find.byType(FadeTransition)),
      )) {
        opacity *= fade.opacity.value;
      }
      expect(opacity, inExclusiveRange(0, 1));
      expect(_inside<CircleStudentsTab>('أحمد خالد'), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('a double tap opens one record', (tester) async {
      await _signInAs(tester, [teacherRole]);
      await tester.tap(_inside<MihrabTabBar>('الطلاب'));
      await tester.pumpAndSettle();

      _doubleTap(tester, _inside<CircleStudentsTab>('أحمد خالد'));
      await tester.pumpAndSettle();

      expect(find.byType(StudentRecordScreen), findsOneWidget);
      // One page above the home: one back is home again.
      await _back(tester);
      expect(find.byType(StudentRecordScreen), findsNothing);
      expect(_inside<CircleStudentsTab>('أحمد خالد'), findsOneWidget);
    });

    testWidgets('the same student opens again once the record is closed', (
      tester,
    ) async {
      await _signInAs(tester, [teacherRole]);
      await tester.tap(_inside<MihrabTabBar>('الطلاب'));
      await tester.pumpAndSettle();

      for (var i = 0; i < 2; i++) {
        await tester.tap(_inside<CircleStudentsTab>('أحمد خالد'));
        await tester.pumpAndSettle();
        expect(find.byType(StudentRecordScreen), findsOneWidget);
        await _back(tester);
      }
    });
  });

  group('a manager', () {
    setUp(() {
      // A circle's page lists today's class from the phone.
      registerClassSessionFakes(session: mixedSession(), mushaf: mushaf);
      registerManagerFakes();
      registerStudentRecordFakes(
        _records({
          's-omar': 'عمر يوسف',
          's-ahmad': 'أحمد خالد',
          's-zaid': 'زيد محمد',
          'a': 'أحمد خالد',
        }),
      );
    });

    testWidgets('taps a student in الطلاب, then سجل الطالب, and the record '
        'opens', (tester) async {
      await _signInAs(tester, [managerRole]);
      await tester.tap(_inside<MihrabTabBar>('الطلاب'));
      await tester.pumpAndSettle();

      await tester.tap(_inside<MosqueStudentsTab>('عمر يوسف'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(arabic.studentActionRecord));
      await tester.pumpAndSettle();

      expect(find.byType(StudentRecordScreen), findsOneWidget);
      await _back(tester);
      expect(find.byType(StudentRecordScreen), findsNothing);
    });

    testWidgets('taps a student on a circle\'s page and the record opens', (
      tester,
    ) async {
      await _signInAs(tester, [managerRole]);

      await tester.tap(find.text('حلقة الفجر').first);
      await tester.pumpAndSettle();
      expect(find.byType(CircleDetailScreen), findsOneWidget);
      await tester.tap(_inside<CircleDetailScreen>('أحمد خالد'));
      await tester.pumpAndSettle();

      expect(find.byType(StudentRecordScreen), findsOneWidget);
      // Back returns to the circle, which opened it.
      await _back(tester);
      expect(find.byType(StudentRecordScreen), findsNothing);
      expect(find.byType(CircleDetailScreen), findsOneWidget);
    });

    testWidgets('a double tap on a circle\'s student opens one record', (
      tester,
    ) async {
      await _signInAs(tester, [managerRole]);
      await tester.tap(find.text('حلقة الفجر').first);
      await tester.pumpAndSettle();

      _doubleTap(tester, _inside<CircleDetailScreen>('أحمد خالد'));
      await tester.pumpAndSettle();

      expect(find.byType(StudentRecordScreen), findsOneWidget);
      await _back(tester);
      expect(find.byType(StudentRecordScreen), findsNothing);
      expect(find.byType(CircleDetailScreen), findsOneWidget);
    });

    testWidgets('taps a student who needs attention and the record opens', (
      tester,
    ) async {
      await _signInAs(tester, [managerRole]);
      await tester.tap(find.text(arabic.managerAttentionShow));
      await tester.pumpAndSettle();
      expect(find.byType(NeedsAttentionScreen), findsOneWidget);

      await tester.tap(_inside<NeedsAttentionScreen>('زيد محمد'));
      await tester.pumpAndSettle();

      expect(find.byType(StudentRecordScreen), findsOneWidget);
    });
  });

  group('a parent of two', () {
    setUp(() {
      registerClassSessionFakes(mushaf: mushaf);
      registerManagerFakes();
      registerStudentRecordFakes(
        _records({'student-1': 'أحمد', 'student-2': 'سارة'}),
      );
    });

    testWidgets('taps a child and the child\'s page opens', (tester) async {
      await _signInAs(tester, [guardianRole, _secondChild]);
      expect(find.byType(ChildrenScreen), findsOneWidget);

      await tester.tap(_inside<ChildrenScreen>('سارة'));
      await tester.pumpAndSettle();

      final child = tester.widget<ChildScreen>(find.byType(ChildScreen));
      expect(child.child.studentId, 'student-2');
      expect(child.embedded, isFalse);
      await _back(tester);
      expect(find.byType(ChildScreen), findsNothing);
    });

    testWidgets('a double tap opens one child\'s page', (tester) async {
      await _signInAs(tester, [guardianRole, _secondChild]);

      _doubleTap(tester, _inside<ChildrenScreen>('سارة'));
      await tester.pumpAndSettle();

      expect(find.byType(ChildScreen), findsOneWidget);
      await _back(tester);
      expect(find.byType(ChildScreen), findsNothing);
      expect(find.byType(ChildrenScreen), findsOneWidget);
    });
  });
}
