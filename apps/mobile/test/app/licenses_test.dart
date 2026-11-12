import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/app/licenses.dart';

void main() {
  test('the bundled fonts appear on the licence page', () async {
    registerFontLicenses();

    final entries = await LicenseRegistry.licenses.toList();
    final packages = {for (final e in entries) ...e.packages};
    String textOf(String package) => entries
        .firstWhere((e) => e.packages.contains(package))
        .paragraphs
        .map((p) => p.text)
        .join('\n');

    expect(
      packages,
      containsAll(['Reem Kufi', 'Readex Pro', 'Phosphor Icons']),
    );
    expect(textOf('Phosphor Icons'), contains('MIT License'));
    expect(textOf('Reem Kufi'), contains('SIL OPEN FONT LICENSE'));
  });
}
