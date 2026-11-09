import 'dart:io';

import 'package:path/path.dart' as p;

/// The app's own package name, as used in `package:` imports.
const String appPackage = 'sunbula';

/// One broken rule, at a line of a file under `lib/features` or
/// `lib/core/domain`.
class Violation {
  const Violation(this.path, this.line, this.message);

  final String path;
  final int line;
  final String message;

  @override
  String toString() => '$path:$line: $message';
}

/// Checks every Dart file under [featuresDir] (`lib/features`, or
/// `lib/core/domain`, which is held to the domain rules).
///
/// Paths are reported relative to [packageRoot].
List<Violation> scanFeatures(
  Directory featuresDir, {
  String packageRoot = '.',
}) {
  if (!featuresDir.existsSync()) {
    return const [];
  }
  final files =
      featuresDir
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  return [
    for (final file in files)
      ...checkFeatureFile(
        p.posix.joinAll(p.split(p.relative(file.path, from: packageRoot))),
        file.readAsStringSync(),
      ),
  ];
}

/// Checks one feature (or `lib/core/domain`) file. [path] is relative to the
/// package root and uses forward slashes, for example
/// `lib/features/auth/domain/user.dart`.
List<Violation> checkFeatureFile(String path, String source) {
  final layer = _layerOf(path);
  final violations = <Violation>[];
  for (final directive in _directives(source)) {
    for (final uri in directive.uris) {
      final message = switch (layer) {
        'domain' => _domainImportProblem(path, uri),
        'presentation' => _presentationImportProblem(path, uri),
        _ => null,
      };
      if (message != null) {
        violations.add(Violation(path, directive.line, message));
      }
    }
  }
  final lines = source.split('\n');
  for (var i = 0; i < lines.length; i++) {
    final code = _withoutLineComment(lines[i]);
    for (final match in _rawStyle.allMatches(code)) {
      violations.add(
        Violation(
          path,
          i + 1,
          'uses `${match.group(0)}`; use SunbulaColors and SunbulaType from '
          'core/design instead',
        ),
      );
    }
    for (final match in _stockFeedback.allMatches(code)) {
      violations.add(
        Violation(
          path,
          i + 1,
          'uses `${match.group(0)}`; use the Sunbula feedback widgets from '
          'core/design/feedback (ArchVeil, SunbulaSnackbar, FailureView, '
          'Shimmer) instead',
        ),
      );
    }
    for (final match in _rawIcon.allMatches(code)) {
      violations.add(
        Violation(
          path,
          i + 1,
          'uses `${match.group(0)}`; use SunbulaIcons from core/design '
          'instead',
        ),
      );
    }
  }
  return violations;
}

/// A raw color or text style built in feature code, matched as a whole name
/// (so `DefaultTextStyle(` and `SunbulaColors.x` pass, `ui.Color(` does not):
/// - `TextStyle(`;
/// - `Color(`, `Color.from(`, `Color.fromARGB(`, `Color.fromRGBO(`;
/// - `Colors.<name>` and `CupertinoColors.<name>`, except `Colors.transparent`.
final RegExp _rawStyle = RegExp(
  r'(?<![\w$])(?:'
  r'TextStyle\('
  r'|Color(?:\.from\w*)?\('
  r'|Colors\.(?!transparent\b)\w+'
  r'|CupertinoColors\.\w+'
  r')',
);

/// The form adapter of `lib/core/validation`, the one file there that may
/// reach Flutter (through the app's localizations).
const String validationAdapter = 'lib/core/validation/validation_message.dart';

/// Checks one file under `lib/core/validation` (its [path] relative to the
/// package root): the rules are plain Dart, so each import is the Dart SDK
/// (not `dart:ui`), `phone_numbers_parser`, or another file of the folder.
/// Only [validationAdapter] may import more.
List<Violation> checkValidationFile(String path, String source) {
  if (path == validationAdapter) {
    return const [];
  }
  final violations = <Violation>[];
  for (final directive in _directives(source)) {
    for (final uri in directive.uris) {
      final target = _resolveInternal(path, uri);
      final allowed = target != null
          ? target.startsWith('lib/core/validation/')
          : (uri.startsWith('dart:') && uri != 'dart:ui') ||
                uri.startsWith('package:phone_numbers_parser/');
      if (!allowed) {
        violations.add(
          Violation(
            path,
            directive.line,
            'validation imports `$uri`; the rules may import only Dart, '
            'phone_numbers_parser and each other (messages belong in '
            'validation_message.dart)',
          ),
        );
      }
    }
  }
  return violations;
}

