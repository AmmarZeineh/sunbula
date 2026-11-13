import 'package:flutter/material.dart';

import '../../../app/di.dart';
import '../../../core/design/feedback/arch_veil.dart';
import '../../../core/design/feedback/field_error.dart';
import '../../../core/design/feedback/sunbula_snackbar.dart';
import '../../../core/design/widgets/form_layout.dart';
import '../../../core/design/widgets/primary_button.dart';
import '../../../core/validation/field_check.dart';
import '../../../core/validation/validation_message.dart';
import '../../../core/validation/validators.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/manager_models.dart';
import '../domain/manager_repository.dart';
import 'circle_form_screen.dart';
import 'manager_error_message.dart';
import 'widgets/person_fields.dart';

/// Gives a circle another teacher: their name and phone. A teacher new to
/// the app goes on to the invite. Pops true when the teacher changed.
class ChangeTeacherScreen extends StatefulWidget {
  const ChangeTeacherScreen({super.key, required this.circle, this.repository});

  final Circle circle;

  /// The app's by default.
  final ManagerRepository? repository;

  @override
  State<ChangeTeacherScreen> createState() => _ChangeTeacherScreenState();
}

class _ChangeTeacherScreenState extends State<ChangeTeacherScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();

  late final FieldCheck _nameCheck = FieldCheck(
    () => Validators.personName(_name.text),
  );
  late final FieldCheck _phoneCheck = FieldCheck(
    () => Validators.compose(_phone.text, const [
      Validators.required,
      Validators.phone,
    ]),
  );

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    // A second tap before the veil's first frame: already saving.
    if (ArchVeil.isUp(context)) {
      return;
    }
    final failures = [_nameCheck.submit(), _phoneCheck.submit()];
    setState(() {});
    if (failures.any((failure) => failure != null)) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final repository = widget.repository ?? sl<ManagerRepository>();
    try {
      final result = await ArchVeil.run(
        context,
        repository.replaceTeacher(
          widget.circle.id,
          phone: _phone.text,
          name: _name.text,
        ),
        l10n.accountSaving,
      );
      if (!mounted) {
        return;
      }
      await afterTeacherSet(
        context,
        result,
        teacherName: _name.text.trim(),
        title: l10n.teacherChanged,
        success: l10n.teacherChanged,
      );
    } on ManagerError catch (error) {
      if (mounted) {
        SunbulaSnackbar.showFailure(
          context,
          kind: managerFailureKind(error),
          message: managerErrorMessage(l10n, error),
        );
      }
    }
  }

  FieldError? _errorOf(AppLocalizations l10n, FieldCheck check) {
    final failure = check.failure;
    return failure == null
        ? null
        : FieldError(validationMessage(l10n, failure));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FormLayout(
      title: l10n.circleChangeTeacher,
      subtitle: widget.circle.name,
      form: PersonFields(
        title: l10n.circleTeacherGroup,
        hint: l10n.circleTeacherGroupHint,
        name: _name,
        phone: _phone,
        nameHint: l10n.circleTeacherNameHint,
        nameError: _errorOf(l10n, _nameCheck),
        phoneError: _errorOf(l10n, _phoneCheck),
        onChanged: () => setState(() {}),
      ),
      bottom: PrimaryButton(
        label: l10n.circleChangeTeacher,
        onPressed: _save,
        expanded: true,
      ),
    );
  }
}
