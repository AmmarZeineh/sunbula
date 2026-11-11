import 'package:flutter/material.dart';

import '../../../../core/design/tokens.dart';
import '../../../../core/design/widgets/arched_header.dart';
import '../../../../core/design/widgets/header_back_button.dart';
import '../../../../core/design/widgets/lifted_card.dart';

/// The frame of the account's small forms (the name, the password): the
/// arched header with [title] and a back button, then the [form] in a
/// white card raised over its edge.
class AccountFormLayout extends StatelessWidget {
  const AccountFormLayout({super.key, required this.title, required this.form});

  final String title;
  final Widget form;

  @override
  Widget build(BuildContext context) {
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
              trailing: HeaderBackButton(
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            LiftedCard(
              padding: const EdgeInsets.all(SunbulaSpace.lg),
              child: form,
            ),
          ],
        ),
      ),
    );
  }
}
