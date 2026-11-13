import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../../app/di.dart';
import '../../../core/design/feedback/arch_veil.dart';
import '../../../core/design/feedback/field_error.dart';
import '../../../core/design/feedback/sunbula_snackbar.dart';
import '../../../core/design/icons.dart';
import '../../../core/design/motion/sunbula_page_route.dart';
import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/form_layout.dart';
import '../../../core/design/widgets/primary_button.dart';
import '../../../core/design/widgets/sunbula_text_field.dart';
import '../../../core/format/arabic_format.dart';
import '../../../core/validation/field_check.dart';
import '../../../core/validation/validation_failure.dart';
import '../../../core/validation/validation_message.dart';
import '../../../core/validation/validators.dart';
import '../../../l10n/app_localizations.dart';
import '../../class_session/domain/student_gender.dart';
import '../domain/add_student.dart';
import '../domain/manager_models.dart';
import '../domain/manager_repository.dart';
import 'invite_screen.dart';
import 'manager_error_message.dart';
import 'widgets/person_fields.dart';

/// Adding a student to a circle (m-manager1.html, "Add a student"): the
/// name, boy or girl, then one to four guardians with a name and phone. A
/// number given twice is refused on the phone. Sending again after a lost
/// answer reuses the request's key, so the student is never added twice.
/// New guardians go on to their invites. Pops true once added.
class AddStudentScreen extends StatefulWidget {
  const AddStudentScreen({
    super.key,
    required this.circleId,
    required this.circleName,
    this.addStudent,
  });

  final String circleId;
  final String circleName;

