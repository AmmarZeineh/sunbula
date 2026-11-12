import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../mushaf/domain/mushaf_repository.dart';
import '../domain/student_record.dart';
import '../domain/student_record_repository.dart';

/// What the list of every recitation asks of its bloc.
sealed class AllRecitationsEvent {
  const AllRecitationsEvent();
}

/// The screen opened: load the first page.
final class AllRecitationsStarted extends AllRecitationsEvent {
  const AllRecitationsStarted();
}

/// The list reached its end. After a failed attempt it asks again only when
/// the person did ([retry]), never just because the list is scrolled.
final class AllRecitationsMoreRequested extends AllRecitationsEvent {
  const AllRecitationsMoreRequested({this.retry = false});

  final bool retry;
}

/// What the list of every recitation shows.
sealed class AllRecitationsState {
  const AllRecitationsState();
}

final class AllRecitationsLoading extends AllRecitationsState {
  const AllRecitationsLoading();
}

/// The first page could not be loaded.
final class AllRecitationsFailed extends AllRecitationsState {
  const AllRecitationsFailed(this.error);

  final RecordError error;
}

/// The recitations loaded so far, newest first.
final class AllRecitationsLoaded extends AllRecitationsState {
  AllRecitationsLoaded({
    required List<RecordedRecitation> items,
    required this.next,
    required this.mushaf,
    this.loadingMore = false,
    this.moreFailure,
  }) : items = List.unmodifiable(items);

  final List<RecordedRecitation> items;

  /// Where the next page starts, or null on the last one.
  final String? next;

  final MushafRepository mushaf;

  /// The next page is being loaded.
  final bool loadingMore;

  /// Why the last attempt at the next page failed, until the next attempt.
  final RecordError? moreFailure;

  bool get hasMore => next != null;

  AllRecitationsLoaded copyWith({
    List<RecordedRecitation>? items,
    String? Function()? next,
    bool? loadingMore,
    RecordError? Function()? moreFailure,
  }) => AllRecitationsLoaded(
    items: items ?? this.items,
    next: next == null ? this.next : next(),
    mushaf: mushaf,
    loadingMore: loadingMore ?? this.loadingMore,
    moreFailure: moreFailure == null ? this.moreFailure : moreFailure(),
  );
}

/// Every recitation of one student, a page at a time.
class AllRecitationsBloc
    extends Bloc<AllRecitationsEvent, AllRecitationsState> {
  AllRecitationsBloc({
    required this._repository,
    required this._studentId,
    required this._mushaf,
  }) : super(const AllRecitationsLoading()) {
    _mushaf.ignore();
    on<AllRecitationsStarted>(_onStarted);
    on<AllRecitationsMoreRequested>(_onMore);
  }

  final StudentRecordRepository _repository;
  final String _studentId;
  final Future<MushafRepository> _mushaf;

  Future<void> _onStarted(
    AllRecitationsStarted event,
    Emitter<AllRecitationsState> emit,
  ) async {
    try {
      final mushaf = await _mushaf;
      final page = await _repository.recitations(_studentId);
      emit(
        AllRecitationsLoaded(
          items: page.items,
          next: page.next,
          mushaf: mushaf,
        ),
      );
    } on RecordError catch (error) {
      emit(AllRecitationsFailed(error));
    } catch (error, stack) {
      _report(error, stack);
      emit(const AllRecitationsFailed(RecordUnexpected()));
    }
  }

  Future<void> _onMore(
    AllRecitationsMoreRequested event,
    Emitter<AllRecitationsState> emit,
  ) async {
    final current = state;
    if (current is! AllRecitationsLoaded ||
        current.loadingMore ||
        !current.hasMore ||
        (current.moreFailure != null && !event.retry)) {
      return;
    }
    emit(current.copyWith(loadingMore: true, moreFailure: () => null));
    try {
      final page = await _repository.recitations(
        _studentId,
        after: current.next,
      );
      emit(
        current.copyWith(
          items: [...current.items, ...page.items],
          next: () => page.next,
          loadingMore: false,
          moreFailure: () => null,
        ),
      );
    } on RecordError catch (error) {
      emit(current.copyWith(loadingMore: false, moreFailure: () => error));
    } catch (error, stack) {
      _report(error, stack);
      emit(
        current.copyWith(
          loadingMore: false,
          moreFailure: () => const RecordUnexpected(),
        ),
      );
    }
  }

  static void _report(Object error, StackTrace stack) =>
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'student record',
          context: ErrorDescription('while loading recitations'),
        ),
      );
}
