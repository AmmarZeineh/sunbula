/// What a push notification is about, read from its data payload (the
/// backend's `pushDataSchema`): the screen it opens.
sealed class PushTarget {
  const PushTarget(this.studentId);

  final String studentId;

  /// The target of a notification's [data], or null when it is not one this
  /// app knows (an older or newer backend, or a malformed payload).
  static PushTarget? fromData(Map<String, Object?> data) {
    final studentId = _text(data['studentId']);
    if (studentId == null) {
      return null;
    }
    return switch (data['type']) {
      'RECITATION_RECORDED' => switch (_text(data['recitationId'])) {
        final id? => RecitationRecorded(studentId, recitationId: id),
        null => null,
      },
      'ABSENCE_RECORDED' => switch (_text(data['sessionId'])) {
        final id? => AbsenceRecorded(studentId, sessionId: id),
        null => null,
      },
      _ => null,
    };
  }

  static String? _text(Object? value) =>
      value is String && value.isNotEmpty ? value : null;
}

/// A recitation of the child was recorded: opens that recitation.
final class RecitationRecorded extends PushTarget {
  const RecitationRecorded(super.studentId, {required this.recitationId});

  final String recitationId;

  @override
  bool operator ==(Object other) =>
      other is RecitationRecorded &&
      other.studentId == studentId &&
      other.recitationId == recitationId;

  @override
  int get hashCode => Object.hash(studentId, recitationId);
}

/// The child was marked absent: opens the child's attendance.
final class AbsenceRecorded extends PushTarget {
  const AbsenceRecorded(super.studentId, {required this.sessionId});

  final String sessionId;

  @override
  bool operator ==(Object other) =>
      other is AbsenceRecorded &&
      other.studentId == studentId &&
      other.sessionId == sessionId;

  @override
  int get hashCode => Object.hash(studentId, sessionId);
}
