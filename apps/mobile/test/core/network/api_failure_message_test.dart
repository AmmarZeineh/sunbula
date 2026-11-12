import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sunbula/core/network/api_failure.dart';
import 'package:sunbula/core/network/api_failure_message.dart';
import 'package:sunbula/l10n/app_localizations.dart';

final RegExp arabicLetter = RegExp('[ء-ي]');

List<String> documentedCodes() => [
  for (final line in File('test/fixtures/error_codes.txt').readAsLinesSync())
    if (line.trim().isNotEmpty && !line.startsWith('#')) line.trim(),
];

void main() {
  final arb =
      json.decode(File('lib/l10n/app_ar.arb').readAsStringSync())
          as Map<String, dynamic>;
  final l10n = lookupAppLocalizations(const Locale('ar'));

  test('the fixture lists codes once each, in SCREAMING_SNAKE', () {
    final codes = documentedCodes();

    expect(codes, isNotEmpty);
    expect(codes.toSet(), hasLength(codes.length));
    expect(codes, everyElement(matches(RegExp(r'^[A-Z][A-Z_]+$'))));
  });

  test('every documented error code has an Arabic message', () {
    for (final code in [...documentedCodes(), 'UNKNOWN', 'NETWORK']) {
      final message = arb['error_$code'];
      expect(message, isA<String>(), reason: 'error_$code is missing');
      expect(message as String, contains(arabicLetter), reason: code);
      expect(arb['@error_$code'], isA<Map<String, dynamic>>(), reason: code);
    }
  });

  test('every documented code resolves to its own message', () {
    for (final code in documentedCodes()) {
      expect(
        apiFailureMessage(l10n, ServerFailure(400, code, '')),
        arb['error_$code'],
        reason: code,
      );
    }
  });

  test('an unknown code shows error_UNKNOWN', () {
    expect(
      apiFailureMessage(l10n, const ServerFailure(500, 'SOMETHING_NEW', '')),
      l10n.error_UNKNOWN,
    );
    expect(
      apiFailureMessage(
        l10n,
        const ServerFailure(502, ServerFailure.unknownCode, ''),
      ),
      l10n.error_UNKNOWN,
    );
  });

  test('network and unexpected failures have their own messages', () {
    expect(apiFailureMessage(l10n, const NetworkFailure()), l10n.error_NETWORK);
    expect(
      apiFailureMessage(l10n, const UnexpectedFailure(null)),
      l10n.error_UNKNOWN,
    );
  });
}
