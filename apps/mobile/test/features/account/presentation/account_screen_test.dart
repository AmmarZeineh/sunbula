import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/design/feedback/arch_veil_view.dart';
import 'package:sunbula/core/design/feedback/sunbula_snackbar.dart';
import 'package:sunbula/core/domain/local_date.dart';
import 'package:sunbula/core/format/phone_format.dart';
import 'package:sunbula/features/account/domain/unsent_records.dart';
import 'package:sunbula/features/account/presentation/account_bloc.dart';
import 'package:sunbula/features/account/presentation/account_screen.dart';
import 'package:sunbula/features/account/presentation/change_password_screen.dart';
import 'package:sunbula/features/account/presentation/edit_name_screen.dart';
import 'package:sunbula/features/auth/domain/auth_error.dart';

import '../../../helpers/golden_harness.dart';
import '../account_fakes.dart';

void main() {
  late List<String> taps;
  late List<String> renamed;
  late List<({String current, String next})> passwords;
  AuthError? renameError;
  AuthError? passwordError;

  /// What the next sign-out waits on; by default it is over at once.
  Completer<void>? signingOut;

  setUp(() {
    taps = [];
    renamed = [];
    passwords = [];
    renameError = null;
    passwordError = null;
    signingOut = null;
  });

  Future<FakeUnsentRecords> pump(
    WidgetTester tester, {
    UnsentSummary? unsent,
    bool canSwitchRole = true,
    String? name = 'أحمد سعيد',
  }) async {
    final records = FakeUnsentRecords(unsent ?? UnsentSummary.none);
    await pumpPhone(
      tester,
      Scaffold(
        body: AccountScreen(
          name: name,
          phone: '+963944123456',
          entry: teacherEntry,
          mosqueName: 'مسجد النور',
          canSwitchRole: canSwitchRole,
          onSwitchRole: () => taps.add('switch'),
          onSignOut: () async {
            taps.add('signOut');
            await signingOut?.future;
          },
          onRename: (fullName) async {
            renamed.add(fullName);
            return renameError;
          },
          onChangePassword: ({required current, required next}) async {
            passwords.add((current: current, next: next));
            return passwordError;
          },
          bloc: AccountBloc(records)..add(const AccountStarted()),
        ),
      ),
      textScale: 1.0,
      height: 900,
    );
    await tester.pumpAndSettle();
    return records;
  }

  testWidgets('shows who is signed in, the role in use and the mosque', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('أحمد سعيد'), findsWidgets);
    expect(find.text(formatPhone('+963944123456')), findsOneWidget);
    expect(find.text('أستاذ، حلقة الفجر'), findsOneWidget);
    expect(find.text('مسجد النور'), findsOneWidget);
    expect(find.byKey(const ValueKey('unsent-card')), findsNothing);
  });

  testWidgets('switch role returns to chooser', (tester) async {
    await pump(tester);

    await tester.tap(find.text('تبديل الدور'));
    expect(taps, ['switch']);
  });

  testWidgets('with one role there is no switching', (tester) async {
    await pump(tester, canSwitchRole: false);

    expect(find.text('تبديل الدور'), findsNothing);
  });

  testWidgets('sign out blocked with unsent records then send now drains '
      'and allows', (tester) async {
    final records = await pump(
      tester,
      unsent: UnsentSummary(count: 3, refused: const []),
    );
    expect(find.text('٣ سجلات لم تُرسل'), findsOneWidget);
    expect(find.text('بعد إرسال السجلات'), findsOneWidget);

    await tester.tap(find.text('تسجيل الخروج'));
    await tester.pump();
    expect(taps, isEmpty, reason: 'the records are still on the phone');
    // The row's hint and the snackbar's title.
    expect(find.text('بعد إرسال السجلات'), findsNWidgets(2));
    await tester.pump(SunbulaSnackbar.duration);
    await tester.pumpAndSettle();

    await tester.tap(find.text('إرسال الآن'));
    await tester.pumpAndSettle();
    expect(records.calls, ['sendNow']);
    expect(find.byKey(const ValueKey('unsent-card')), findsNothing);
    expect(find.text('بعد إرسال السجلات'), findsNothing);

    await tester.tap(find.text('تسجيل الخروج'));
    expect(taps, ['signOut']);
  });

  testWidgets('signing out shows the veil with its line until it is over, '
      'and a second tap meanwhile signs out once', (tester) async {
    await pump(tester);
    signingOut = Completer<void>();

    await tester.tap(find.text('تسجيل الخروج'));
    // Pressed again before the veil is drawn, and then under it.
    await tester.tap(find.text('تسجيل الخروج'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('تسجيل الخروج'), warnIfMissed: false);
    await tester.pump();

    expect(find.byType(ArchVeilView), findsOneWidget);
    expect(find.text('جارٍ تسجيل الخروج'), findsOneWidget);
    expect(taps, ['signOut']);

    // Over (refused or not): the veil lifts.
    signingOut!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(ArchVeilView), findsNothing);
    expect(find.text('جارٍ تسجيل الخروج'), findsNothing);
  });

  testWidgets('a refused record says why and is sent again on retry', (
    tester,
  ) async {
    final records = await pump(
      tester,
      unsent: UnsentSummary(
        count: 2,
        refused: [
          const RefusedRecord(
            id: 'item-1',
            kind: RecordKind.recitation,
            code: 'EDIT_WINDOW_CLOSED',
            studentName: 'عمر يوسف',
          ),
          RefusedRecord(
            id: 'item-2',
            kind: RecordKind.attendance,
            code: 'INVALID_DATE',
            date: LocalDate.parse('2026-11-08'),
          ),
        ],
      ),
    );
    expect(find.text('سجل لم يُقبل: تسميع عمر يوسف'), findsOneWidget);
    expect(find.textContaining('سجل لم يُقبل: حضور'), findsOneWidget);
    expect(
      find.text('يُعدَّل السجل خلال ٢٤ ساعة من تسجيله فقط.'),
      findsOneWidget,
    );

    await tester.tap(find.text('أعد المحاولة').first);
    await tester.pumpAndSettle();
    expect(records.calls, ['retry item-1']);
    expect(find.text('سجل لم يُقبل: تسميع عمر يوسف'), findsNothing);
    expect(find.textContaining('سجل لم يُقبل: حضور'), findsOneWidget);
  });

  testWidgets('a new name is saved and the screen goes back', (tester) async {
    await pump(tester);

    await tester.tap(find.text('الاسم'));
    await tester.pumpAndSettle();
    expect(find.byType(EditNameScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField), '  أحمد سعيد الحلبي ');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(renamed, ['أحمد سعيد الحلبي']);
    expect(find.byType(EditNameScreen), findsNothing);
    expect(find.text('تم حفظ الاسم'), findsOneWidget);
  });

  testWidgets('a name that cannot be saved keeps the screen open', (
    tester,
  ) async {
    renameError = const AuthOffline();
    await pump(tester, name: null);
    expect(find.text('أضف اسمك'), findsOneWidget);

    await tester.tap(find.text('الاسم'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حفظ'));
    await tester.pump();
    expect(renamed, isEmpty, reason: 'an empty name is refused on the phone');

    await tester.enterText(find.byType(TextField), 'أحمد');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(renamed, ['أحمد']);
    expect(find.byType(EditNameScreen), findsOneWidget);
  });

  testWidgets('a wrong current password marks it and keeps the screen', (
    tester,
  ) async {
    passwordError = const AuthRefused('INVALID_CREDENTIALS');
    await pump(tester);

    await tester.tap(find.text('تغيير كلمة المرور'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'old-pass1');
    await tester.enterText(fields.at(1), 'new-pass1');
    await tester.enterText(fields.at(2), 'new-pass2');
    await tester.tap(find.text('حفظ'));
    await tester.pump();
    expect(passwords, isEmpty, reason: 'the two new ones differ');

    await tester.enterText(fields.at(2), 'new-pass1');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(passwords, [(current: 'old-pass1', next: 'new-pass1')]);
    expect(find.byType(ChangePasswordScreen), findsOneWidget);
    expect(find.text('كلمة المرور الحالية غير صحيحة.'), findsOneWidget);
  });

  testWidgets('a changed password says so and goes back', (tester) async {
    await pump(tester);

    await tester.tap(find.text('تغيير كلمة المرور'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'old-pass1');
    await tester.enterText(fields.at(1), 'new-pass1');
    await tester.enterText(fields.at(2), 'new-pass1');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.byType(ChangePasswordScreen), findsNothing);
    expect(find.text('تم تغيير كلمة المرور'), findsOneWidget);
  });
}
