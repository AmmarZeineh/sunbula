import 'manager_models.dart';
import 'manager_repository.dart';

/// Adding a student from one add-student form. Sending the same student to
/// the same circle again (a retry after a lost answer) reuses the
/// idempotency key, so the server answers the student it already added
/// instead of adding a second one; a changed form gets a new key.
class AddStudent {
  AddStudent(this._repository, {required this._newKey});

  final ManagerRepository _repository;
  final String Function() _newKey;

  String? _key;
  String? _sentCircle;
  NewStudent? _sent;

  Future<AddedStudent> call(String circleId, NewStudent student) {
    if (_key == null || _sentCircle != circleId || _sent != student) {
      _key = _newKey();
      _sentCircle = circleId;
      _sent = student;
    }
    return _repository.addStudent(circleId, student, idempotencyKey: _key!);
  }
}
