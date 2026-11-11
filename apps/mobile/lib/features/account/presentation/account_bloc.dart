import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/unsent_records.dart';

/// What the account screen asks of its bloc.
sealed class AccountEvent {
  const AccountEvent();
}

/// The screen opened: follow the records on the phone.
final class AccountStarted extends AccountEvent {
  const AccountStarted();
}

/// "إرسال الآن". [done] completes once the sending is over.
final class SendNowPressed extends AccountEvent {
  const SendNowPressed({this.done});

  final Completer<void>? done;
}

/// "أعد المحاولة" on the refused record [id].
final class RetryPressed extends AccountEvent {
  const RetryPressed(this.id, {this.done});

  final String id;
  final Completer<void>? done;
}

/// The records on the phone, as the account screen shows them.
final class AccountState {
  const AccountState({required this.unsent});

  /// Null until first read.
  final UnsentSummary? unsent;

  /// Sign-out waits until nothing is left on the phone. Before the first
  /// read the sign-out itself checks.
  bool get canSignOut => unsent?.isEmpty ?? true;
}

/// The account screen's records on the phone and sending them.
class AccountBloc extends Bloc<AccountEvent, AccountState> {
  AccountBloc(this._records) : super(const AccountState(unsent: null)) {
    on<AccountStarted>(
      (event, emit) => emit.forEach<UnsentSummary>(
        _records.watch(),
        onData: (summary) => AccountState(unsent: summary),
        onError: (error, stack) {
          _report(error, stack);
          return state;
        },
      ),
    );
    on<SendNowPressed>((event, emit) => _run(_records.sendNow, event.done));
    on<RetryPressed>(
      (event, emit) => _run(() => _records.retry(event.id), event.done),
    );
  }

  final UnsentRecords _records;

  /// Runs [send]; a failure is the engine's to report, the list says what is
  /// left.
  Future<void> _run(Future<void> Function() send, Completer<void>? done) async {
    try {
      await send();
    } catch (error, stack) {
      _report(error, stack);
    } finally {
      done?.complete();
    }
  }

  static void _report(Object error, StackTrace stack) =>
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'account',
          context: ErrorDescription('while sending the records on the phone'),
        ),
      );
}
