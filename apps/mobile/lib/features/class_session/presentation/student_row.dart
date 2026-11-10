import 'package:flutter/material.dart';

import '../../../core/design/tokens.dart';
import '../../../core/design/widgets/monogram_avatar.dart';

/// A student in a list: avatar, name, a [detail] line under it and a
/// [trailing] control. The name stays on one line.
///
/// The compact button's 48 pt tap target reaches past its outline, so 5 pt
/// of vertical padding keeps the mockup's 59 pt row.
class StudentRow extends StatelessWidget {
  const StudentRow({
    super.key,
    required this.name,
    required this.detail,
    required this.trailing,
  });

  final String name;
  final Widget detail;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SunbulaSpace.xs,
        vertical: 5,
      ),
      child: Row(
        children: [
          MonogramAvatar(name),
          const SizedBox(width: SunbulaSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: SunbulaType.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                detail,
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

/// A one-line caption under a name, in the muted color unless [color] says
/// otherwise.
class RowCaption extends StatelessWidget {
  const RowCaption(this.text, {super.key, this.color = SunbulaColors.mute});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: SunbulaType.caption.copyWith(color: color),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// The students of a list between hairlines, in the screen's side margins.
class StudentRows extends StatelessWidget {
  const StudentRows({super.key, required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SunbulaSpace.gutter),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(),
            rows[i],
          ],
        ],
      ),
    );
  }
}
