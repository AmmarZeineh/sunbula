import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/feedback/shimmer.dart';
import 'package:sunbula/core/design/motion/sunbula_motion.dart';
import 'package:sunbula/core/time/damascus_clock.dart';
import 'package:sunbula/features/auth/domain/profile.dart';
import 'package:sunbula/features/class_session/domain/attendance_status.dart';
import 'package:sunbula/features/class_session/domain/student_gender.dart';
import 'package:sunbula/features/mushaf/data/asset_mushaf_repository.dart';
import 'package:sunbula/features/parent/presentation/child_screen.dart';
import 'package:sunbula/features/parent/presentation/children_bloc.dart';
import 'package:sunbula/features/parent/presentation/children_screen.dart';
import 'package:sunbula/features/roles/domain/role_set.dart';
import 'package:sunbula/features/roles/presentation/role_shell.dart';
import 'package:sunbula/features/student_record/presentation/recitation_detail_screen.dart';
import 'package:sunbula/features/student_record/presentation/student_record_bloc.dart';

import '../../../helpers/golden_harness.dart';
import '../../account/account_fakes.dart';
import '../../student_record/presentation/student_record_fakes.dart';

const omar = GuardianRole(
  studentId: 'omar',
  studentName: 'عمر يوسف',
  mosqueName: 'مسجد الإيمان',
);
const sara = GuardianRole(
  studentId: 'sara',
  studentName: 'سارة يوسف',
  mosqueName: 'مسجد الإيمان',
);

const guardianEntry = RoleEntry(
  role: AppRole.guardian,
  scopeId: 'acc-1',
  title: 'أبنائي',
  hint: '',
);

void main() {
  late AssetMushafRepository mushaf;
  late FakeStudentRecordRepository repository;

  setUpAll(() async => mushaf = await loadMushaf());

  setUp(() {
    repository = FakeStudentRecordRepository()
      ..records['omar'] = omarRecord(
        id: 'omar',
        recitations: [
          recitationOf(id: 'r-today', note: 'أحسن عمر اليوم'),
          recitationOf(id: 'r-old', at: DateTime.utc(2026, 11, 7, 7)),
        ],
      )
      // Absent today, and recited last on Saturday.
      ..records['sara'] = omarRecord(
        id: 'sara',
        name: 'سارة يوسف',
        gender: StudentGender.female,
        recitations: [
          recitationOf(id: 'r-sara', at: DateTime.utc(2026, 11, 7, 7)),
        ],
        attendance: [day(10, AttendanceStatus.absent)],
      );
  });

  ChildrenBloc childrenBloc(List<GuardianRole> children) => ChildrenBloc(
    repository: repository,
    children: children,
    mushaf: Future.value(mushaf),
    clock: DamascusClock(now: () => todayAt),
  )..add(const ChildrenStarted());

  StudentRecordBloc recordBloc(String studentId) => StudentRecordBloc(
    repository: repository,
    studentId: studentId,
    mushaf: Future.value(mushaf),
    clock: DamascusClock(now: () => todayAt),
  )..add(const StudentRecordStarted());

  testWidgets('parent with 2 children sees chooser list', (tester) async {
    final opened = <String>[];
    await pumpPhone(
      tester,
      BlocProvider(
        create: (_) => childrenBloc(const [omar, sara]),
        child: Scaffold(body: ChildrenScreen(onOpenChild: opened.add)),
      ),
      textScale: 1.0,
    );
    await tester.pumpAndSettle();

    expect(find.text('عمر يوسف'), findsOneWidget);
    expect(find.text('سارة يوسف'), findsOneWidget);
    expect(
      find.textContaining('سمّع اليوم', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('غابت اليوم', findRichText: true),
      findsOneWidget,
    );

    await tester.tap(find.text('سارة يوسف'));
    expect(opened, ['sara']);
  });

  testWidgets('a child\'s line fades in over its placeholder', (tester) async {
    final gate = repository.loadGate = Completer<void>();
    await pumpPhone(
      tester,
      BlocProvider(
        create: (_) => childrenBloc(const [omar]),
        child: Scaffold(body: ChildrenScreen(onOpenChild: (_) {})),
      ),
      textScale: 1.0,
      settleFor: const Duration(milliseconds: 100),
    );
    expect(find.byType(Shimmer), findsOneWidget);

    gate.complete();
    await tester.pump();
    await tester.pump(SunbulaMotion.base ~/ 2);
    final today = find.textContaining('سمّع اليوم', findRichText: true);
    expect(find.byType(Shimmer), findsOneWidget);
    expect(today, findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byType(Shimmer), findsNothing);
    expect(today, findsOneWidget);
  });

  testWidgets('a parent with one child lands on the child page', (
    tester,
  ) async {
    registerStudentRecordFakes(repository, mushaf: mushaf);
    await pumpPhone(
      tester,
      RoleShell(
        entry: guardianEntry,
        account: idleAccountScreen(
          entry: guardianEntry,
          name: 'يوسف',
          canSwitchRole: false,
        ),
        children: const [omar],
      ),
      textScale: 1.0,
    );
    await tester.pumpAndSettle();

    expect(find.byType(ChildScreen), findsOneWidget);
    expect(find.byType(ChildrenScreen), findsNothing);
  });

  testWidgets("child home shows today's recitation first", (tester) async {
    registerStudentRecordFakes(repository, mushaf: mushaf);
    await pumpPhone(
      tester,
      ChildScreen(child: omar, bloc: recordBloc('omar')),
      textScale: 1.0,
    );
    await tester.pumpAndSettle();

    final todayTitle = find.text('تسميع اليوم');
    final earlierTitle = find.text('تسميعات سابقة');
    expect(todayTitle, findsOneWidget);
    expect(earlierTitle, findsOneWidget);
    expect(
      tester.getTopLeft(todayTitle).dy,
      lessThan(tester.getTopLeft(earlierTitle).dy),
      reason: "today's recitation leads the page",
    );
    expect(find.text('ملاحظة الأستاذ'), findsOneWidget);
    expect(find.text('أحسن عمر اليوم'), findsOneWidget);

    await tester.tap(find.text('عرض الصفحة والأخطاء'));
    await tester.pumpAndSettle();
    expect(find.byType(RecitationDetailScreen), findsOneWidget);
  });

  testWidgets('a day without a recitation has no today card', (tester) async {
    registerStudentRecordFakes(repository, mushaf: mushaf);
    await pumpPhone(
      tester,
      ChildScreen(child: sara, bloc: recordBloc('sara')),
      textScale: 1.0,
    );
    await tester.pumpAndSettle();

    expect(find.text('تسميع اليوم'), findsNothing);
    expect(find.text('عرض الصفحة والأخطاء'), findsNothing);
    expect(find.text('تسميعات سابقة'), findsOneWidget);
  });
}
