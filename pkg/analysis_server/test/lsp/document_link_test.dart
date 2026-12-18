// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/error/error.dart';
import 'package:analyzer/src/test_utilities/lint_registration_mixin.dart';
import 'package:analyzer/src/test_utilities/test_code_format.dart';
import 'package:collection/collection.dart';
import 'package:linter/src/rules.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../utils/test_code_extensions.dart';
import 'server_abstract.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(DocumentLinkTest);
  });
}

@reflectiveTest
class DocumentLinkTest extends AbstractLspAnalysisServerTest
    with LintRegistrationMixin {
  static const _pubBase = 'https://pub.dev/packages/';
  static const _lintBase = 'https://dart.dev/lints/';
  static const _lintStatesBase =
      'https://github.com/dart-lang/sdk/blob/main/'
      'pkg/linter/doc/lint-lifecycle.md';

  @override
  void setUp() {
    registerLintRules();
    super.setUp();
  }

  @override
  Future<void> tearDown() async {
    unregisterLintRules();
    await super.tearDown();
  }

  Future<void> test_analysisOptions_empty() async {
    var content = '';

    await _test_analysisOptions_links(content, []);
  }

  Future<void> test_analysisOptions_legacyPlugins() async {
    var content = '''
analyzer:
  plugins:
    - /*[0*/my_plugin/*0]*/
''';

    var expectedLinks = ['${_pubBase}my_plugin'];

    await _test_analysisOptions_links(content, expectedLinks);
  }

  Future<void> test_analysisOptions_legacyPlugins_list() async {
    var content = '''
analyzer:
  plugins:
    - /*[0*/mockito_analyzer_plugin/*0]*/
    - /*[1*/test_analyzer_plugin/*1]*/
''';

    var expectedLinks = [
      '${_pubBase}mockito_analyzer_plugin',
      '${_pubBase}test_analyzer_plugin',
    ];

    await _test_analysisOptions_links(content, expectedLinks);
  }

  Future<void> test_analysisOptions_legacyPlugins_map() async {
    var content = '''
analyzer:
  plugins:
    /*[0*/mockito_analyzer_plugin/*0]*/:
      enabled: true
    /*[1*/test_analyzer_plugin/*1]*/:
      options:
        foo: bar
''';

    var expectedLinks = [
      '${_pubBase}mockito_analyzer_plugin',
      '${_pubBase}test_analyzer_plugin',
    ];

    await _test_analysisOptions_links(content, expectedLinks);
  }

  Future<void> test_analysisOptions_linterRules_empty() async {
    var content = '''
linter:
  rules:
''';

    await _test_pubspec_links(content, []);
  }

  Future<void> test_analysisOptions_linterRules_hiddenStates() async {
    registerLintRule(_InternalRule());
    registerLintRule(
      RemovedAnalysisRule(name: 'removed_rule_lint', description: ''),
    );
    registerLintRule(_TestingRule());

    var content = '''
linter:
  rules:
    - /*[0*/internal_lint/*0]*/
    - /*[1*/removed_rule_lint/*1]*/
    - /*[2*/testing_lint/*2]*/
    - /*[3*/prefer_single_quotes/*3]*/
''';

    var expectedLinks = [
      '$_lintStatesBase#internal',
      '$_lintStatesBase#removed',
      '$_lintStatesBase#testing',
      '${_lintBase}prefer_single_quotes',
    ];

    await _test_analysisOptions_links(content, expectedLinks);
  }

  Future<void> test_analysisOptions_linterRules_list() async {
    var content = '''
linter:
  rules:
    - /*[0*/prefer_relative_imports/*0]*/
    - /*[1*/prefer_single_quotes/*1]*/
    - /*[2*/prefer_int_literals/*2]*/
    - /*[3*/no_runtimeType_toString/*3]*/
''';

    var expectedLinks = [
      '${_lintBase}prefer_relative_imports',
      '${_lintBase}prefer_single_quotes',
      '${_lintBase}prefer_int_literals',
      '${_lintBase}no_runtimetype_tostring',
    ];

    await _test_analysisOptions_links(content, expectedLinks);
  }

  Future<void> test_analysisOptions_linterRules_map() async {
    var content = '''
linter:
  rules:
    /*[0*/prefer_relative_imports/*0]*/: true
    /*[1*/prefer_single_quotes/*1]*/: true
    /*[2*/prefer_int_literals/*2]*/: false
''';

    var expectedLinks = [
      '${_lintBase}prefer_relative_imports',
      '${_lintBase}prefer_single_quotes',
      '${_lintBase}prefer_int_literals',
    ];

    await _test_analysisOptions_links(content, expectedLinks);
  }

  Future<void> test_analysisOptions_plugins_git() async {
    var content = '''
plugins:
  /*[0*/github_package_1/*0]*/:
    git: https://github.com/dart-lang/sdk.git
  /*[1*/github_package_2/*1]*/:
    git: git@github.com:dart-lang/sdk.git
  /*[2*/github_package_3/*2]*/:
    git:
      url: https://github.com/dart-lang/sdk.git
''';

    var expectedLinks = [
      'https://github.com/dart-lang/sdk.git',
      'https://github.com/dart-lang/sdk.git',
      'https://github.com/dart-lang/sdk.git',
    ];

    await _test_analysisOptions_links(content, expectedLinks);
  }

  Future<void> test_analysisOptions_plugins_hosted() async {
    var content = '''
plugins:
  /*[0*/hosted_package_1/*0]*/:
    hosted: https://custom.dart.dev/
  /*[1*/hosted_package_2/*1]*/:
    hosted:
      url: https://custom.dart.dev/
''';

    var expectedLinks = [
      'https://custom.dart.dev/packages/hosted_package_1',
      'https://custom.dart.dev/packages/hosted_package_2',
    ];

    await _test_analysisOptions_links(content, expectedLinks);
  }

  Future<void> test_analysisOptions_plugins_list() async {
    var content = '''
plugins:
  - /*[0*/mockito_analyzer_plugin/*0]*/
  - /*[1*/test_analyzer_plugin/*1]*/
''';

    var expectedLinks = [
      '${_pubBase}mockito_analyzer_plugin',
      '${_pubBase}test_analyzer_plugin',
    ];

    await _test_analysisOptions_links(content, expectedLinks);
  }

  Future<void> test_analysisOptions_plugins_map() async {
    var content = '''
plugins:
  /*[0*/mockito_analyzer_plugin/*0]*/:
    enabled: true
  /*[1*/test_analyzer_plugin/*1]*/:
    options:
      foo: bar
''';

    var expectedLinks = [
      '${_pubBase}mockito_analyzer_plugin',
      '${_pubBase}test_analyzer_plugin',
    ];

    await _test_analysisOptions_links(content, expectedLinks);
  }

  Future<void> test_analysisOptions_undefinedLint() async {
    var content = '''
linter:
  rules:
    - undefined
    - /*[0*/prefer_single_quotes/*0]*/
''';

    var expectedLinks = ['${_lintBase}prefer_single_quotes'];

    await _test_analysisOptions_links(content, expectedLinks);
  }

  Future<void> test_exampleDirective_mustExist() async {
    var code = TestCode.parse('''
/// <callout-box>
///
/// This example shows ...
///
/// {@example examples/api/foo.dart }
///
/// </callout-box>
class A {}
''');

    newFile(mainFilePath, code.code);

    await initialize();
    var links = await getDocumentLinks(mainFileUri);
    expect(links, isEmpty); // Target doesn't exist, so no links.
  }

  Future<void> test_exampleDirective_packageRelative() async {
    var exampleFolderPath = join(projectFolderPath, 'examples', 'api');
    var exampleFilePath = join(exampleFolderPath, 'foo.dart');
    var exampleFileUri = toUri(exampleFilePath);
    newFile(exampleFilePath, ''); // Target must exist to get links.

    var code = TestCode.parse('''
/// <callout-box>
///
/// This example shows ...
///
/// {@example [!/examples/api/foo.dart!] }
///
/// </callout-box>
class A {}
''');

    newFile(mainFilePath, code.code);

    await initialize();
    var links = await getDocumentLinks(mainFileUri);

    var link = links!.single;
    expect(link.range, code.range.range);
    expect(link.target, exampleFileUri);
  }

  /// The new example format rules state:
  ///
  /// `..` segments stop at the package root and never escape it"
  ///
  /// https://github.com/dart-lang/dartdoc/blob/main/doc/directives.md#example
  Future<void>
  test_exampleDirective_packageRelative_cannotEscapePackage() async {
    var exampleFolderPath = normalize(
      join(projectFolderPath, '..', 'examples', 'api'),
    );
    var exampleFilePath = join(exampleFolderPath, 'foo.dart');
    newFile(exampleFilePath, ''); // Target must exist to get links.

    var code = TestCode.parse('''
/// <callout-box>
///
/// This example shows ...
///
/// {@example /../examples/api/foo.dart }
///
/// </callout-box>
class A {}
''');

    newFile(mainFilePath, code.code);

    await initialize();
    var links = await getDocumentLinks(mainFileUri);
    expect(links, isEmpty);
  }

  /// Example directives can have regions on the end of the URI but
  /// they should not form part of the target URI.
  ///
  /// DocumentLinks do not support target ranges/positions.
  Future<void> test_exampleDirective_region() async {
    var exampleFolderPath = join(projectFolderPath, 'examples', 'api');
    var exampleFilePath = join(exampleFolderPath, 'foo.dart');
    var exampleFileUri = toUri(exampleFilePath);
    newFile(exampleFilePath, ''); // Target must exist to get links.

    var code = TestCode.parse('''
/// <callout-box>
///
/// This example shows ...
///
/// {@example [!../examples/api/foo.dart#region!] }
///
/// </callout-box>
class A {}
''');

    newFile(mainFilePath, code.code);

    await initialize();
    var links = await getDocumentLinks(mainFileUri);

    var link = links!.single;
    expect(link.range, code.range.range);
    expect(link.target, exampleFileUri);
  }

  Future<void> test_exampleDirective_relative() async {
    var exampleFolderPath = join(projectFolderPath, 'examples', 'api');
    var exampleFilePath = join(exampleFolderPath, 'foo.dart');
    var exampleFileUri = toUri(exampleFilePath);
    newFile(exampleFilePath, ''); // Target must exist to get links.

    var code = TestCode.parse('''
/// <callout-box>
///
/// This example shows ...
///
/// {@example [!../examples/api/foo.dart!] }
///
/// </callout-box>
class A {}
''');

    newFile(mainFilePath, code.code);

    await initialize();
    var links = await getDocumentLinks(mainFileUri);

    var link = links!.single;
    expect(link.range, code.range.range);
    expect(link.target, exampleFileUri);
  }

  /// The new example format rules state:
  ///
  /// `..` segments stop at the package root and never escape it"
  ///
  /// https://github.com/dart-lang/dartdoc/blob/main/doc/directives.md#example
  Future<void> test_exampleDirective_relative_cannotEscapePackage() async {
    var exampleFolderPath = normalize(
      join(projectFolderPath, '..', 'examples', 'api'),
    );
    var exampleFilePath = join(exampleFolderPath, 'foo.dart');
    newFile(exampleFilePath, ''); // Target must exist to get links.

    var code = TestCode.parse('''
/// <callout-box>
///
/// This example shows ...
///
/// {@example ../../examples/api/foo.dart }
///
/// </callout-box>
class A {}
''');

    newFile(mainFilePath, code.code);

    await initialize();
    var links = await getDocumentLinks(mainFileUri);
    expect(links, isEmpty);
  }

  /// The paths are URIs, and can be escaped as such
  Future<void> test_exampleDirective_urlEncoding() async {
    var exampleFolderPath = join(projectFolderPath, 'examples examples', 'api');
    var exampleFilePath = join(exampleFolderPath, 'foo.dart');
    var exampleFileUri = toUri(exampleFilePath);
    newFile(exampleFilePath, ''); // Target must exist to get links.

    var code = TestCode.parse('''
/// <callout-box>
///
/// This example shows ...
///
/// {@example [!../examples%20examples/api/foo.dart!] }
///
/// </callout-box>
class A {}
''');

    newFile(mainFilePath, code.code);

    await initialize();
    var links = await getDocumentLinks(mainFileUri);

    var link = links!.single;
    expect(link.range, code.range.range);
    expect(link.target, exampleFileUri);
  }

  Future<void> test_exampleLink_legacy() async {
    var exampleFolderPath = join(projectFolderPath, 'examples', 'api');
    var exampleFileUri = toUri(join(exampleFolderPath, 'foo.dart'));

    var code = TestCode.parse('''
/// {@tool dartpad}
/// ** See code in [!examples/api/foo.dart!] **
/// {@end-tool}
class A {}
''');

    newFolder(exampleFolderPath);
    newFile(mainFilePath, code.code);

    await initialize();
    var links = await getDocumentLinks(mainFileUri);

    var link = links!.single;
    expect(link.range, code.range.range);
    expect(link.target, exampleFileUri);
  }

  Future<void> test_pubspec_empty() async {
    var content = '';

    await _test_pubspec_links(content, []);
  }

  Future<void> test_pubspec_packages_empty() async {
    var content = '''
dependencies:
''';

    await _test_pubspec_links(content, []);
  }

  Future<void> test_pubspec_packages_git() async {
    var content = '''
dependencies:
  /*[0*/github_package_1/*0]*/:
    git: https://github.com/dart-lang/sdk.git
  /*[1*/github_package_2/*1]*/:
    git: git@github.com:dart-lang/sdk.git
  /*[2*/github_package_3/*2]*/:
    git:
      url: https://github.com/dart-lang/sdk.git
''';

    var expectedLinks = [
      'https://github.com/dart-lang/sdk.git',
      'https://github.com/dart-lang/sdk.git',
      'https://github.com/dart-lang/sdk.git',
    ];

    await _test_pubspec_links(content, expectedLinks);
  }

  Future<void> test_pubspec_packages_hosted() async {
    var content = '''
dependencies:
  /*[0*/hosted_package_1/*0]*/:
    hosted: https://custom.dart.dev/
  /*[1*/hosted_package_2/*1]*/:
    hosted:
      url: https://custom.dart.dev/
''';

    var expectedLinks = [
      'https://custom.dart.dev/packages/hosted_package_1',
      'https://custom.dart.dev/packages/hosted_package_2',
    ];

    await _test_pubspec_links(content, expectedLinks);
  }

  Future<void> test_pubspec_packages_hosted_invalidUri() async {
    var content = '''
dependencies:
  invalid_hosted:
    hosted: http://[bad
  /*[0*/valid_hosted/*0]*/:
    hosted: https://custom.dart.dev/
''';

    await _test_pubspec_links(content, [
      'https://custom.dart.dev/packages/valid_hosted',
    ]);
  }

  Future<void> test_pubspec_packages_pub() async {
    var content = '''
dependencies:
  /*[0*/pub_package_1/*0]*/: 1.2.3
  /*[1*/pub_package_2/*1]*/: ^1.2.3
  /*[2*/pub_package_3/*2]*/:
  /*[3*/pub_package_4/*3]*/: any
''';

    var expectedLinks = [
      '${_pubBase}pub_package_1',
      '${_pubBase}pub_package_2',
      '${_pubBase}pub_package_3',
      '${_pubBase}pub_package_4',
    ];

    await _test_pubspec_links(content, expectedLinks);
  }

  Future<void> test_pubspec_packages_unknown() async {
    var content = '''
dependencies:
  flutter:
    sdk: flutter
  foo:
    path: foo/
  bar:
    future_unknown_kind:
''';

    await _test_pubspec_links(content, []);
  }

  Future<void> test_pubspec_packages_withDependencyOverrides() async {
    var content = '''
dependencies:
  /*[0*/dep_package/*0]*/: 1.0.0

dependency_overrides:
  /*[1*/dep_package/*1]*/: 1.2.3
''';

    var expectedLinks = ['${_pubBase}dep_package', '${_pubBase}dep_package'];

    await _test_pubspec_links(content, expectedLinks);
  }

  Future<void> test_pubspec_packages_withDevDependencies() async {
    var content = '''
dependencies:
  /*[0*/dep_package/*0]*/: 1.2.3

dev_dependencies:
  /*[1*/dev_dep_package/*1]*/:
''';

    var expectedLinks = [
      '${_pubBase}dep_package',
      '${_pubBase}dev_dep_package',
    ];

    await _test_pubspec_links(content, expectedLinks);
  }

  Future<void> _test_analysisOptions_links(
    String content,
    List<String> expected,
  ) async {
    await _test_file_links(
      analysisOptionsUri,
      analysisOptionsPath,
      content,
      expected,
    );
  }

  Future<void> _test_file_links(
    Uri fileUri,
    String filePath,
    String content,
    List<String> expectedLinks,
  ) async {
    var code = TestCode.parse(content);

    // Combine expectedLinks with the ranges from the markers in the content
    // so we can verify both ranges and links.
    expect(expectedLinks.length, code.ranges.length);
    var expectedLinksWithRanges = expectedLinks.mapIndexed(
      (i, link) => (code.ranges[i].range, link),
    );

    newFile(filePath, code.code);

    await initialize();
    var links = await getDocumentLinks(fileUri);

    // Convert the results into the same format as expectedLinksWithRanges.
    var linkData = links!
        .map((link) => (link.range, link.target?.toString()))
        .toList();

    expect(linkData, equals(expectedLinksWithRanges));
  }

  Future<void> _test_pubspec_links(
    String content,
    List<String> expected,
  ) async {
    await _test_file_links(pubspecFileUri, pubspecFilePath, content, expected);
  }
}

class _InternalRule extends AnalysisRule {
  new() : super(name: 'internal_lint', state: .internal(), description: '');

  @override
  DiagnosticCode get diagnosticCode => const LintCode(
    'internal_rule',
    'Internal rule.',
    uniqueName: 'LintCode.internal_rule',
  );
}

class _TestingRule extends AnalysisRule {
  new() : super(name: 'testing_lint', state: .testing(), description: '');

  @override
  DiagnosticCode get diagnosticCode => const LintCode(
    'testing_rule',
    'Testing rule.',
    uniqueName: 'LintCode.testing_rule',
  );
}