  /// The app's by default.
  final AddStudent? addStudent;

  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _Guardian {
  _Guardian(this._rules);

  final TextEditingController name = TextEditingController();
  final TextEditingController phone = TextEditingController();
  final _GuardianRules _rules;

  late final FieldCheck nameCheck = FieldCheck(
    () => Validators.personName(name.text),
  );
  late final FieldCheck phoneCheck = FieldCheck(
    () =>
        Validators.compose(phone.text, const [
          Validators.required,
          Validators.phone,
        ]) ??
        (_rules.repeats(this) ? ValidationFailure.repeatedPhone : null),
  );

  void dispose() {
    name.dispose();
    phone.dispose();
  }
}

/// Whether a guardian's number repeats an earlier guardian's.
abstract interface class _GuardianRules {
  bool repeats(_Guardian guardian);
}

class _AddStudentScreenState extends State<AddStudentScreen>
    implements _GuardianRules {
  final TextEditingController _name = TextEditingController();
  StudentGender? _gender;
  late final List<_Guardian> _guardians = [_Guardian(this)];

  late final FieldCheck _nameCheck = FieldCheck(
    () => Validators.studentName(_name.text),
  );
  late final FieldCheck _genderCheck = FieldCheck(
    () => _gender == null ? ValidationFailure.required : null,
  );

  /// One per screen: a retry of the same student keeps its key.
  late final AddStudent _add =
      widget.addStudent ??
      AddStudent(sl<ManagerRepository>(), newKey: const Uuid().v4);

  @override
  bool repeats(_Guardian guardian) {
    final index = _guardians.indexOf(guardian);
    return Validators.repeatedPhones([
      for (final g in _guardians) g.phone.text,
    ]).contains(index);
  }

  @override
  void dispose() {
    _name.dispose();
    for (final guardian in _guardians) {
      guardian.dispose();
    }
    super.dispose();
  }

  void _addGuardian() => setState(() => _guardians.add(_Guardian(this)));

  void _removeGuardian(_Guardian guardian) {
    setState(() => _guardians.remove(guardian));
    guardian.dispose();
  }

  Future<void> _save() async {
    // A second tap before the veil's first frame: already saving.
    if (ArchVeil.isUp(context)) {
      return;
    }
    final failures = [
      _nameCheck.submit(),
      _genderCheck.submit(),
      for (final g in _guardians) ...[
        g.nameCheck.submit(),
        g.phoneCheck.submit(),
      ],
    ];
    setState(() {});
    if (failures.any((failure) => failure != null)) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final student = NewStudent(
      fullName: _name.text.trim(),
      gender: _gender!,
      guardians: [
        for (final g in _guardians)
          NewGuardian(phone: g.phone.text.trim(), name: g.name.text.trim()),
      ],
    );
    try {
      final added = await ArchVeil.run(
        context,
        _add(widget.circleId, student),
        l10n.studentAdding,
      );
      if (!mounted) {
        return;
      }
      _done(l10n, added, student);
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

  void _done(AppLocalizations l10n, AddedStudent added, NewStudent sent) {
    final navigator = Navigator.of(context);
    switch (added) {
      case StudentReplayed(:final student):
        SunbulaSnackbar.show(
          context,
          title: l10n.studentReplayed(student.fullName),
          detail: l10n.studentReplayedBody,
          tone: SnackbarTone.success,
        );
        navigator.pop(true);
      case StudentCreated(:final student, :final invites):
        final shown = [
          for (final invite in invites)
            if (invite.invite case final answer?)
              InviteFor(
                name: _nameOf(sent, invite.phone),
                phone: invite.phone,
                invite: answer,
              ),
        ];
        if (shown.isEmpty) {
          navigator.pop(true);
          return;
        }
        navigator.pushReplacement<bool, bool>(
          SunbulaPageRoute(
            builder: (_) => InviteScreen(
              title: l10n.inviteAddedTitle(student.fullName.split(' ').first),
              audience: InviteAudience.guardians,
              invites: shown,
            ),
          ),
          result: true,
        );
    }
  }

  /// The name typed for the guardian whose number the server answered
  /// with (in E.164).
  static String _nameOf(NewStudent sent, String e164) {
    for (final guardian in sent.guardians) {
      if (Validators.canonicalPhone(guardian.phone) == e164) {
        return guardian.name;
      }
    }
    return '';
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
    final genderFailure = _genderCheck.failure;
    return FormLayout(
      title: l10n.studentNewTitle,
      subtitle: widget.circleName,
      closes: true,
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SunbulaTextField(
            label: l10n.studentNameField,
            controller: _name,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() {}),
            error: _errorOf(l10n, _nameCheck),
          ),
          const SizedBox(height: SunbulaSpace.md),
          _GenderChoice(
            value: _gender,
            error: genderFailure != null,
            onChanged: (gender) => setState(() => _gender = gender),
          ),
          FieldErrorSlot(
            genderFailure == null
                ? null
                : validationMessage(l10n, genderFailure),
          ),
          for (final (i, guardian) in _guardians.indexed) ...[
            const SizedBox(height: SunbulaSpace.lg),
            PersonFields(
              key: ObjectKey(guardian),
              title: l10n.guardianNumbered(formatInt(i + 1)),
              name: guardian.name,
              phone: guardian.phone,
              nameHint: l10n.guardianNameHint,
              nameError: _errorOf(l10n, guardian.nameCheck),
              phoneError: _errorOf(l10n, guardian.phoneCheck),
              onChanged: () => setState(() {}),
              trailing: _guardians.length > 1
                  ? IconButton(
                      tooltip: l10n.guardianRemove(formatInt(i + 1)),
                      onPressed: () => _removeGuardian(guardian),
                      icon: const Icon(
                        SunbulaIcons.close,
                        size: 18,
                        color: SunbulaColors.mute,
                      ),
                    )
                  : null,
            ),
          ],
          if (_guardians.length < NewStudent.maxGuardians) ...[
            const SizedBox(height: SunbulaSpace.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: _addGuardian,
                icon: const Icon(
                  SunbulaIcons.add,
                  size: 16,
                  color: SunbulaColors.emerald,
                ),
                label: Text(
                  l10n.guardianAddMore,
                  style: SunbulaType.label.copyWith(
                    color: SunbulaColors.emerald,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
      bottom: PrimaryButton(
        label: l10n.studentAdd,
        onPressed: _save,
        expanded: true,
      ),
    );
  }
}

/// ولد / بنت, as a two-part switch.
class _GenderChoice extends StatelessWidget {
  const _GenderChoice({
    required this.value,
    required this.error,
    required this.onChanged,
  });

  final StudentGender? value;
  final bool error;
  final ValueChanged<StudentGender> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SunbulaColors.ivory,
        borderRadius: BorderRadius.circular(SunbulaRadius.button),
        border: Border.all(
          color: error ? SunbulaColors.rose : SunbulaColors.rule,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Row(
          children: [
            for (final (gender, label) in [
              (StudentGender.male, l10n.studentBoy),
              (StudentGender.female, l10n.studentGirl),
            ])
              Expanded(
                child: Semantics(
                  button: true,
                  selected: value == gender,
                  child: Material(
                    color: value == gender
                        ? SunbulaColors.surface
                        : SunbulaColors.ivory,
                    borderRadius: BorderRadius.circular(11),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(11),
                      onTap: () => onChanged(gender),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 44),
                        child: Center(
                          child: Text(
                            label,
                            style: SunbulaType.label.copyWith(
                              color: value == gender
                                  ? SunbulaColors.night
                                  : SunbulaColors.mute,
                              fontWeight: value == gender
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
