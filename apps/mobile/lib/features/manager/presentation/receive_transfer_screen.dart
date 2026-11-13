import 'package:flutter/material.dart';

import '../../../app/di.dart';
import '../../../core/design/feedback/arch_veil.dart';
import '../../../core/design/feedback/field_error.dart';
import '../../../core/design/feedback/sunbula_snackbar.dart';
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
import 'manager_error_message.dart';
import 'widgets/circle_mark.dart';

/// Takes a student in from another mosque: the transfer code its manager
/// gave, and the circle the student joins. Pops true once received.
class ReceiveTransferScreen extends StatefulWidget {
  const ReceiveTransferScreen({
    super.key,
    required this.mosqueId,
    required this.circles,
    this.repository,
  });

  final String mosqueId;

  /// The mosque's active circles.
  final List<Circle> circles;

  /// The app's by default.
  final ManagerRepository? repository;

  @override
  State<ReceiveTransferScreen> createState() => _ReceiveTransferScreenState();
}

class _ReceiveTransferScreenState extends State<ReceiveTransferScreen> {
  final TextEditingController _code = TextEditingController();
  late String? _circleId = widget.circles.length == 1
      ? widget.circles.single.id
      : null;
  bool _circleShown = false;
  bool _codeRefused = false;

  late final FieldCheck _codeCheck = FieldCheck(
    () => Validators.transferCode(_code.text),
  );

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    // A second tap before the veil's first frame: already saving.
    if (ArchVeil.isUp(context)) {
      return;
    }
    final failure = _codeCheck.submit();
    setState(() {
      _circleShown = true;
      _codeRefused = false;
    });
    final circleId = _circleId;
    if (failure != null || circleId == null) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final repository = widget.repository ?? sl<ManagerRepository>();
    try {
      final student = await ArchVeil.run(
        context,
        repository.redeemTransfer(
          widget.mosqueId,
          code: _code.text,
          circleId: circleId,
        ),
        l10n.accountSaving,
      );
      if (!mounted) {
        return;
      }
      SunbulaSnackbar.show(
        context,
        title: l10n.receiveDone(student.fullName),
        tone: SnackbarTone.success,
      );
      Navigator.of(context).pop(true);
    } on ManagerError catch (error) {
      if (!mounted) {
        return;
      }
      SunbulaSnackbar.showFailure(
        context,
        kind: managerFailureKind(error),
        message: managerErrorMessage(l10n, error),
      );
      setState(
        () => _codeRefused =
            error is ManagerRefused && error.code.startsWith('TRANSFER_CODE') ||
            error == const ManagerRefused('INVALID_TRANSFER_CODE'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final codeFailure = _codeCheck.failure;
    return FormLayout(
      title: l10n.receiveTitle,
      closes: true,
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.receiveHint,
            style: SunbulaType.label.copyWith(color: SunbulaColors.mute),
          ),
          const SizedBox(height: SunbulaSpace.md),
          SunbulaTextField(
            label: l10n.receiveCodeField,
            controller: _code,
            ltr: true,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() => _codeRefused = false),
            error: codeFailure != null
                ? FieldError(validationMessage(l10n, codeFailure))
                : _codeRefused
                ? const FieldError()
                : null,
          ),
          const SizedBox(height: SunbulaSpace.md),
          Text(
            l10n.receiveCircleField,
            style: SunbulaType.label.copyWith(color: SunbulaColors.mute),
          ),
          const SizedBox(height: SunbulaSpace.xs),
          RadioGroup<String>(
            groupValue: _circleId,
            onChanged: (id) => setState(() => _circleId = id),
            child: Column(
              children: [
                for (final circle in widget.circles)
                  RadioListTile<String>(
                    value: circle.id,
                    contentPadding: EdgeInsets.zero,
                    activeColor: SunbulaColors.emerald,
                    secondary: CircleMark(circle.name),
                    title: Text(
                      circle.name,
                      style: SunbulaType.body.copyWith(
                        color: SunbulaColors.ink,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          FieldErrorSlot(
            _circleShown && _circleId == null
                ? l10n.receiveCircleRequired
                : null,
          ),
        ],
      ),
      bottom: PrimaryButton(
        label: l10n.receiveSubmit,
        onPressed: _save,
        expanded: true,
      ),
    );
  }
}
