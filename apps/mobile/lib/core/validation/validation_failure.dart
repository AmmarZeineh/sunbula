/// Why a value typed into a form was refused by [Validators], before anything
/// is sent. The presentation shows it in Arabic (`validationMessage`).
enum ValidationFailure {
  /// Empty, or only spaces.
  required,

  /// Not a phone number the server accepts.
  invalidPhone,

  /// Under eight characters.
  passwordTooShort,

  /// Over 128 characters.
  passwordTooLong,

  /// The confirmation differs from the password.
  confirmMismatch,

  /// Not eight letters and digits.
  invalidInviteCode,

  /// Not eight letters and digits.
  invalidTransferCode,

  /// A person's name that is empty or over 120 characters.
  invalidPersonName,

  /// A student's name that is empty or over 120 characters.
  invalidStudentName,

  /// A circle's name that is empty or over 120 characters.
  invalidCircleName,

  /// A schedule without a single day.
  noScheduleDays,

  /// A number given twice in the same form.
  repeatedPhone,
}