/// A stock loading indicator, snackbar or dialog, which feature code must
/// not use (owner rule: every loading and failure uses the Sunbula feedback
/// widgets). Bottom sheets stay allowed.
final RegExp _stockFeedback = RegExp(
  r'(?<![\w$])(?:'
  r'CircularProgressIndicator'
  r'|LinearProgressIndicator'
  r'|SnackBar\w*'
  r'|ScaffoldMessenger\w*'
  r'|showDialog'
  r'|AlertDialog'
  r')(?![\w$])',
);

/// An icon taken from an icon set instead of the `SunbulaIcons` facade:
/// `Icons.<name>`, `CupertinoIcons.<name>` or `IconData(`.
final RegExp _rawIcon = RegExp(
  r'(?<![\w$])(?:Icons\.\w+|CupertinoIcons\.\w+|IconData\()',
);

/// [line] without a trailing `//` comment (doc comments included). A `//`
/// inside a string literal also ends the scan, which can only hide a match.
String _withoutLineComment(String line) {
  final start = line.indexOf('//');
  return start < 0 ? line : line.substring(0, start);
}

/// The layer segment after `lib/features/<feature>/`, `domain` for the shared
/// pure-Dart concepts under `lib/core/domain/`, or null.
String? _layerOf(String path) {
  final segments = path.split('/');
  if (segments.length >= 4 &&
      segments[0] == 'lib' &&
      segments[1] == 'core' &&
      segments[2] == 'domain') {
    return 'domain';
  }
  if (segments.length < 5 ||
      segments[0] != 'lib' ||
      segments[1] != 'features') {
    return null;
  }
  return segments[3];
}

String? _domainImportProblem(String path, String uri) {
  if (uri.startsWith('dart:')) {
    return uri == 'dart:ui'
        ? 'domain imports `$uri`; domain code is plain Dart'
        : null;
  }
  if (uri.startsWith('package:freezed_annotation/') ||
      uri.startsWith('package:meta/')) {
    return null;
  }
  final target = _resolveInternal(path, uri);
  if (target != null && _layerOf(target) == 'domain') {
    return null;
  }
  return 'domain imports `$uri`; domain may import only Dart, '
      'freezed_annotation, meta and other domain code';
}

String? _presentationImportProblem(String path, String uri) {
  final target = _resolveInternal(path, uri);
  if (target != null && _layerOf(target) == 'data') {
    return 'presentation imports `$uri`; presentation must not import data';
  }
  return null;
}

/// The package-relative path [uri] points at when it is the app's own code,
/// or null for SDK and third-party imports.
String? _resolveInternal(String fromPath, String uri) {
  const ownPrefix = 'package:$appPackage/';
  if (uri.startsWith(ownPrefix)) {
    return 'lib/${uri.substring(ownPrefix.length)}';
  }
  if (uri.contains(':')) {
    return null;
  }
  return p.posix.normalize(p.posix.join(p.posix.dirname(fromPath), uri));
}

class _Directive {
  const _Directive(this.line, this.uris);

  final int line;
  final List<String> uris;
}

final RegExp _directivePattern = RegExp(
  r'^[ \t]*(?:import|export)\s[^;]*;',
  multiLine: true,
);
final RegExp _stringPattern = RegExp(r'''['"]([^'"]+)['"]''');

/// Every import and export, with all the URIs it names (conditional imports
/// name several).
Iterable<_Directive> _directives(String source) sync* {
  for (final match in _directivePattern.allMatches(source)) {
    final line = '\n'.allMatches(source.substring(0, match.start)).length + 1;
    final uris = [
      for (final uri in _stringPattern.allMatches(match.group(0)!))
        uri.group(1)!,
    ];
    yield _Directive(line, uris);
  }
}
