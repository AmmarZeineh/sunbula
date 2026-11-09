import 'validation_failure.dart';

/// One form field's rule as the person sees it: nothing until the form is
/// first submitted, then the rule's result on every later edit, so the
/// message under the field follows what is typed.
class FieldCheck {
  FieldCheck(this._rule);

  final ValidationFailure? Function() _rule;
  bool _shown = false;

  /// The failure to show now, or null.
  ValidationFailure? get failure => _shown ? _rule() : null;

  /// The form was submitted: from now on the field shows its failure.
  ValidationFailure? submit() {
    _shown = true;
    return _rule();
  }

  /// Back to showing nothing, as before the first submit.
  void reset() => _shown = false;
}
