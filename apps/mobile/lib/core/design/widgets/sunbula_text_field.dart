import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens.dart';

/// A labeled form field: a quiet ivory box that turns white with an emerald
/// ring while focused.
///
/// [ltr] lays out the text left to right (phone numbers, codes) while the
/// field stays aligned to the right. An [obscure] field hides what is typed;
/// with [revealLabel] and [concealLabel] a text toggle beside it shows or
/// hides it again.
class SunbulaTextField extends StatefulWidget {
  const SunbulaTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.ltr = false,
    this.obscure = false,
    this.revealLabel,
    this.concealLabel,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
  }) : assert(
         (revealLabel == null) == (concealLabel == null) &&
             (obscure || revealLabel == null),
         'A reveal toggle needs an obscured field and both labels.',
       );

  final String label;
  final TextEditingController controller;
  final String? hint;
  final bool ltr;
  final bool obscure;
  final String? revealLabel;
  final String? concealLabel;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;

  @override
  State<SunbulaTextField> createState() => _SunbulaTextFieldState();
}

class _SunbulaTextFieldState extends State<SunbulaTextField> {
  final FocusNode _focus = FocusNode();
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focus
      ..removeListener(_onFocusChange)
      ..dispose();
    super.dispose();
  }

  void _onFocusChange() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final focused = _focus.hasFocus;
    final revealLabel = widget.revealLabel;
    final concealLabel = widget.concealLabel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.label,
          style: SunbulaType.small.copyWith(color: SunbulaColors.mute),
        ),
        const SizedBox(height: 6),
        AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: focused ? SunbulaColors.surface : SunbulaColors.ivory,
            borderRadius: BorderRadius.circular(SunbulaRadius.button),
            border: Border.all(
              color: focused ? SunbulaColors.emerald : SunbulaColors.rule,
            ),
            boxShadow: focused ? SunbulaShadows.focusRing : null,
          ),
          child: Row(
            children: [
              Expanded(
                // The label above names the field for screen readers.
                child: Semantics(
                  label: widget.label,
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focus,
                    enabled: widget.enabled,
                    obscureText: widget.obscure && !_revealed,
                    autocorrect: !widget.obscure && !widget.ltr,
                    enableSuggestions: !widget.obscure && !widget.ltr,
                    keyboardType: widget.keyboardType,
                    textInputAction: widget.textInputAction,
                    autofillHints: widget.autofillHints,
                    inputFormatters: widget.inputFormatters,
                    onChanged: widget.onChanged,
                    onSubmitted: widget.onSubmitted,
                    textDirection: widget.ltr ? TextDirection.ltr : null,
                    textAlign: widget.ltr ? TextAlign.right : TextAlign.start,
                    style: SunbulaType.input.copyWith(color: SunbulaColors.ink),
                    cursorColor: SunbulaColors.emerald,
                    decoration: InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      hintText: widget.hint,
                      hintStyle: SunbulaType.input.copyWith(
                        color: SunbulaColors.hint,
                      ),
                    ),
                  ),
                ),
              ),
              if (revealLabel != null && concealLabel != null) ...[
                const SizedBox(width: SunbulaSpace.sm),
                Semantics(
                  button: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _revealed = !_revealed),
                    child: Text(
                      _revealed ? concealLabel : revealLabel,
                      style: SunbulaType.small.copyWith(
                        color: SunbulaColors.emerald,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
