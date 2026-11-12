import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/app/di.dart';
import 'package:sunbula/core/domain/local_date.dart';
import 'package:sunbula/features/class_session/domain/attendance_status.dart';
import 'package:sunbula/features/class_session/domain/recitation_grade.dart';
import 'package:sunbula/features/class_session/domain/student_gender.dart';
import 'package:sunbula/features/mushaf/data/asset_mushaf_repository.dart';
import 'package:sunbula/features/mushaf/domain/ayah_range.dart';
import 'package:sunbula/features/mushaf/domain/ayah_ref.dart';
import 'package:sunbula/features/mushaf/domain/mistake_mark.dart';
import 'package:sunbula/features/mushaf/domain/mushaf_repository.dart';
import 'package:sunbula/features/mushaf/presentation/renderer/fallback_renderer.dart';
import 'package:sunbula/features/mushaf/presentation/renderer/mushaf_page_renderer.dart';
import 'package:sunbula/features/recitation/domain/recitation_record.dart';
import 'package:sunbula/features/student_record/domain/student_record.dart';
import 'package:sunbula/features/student_record/domain/student_record_repository.dart';

/// Tuesday 10 November 2026, 10:00 in Damascus: "today" in these tests.
final DateTime todayAt = DateTime.utc(2026, 11, 10, 7);
final LocalDate today = LocalDate(2026, 11, 10);

/// A student-record repository the test steers: records by student, recitation
/// pages by cursor, and failures or holds on any call.
class FakeStudentRecordRepository implements StudentRecordRepository {
  final Map<String, StudentRecord> records = {};
  final Map<String, RecordedRecitation> byId = {};

  /// Pages of [recitations] by cursor (null is the first).
  final Map<String?, RecitationPage> pages = {};

  /// Thrown by [load] for a student, once per entry, in order.
  final Map<String, List<RecordError>> loadFailures = {};

  /// When set, [load] waits for it (all students).
  Completer<void>? loadGate;

  final List<String> loads = [];
  final List<String?> cursors = [];
  final List<String> recitationLookups = [];

  /// Thrown by the next [recitations] call, once.
  RecordError? failNextPage;

  /// Thrown by the next [recitation] call, once.
  RecordError? failNextLookup;

  @override
  Future<StudentRecord> load(String studentId) async {
    loads.add(studentId);
    await loadGate?.future;
    final failures = loadFailures[studentId];
    if (failures != null && failures.isNotEmpty) {
      throw failures.removeAt(0);
    }
    return records[studentId] ??
        (throw const RecordRefused('STUDENT_NOT_FOUND'));
  }

  @override
  Future<RecitationPage> recitations(String studentId, {String? after}) async {
    cursors.add(after);
    if (failNextPage case final failure?) {
      failNextPage = null;
      throw failure;
    }
    return pages[after] ?? RecitationPage(items: const [], next: null);
  }

  @override
  Future<RecordedRecitation> recitation(
    String studentId,
    String recitationId,
  ) async {
    recitationLookups.add(recitationId);
    if (failNextLookup case final failure?) {
      failNextLookup = null;
      throw failure;
    }
    return byId[recitationId] ??
        (throw const RecordRefused('RECITATION_NOT_FOUND'));
  }

  @override
  Future<List<AttendanceDay>> attendance(
    String studentId, {
    required int year,
    required int month,
  }) async => const [];

  /// Every [addPaper] and [removePaper] call, as `add 1:JUZ 27` or
  /// `remove p-1`.
  final List<String> paperCalls = [];

  /// Thrown by the next [addPaper] or [removePaper] call, once.
  RecordError? failNextPaper;

  /// Runs after a paper change is saved, to change what [load] answers.
  void Function()? afterPaperChange;

  @override
  Future<void> addPaper(String studentId, List<PaperPortion> portions) async {
    paperCalls.add(
      'add $studentId:${portions.map((p) => '${p.kind.wireName} ${p.number}').join(',')}',
    );
    _paperChanged();
  }

  @override
  Future<void> removePaper(String entryId) async {
    paperCalls.add('remove $entryId');
    _paperChanged();
  }

  void _paperChanged() {
    if (failNextPaper case final failure?) {
      failNextPaper = null;
      throw failure;
    }
    afterPaperChange?.call();
  }
}

/// The real mushaf, loaded once per test file.
Future<AssetMushafRepository> loadMushaf() => AssetMushafRepository.load();

