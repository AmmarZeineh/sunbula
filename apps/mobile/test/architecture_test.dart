import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'architecture/architecture_rules.dart';

void main() {
  test('lib/features keeps the layer and design-token rules', () {
    final violations = scanFeatures(Directory('lib/features'));

    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  test('lib/core/domain is plain Dart', () {
    final violations = scanFeatures(Directory('lib/core/domain'));

    expect(violations, isEmpty, reason: violations.join('\n'));
  });

  group('domain', () {
    const path = 'lib/features/auth/domain/session.dart';

    List<String> problems(String source) => [
      for (final v in checkFeatureFile(path, source)) v.message,
    ];

    test('may import Dart, freezed_annotation, meta and domain code', () {
      expect(
        problems('''
import 'dart:async';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:meta/meta.dart';
import 'user.dart';
import '../../roles/domain/role.dart';
import 'package:sunbula/features/roles/domain/role_set.dart';
'''),
        isEmpty,
      );
    });

    test('may import the shared domain under lib/core/domain', () {
      expect(
        problems('''
import 'package:sunbula/core/domain/local_date.dart';
import '../../../core/domain/local_date.dart';
'''),
        isEmpty,
      );
    });

    for (final uri in [
      'package:flutter/foundation.dart',
      'package:dio/dio.dart',
      'package:drift/drift.dart',
      'package:sunbula_api/sunbula_api.dart',
      'dart:ui',
      '../data/session_dto.dart',
      '../presentation/sign_in_screen.dart',
      'package:sunbula/features/auth/data/token_api.dart',
      'package:sunbula/core/network/dio_factory.dart',
      'package:sunbula/core/time/damascus_clock.dart',
      '../../../core/design/tokens.dart',
    ]) {
      test('must not import $uri', () {
        expect(problems("import '$uri';"), hasLength(1));
      });
    }

    test('checks exports and every URI of a conditional import', () {
      expect(
        problems('''
export 'package:flutter/widgets.dart';
import 'session_io.dart'
    if (dart.library.html) '../data/session_web.dart';
'''),
        hasLength(2),
      );
    });

    test('reports the line of the directive', () {
      final violations = checkFeatureFile(
        path,
        "import 'dart:async';\n\nimport 'package:dio/dio.dart';\n",
      );

      expect(violations.single.line, 3);
    });
  });

  group('core domain', () {
    test('is held to the domain rules', () {
      final violations = checkFeatureFile('lib/core/domain/local_date.dart', '''
import 'package:meta/meta.dart';
import 'other_value.dart';
import 'package:flutter/foundation.dart';
import '../time/damascus_clock.dart';
''');

      expect([for (final v in violations) v.line], [3, 4]);
    });
  });

  group('presentation', () {
    const path = 'lib/features/auth/presentation/sign_in_screen.dart';

    test('must not import data, relatively or by package', () {
      expect(
        checkFeatureFile(path, '''
import '../data/auth_repository_impl.dart';
import 'package:sunbula/features/roles/data/me_api.dart';
'''),
        hasLength(2),
      );
    });

    test('may import Flutter, domain and core', () {
      expect(
        checkFeatureFile(path, '''
import 'package:flutter/material.dart';
import '../domain/session.dart';
import 'package:sunbula/core/design/tokens.dart';
'''),
        isEmpty,
      );
    });
  });

  group('design tokens', () {
    test('feature code must not build raw colors or text styles', () {
      final violations = checkFeatureFile(
        'lib/features/manager/presentation/home.dart',
        '''
const a = Color(0xFF0B3B2E);
const b = TextStyle(fontSize: 12);
const c = SunbulaColors.night;
''',
      );

      expect([for (final v in violations) v.line], [1, 2]);
    });

    test('data files are held to the same rule', () {
      expect(
        checkFeatureFile(
          'lib/features/manager/data/x.dart',
          'final c = Color(0x11223344);',
        ),
        hasLength(1),
      );
    });

    List<int> flaggedLines(String source) => [
      for (final v in checkFeatureFile(
        'lib/features/manager/presentation/home.dart',
        source,
      ))
        v.line,
    ];

    test('Material and Cupertino palette colors are raw colors', () {
      expect(
        flaggedLines('''
final a = Colors.white;
final b = Colors.black54;
final c = material.Colors.red.shade100;
final d = CupertinoColors.systemRed;
'''),
        [1, 2, 3, 4],
      );
    });

    test('Colors.transparent is allowed', () {
      expect(flaggedLines('final a = Colors.transparent;'), isEmpty);
    });

    test('Color constructors of every form are raw colors', () {
      expect(
        flaggedLines('''
final a = Color.fromARGB(255, 0, 0, 0);
final b = Color.fromRGBO(0, 0, 0, 1);
final c = Color.from(alpha: 1, red: 0, green: 0, blue: 0);
final d = ui.Color(0xFF000000);
'''),
        [1, 2, 3, 4],
      );
    });

    test('DefaultTextStyle and AnimatedDefaultTextStyle use tokens', () {
      expect(
        flaggedLines('''
DefaultTextStyle(style: SunbulaType.body, child: child);
AnimatedDefaultTextStyle(style: SunbulaType.body, duration: d, child: c);
final s = SunbulaType.body.copyWith(color: SunbulaColors.mute);
final t = myColors.white;
'''),
        isEmpty,
      );
    });

    test('a qualified TextStyle is still a raw text style', () {
      expect(flaggedLines('final s = painting.TextStyle(fontSize: 12);'), [1]);
    });

    test('comments may name raw styles', () {
      expect(
        flaggedLines('''
// Never write TextStyle( or Colors.white here.
/// Unlike Color(0xFF000000), tokens follow the theme.
final c = SunbulaColors.night; // not Colors.black
'''),
        isEmpty,
      );
    });

    test('each raw style on a line is reported', () {
      final violations = checkFeatureFile(
        'lib/features/manager/presentation/home.dart',
        'final s = TextStyle(color: Colors.white);',
      );

      expect(
        [for (final v in violations) v.message],
        [contains('`TextStyle(`'), contains('`Colors.white`')],
      );
    });
  });

  group('icons', () {
    List<int> flaggedLines(String source) => [
      for (final v in checkFeatureFile(
        'lib/features/roles/presentation/role_shell.dart',
        source,
      ))
        v.line,
    ];

    test('feature code takes icons from SunbulaIcons only', () {
      expect(
        flaggedLines('''
const a = Icon(Icons.person_outline);
const b = Icon(CupertinoIcons.person);
const c = IconData(0xe4c2, fontFamily: 'PhosphorLight');
const d = Icon(SunbulaIcons.person);
final IconData e = SunbulaIcons.people;
'''),
        [1, 2, 3],
      );
    });

    test('names that end in Icons are not icon sets', () {
      expect(flaggedLines('final a = roleIcons.manager;'), isEmpty);
    });
  });

  group('feedback', () {
    List<int> flaggedLines(String source) => [
      for (final v in checkFeatureFile(
        'lib/features/manager/presentation/home.dart',
        source,
      ))
        v.line,
    ];

    test('architecture: features use no stock spinner, snackbar or dialog', () {
      expect(
        flaggedLines('''
const a = CircularProgressIndicator();
const b = LinearProgressIndicator();
ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: c));
showDialog(context: context, builder: (_) => const AlertDialog());
final m = ScaffoldMessengerState;
const ok = CircularProgressIndicator.adaptive();
'''),
        [1, 2, 3, 3, 4, 4, 5, 6],
      );
    });

    test('the Sunbula widgets and bottom sheets are allowed', () {
      expect(
        flaggedLines('''
SunbulaSnackbar.show(context, title: t);
ArchVeil.run(context, future, label);
showModalBottomSheet(context: context, builder: b);
final s = mySnackBarHelper;
// Never a SnackBar or showDialog here.
'''),
        isEmpty,
      );
    });
  });

  group('validation', () {
    test('lib/core/validation is plain Dart apart from its form adapter', () {
      final files = Directory('lib/core/validation')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .toList();
      final violations = [
        for (final file in files)
          ...checkValidationFile(
            'lib/core/validation/${file.uri.pathSegments.last}',
            file.readAsStringSync(),
          ),
      ];

      expect(files, isNotEmpty);
      expect(violations, isEmpty, reason: violations.join('\n'));
    });

    List<int> flaggedLines(String source) => [
      for (final v in checkValidationFile(
        'lib/core/validation/validators.dart',
        source,
      ))
        v.line,
    ];

    test('the rules may import Dart, the phone parser and each other', () {
      expect(
        flaggedLines('''
import 'dart:math';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'validation_failure.dart';
import 'package:sunbula/core/validation/field_check.dart';
'''),
        isEmpty,
      );
    });

    test('the rules must not reach Flutter, l10n or the design system', () {
      expect(
        flaggedLines('''
import 'package:flutter/foundation.dart';
import '../../l10n/app_localizations.dart';
import '../design/tokens.dart';
import 'package:sunbula/l10n/app_localizations.dart';
import 'dart:ui';
import 'package:meta/meta.dart';
'''),
        [1, 2, 3, 4, 5, 6],
      );
    });

    test('the form adapter may use the localizations', () {
      expect(
        checkValidationFile(
          validationAdapter,
          "import '../../l10n/app_localizations.dart';",
        ),
        isEmpty,
      );
    });
  });
}
