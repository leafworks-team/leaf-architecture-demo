import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _importPattern = RegExp(r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''', multiLine: true);
final _snakeCaseFile = RegExp(r'^[a-z0-9_]+(\.(freezed|g))?\.dart$');

List<File> _dartFilesIn(String relativePath) {
  final dir = Directory(relativePath);
  if (!dir.existsSync()) return const [];
  return dir.listSync(recursive: true).whereType<File>().where((file) => file.path.endsWith('.dart')).toList()
    ..sort((a, b) => a.path.compareTo(b.path));
}

List<String> _importsOf(File file) =>
    _importPattern.allMatches(file.readAsStringSync()).map((match) => match.group(1)!).toList();

void main() {
  group('Clean Architecture dependency guards', () {
    test('lib/domain/ never imports Flutter, Dio, Drift, leaf_architecture, data, presentation, or di', () {
      const forbiddenPrefixes = [
        'package:flutter/',
        'package:flutter_riverpod/',
        'package:riverpod',
        'package:dio/',
        'package:drift/',
        'package:drift_flutter/',
        'package:go_router/',
        'package:leaf_architecture/',
      ];
      const forbiddenSegments = ['/data/', '/presentation/', '/di/', '../data/', '../presentation/', '../di/'];

      final violations = <String>[];
      for (final file in _dartFilesIn('lib/domain')) {
        for (final uri in _importsOf(file)) {
          if (forbiddenPrefixes.any(uri.startsWith) || forbiddenSegments.any(uri.contains)) {
            violations.add('${file.path} imports $uri');
          }
        }
      }
      expect(violations, isEmpty);
    });

    test('lib/core/ never imports domain, data, presentation, or di', () {
      const forbiddenSegments = [
        '/domain/',
        '/data/',
        '/presentation/',
        '/di/',
        '../domain/',
        '../data/',
        '../presentation/',
        '../di/',
      ];

      final violations = <String>[];
      for (final file in _dartFilesIn('lib/core')) {
        for (final uri in _importsOf(file)) {
          if (forbiddenSegments.any(uri.contains)) {
            violations.add('${file.path} imports $uri');
          }
        }
      }
      expect(violations, isEmpty);
    });

    test('lib/presentation/ never imports leaf_architecture/network.dart', () {
      final violations = <String>[];
      for (final file in _dartFilesIn('lib/presentation')) {
        for (final uri in _importsOf(file)) {
          if (uri == 'package:leaf_architecture/network.dart') {
            violations.add('${file.path} imports $uri');
          }
        }
      }
      expect(violations, isEmpty);
    });

    test('appRouterProvider never calls ref.watch', () {
      final routerFile = File('lib/presentation/router/app_router.dart');
      expect(routerFile.existsSync(), isTrue);
      expect(routerFile.readAsStringSync().contains('ref.watch('), isFalse);
    });

    test('all source files under lib/ use snake_case names', () {
      final violations = <String>[];
      for (final file in _dartFilesIn('lib')) {
        final name = file.uri.pathSegments.last;
        if (!_snakeCaseFile.hasMatch(name)) {
          violations.add(file.path);
        }
      }
      expect(violations, isEmpty);
    });
  });
}
