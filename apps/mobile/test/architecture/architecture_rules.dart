import 'dart:io';

import 'package:path/path.dart' as p;

/// The app's own package name, as used in `package:` imports.
const String appPackage = 'sunbula';

/// One broken rule, at a line of a file under `lib/features`.
class Violation {
  const Violation(this.path, this.line, this.message);

  final String path;
  final int line;
  final String message;

  @override
  String toString() => '$path:$line: $message';
}

/// Checks every Dart file under [featuresDir] (normally `lib/features`).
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

/// Checks one feature file. [path] is relative to the package root and uses
/// forward slashes, for example `lib/features/auth/domain/user.dart`.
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
    for (final raw in _rawStyles) {
      if (lines[i].contains(raw)) {
        violations.add(
          Violation(
            path,
            i + 1,
            'uses `$raw`; use SunbulaColors and SunbulaType from '
            'core/design instead',
          ),
        );
      }
    }
  }
  return violations;
}

const List<String> _rawStyles = ['Color(0x', 'TextStyle('];

/// The layer segment after `lib/features/<feature>/`, or null.
String? _layerOf(String path) {
  final segments = path.split('/');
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
