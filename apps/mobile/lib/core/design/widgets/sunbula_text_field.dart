import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../feedback/field_error.dart';
import '../tokens.dart';

/// A labeled form field: a quiet ivory box that turns white with an emerald
/// ring while focused.
///
/// [ltr] lays out the text left to right (phone numbers, codes) while the
/// field stays aligned to the right. An [obscure] field hides what is typed;
/// with [revealLabel] and [concealLabel] a text toggle beside it shows or
/// hides it again.
///
/// An [error] turns the border rose, with its message under the field.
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
    this.error,
    this.minLines,
    this.maxLines = 1,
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

  /// The field's rose state, or null.
  final FieldError? error;

  /// The field's height in lines of text: [minLines] when empty, growing to
  /// [maxLines]. A note takes several lines; the default is one.
  final int? minLines;
  final int? maxLines;

  @override
  State<SunbulaTextField> createState() => _SunbulaTextFieldState();
}

class _SunbulaTextFieldState extends State<SunbulaTextField> {
  static const double _sidePadding = 14;

  /// The smallest tap target, and so the smallest height of the box's inside.
  static const double _minTapSize = 48;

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
    final toggles = revealLabel != null && concealLabel != null;
    final error = widget.error;
    final message = error?.message;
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
          // A toggle reaches the field's end edge, so its tap target spans
          // the field's height and at least 48 pt of its width.
          padding: EdgeInsetsDirectional.only(
            start: _sidePadding,
            end: toggles ? 0 : _sidePadding,
          ),
          decoration: BoxDecoration(
            color: focused || error != null
                ? SunbulaColors.surface
                : SunbulaColors.ivory,
            borderRadius: BorderRadius.circular(SunbulaRadius.button),
            border: Border.all(
              color: error != null
                  ? SunbulaColors.rose
                  : focused
                  ? SunbulaColors.emerald
                  : SunbulaColors.rule,
            ),
            boxShadow: focused && error == null
                ? SunbulaShadows.focusRing
                : null,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _minTapSize),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    // The label above names the field for screen readers.
                    child: Semantics(label: widget.label, child: _textField()),
                  ),
                ),
                if (toggles)
                  Semantics(
                    button: true,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _revealed = !_revealed),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: _minTapSize,
                          minHeight: _minTapSize,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: _sidePadding,
                          ),
                          child: Center(
                            widthFactor: 1,
                            child: Text(
                              _revealed ? concealLabel : revealLabel,
                              style: SunbulaType.small.copyWith(
                                color: SunbulaColors.emerald,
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
        ),
        if (message != null) FieldErrorMessage(message),
      ],
    );
  }

  Widget _textField() => TextField(
    controller: widget.controller,
    focusNode: _focus,
    enabled: widget.enabled,
    obscureText: widget.obscure && !_revealed,
    autocorrect: !widget.obscure && !widget.ltr,
    enableSuggestions: !widget.obscure && !widget.ltr,
    keyboardType: widget.keyboardType,
    minLines: widget.minLines,
    maxLines: widget.obscure ? 1 : widget.maxLines,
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
      hintStyle: SunbulaType.input.copyWith(color: SunbulaColors.hint),
    ),
  );
}
