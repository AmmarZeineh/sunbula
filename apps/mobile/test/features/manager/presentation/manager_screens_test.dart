import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/format/arabic_format.dart';
import 'package:sunbula/core/format/phone_format.dart';
import 'package:sunbula/core/time/damascus_clock.dart';
import 'package:sunbula/features/class_session/domain/class_session.dart';
import 'package:sunbula/features/class_session/domain/recitation_grade.dart';
import 'package:sunbula/features/class_session/presentation/class_session_screen.dart';
import 'package:sunbula/features/manager/domain/add_student.dart';
import 'package:sunbula/features/manager/domain/manager_models.dart';
import 'package:sunbula/features/manager/domain/manager_repository.dart';
import 'package:sunbula/features/manager/presentation/add_student_screen.dart';
import 'package:sunbula/features/manager/presentation/change_teacher_screen.dart';
import 'package:sunbula/features/manager/presentation/circle_detail_bloc.dart';
import 'package:sunbula/features/manager/presentation/circle_detail_screen.dart';
import 'package:sunbula/features/manager/presentation/circle_form_screen.dart';
import 'package:sunbula/features/manager/presentation/invite_screen.dart';
import 'package:sunbula/features/manager/presentation/manager_home_bloc.dart';
import 'package:sunbula/features/manager/presentation/manager_home_screen.dart';
import 'package:sunbula/features/manager/presentation/mosque_students_bloc.dart';
import 'package:sunbula/features/manager/presentation/mosque_students_tab.dart';
import 'package:sunbula/features/manager/presentation/receive_transfer_screen.dart';
import 'package:sunbula/features/manager/presentation/transfer_code_screen.dart';
import 'package:sunbula/features/mushaf/domain/ayah_range.dart';
import 'package:sunbula/features/mushaf/domain/ayah_ref.dart';
import 'package:sunbula/features/mushaf/domain/mushaf_repository.dart';

import '../../../helpers/golden_harness.dart';
import '../../class_session/presentation/class_session_fakes.dart';
import '../manager_fakes.dart';

/// Tuesday 10 November 2026, noon in Damascus.
final DateTime managerNow = DateTime.utc(2026, 11, 10, 9);

