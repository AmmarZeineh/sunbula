import 'package:phone_numbers_parser/phone_numbers_parser.dart';

import 'validation_failure.dart';

/// One rule for one typed value: null when the value is fine.
typedef ValidationRule = ValidationFailure? Function(String value);

/// The checks every form makes before sending, matching the server's own
/// rules, so a refusal can be shown on its field at once. Plain Dart: each
/// rule returns a [ValidationFailure], never a message.
///
/// The values are checked as typed and are still sent as typed; the server
/// normalizes them in the same way.
abstract final class Validators {
  /// The shortest password the server accepts.
  static const int minPasswordLength = 8;

  /// The longest password the server accepts.
  static const int maxPasswordLength = 128;

  /// The length of invite and transfer codes, without spaces and dashes.
  static const int codeLength = 8;

  /// The longest name (of a person, a student or a circle).
  static const int maxNameLength = 120;

  /// Not empty once trimmed.
  static ValidationFailure? required(String value) =>
      value.trim().isEmpty ? ValidationFailure.required : null;

  /// A valid number, read as the server reads it: libphonenumber with Syria
  /// as the default region, so `09…`, `+963…` and `00963…` all pass, with
  /// spaces and dashes, in Latin or Eastern Arabic digits.
  static ValidationFailure? phone(String value) {
    final digits = _latinDigits(value.trim());
    if (digits.isEmpty) {
      return ValidationFailure.invalidPhone;
    }
    try {
      final parsed = PhoneNumber.parse(digits, callerCountry: IsoCode.SY);
      return parsed.isValid() ? null : ValidationFailure.invalidPhone;
    } on PhoneNumberException {
      return ValidationFailure.invalidPhone;
    }
  }

  /// [value] as the server stores it (E.164, such as `+963944123456`), or
  /// null when it is not a valid number.
  static String? canonicalPhone(String value) {
    if (phone(value) != null) {
      return null;
    }
    return PhoneNumber.parse(
      _latinDigits(value.trim()),
      callerCountry: IsoCode.SY,
    ).international;
  }

  /// The indexes of [phones] that repeat an earlier one, compared as the
  /// server compares them (`0944…` and `+963944…` are the same number).
  /// Invalid numbers are left to [phone].
  static Set<int> repeatedPhones(List<String> phones) {
    final seen = <String>{};
    return {
      for (var i = 0; i < phones.length; i++)
        if (canonicalPhone(phones[i]) case final canonical?)
          if (!seen.add(canonical)) i,
    };
  }

  /// From [minPasswordLength] to [maxPasswordLength] characters.
  static ValidationFailure? password(String value) {
    if (value.length < minPasswordLength) {
      return ValidationFailure.passwordTooShort;
    }
    if (value.length > maxPasswordLength) {
      return ValidationFailure.passwordTooLong;
    }
    return null;
  }

  /// [confirmation] is exactly [password].
  static ValidationFailure? confirmMatches(
    String confirmation,
    String password,
  ) => confirmation == password ? null : ValidationFailure.confirmMismatch;

  /// Eight letters and digits once spaces and dashes are dropped, in any case.
  static ValidationFailure? inviteCode(String value) =>
      _isCode(value) ? null : ValidationFailure.invalidInviteCode;

  /// Eight letters and digits once spaces and dashes are dropped, in any case.
  static ValidationFailure? transferCode(String value) =>
      _isCode(value) ? null : ValidationFailure.invalidTransferCode;

  /// 1 to [maxNameLength] characters once trimmed.
  static ValidationFailure? personName(String value) =>
      _isName(value) ? null : ValidationFailure.invalidPersonName;

  /// 1 to [maxNameLength] characters once trimmed.
  static ValidationFailure? studentName(String value) =>
      _isName(value) ? null : ValidationFailure.invalidStudentName;

  /// 1 to [maxNameLength] characters once trimmed.
  static ValidationFailure? circleName(String value) =>
      _isName(value) ? null : ValidationFailure.invalidCircleName;

  /// At least one day of the week.
  static ValidationFailure? scheduleDays(Set<int> days) =>
      days.isEmpty ? ValidationFailure.noScheduleDays : null;

  /// The first failure of [rules] on [value], in order, or null.
  static ValidationFailure? compose(String value, List<ValidationRule> rules) {
    for (final rule in rules) {
      final failure = rule(value);
      if (failure != null) {
        return failure;
      }
    }
    return null;
  }

  static final RegExp _codeSeparators = RegExp(r'[\s-]');
  static final RegExp _codeCharacters = RegExp(r'^[A-Za-z0-9]+$');

  static bool _isCode(String value) {
    final code = value.replaceAll(_codeSeparators, '');
    return code.length == codeLength && _codeCharacters.hasMatch(code);
  }

  static bool _isName(String value) {
    final length = value.trim().length;
    return length >= 1 && length <= maxNameLength;
  }

  /// [value] with Eastern Arabic (U+0660) and Persian (U+06F0) digits
  /// replaced by Latin ones.
  static String _latinDigits(String value) {
    final out = StringBuffer();
    for (final unit in value.codeUnits) {
      if (unit >= 0x0660 && unit <= 0x0669) {
        out.writeCharCode(0x30 + unit - 0x0660);
      } else if (unit >= 0x06F0 && unit <= 0x06F9) {
        out.writeCharCode(0x30 + unit - 0x06F0);
      } else {
        out.writeCharCode(unit);
      }
    }
    return out.toString();
  }
}
