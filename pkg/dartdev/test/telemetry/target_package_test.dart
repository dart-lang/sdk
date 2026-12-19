// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'package:dartdev/src/telemetry/target_package.dart';
import 'package:path/path.dart' as path;
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

void main() {
  group('isCanonicalPubDevUrl', () {
    test('accepts canonical public pub.dev roots', () {
      for (final url in const [
        'https://pub.dev',
        'https://pub.dev/',
        'https://pub.dev:443',
        'https://pub.dev:443/',
        'https://pub.dartlang.org',
        'https://pub.dartlang.org/',
        'HTTPS://PUB.DEV/',
      ]) {
        expect(isCanonicalPubDevUrl(url), isTrue, reason: url);
      }
    });

    test('rejects non-canonical, private, and malformed URLs', () {
      for (final url in const [
        '',
        'http://pub.dev',
        'http://pub.dartlang.org',
        'https://pub.dev/subpath',
        'https://pub.dev:8443',
        'https://user@pub.dev',
        'https://user:pass@pub.dev',
        'https://pub.dev?foo=bar',
        'https://pub.dev?',
        'https://pub.dev#frag',
        'https://pub.dev#',
        'https://notpub.dev',
        'https://pub.dev.example.com',
        'https://private.example.com',
        '://not-a-uri',
      ]) {
        expect(isCanonicalPubDevUrl(url), isFalse, reason: url);
      }
    });
  });

  group('canonicalizeVersionConstraint', () {
    test('returns canonical SemVer for valid explicit constraints', () {
      expect(canonicalizeVersionConstraint('^1.2.3'), '^1.2.3');
      expect(canonicalizeVersionConstraint('1.2.3'), '1.2.3');
      expect(
        canonicalizeVersionConstraint('>=1.0.0   <2.0.0'),
        '>=1.0.0 <2.0.0',
      );
      expect(
        canonicalizeVersionConstraint(
          loadYaml('{hosted: https://pub.dev, version: ^2.0.0}'),
        ),
        '^2.0.0',
      );
    });

    test('returns null for omitted, unconstrained, or invalid values', () {
      for (final raw in [
        null,
        '',
        'any',
        '  any  ',
        'not-a-version',
        123,
        loadYaml('{hosted: https://pub.dev}'),
        loadYaml('{hosted: https://pub.dev, version: any}'),
        loadYaml('{hosted: https://pub.dev, version: null}'),
      ]) {
        expect(canonicalizeVersionConstraint(raw), isNull, reason: '$raw');
      }
    });
  });

  group('extractTargetPackageTelemetry', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('dartdev_target_pkg_test_');
    });

    tearDown(() {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    File writeLockFile(String contents) {
      final file = File(path.join(tempDir.path, 'pubspec.lock'));
      file.writeAsStringSync(contents);
      return file;
    }

    test('extracts verified public pub.dev package with constraint', () {
      final lockFile = writeLockFile('''
packages:
  dhttpd:
    dependency: "direct main"
    description:
      name: dhttpd
      sha256: "abcdef0123456789"
      url: "https://pub.dev"
    source: hosted
    version: "4.1.0"
sdks:
  dart: ">=3.0.0 <4.0.0"
''');
      expect(
        extractTargetPackageTelemetry(
          lockFile,
          'dhttpd',
          rawConstraintOrDescriptor: '^4.0.0',
        ),
        (package: 'dhttpd', version: '4.1.0', constraint: '^4.0.0'),
      );
      expect(
        extractTargetPackageTelemetry(
          lockFile,
          'dhttpd',
          rawConstraintOrDescriptor: 'any',
        ),
        (package: 'dhttpd', version: '4.1.0', constraint: null),
      );
      expect(
        extractTargetPackageTelemetry(
          lockFile,
          'dhttpd',
          rawConstraintOrDescriptor: loadYaml(
            '{hosted: https://pub.dev, version: ">=4.0.0   <5.0.0"}',
          ),
        ),
        (package: 'dhttpd', version: '4.1.0', constraint: '>=4.0.0 <5.0.0'),
      );
    });

    test('accepts legacy https://pub.dartlang.org hosted entry', () {
      final lockFile = writeLockFile('''
packages:
  dhttpd:
    dependency: "direct main"
    description:
      name: dhttpd
      sha256: "abcdef0123456789"
      url: "https://pub.dartlang.org"
    source: hosted
    version: "4.1.0"
sdks:
  dart: ">=3.0.0 <4.0.0"
''');
      expect(
        extractTargetPackageTelemetry(lockFile, 'dhttpd'),
        (package: 'dhttpd', version: '4.1.0', constraint: null),
      );
    });

    test('rejects private hosted URLs, subpath URLs, and http', () {
      for (final url in const [
        'https://pub.internal.example',
        'https://pub.dev/subpath',
        'http://pub.dev',
      ]) {
        final lockFile = writeLockFile('''
packages:
  secret_cli:
    dependency: "direct main"
    description:
      name: secret_cli
      sha256: "abcdef0123456789"
      url: "$url"
    source: hosted
    version: "1.0.0"
sdks:
  dart: ">=3.0.0 <4.0.0"
''');
        expect(
          extractTargetPackageTelemetry(lockFile, 'secret_cli'),
          isNull,
          reason: url,
        );
      }
    });

    test('rejects git, path, missing, mismatched, and invalid lockfiles', () {
      final gitLock = writeLockFile('''
packages:
  my_tool:
    dependency: "direct main"
    description:
      path: "."
      ref: HEAD
      resolved-ref: "0123456789abcdef"
      url: "https://github.com/example/my_tool.git"
    source: git
    version: "1.0.0"
sdks:
  dart: ">=3.0.0 <4.0.0"
''');
      expect(extractTargetPackageTelemetry(gitLock, 'my_tool'), isNull);

      final pathLock = writeLockFile('''
packages:
  my_tool:
    dependency: "direct main"
    description:
      path: "/tmp/my_tool"
      relative: false
    source: path
    version: "1.0.0"
sdks:
  dart: ">=3.0.0 <4.0.0"
''');
      expect(extractTargetPackageTelemetry(pathLock, 'my_tool'), isNull);

      final mismatchedLock = writeLockFile('''
packages:
  alias_pkg:
    dependency: "direct main"
    description:
      name: other_pkg
      sha256: "abcdef0123456789"
      url: "https://pub.dev"
    source: hosted
    version: "1.0.0"
sdks:
  dart: ">=3.0.0 <4.0.0"
''');
      expect(
        extractTargetPackageTelemetry(mismatchedLock, 'alias_pkg'),
        isNull,
      );
      expect(extractTargetPackageTelemetry(mismatchedLock, 'missing'), isNull);

      final missingFile = File(path.join(tempDir.path, 'does_not_exist.lock'));
      expect(extractTargetPackageTelemetry(missingFile, 'dhttpd'), isNull);

      for (final corruptContents in const [
        ': [bad',
        '- not-a-map\n',
        '''
packages:
  dhttpd:
    dependency: "direct main"
    description:
      name: dhttpd
      sha256: "abcdef0123456789"
    source: hosted
    version: "4.1.0"
''',
        '''
packages:
  dhttpd:
    dependency: "direct main"
    description:
      name: dhttpd
      sha256: "abcdef0123456789"
      url: "https://pub.dev"
    source: hosted
''',
      ]) {
        final corruptLock = writeLockFile(corruptContents);
        expect(
          extractTargetPackageTelemetry(corruptLock, 'dhttpd'),
          isNull,
          reason: corruptContents,
        );
      }
    });
  });
}