void main() {
  setUpAll(initArabicFormatting);

  late FakeManagerRepository repository;
  setUp(() => repository = FakeManagerRepository());

  Future<void> pump(WidgetTester tester, Widget screen) =>
      pumpPhone(tester, screen, textScale: 1.0);

  /// The submit button of a form, below the card.
  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  group('home', () {
    testWidgets('home lists circles with attendance', (tester) async {
      final opened = <NeedsAttention>[];
      await pump(
        tester,
        Scaffold(
          body: ManagerHomeScreen(
            mosqueId: mosqueId,
            mosqueName: 'مسجد النور',
            onOpenCircle: (_) async {},
            onAddCircle: () async {},
            onOpenAttention: opened.add,
            bloc: ManagerHomeBloc(repository: repository, mosqueId: mosqueId)
              ..add(const ManagerHomeLoaded()),
          ),
        ),
      );

      expect(find.text('٤ حلقات، ٥٢ طالبًا'), findsOneWidget);
      expect(find.text('الحلقات هذا الشهر'), findsOneWidget);
      expect(find.text('حلقة الفجر'), findsOneWidget);
      expect(find.text('الأستاذ خالد، ١٢ طالبًا'), findsOneWidget);
      expect(find.text('حضور ٩٢٪'), findsOneWidget);
      expect(find.text('حضور ٦٧٪'), findsOneWidget);
      // No teacher name yet: the number; no class yet: said so.
      expect(
        find.text('الأستاذ ${formatPhone('+963944000111')}، ١٤ طالبًا'),
        findsOneWidget,
      );
      expect(find.text('لا حضور بعد'), findsOneWidget);

      await tapAndSettle(tester, find.text('٣ أمور بحاجة لمتابعة'));
      expect(opened.single.count, 3);
    });

    testWidgets('a failed load says why and retries', (tester) async {
      repository.failWith = const ManagerOffline();
      await pump(
        tester,
        Scaffold(
          body: ManagerHomeScreen(
            mosqueId: mosqueId,
            mosqueName: 'مسجد النور',
            onOpenCircle: (_) async {},
            onAddCircle: () async {},
            onOpenAttention: (_) {},
            bloc: ManagerHomeBloc(repository: repository, mosqueId: mosqueId)
              ..add(const ManagerHomeLoaded()),
          ),
        ),
      );
      expect(find.text('لم نتمكن من تحميل حلقات المسجد.'), findsOneWidget);

      repository.failWith = null;
      await tester.tap(find.text('إعادة المحاولة'));
      await tester.pumpAndSettle();
      expect(find.text('حلقة الفجر'), findsOneWidget);
    });

    testWidgets('the circles show without the follow-up list', (tester) async {
      final failing = _AttentionFails();
      await pump(
        tester,
        Scaffold(
          body: ManagerHomeScreen(
            mosqueId: mosqueId,
            mosqueName: 'مسجد النور',
            onOpenCircle: (_) async {},
            onAddCircle: () async {},
            onOpenAttention: (_) {},
            bloc: ManagerHomeBloc(repository: failing, mosqueId: mosqueId)
              ..add(const ManagerHomeLoaded()),
          ),
        ),
      );

      expect(find.text('حلقة الفجر'), findsOneWidget);
      expect(find.textContaining('بحاجة لمتابعة'), findsNothing);
    });
  });

  group('circle', () {
    late FakeClassSessionRepository sessions;
    late FakeCircleFollowing following;

    setUp(() {
      registerClassSessionFakes(session: mixedSession(recited: true));
      sessions = FakeClassSessionRepository()
        ..emit(mixedSession(recited: true));
      following = FakeCircleFollowing();
    });

    Widget detail() => CircleDetailScreen(
      mosqueId: mosqueId,
      circleId: 'circle-1',
      circleName: 'حلقة الفجر',
      summary: summaryOf('circle-1', 'حلقة الفجر', rate: 0.87),
      onOpenStudent: (_, _) {},
      clock: DamascusClock(now: () => managerNow),
      bloc: CircleDetailBloc(
        repository: repository,
        following: following,
        sessions: sessions,
        mushaf: Future<MushafRepository>.value(FakeMushaf()),
        mosqueId: mosqueId,
        circleId: 'circle-1',
      )..add(const CircleDetailStarted()),
    );

    testWidgets('shows the teacher, the days and the students, and follows '
        'the circle', (tester) async {
      await pump(tester, detail());

      expect(following.followed, ['circle-1']);
      expect(find.text('الأستاذ أحمد سعيد'), findsOneWidget);
      expect(
        find.text('السبت، الاثنين، الأربعاء · ٦ طلاب · حضور الشهر ٨٧٪'),
        findsOneWidget,
      );
      expect(find.text('أحمد خالد'), findsOneWidget);
      expect(find.textContaining('النبأ ١ إلى ١٦'), findsWidgets);
      expect(find.text('لم يسمّع بعد'), findsWidgets);
    });

    testWidgets('a student not heard for two weeks shows how long', (
      tester,
    ) async {
      sessions.emit(
        sessionOf([
          student(
            'z',
            name: 'زيد محمد',
            last: StudentRecitation(
              range: AyahRange(const AyahRef(78, 1), const AyahRef(78, 16)),
              pages: const [582],
              grade: RecitationGrade.good,
              recordedAt: DateTime.utc(2026, 10, 25, 7),
              unsent: false,
            ),
          ),
        ]),
      );
      await pump(tester, detail());

      expect(find.text('لم يسمّع منذ ١٦ يومًا'), findsOneWidget);
      expect(find.text('٢٥ أكتوبر'), findsOneWidget);
    });

    testWidgets('"فتح الحلقة" opens the class screen with a way back', (
      tester,
    ) async {
      await pump(tester, detail());

      await tapAndSettle(tester, find.text('فتح الحلقة'));
      expect(find.byType(ClassSessionScreen), findsOneWidget);

      await tapAndSettle(tester, find.byKey(const ValueKey('header-back')));
      expect(find.byType(ClassSessionScreen), findsNothing);
    });
  });

  group('add student', () {
    late List<String> keys;
    late AddStudent add;

    setUp(() {
      keys = [];
      var issued = 0;
      add = AddStudent(
        repository,
        newKey: () {
          final key = 'key-${++issued}';
          keys.add(key);
          return key;
        },
      );
    });

    Future<void> fill(
      WidgetTester tester, {
      required List<(String, String)> guardians,
    }) async {
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'ياسر خالد العلي');
      await tester.tap(find.text('ولد'));
      for (var i = 0; i < guardians.length; i++) {
        if (i > 0) {
          await tapAndSettle(tester, find.text('إضافة ولي أمر آخر'));
        }
        final (name, phone) = guardians[i];
        await tester.enterText(find.byType(TextField).at(1 + i * 2), name);
        await tester.enterText(find.byType(TextField).at(2 + i * 2), phone);
      }
      await tester.pump();
    }

    testWidgets('add student with duplicate guardian phone blocked '
        'client-side', (tester) async {
      await pump(
        tester,
        AddStudentScreen(
          circleId: 'circle-1',
          circleName: 'حلقة الفجر',
          addStudent: add,
        ),
      );
      await fill(
        tester,
        guardians: [
          ('خالد العلي', '0933 456 789'),
          ('منى العلي', '+963 933 456 789'),
        ],
      );

      await tapAndSettle(tester, find.text('إضافة الطالب'));

      expect(repository.added, isEmpty);
      expect(find.text('هذا الرقم مكتوب من قبل.'), findsOneWidget);
    });

    testWidgets('create student retry uses same idempotencyKey', (
      tester,
    ) async {
      var attempts = 0;
      repository.addAnswers = [
        () {
          attempts++;
          if (attempts == 1) {
            throw const ManagerOffline();
          }
          return StudentCreated(studentOf('s-new', 'ياسر خالد العلي'), [
            GuardianInvite(
              phone: '+963933456789',
              invite: inviteOf('H4TQ8M2W'),
            ),
          ]);
        },
      ];
      await pump(
        tester,
        AddStudentScreen(
          circleId: 'circle-1',
          circleName: 'حلقة الفجر',
          addStudent: add,
        ),
      );
      await fill(tester, guardians: [('خالد العلي', '0933 456 789')]);

      await tapAndSettle(tester, find.text('إضافة الطالب'));
      expect(find.byType(AddStudentScreen), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tapAndSettle(tester, find.text('إضافة الطالب'));

      expect(repository.keys, ['key-1', 'key-1']);
      expect(keys, ['key-1']);
      expect(find.byType(InviteScreen), findsOneWidget);
      expect(find.text('أُضيف ياسر'), findsOneWidget);
      expect(find.text('خالد العلي'), findsOneWidget);
    });

    testWidgets('a replayed student is said to be added already', (
      tester,
    ) async {
      repository.addAnswers = [
        () => StudentReplayed(studentOf('s-new', 'ياسر خالد العلي'), [
          '+963933456789',
        ]),
      ];
      await pump(
        tester,
        AddStudentScreen(
          circleId: 'circle-1',
          circleName: 'حلقة الفجر',
          addStudent: add,
        ),
      );
      await fill(tester, guardians: [('خالد العلي', '0933 456 789')]);

      await tapAndSettle(tester, find.text('إضافة الطالب'));

      expect(find.text('أُضيف ياسر خالد العلي من قبل'), findsOneWidget);
      expect(find.byType(InviteScreen), findsNothing);
    });
  });

  group('invites', () {
    testWidgets('invite opens wa.me url', (tester) async {
      final links = FakeExternalLinks();
      await pump(
        tester,
        InviteScreen(
          title: 'أُضيف ياسر',
          audience: InviteAudience.guardians,
          invites: [
            InviteFor(
              name: 'خالد العلي',
              phone: '+963933456789',
              invite: inviteOf('H4TQ8M2W'),
            ),
          ],
          now: () => managerNow,
          links: links,
        ),
      );

      expect(find.text('H 4 T Q 8 M 2 W'), findsOneWidget);
      expect(find.text('صالح لمدة ٧ أيام'), findsOneWidget);
      expect(find.text(formatPhone('+963933456789')), findsOneWidget);

      await tapAndSettle(tester, find.text('إرسال عبر واتساب'));
      expect(links.opened.single.host, 'wa.me');
    });

    testWidgets('without WhatsApp it says to copy the message', (tester) async {
      await pump(
        tester,
        InviteScreen(
          title: 'أُضيف ياسر',
          audience: InviteAudience.guardians,
          invites: [
            InviteFor(
              name: 'خالد العلي',
              phone: '+963933456789',
              invite: inviteOf('H4TQ8M2W'),
            ),
          ],
          now: () => managerNow,
          links: FakeExternalLinks(opens: false),
        ),
      );

      await tapAndSettle(tester, find.text('إرسال عبر واتساب'));
      expect(
        find.text('تعذّر فتح واتساب. انسخ الرسالة وأرسلها بنفسك.'),
        findsOneWidget,
      );
    });

    testWidgets('inviteWithheld shows message', (tester) async {
      await pump(
        tester,
        InviteScreen(
          title: 'تم تغيير الأستاذ',
          audience: InviteAudience.teacher,
          invites: const [
            InviteFor(
              name: 'سامر',
              phone: '+963944000222',
              invite: InviteWithheld(),
            ),
          ],
          now: () => managerNow,
        ),
      );

      expect(
        find.text('سامر لديه حساب في سنبلة، فيدخل بكلمة مروره دون رمز.'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('invite-code')), findsNothing);
      expect(find.text('إرسال عبر واتساب'), findsNothing);
    });

    testWidgets('two new guardians are shown one after the other', (
      tester,
    ) async {
      await pump(
        tester,
        InviteScreen(
          title: 'أُضيف ياسر',
          audience: InviteAudience.guardians,
          invites: [
            InviteFor(
              name: 'خالد العلي',
              phone: '+963933456789',
              invite: inviteOf('H4TQ8M2W'),
            ),
            InviteFor(
              name: 'منى العلي',
              phone: '+963933000111',
              invite: inviteOf('M0NA2345'),
            ),
          ],
          now: () => managerNow,
        ),
      );
      expect(find.text('١ من ٢'), findsOneWidget);

      await tapAndSettle(tester, find.text('التالي'));

      expect(find.text('منى العلي'), findsOneWidget);
      expect(find.text('M 0 N A 2 3 4 5'), findsOneWidget);
      expect(find.text('تم'), findsOneWidget);
    });

    testWidgets('a teacher who has an account changes without a code', (
      tester,
    ) async {
      await pump(
        tester,
        ChangeTeacherScreen(
          circle: circleOf('circle-1', 'حلقة الفجر'),
          repository: repository,
        ),
      );
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'سامر');
      await tester.enterText(fields.at(1), '0944 000 222');

      await tapAndSettle(tester, find.text('تغيير الأستاذ').last);

      expect(repository.calls, ['replaceTeacher circle-1 سامر']);
      expect(find.byType(InviteScreen), findsOneWidget);
      expect(find.textContaining('لديه حساب في سنبلة'), findsOneWidget);
    });
  });

  group('circle form', () {
    testWidgets('a new circle needs a day, then goes on to the teacher '
        'invite', (tester) async {
      await pump(
        tester,
        CircleFormScreen.add(
          mosqueId: mosqueId,
          mosqueName: 'مسجد الإيمان',
          repository: repository,
        ),
      );
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'حلقة العصر');
      await tester.enterText(fields.at(1), 'أحمد سعيد');
      await tester.enterText(fields.at(2), '0944 000 111');

      await tapAndSettle(tester, find.text('إنشاء الحلقة'));
      expect(repository.calls, isEmpty);
      expect(
        find.text('اختر يومًا واحدًا على الأقل لمواعيد الحلقة.'),
        findsOneWidget,
      );

      await tester.tap(find.text('سبت'));
      await tester.tap(find.text('اثنين'));
      await tapAndSettle(tester, find.text('إنشاء الحلقة'));

      expect(repository.calls, ['createCircle حلقة العصر']);
      expect(find.byType(InviteScreen), findsOneWidget);
      expect(find.text('أرسل رمز الدعوة إلى الأستاذ'), findsOneWidget);
    });

    testWidgets('editing a circle saves its days, Saturday first', (
      tester,
    ) async {
      await pump(
        tester,
        CircleFormScreen.edit(
          circle: circleOf('circle-1', 'حلقة الفجر', days: [6, 1]),
          repository: repository,
        ),
      );
      await tester.tap(find.text('أربعاء'));

      await tapAndSettle(tester, find.text('حفظ'));

      expect(repository.calls, ['updateCircle circle-1 حلقة الفجر [1, 3, 6]']);
    });
  });

  group('students', () {
    Widget tab() => Scaffold(
      body: MosqueStudentsTab(
        mosqueId: mosqueId,
        mosqueName: 'مسجد النور',
        onOpenStudent: (_, _) {},
        bloc: MosqueStudentsBloc(repository: repository, mosqueId: mosqueId)
          ..add(const MosqueStudentsLoaded()),
      ),
    );

    testWidgets('search and circle chips narrow the list', (tester) async {
      registerManagerFakes(repository: repository);
      await pump(tester, tab());
      expect(find.text('مسجد النور، ٤ طلاب'), findsOneWidget);
      expect(find.text('سامي نور'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(ChoiceChip),
          matching: find.text('حلقة العصر'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('سامي نور'), findsOneWidget);
      expect(find.text('عمر يوسف'), findsNothing);

      await tester.tap(find.text('الكل'));
      await tester.enterText(find.byType(TextField), 'احمد');
      await tester.pumpAndSettle();
      expect(find.text('أحمد خالد'), findsOneWidget);
      expect(find.text('عمر يوسف'), findsNothing);
    });

    testWidgets('transfer code shown once with expiry', (tester) async {
      registerManagerFakes(repository: repository);
      await pump(tester, tab());

      await tapAndSettle(tester, find.text('عمر يوسف'));
      await tapAndSettle(tester, find.text('رمز نقل إلى مسجد آخر'));

      expect(find.byType(TransferCodeScreen), findsOneWidget);
      expect(find.text('X Y 7 K 2 M 9 Q'), findsOneWidget);
      expect(
        find.text('صالح حتى ${_expiry(repository.transferAnswer)}'),
        findsOneWidget,
      );
      expect(
        find.text(
          'لن يظهر هذا الرمز مرة أخرى. إن ضاع، أنشئ رمزًا جديدًا، فيبطل القديم.',
        ),
        findsOneWidget,
      );
      expect(repository.calls.where((c) => c.startsWith('transferCode')), [
        'transferCode s-omar',
      ]);
    });

    testWidgets('a guardian gets a new invite from the student', (
      tester,
    ) async {
      registerManagerFakes(repository: repository);
      await pump(tester, tab());

      await tapAndSettle(tester, find.text('عمر يوسف'));
      await tapAndSettle(tester, find.text('رمز دعوة لولي الأمر'));
      await tapAndSettle(tester, find.text('خالد العلي'));

      expect(repository.calls, contains('inviteGuardian s-omar g-1'));
      expect(find.byType(InviteScreen), findsOneWidget);
      expect(find.text('G 2 N 3 W 4 C D'), findsOneWidget);
    });

    testWidgets('a student is received with a code and a circle', (
      tester,
    ) async {
      await pump(
        tester,
        ReceiveTransferScreen(
          mosqueId: mosqueId,
          circles: repository.circlesAnswer,
          repository: repository,
        ),
      );
      await tester.enterText(find.byType(TextField), 'xy7k-2m9q');

      await tapAndSettle(tester, find.text('استقبال الطالب'));
      expect(find.text('اختر حلقة الطالب'), findsOneWidget);
      expect(repository.calls, isEmpty);

      await tester.tap(find.text('حلقة العصر'));
      await tapAndSettle(tester, find.text('استقبال الطالب'));

      expect(repository.calls, ['redeemTransfer xy7k-2m9q circle-2']);
    });
  });
}

String _expiry(TransferCode code) =>
    '${formatWeekdayDate(DamascusClock().dateOf(code.expiresAt))}، '
    '${formatTime(code.expiresAt)}';

class _AttentionFails extends FakeManagerRepository {
  @override
  Future<NeedsAttention> attention(String mosqueId) async =>
      throw const ManagerUnexpected();
}