/// Pages 582 to 604 (juz 30) and 562 to 581 (juz 29) whole, and the first
/// eight pages of juz 28 (542 to 549): 51 pages, as in the mockup. Surahs 78
/// to 114, 67 to 77, 59 and 60 whole; 58 and 61 in part.
StudentProgress omarProgress() {
  Coverage page(int p) =>
      p >= 542 && p <= 549 || p >= 562 ? Coverage.full : Coverage.none;
  Coverage surah(int s) => s >= 78 || (s >= 67 && s <= 77) || s == 59 || s == 60
      ? Coverage.full
      : s == 58 || s == 61
      ? Coverage.partial
      : Coverage.none;
  return StudentProgress(
    memorizedWords: 6500,
    totalWords: 77430,
    percent: 8.4,
    pages: [for (var p = 1; p <= 604; p++) page(p)],
    surahs: [for (var s = 1; s <= 114; s++) surah(s)],
    appWords: 3560,
    paperWords: 2940,
  );
}

RecordedRecitation recitationOf({
  String? id = 'r-1',
  AyahRange? range,
  List<int> pages = const [582, 583],
  RecitationGrade? grade = RecitationGrade.veryGood,
  String? note,
  List<RecitationMistake> mistakes = const [],
  DateTime? at,
  bool unsent = false,
}) => RecordedRecitation(
  id: unsent ? null : id,
  range: range ?? AyahRange(const AyahRef(78, 1), const AyahRef(78, 40)),
  pages: pages,
  grade: grade,
  note: note,
  mistakes: mistakes,
  recordedAt: at ?? todayAt,
  unsent: unsent,
);

AttendanceDay day(int d, AttendanceStatus status) =>
    AttendanceDay(date: LocalDate(2026, 11, d), status: status, extra: false);

/// Eight classes: seven attended (one late), one absent.
List<AttendanceDay> omarAttendance() => [
  day(1, AttendanceStatus.present),
  day(2, AttendanceStatus.present),
  day(3, AttendanceStatus.late),
  day(4, AttendanceStatus.present),
  day(5, AttendanceStatus.absent),
  day(6, AttendanceStatus.present),
  day(7, AttendanceStatus.present),
  day(8, AttendanceStatus.present),
];

/// A current record in the mockups' state, with [recitations] (by default
/// three: today's, one to repeat, one earlier).
CurrentStudentRecord omarRecord({
  String id = 'student-1',
  String name = 'عمر يوسف',
  StudentGender? gender = StudentGender.male,
  StudentProgress? progress,
  bool noProgress = false,
  List<RecordedRecitation>? recitations,
  bool more = false,
  List<AttendanceDay>? attendance,
  bool noAttendance = false,
  DateTime? cachedAt,
  List<PaperPortion> paper = const [PaperPortion(PaperKind.juz, 30)],
}) => CurrentStudentRecord(
  studentId: id,
  fullName: name,
  active: true,
  gender: gender,
  since: DateTime.utc(2026, 9, 3),
  guardians: cachedAt == null
      ? const [Guardian(name: 'يوسف', phone: '+963900000001')]
      : const [],
  progress: noProgress ? null : progress ?? omarProgress(),
  paper: cachedAt == null ? paper : const [],
  recitations:
      recitations ??
      [
        recitationOf(),
        recitationOf(
          id: 'r-2',
          range: AyahRange(const AyahRef(58, 1), const AyahRef(58, 6)),
          pages: const [543],
          grade: RecitationGrade.repeat,
          at: DateTime.utc(2026, 11, 7, 7),
        ),
        recitationOf(
          id: 'r-3',
          range: AyahRange(const AyahRef(59, 18), const AyahRef(59, 24)),
          pages: const [548],
          grade: RecitationGrade.excellent,
          at: DateTime.utc(2026, 11, 3, 7),
        ),
      ],
  moreRecitations: more,
  attendance: noAttendance || cachedAt != null
      ? null
      : attendance ?? omarAttendance(),
  cachedAt: cachedAt,
);

/// Registers in the service locator what the student-record screens look
/// up: [repository], the real [mushaf] (unless a mushaf is registered
/// already) and the fallback page renderer. Resets the locator after the
/// test.
void registerStudentRecordFakes(
  FakeStudentRecordRepository repository, {
  MushafRepository? mushaf,
}) {
  sl.registerSingleton<StudentRecordRepository>(repository);
  if (!sl.isRegistered<MushafRepository>()) {
    sl.registerSingletonAsync<MushafRepository>(
      () async => mushaf ?? await loadMushaf(),
    );
  }
  sl.registerSingleton<MushafPageRenderer>(const FallbackRenderer());
  addTearDown(sl.reset);
}

/// Waits for the service locator's async registrations.
Future<void> allReady() => sl.allReady();

/// The mistake types in the order the key shows them.
const List<MistakeType> mistakeOrder = MistakeType.values;
