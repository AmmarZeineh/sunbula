import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../icons.dart';
import '../tokens.dart';
import 'arched_header.dart';
import 'header_back_button.dart';
import 'header_icon_button.dart';
import 'lifted_card.dart';

/// The frame of a form screen (m-manager1.html, m-last.html): the arched
/// header with [title], an optional [subtitle] and a back button (or ✕
/// when [closes]), then the [form] in a white card raised over its edge,
/// and [bottom] (the form's button) under it.
class FormLayout extends StatelessWidget {
  const FormLayout({
    super.key,
    required this.title,
    required this.form,
    this.subtitle,
    this.bottom,
    this.closes = false,
  });

  final String title;
  final String? subtitle;
  final Widget form;
  final Widget? bottom;

  /// A form that adds something new closes (✕) rather than goes back.
  final bool closes;

  @override
  Widget build(BuildContext context) {
    final bottom = this.bottom;
    void leave() => Navigator.of(context).maybePop();
    return Scaffold(
      body: SingleChildScrollView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom + SunbulaSpace.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ArchedHeader(
              title: title,
              subtitle: subtitle,
              trailing: closes
                  ? HeaderIconButton(
                      icon: SunbulaIcons.close,
                      label: AppLocalizations.of(context).feedbackClose,
                      onPressed: leave,
                    )
                  : HeaderBackButton(onPressed: leave),
            ),
            LiftedCard(
              padding: const EdgeInsets.all(SunbulaSpace.lg),
              // Ink of the form's rows paints on the card, not under it.
              child: Material(type: MaterialType.transparency, child: form),
            ),
            if (bottom != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  SunbulaSpace.gutter,
                  SunbulaSpace.lg,
                  SunbulaSpace.gutter,
                  0,
                ),
                child: bottom,
              ),
          ],
        ),
      ),
    );
  }
}
