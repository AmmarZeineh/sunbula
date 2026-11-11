import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/design/feedback/field_error.dart';
import '../../../../core/design/tokens.dart';
import '../../../../core/design/widgets/sunbula_text_field.dart';
import '../../../../l10n/app_localizations.dart';

/// A person typed into a form (a teacher, a guardian): a titled group with
/// their name and phone (m-manager1.html). [trailing] sits by the title,
/// such as a guardian's remove button.
class PersonFields extends StatelessWidget {
  const PersonFields({
    super.key,
    required this.title,
    required this.name,
    required this.phone,
    required this.nameHint,
    required this.onChanged,
    this.hint,
    this.nameError,
    this.phoneError,
    this.trailing,
  });

  final String title;

  /// Under the title, such as "يصله رمز دعوة إن كان جديدًا".
  final String? hint;
  final TextEditingController name;
  final TextEditingController phone;
  final String nameHint;
  final FieldError? nameError;
  final FieldError? phoneError;
  final VoidCallback onChanged;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hint = this.hint;
    final trailing = this.trailing;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SunbulaColors.ivory,
        borderRadius: BorderRadius.circular(SunbulaRadius.field),
        border: Border.all(color: SunbulaColors.rule),
      ),
      child: Padding(
        padding: const EdgeInsets.all(SunbulaSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: SunbulaType.labelStrong.copyWith(
                      color: SunbulaColors.night,
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
            if (hint != null)
              Text(
                hint,
                style: SunbulaType.small.copyWith(color: SunbulaColors.mute),
              ),
            const SizedBox(height: SunbulaSpace.sm),
            SunbulaTextField(
              label: l10n.accountName,
              hint: nameHint,
              controller: name,
              textInputAction: TextInputAction.next,
              onChanged: (_) => onChanged(),
              error: nameError,
            ),
            const SizedBox(height: SunbulaSpace.sm),
            SunbulaTextField(
              label: l10n.fieldPhone,
              hint: l10n.phoneHint,
              controller: phone,
              ltr: true,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9٠-٩+\s-]')),
              ],
              onChanged: (_) => onChanged(),
              error: phoneError,
            ),
          ],
        ),
      ),
    );
  }
}
