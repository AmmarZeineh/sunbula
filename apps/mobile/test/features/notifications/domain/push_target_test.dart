import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/features/notifications/domain/push_target.dart';

void main() {
  test('reads a recitation notification', () {
    expect(
      PushTarget.fromData({
        'type': 'RECITATION_RECORDED',
        'studentId': 's-1',
        'recitationId': 'r-1',
      }),
      const RecitationRecorded('s-1', recitationId: 'r-1'),
    );
  });

  test('reads an absence notification', () {
    expect(
      PushTarget.fromData({
        'type': 'ABSENCE_RECORDED',
        'studentId': 's-1',
        'sessionId': 'ses-1',
      }),
      const AbsenceRecorded('s-1', sessionId: 'ses-1'),
    );
  });

  test('ignores payloads it does not know', () {
    for (final data in <Map<String, Object?>>[
      {},
      {'type': 'RECITATION_RECORDED', 'studentId': 's-1'},
      {'type': 'RECITATION_RECORDED', 'recitationId': 'r-1'},
      {'type': 'ABSENCE_RECORDED', 'studentId': 's-1', 'sessionId': ''},
      {'type': 'NEW_KIND', 'studentId': 's-1'},
      {'type': 'RECITATION_RECORDED', 'studentId': 1, 'recitationId': 'r'},
    ]) {
      expect(PushTarget.fromData(data), isNull, reason: '$data');
    }
  });
}
