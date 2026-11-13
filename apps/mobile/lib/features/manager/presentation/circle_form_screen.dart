import 'package:flutter/material.dart';

import '../../../app/di.dart';
import '../../../core/design/feedback/arch_veil.dart';
import '../../../core/design/feedback/field_error.dart';
import '../../../core/design/feedback/sunbula_snackbar.dart';
import '../../../core/design/motion/sunbula_page_route.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/form_layout.dart';
import '../../../core/design/widgets/primary_button.dart';
import '../../../core/design/widgets/sunbula_text_field.dart';
import '../../../core/validation/field_check.dart';
import '../../../core/validation/validation_message.dart';
import '../../../core/validation/validators.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/manager_models.dart';
import '../domain/manager_repository.dart';
import 'invite_screen.dart';
import 'manager_error_message.dart';
import 'widgets/day_picker.dart';
import 'widgets/person_fields.dart';

/// A circle's name and class days, and for a new circle its teacher
/// (m-manager1.html, "Add a circle"). A new circle whose teacher is new to
/// the app goes on to the invite. It pops true when something was saved.
class CircleFormScreen extends StatefulWidget {
  /// A new circle of [mosqueId].
  const CircleFormScreen.add({
    super.key,
    required String this.mosqueId,
    required String this.mosqueName,
    this.repository,
  }) : circle = null;

  /// Renaming [circle] or changing its days.
  const CircleFormScreen.edit({
    super.key,
    required Circle this.circle,
    this.repository,
  }) : mosqueId = null,
       mosqueName = null;

  final String? mosqueId;
  final String? mosqueName;
  final Circle? circle;

  /// The app's by default.
  final ManagerRepository? repository;

  @override
  State<CircleFormScreen> createState() => _CircleFormScreenState();
}

class _CircleFormScreenState extends State<CircleFormScreen> {
  late final TextEditingController _name = TextEditingController(
    text: widget.circle?.name ?? '',
  );
  final TextEditingController _teacherName = TextEditingController();
  final TextEditingController _teacherPhone = TextEditingController();
  late Set<int> _days = {...?widget.circle?.scheduleDays};

  late final FieldCheck _nameCheck = FieldCheck(
    () => Validators.circleName(_name.text),
  );
  late final FieldCheck _daysCheck = FieldCheck(
    () => Validators.scheduleDays(_days),
  );
  late final FieldCheck _teacherNameCheck = FieldCheck(
    () => Validators.personName(_teacherName.text),
  );
  late final FieldCheck _teacherPhoneCheck = FieldCheck(
    () => Validators.compose(_teacherPhone.text, const [
      Validators.required,
      Validators.phone,
    ]),
  );

  bool get _adding => widget.circle == null;

  ManagerRepository get _repository =>
      widget.repository ?? sl<ManagerRepository>();

  @override
  void dispose() {
    _name.dispose();
    _teacherName.dispose();
    _teacherPhone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    // A second tap before the veil's first frame: already saving.
    if (ArchVeil.isUp(context)) {
      return;
    }
    final failures = [
      _nameCheck.submit(),
      _daysCheck.submit(),
      if (_adding) ...[_teacherNameCheck.submit(), _teacherPhoneCheck.submit()],
    ];
    setState(() {});
    if (failures.any((failure) => failure != null)) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final days = [..._days]..sort();
    try {
      if (_adding) {
        final created = await ArchVeil.run(
          context,
          _repository.createCircle(
            widget.mosqueId!,
            NewCircle(
              name: _name.text,
              teacherPhone: _teacherPhone.text,
              teacherName: _teacherName.text,
              scheduleDays: days,
            ),
          ),
          l10n.accountSaving,
        );
        if (!mounted) {
          return;
        }
        await afterTeacherSet(
          context,
          created,
          teacherName: _teacherName.text.trim(),
          title: l10n.inviteAddedTitle(created.circle.name),
          success: l10n.circleCreated,
        );
      } else {
        await ArchVeil.run(
          context,
          _repository.updateCircle(
            widget.circle!.id,
            name: _name.text,
            scheduleDays: days,
          ),
          l10n.accountSaving,
        );
        if (!mounted) {
          return;
        }
        SunbulaSnackbar.show(
          context,
          title: l10n.circleSaved,
          tone: SnackbarTone.success,
        );
        Navigator.of(context).pop(true);
      }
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
    final daysFailure = _daysCheck.failure;
    return FormLayout(
      title: _adding ? l10n.circleNewTitle : l10n.circleEdit,
      subtitle: _adding ? widget.mosqueName : widget.circle!.name,
      closes: _adding,
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SunbulaTextField(
            label: l10n.circleNameField,
            controller: _name,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() {}),
            error: _errorOf(l10n, _nameCheck),
          ),
          const SizedBox(height: SunbulaSpace.md),
          Text(
            l10n.circleDaysField,
            style: SunbulaType.label.copyWith(color: SunbulaColors.mute),
          ),
          const SizedBox(height: SunbulaSpace.xs),
          DayPicker(
            selected: _days,
            error: daysFailure != null,
            onChanged: (days) => setState(() => _days = days),
          ),
          FieldErrorSlot(
            daysFailure == null ? null : validationMessage(l10n, daysFailure),
          ),
          if (_adding) ...[
            const SizedBox(height: SunbulaSpace.lg),
            PersonFields(
              title: l10n.circleTeacherGroup,
              hint: l10n.circleTeacherGroupHint,
              name: _teacherName,
              phone: _teacherPhone,
              nameHint: l10n.circleTeacherNameHint,
              nameError: _errorOf(l10n, _teacherNameCheck),
              phoneError: _errorOf(l10n, _teacherPhoneCheck),
              onChanged: () => setState(() {}),
            ),
          ],
        ],
      ),
      bottom: PrimaryButton(
        label: _adding ? l10n.circleCreate : l10n.accountSave,
        onPressed: _save,
        expanded: true,
      ),
    );
  }
}

/// After a circle got a teacher (a new circle, or a new teacher): the
/// invite when one was issued or withheld, otherwise [success]. Pops the
/// form with true either way.
Future<void> afterTeacherSet(
  BuildContext context,
  CircleWithInvite result, {
  required String teacherName,
  required String title,
  required String success,
}) async {
  final invite = result.invite;
  final navigator = Navigator.of(context);
  if (invite == null) {
    SunbulaSnackbar.show(context, title: success, tone: SnackbarTone.success);
    navigator.pop(true);
    return;
  }
  await navigator.pushReplacement<bool, bool>(
    SunbulaPageRoute(
      builder: (_) => InviteScreen(
        title: title,
        audience: InviteAudience.teacher,
        invites: [
          InviteFor(
            name: teacherName,
            phone: result.circle.teacherPhone,
            invite: invite,
          ),
        ],
      ),
    ),
    result: true,
  );
}
