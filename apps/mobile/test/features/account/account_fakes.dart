import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/app/di.dart';
import 'package:sunbula/features/account/domain/unsent_records.dart';
import 'package:sunbula/features/account/presentation/account_bloc.dart';
import 'package:sunbula/features/account/presentation/account_screen.dart';
import 'package:sunbula/features/roles/domain/role_set.dart';

const teacherEntry = RoleEntry(
  role: AppRole.teacher,
  scopeId: 'c1',
  title: 'حلقة الفجر',
  hint: '',
);

/// Records on a phone: [summary] is what is waiting; sending sends all
/// but the refused ones.
class FakeUnsentRecords implements UnsentRecords {
  FakeUnsentRecords(UnsentSummary summary) : _summary = summary;

  UnsentSummary _summary;
  final StreamController<UnsentSummary> _changes =
      StreamController<UnsentSummary>.broadcast();
  final List<String> calls = [];

  @override
  Stream<UnsentSummary> watch() async* {
    yield _summary;
    yield* _changes.stream;
  }

  void _set(UnsentSummary summary) {
    _summary = summary;
    _changes.add(summary);
  }

  @override
  Future<void> sendNow() async {
    calls.add('sendNow');
    final left = _summary.refused.length;
    _set(UnsentSummary(count: left, refused: _summary.refused));
  }

  @override
  Future<void> retry(String id) async {
    calls.add('retry $id');
    final left = [
      for (final record in _summary.refused)
        if (record.id != id) record,
    ];
    _set(UnsentSummary(count: left.length, refused: left));
  }
}

/// An account screen over [records] whose callbacks do nothing, for the
/// screens that hold it.
AccountScreen idleAccountScreen({
  required RoleEntry entry,
  String? name = 'خالد',
  String? mosqueName,
  bool canSwitchRole = false,
  UnsentRecords? records,
  VoidCallback? onSignOut,
}) => AccountScreen(
  name: name,
  phone: '+963944123456',
  entry: entry,
  mosqueName: mosqueName,
  canSwitchRole: canSwitchRole,
  onSwitchRole: () {},
  onSignOut: onSignOut ?? () {},
  onRename: (_) async => null,
  onChangePassword: ({required current, required next}) async => null,
  bloc: AccountBloc(records ?? FakeUnsentRecords(UnsentSummary.none))
    ..add(const AccountStarted()),
);

/// Registers [records] (nothing waiting by default) for the account tab the
/// app builds itself.
void registerAccountFakes([UnsentRecords? records]) {
  sl.registerSingleton<UnsentRecords>(
    records ?? FakeUnsentRecords(UnsentSummary.none),
  );
  addTearDown(sl.reset);
}
