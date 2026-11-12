import 'package:flutter/material.dart';

import '../../../../core/design/widgets/monogram_avatar.dart';

/// The letter that tells a circle from the others: the first of its name
/// once the word "حلقة" is dropped (حلقة الفجر → ف, past the article).
String circleLetter(String name) {
  var words = name.trim().split(RegExp(r'\s+'));
  if (words.length > 1 && words.first == 'حلقة') {
    words = words.sublist(1);
  }
  var word = words.first;
  if (word.length > 2 && word.startsWith('ال')) {
    word = word.substring(2);
  }
  return word.characters.take(1).toString();
}

/// A circle's letter in gold on deep green, as the manager's lists show it.
class CircleMark extends StatelessWidget {
  const CircleMark(this.name, {super.key, this.large = false});

  final String name;
  final bool large;

  @override
  Widget build(BuildContext context) =>
      MonogramAvatar(circleLetter(name), emphasized: true, large: large);
}
