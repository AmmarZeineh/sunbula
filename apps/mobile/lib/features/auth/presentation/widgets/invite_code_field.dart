import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/design/tokens.dart';

/// The eight-character invite code, one box per character, left to right.
///
/// One hidden text field takes the typing, or a paste of the code copied
/// from the invite message; the boxes show it. Letters are shown in capitals,
/// and anything but letters and digits (spaces, dashes) is dropped before the
/// length limit, so a pasted "K7MQ-2X9P" fills all eight boxes. The server
/// ignores case, spaces and dashes too.
class InviteCodeField extends StatefulWidget {
  const InviteCodeField({
    super.key,
    required this.label,
    required this.controller,
    this.onChanged,
  });

  /// The code's length.
  static const int length = 8;

  final String label;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;

  @override
  State<InviteCodeField> createState() => _InviteCodeFieldState();
}

class _InviteCodeFieldState extends State<InviteCodeField> {
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_redraw);
    widget.controller.addListener(_redraw);
  }

  @override
  void didUpdateWidget(InviteCodeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_redraw);
      widget.controller.addListener(_redraw);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_redraw);
    _focus
      ..removeListener(_redraw)
      ..dispose();
    super.dispose();
  }

  void _redraw() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final code = widget.controller.text;
    // The box the next character goes into; the last one once full.
    final cursor = code.length.clamp(0, InviteCodeField.length - 1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.label,
          style: SunbulaType.small.copyWith(color: SunbulaColors.mute),
        ),
        const SizedBox(height: 6),
        Stack(
          children: [
            ExcludeSemantics(
              child: Row(
                textDirection: TextDirection.ltr,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < InviteCodeField.length; i++)
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: _Box(
                          character: i < code.length ? code[i] : '',
                          focused: _focus.hasFocus && i == cursor,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Positioned.fill(
              child: Semantics(
                label: widget.label,
                child: Opacity(
                  opacity: 0,
                  alwaysIncludeSemantics: true,
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focus,
                    onChanged: widget.onChanged,
                    autocorrect: false,
                    enableSuggestions: false,
                    showCursor: false,
                    keyboardType: TextInputType.visiblePassword,
                    textCapitalization: TextCapitalization.characters,
                    textDirection: TextDirection.ltr,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
                      LengthLimitingTextInputFormatter(InviteCodeField.length),
                      const _UpperCase(),
                    ],
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      counterText: '',
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.character, required this.focused});

  final String character;
  final bool focused;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 30),
      child: Container(
        height: 42,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: focused ? SunbulaColors.surface : SunbulaColors.ivory,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: focused ? SunbulaColors.emerald : SunbulaColors.rule,
          ),
        ),
        child: Text(
          character,
          style: SunbulaType.nameLarge.copyWith(color: SunbulaColors.night),
          textScaler: MediaQuery.textScalerOf(
            context,
          ).clamp(maxScaleFactor: 1.3),
        ),
      ),
    );
  }
}

class _UpperCase extends TextInputFormatter {
  const _UpperCase();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) => newValue.copyWith(text: newValue.text.toUpperCase());
}
