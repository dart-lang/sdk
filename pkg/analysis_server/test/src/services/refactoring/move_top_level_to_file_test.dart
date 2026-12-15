// Copyright (c) 2022, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/lsp_protocol/protocol.dart';
import 'package:analysis_server/src/lsp/extensions/code_action.dart';
import 'package:analysis_server/src/services/refactoring/move_top_level_to_file.dart';
import 'package:analyzer/src/test_utilities/test_code_format.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../../support/interactive_forms.dart';
import '../../../utils/lsp_protocol_extensions.dart';
import 'refactoring_test_support.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(OriginalInteractiveRefactorsMoveTopLevelToFileTest);
    defineReflectiveTests(InteractiveFormsMoveTopLevelToFileTest);
  });
}

/// Tests running using the new Interactive Forms refactors
/// implementation. Extends [MoveTopLevelToFileTest] for basic tests and adds
/// protocol-specific tests.
///
/// Tests in the base class do not excercise the input collecting mechanism,
/// they just verify the refactors using defaults behave the same. Tests in this
/// sub-class like [test_protocol_clientModifiedValues] test providing custom
/// (non-default) values.
///
/// There are more tests verifying resolve behaviour in
/// `test/lsp/commands/resolve_test.dart` and tests verifying the Interactive
/// Forms helper classes in
/// `test/src/services/interactive_forms/interactive_forms_test.dart`.
@reflectiveTest
class InteractiveFormsMoveTopLevelToFileTest extends MoveTopLevelToFileTest
    with InteractiveFormsTestMixin {
  @override
  void setUp() {
    super.setUp();

    setSupportedInteractiveFormInputKinds({'file'});
  }

  Future<void> test_protocol_clientModifiedValues() async {
    addTestSource(simpleClassContent);

    /// Filename to inject to replace default.
    var newFilePath = join(projectFolderPath, 'lib', 'my_new_class.dart');
    var newFileUri = Uri.file(newFilePath);

    /// Expected new file content.
    const expected = '''
>>>>>>>>>> lib/main.dart empty
>>>>>>>>>> lib/my_new_class.dart created
class A {}
''';

    await initializeServer();
    var action = await expectCodeActionWithTitle(simpleClassRefactorTitle);
    var originalCommand = action.command!;

    var completedCommand = await completeInteractiveForm(originalCommand, {
      'destinationUri': newFileUri.toString(),
    });

    await verifyCommandEdits(completedCommand, expected);
  }

  /// Since we have Interactive Forms enabled, we should not see the parameters
  /// (which support the original Dart-specific interactive refactors) in the
  /// returned action's data field.
  Future<void> test_protocol_doesNotAddParametersToData() async {
    // data is on CodeAction so we need to support that, otherwise we'll get the
    // Command version (which would just execute with the default value in the
    // original system).
    setSupportedCodeActionKinds([CodeActionKind.Refactor]);

    addTestSource(simpleClassContent);

    await initializeServer();
    var action = await expectCodeActionWithTitle(simpleClassRefactorTitle);
    var actionLiteral = action.asCodeActionLiteral;
    expect(actionLiteral.data, isNull);
  }

  Future<void> test_protocol_expectedFields() async {
    addTestSource(simpleClassContent);

    await initializeServer();
    var action = await expectCodeActionWithTitle(simpleClassRefactorTitle);
    var command = action.asCommand;
    var interactiveCommand = await resolveCommand(
      ExecuteCommandParams(
        command: command.command,
        arguments: command.arguments,
      ),
    );

    expect(interactiveCommand.formFields, hasLength(1));
    var field = interactiveCommand.formFields!.single;
    expect(
      field.type,
      isA<FormFieldTypeFile>()
          .having((fieldType) => fieldType.type, 'type', FileType.Regular)
          .having((fieldType) => fieldType.existence, 'existence', isNull)
          .having((fieldType) => fieldType.filters, 'filters', ['dart']),
    );
  }
}

abstract class MoveTopLevelToFileTest extends RefactoringTest {
  /// Simple file content with a single class named 'A'.
  final simpleClassContent = '''
class ^A {}
''';

  /// The title of the refactor when using [simpleClassContent].
  final simpleClassRefactorTitle = "Move 'A' to file";

  @override
  bool get addMetaPackageDep => true;

  @override
  String get refactoringCommandId => MoveTopLevelToFile.commandName;

  @override
  void setUp() {
    super.setUp();

    setFileCreateSupport();
  }

  /// Test that references to getter/setters in different libraries used in
  /// a compound assignment are both imported into the destination file.
  Future<void> test_compoundAssignment_multipleLibraries() async {
    newFile('$projectFolderPath/lib/getter.dart', '''
int get splitVariable => 0;
''');
    newFile('$projectFolderPath/lib/setter.dart', '''
set splitVariable(num _) {}
''');

    var originalSource = '''
import 'package:test/getter.dart';
import 'package:test/setter.dart';

void function^ToMove() {
  splitVariable += 1;
}
''';
    var declarationName = 'functionToMove';

    var expected = '''
>>>>>>>>>> lib/function_to_move.dart created
import 'package:test/getter.dart';
import 'package:test/setter.dart';

void functionToMove() {
  splitVariable += 1;
}
>>>>>>>>>> lib/main.dart
import 'package:test/getter.dart';
import 'package:test/setter.dart';
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  Future<void> test_copyFileHeader() async {
    var originalSource = '''
// File header.

class A {}

class ClassToMove^ {}

class B {}
''';
    var declarationName = 'ClassToMove';

    var expected = '''
>>>>>>>>>> lib/class_to_move.dart created
// File header.

class ClassToMove {}
>>>>>>>>>> lib/main.dart
// File header.

class A {}

class B {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  Future<void> test_existingFile() async {
    addTestSource(simpleClassContent);

    /// Existing new file contents where 'ClassToMove' will be moved to.
    var newFilePath = join(projectFolderPath, 'lib', 'a.dart');
    newFile(newFilePath, '''
int? a;
''');

    /// Expected updated new file contents.
    const expected = '''
>>>>>>>>>> lib/a.dart
int? a;

class A {}
>>>>>>>>>> lib/main.dart empty
''';

    await initializeServer();
    var action = await expectCodeActionWithTitle(simpleClassRefactorTitle);
    await verifyCommandEdits(action.command!, expected);
  }

  Future<void> test_existingFile_referencedInDestination() async {
    var destinationFilePath = join(projectFolderPath, 'lib', 'b.dart');
    newFile(destinationFilePath, '''
import 'package:test/main.dart';

B? b;
''');
    var originalSource = '''
class A {}

class B^ {}
''';
    var declarationName = 'B';

    var expected = '''
>>>>>>>>>> lib/b.dart
import 'package:test/main.dart';

B? b;

class B {}
>>>>>>>>>> lib/main.dart
class A {}
''';

    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
      destinationFilePath: destinationFilePath,
    );
  }

  Future<void> test_existingFile_withHeader() async {
    addTestSource(simpleClassContent);

    /// Existing new file contents where 'ClassToMove' will be moved to.
    var newFilePath = join(projectFolderPath, 'lib', 'a.dart');
    newFile(newFilePath, '''
// This is a file header

int? a;
''');

    /// Expected updated new file contents.
    const expected = '''
>>>>>>>>>> lib/a.dart
// This is a file header

int? a;

class A {}
>>>>>>>>>> lib/main.dart empty
''';

    await initializeServer();
    var action = await expectCodeActionWithTitle(simpleClassRefactorTitle);
    await verifyCommandEdits(action.command!, expected);
  }

  Future<void> test_existingFile_withImports() async {
    addTestSource(simpleClassContent);

    /// Existing new file contents where 'ClassToMove' will be moved to.
    var newFilePath = join(projectFolderPath, 'lib', 'a.dart');
    newFile(newFilePath, '''
import 'dart:async';

FutureOr<int>? a;
''');

    /// Expected updated new file contents.
    const expected = '''
>>>>>>>>>> lib/a.dart
import 'dart:async';

FutureOr<int>? a;

class A {}
>>>>>>>>>> lib/main.dart empty
''';

    await initializeServer();
    var action = await expectCodeActionWithTitle(simpleClassRefactorTitle);
    await verifyCommandEdits(action.command!, expected);
  }

  Future<void> test_exports_barrelConsumer() async {
    mainFilePath = join(projectFolderPath, 'lib', 'src', 'main.dart');
    newFile(join(projectFolderPath, 'lib', 'barrel.dart'), '''
export 'package:test/src/main.dart';
''');
    newFile(join(projectFolderPath, 'lib', 'consumer.dart'), '''
import 'package:test/barrel.dart';

B? b;
''');
    var originalSource = '''
class A {}

class B^ {}
''';

    var expected = '''
>>>>>>>>>> lib/barrel.dart
export 'package:test/src/b.dart';
export 'package:test/src/main.dart';
>>>>>>>>>> lib/src/b.dart created
class B {}
>>>>>>>>>> lib/src/main.dart
class A {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: 'B',
    );
  }

  /// We don't update conditionals because it's not clear what the user would
  /// expect. This might mean we leave an analysis error for them to resolve.
  Future<void> test_exports_conditional() async {
    newFile(join(projectFolderPath, 'lib', 'main_io.dart'), '''
class A {}

class B {}
''');
    newFile(join(projectFolderPath, 'lib', 'barrel.dart'), '''
export 'main.dart' if (dart.library.io) 'main_io.dart';
''');
    newFile(join(projectFolderPath, 'lib', 'consumer.dart'), '''
import 'package:test/barrel.dart';

B? b;
''');
    var originalSource = '''
class A {}

class B^ {}
''';

    var expected = '''
>>>>>>>>>> lib/b.dart created
class B {}
>>>>>>>>>> lib/main.dart
class A {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: 'B',
    );
  }

  Future<void> test_exports_existingDestination_alreadyExported() async {
    newFile(join(projectFolderPath, 'lib', 'b.dart'), '''
class Existing {}
''');
    newFile(join(projectFolderPath, 'lib', 'barrel.dart'), '''
export 'package:test/b.dart' show Existing;
export 'main.dart' show B;
''');
    var originalSource = '''
class A {}

class B^ {}
''';

    var expected = '''
>>>>>>>>>> lib/b.dart
class Existing {}

class B {}
>>>>>>>>>> lib/barrel.dart
export 'package:test/b.dart' show B, Existing;
>>>>>>>>>> lib/main.dart
class A {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: 'B',
    );
  }

  Future<void> test_exports_existingDestination_isExportingFile() async {
    newFile(join(projectFolderPath, 'lib', 'b.dart'), '''
export 'main.dart' show B;

class Existing {}
''');
    var originalSource = '''
class A {}

class B^ extends A {}
''';

    var expected = '''
>>>>>>>>>> lib/b.dart

import 'package:test/main.dart';

class Existing {}

class B extends A {}
>>>>>>>>>> lib/main.dart
class A {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: 'B',
    );
  }

  /// When we add a new export, if the destination existed and had other
  /// declarations in it, we use `show` to avoid bringing all those other new
  /// declarations in.
  Future<void> test_exports_existingDestination_notYetExported() async {
    newFile(join(projectFolderPath, 'lib', 'b.dart'), '''
class Existing {}
''');
    newFile(join(projectFolderPath, 'lib', 'barrel.dart'), '''
export 'package:test/main.dart';
''');
    var originalSource = '''
class A {}

class B^ {}
''';

    var expected = '''
>>>>>>>>>> lib/b.dart
class Existing {}

class B {}
>>>>>>>>>> lib/barrel.dart
export 'package:test/b.dart' show B;
export 'package:test/main.dart';
>>>>>>>>>> lib/main.dart
class A {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: 'B',
    );
  }

  Future<void> test_exports_getterMoving_setterStaying() async {
    newFile(join(projectFolderPath, 'lib', 'barrel.dart'), '''
export 'package:test/main.dart' show b;
''');
    var originalSource = '''
set b(int value) {}

int get ^b => 1;
''';

    var expected = '''
>>>>>>>>>> lib/b.dart created
int get b => 1;
>>>>>>>>>> lib/barrel.dart
export 'package:test/b.dart' show b;
export 'package:test/main.dart' show b;
>>>>>>>>>> lib/main.dart
set b(int value) {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: 'b',
    );
  }

  Future<void> test_exports_hide_movingAndStaying() async {
    newFile(join(projectFolderPath, 'lib', 'barrel.dart'), '''
export 'main.dart' hide A, B;
''');
    var originalSource = '''
class A {}

class B^ {}

class C {}
''';

    var expected = '''
>>>>>>>>>> lib/b.dart created
class B {}
>>>>>>>>>> lib/barrel.dart
export 'main.dart' hide A;
>>>>>>>>>> lib/main.dart
class A {}

class C {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: 'B',
    );
  }

  Future<void> test_exports_hide_movingHiddenAndVisible() async {
    newFile(join(projectFolderPath, 'lib', 'barrel.dart'), '''
export 'package:test/main.dart' hide B;
''');
    var originalSource = '''
class A {}

class [!B {}

class C!] {}
''';

    var expected = '''
>>>>>>>>>> lib/b.dart created
class B {}

class C {}
>>>>>>>>>> lib/barrel.dart
export 'package:test/b.dart' show C;
export 'package:test/main.dart';
>>>>>>>>>> lib/main.dart
class A {}
''';
    await _multipleDeclarations(
      originalSource: originalSource,
      expected: expected,
      count: 2,
    );
  }

  Future<void> test_exports_privateDeclaration() async {
    newFile(join(projectFolderPath, 'lib', 'barrel.dart'), '''
export 'main.dart';
''');
    var originalSource = '''
class A {}

class _B^ {}
''';

    var expected = '''
>>>>>>>>>> lib/__b.dart created
class _B {}
>>>>>>>>>> lib/main.dart
class A {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: '_B',
    );
  }

  Future<void> test_exports_sameLibrary_part() async {
    var partFilePath = join(projectFolderPath, 'lib', 'b.dart');
    newFile(partFilePath, '''
part of 'main.dart';
''');
    newFile(join(projectFolderPath, 'lib', 'barrel.dart'), '''
export 'main.dart' show B;
''');
    var originalSource = '''
part 'b.dart';

class B^ {}
''';

    var expected = '''
>>>>>>>>>> lib/b.dart
part of 'main.dart';

class B {}
>>>>>>>>>> lib/main.dart
part 'b.dart';
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: 'B',
      destinationFilePath: partFilePath,
    );
  }

  Future<void> test_exports_show_movingAndStaying() async {
    newFile(join(projectFolderPath, 'lib', 'barrel.dart'), '''
export 'package:test/main.dart' show A, B, c;
''');
    var originalSource = '''
class A {}

[!class B {}

int c = 1;!]
''';

    var expected = '''
>>>>>>>>>> lib/b.dart created
class B {}

int c = 1;
>>>>>>>>>> lib/barrel.dart
export 'package:test/b.dart' show B, c;
export 'package:test/main.dart' show A;
>>>>>>>>>> lib/main.dart
class A {}
''';
    await _multipleDeclarations(
      originalSource: originalSource,
      expected: expected,
      count: 2,
    );
  }

  Future<void> test_exports_show_onlyMoving() async {
    newFile(join(projectFolderPath, 'lib', 'barrel.dart'), '''
export 'package:test/main.dart' show B;
''');
    var originalSource = '''
class A {}

class B^ {}
''';

    var expected = '''
>>>>>>>>>> lib/b.dart created
class B {}
>>>>>>>>>> lib/barrel.dart
export 'package:test/b.dart' show B;
>>>>>>>>>> lib/main.dart
class A {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: 'B',
    );
  }

  Future<void> test_exports_show_onlyStaying() async {
    newFile(join(projectFolderPath, 'lib', 'barrel.dart'), '''
export 'main.dart' show A;
''');
    var originalSource = '''
class A {}

class B^ {}
''';

    var expected = '''
>>>>>>>>>> lib/b.dart created
class B {}
>>>>>>>>>> lib/main.dart
class A {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: 'B',
    );
  }

  Future<void> test_imports_declarationInSrc() async {
    var libFilePath = join(projectFolderPath, 'lib', 'a.dart');
    var srcFilePath = join(projectFolderPath, 'lib', 'src', 'a.dart');
    newFile(libFilePath, 'export "src/a.dart";');
    newFile(srcFilePath, 'class A {}');
    var originalSource = '''
import 'package:test/a.dart';

A? staying;
A? mov^ing;
''';
    var declarationName = 'moving';

    var expected = '''
>>>>>>>>>> lib/main.dart
import 'package:test/a.dart';

A? staying;
>>>>>>>>>> lib/moving.dart created
import 'package:test/a.dart';

A? moving;
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  Future<void> test_imports_extensionMethod() async {
    var otherFilePath = '$projectFolderPath/lib/extensions.dart';
    var otherFileContent = '''
import 'package:test/main.dart';

extension AExtension on A {
  void extensionMethod() {}
}
''';

    var originalSource = '''
import 'package:test/extensions.dart';

class A {}

void ^f() {
  A().extensionMethod();
}
''';
    var declarationName = 'f';

    var expected = '''
>>>>>>>>>> lib/f.dart created
import 'package:test/extensions.dart';
import 'package:test/main.dart';

void f() {
  A().extensionMethod();
}
>>>>>>>>>> lib/main.dart
import 'package:test/extensions.dart';

class A {}
''';

    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
      otherFilePath: otherFilePath,
      otherFileContent: otherFileContent,
    );
  }

  Future<void> test_imports_extensionOperator() async {
    var otherFilePath = '$projectFolderPath/lib/extensions.dart';
    var otherFileContent = '''
import 'package:test/main.dart';

extension AExtension on A {
  A operator +(A other) => this;
}
''';

    var originalSource = '''
import 'package:test/extensions.dart';

class A {}

void ^f() {
  A() + A();
}
''';
    var declarationName = 'f';

    var expected = '''
>>>>>>>>>> lib/f.dart created
import 'package:test/extensions.dart';
import 'package:test/main.dart';

void f() {
  A() + A();
}
>>>>>>>>>> lib/main.dart
import 'package:test/extensions.dart';

class A {}
''';

    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
      otherFilePath: otherFilePath,
      otherFileContent: otherFileContent,
    );
  }

  /// Test that if the destination file gets both relative and package imports,
  /// they are added in the correct order.
  ///
  /// https://github.com/dart-lang/sdk/issues/56657
  Future<void> test_imports_ordering() async {
    var libFilePath = join(projectFolderPath, 'lib', 'mixin.dart');

    // Put the file in tool/ so we can use a package: import for the file
    // above but get a relative import back to src.
    mainFilePath = join(projectFolderPath, 'tool', 'main.dart');

    newFile(libFilePath, 'mixin PackageMixin {}');
    var originalSource = '''
import 'package:test/mixin.dart';

class Staying {}
class Mov^ing extends Staying with PackageMixin {}
''';
    var declarationName = 'Moving';

    var expected = '''
>>>>>>>>>> tool/main.dart
import 'package:test/mixin.dart';

class Staying {}
>>>>>>>>>> tool/moving.dart created
import 'package:test/mixin.dart';
import 'main.dart';

class Moving extends Staying with PackageMixin {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  Future<void> test_imports_prefix_cascade() async {
    var otherFileDeclarations = '''
final list = <int>[];
''';

    var movingCode = '''
void ^moving() {
  other.list
    ..add(1)
    ..add(2);
}
''';

    await _testPrefixCopied(
      declarations: otherFileDeclarations,
      movingCode: movingCode,
    );
  }

  Future<void> test_imports_prefix_class() async {
    var otherFileDeclarations = '''
class A {}
''';

    var movingCode = '''
other.A? ^moving;
''';

    await _testPrefixCopied(
      declarations: otherFileDeclarations,
      movingCode: movingCode,
    );
  }

  Future<void> test_imports_prefix_class_extends() async {
    var otherFileDeclarations = '''
class A {}
''';

    var movingCode = '''
class Mov^ing extends other.A {}
''';

    await _testPrefixCopied(
      declarations: otherFileDeclarations,
      movingDeclarationName: 'Moving',
      movingCode: movingCode,
    );
  }

  Future<void> test_imports_prefix_class_importInPart() async {
    newFile('$projectFolderPath/lib/other.dart', '''
class A {}
''');
    newFile('$projectFolderPath/lib/lib.dart', '''
part 'main.dart';
''');
    var originalSource = '''
part of 'lib.dart';
import 'package:test/other.dart' as other;

other.A? ^moving;
''';

    var expected = '''
>>>>>>>>>> lib/main.dart
part of 'lib.dart';
import 'package:test/other.dart' as other;
>>>>>>>>>> lib/moving.dart created
import 'package:test/other.dart' as other;

other.A? moving;
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: 'moving',
    );
  }

  Future<void> test_imports_prefix_compoundAssignment() async {
    var otherFileDeclarations = '''
int a = 0;
''';

    var movingCode = '''
void ^moving() {
  other.a += 1;
}
''';

    await _testPrefixCopied(
      declarations: otherFileDeclarations,
      movingCode: movingCode,
    );
  }

  Future<void> test_imports_prefix_constructor_named() async {
    var otherFileDeclarations = '''
class A {
  A.named();
}
''';

    var movingCode = '''
final ^moving = other.A.named();
''';

    await _testPrefixCopied(
      declarations: otherFileDeclarations,
      movingCode: movingCode,
    );
  }

  Future<void> test_imports_prefix_constructor_named_tearoff() async {
    var otherFileDeclarations = '''
class A {
  A.named();
}
''';

    var movingCode = '''
final ^moving = other.A.named;
''';

    await _testPrefixCopied(
      declarations: otherFileDeclarations,
      movingCode: movingCode,
    );
  }

  Future<void> test_imports_prefix_constructor_unnamed() async {
    var otherFileDeclarations = '''
class A {}
''';

    var movingCode = '''
final ^moving = other.A();
''';

    await _testPrefixCopied(
      declarations: otherFileDeclarations,
      movingCode: movingCode,
    );
  }

  Future<void> test_imports_prefix_constructor_unnamed_tearoff() async {
    var otherFileDeclarations = '''
class A {}
''';

    var movingCode = '''
final ^moving = other.A.new;
''';

    await _testPrefixCopied(
      declarations: otherFileDeclarations,
      movingCode: movingCode,
    );
  }

  Future<void> test_imports_prefix_extension_method() async {
    var otherFilePath = '$projectFolderPath/lib/extensions.dart';
    var otherFileContent = '''
import 'package:test/main.dart';

extension X on A {
  void extensionMethod() {}
}
''';

    var originalSource = '''
import 'package:test/extensions.dart' as other;

class A {}

void ^moving() {
  A().extensionMethod();
}
''';
    var movingDeclarationName = 'moving';

    var expected = '''
>>>>>>>>>> lib/main.dart
import 'package:test/extensions.dart' as other;

class A {}
>>>>>>>>>> lib/moving.dart created
import 'package:test/extensions.dart' as other;
import 'package:test/main.dart';

void moving() {
  A().extensionMethod();
}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: movingDeclarationName,
      otherFilePath: otherFilePath,
      otherFileContent: otherFileContent,
    );
  }

  Future<void> test_imports_prefix_extension_operator() async {
    var otherFilePath = '$projectFolderPath/lib/extensions.dart';
    var otherFileContent = '''
import 'package:test/main.dart';

extension X on A {
  A operator +(A other) => this;
}
''';

    var originalSource = '''
import 'package:test/extensions.dart' as other;

class A {}

void ^moving() {
  A() + A();
}
''';
    var movingDeclarationName = 'moving';

    var expected = '''
>>>>>>>>>> lib/main.dart
import 'package:test/extensions.dart' as other;

class A {}
>>>>>>>>>> lib/moving.dart created
import 'package:test/extensions.dart' as other;
import 'package:test/main.dart';

void moving() {
  A() + A();
}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: movingDeclarationName,
      otherFilePath: otherFilePath,
      otherFileContent: otherFileContent,
    );
  }

  Future<void> test_imports_prefix_extensionOverride() async {
    var otherFileDeclarations = '''
extension E on int { void f() {} }
''';

    var movingCode = '''
void ^moving() {
  other.E(0).f();
}
''';

    await _testPrefixCopied(
      declarations: otherFileDeclarations,
      movingCode: movingCode,
    );
  }

  Future<void> test_imports_prefix_function() async {
    var otherFileDeclarations = '''
void f() {}
''';

    var movingCode = '''
void ^moving() {
  other.f();
}
''';

    await _testPrefixCopied(
      declarations: otherFileDeclarations,
      movingCode: movingCode,
    );
  }

  Future<void> test_imports_prefix_function_tearoff() async {
    var otherFileDeclarations = '''
void f() {}
''';

    var movingCode = '''
final mov^ing = other.f;
''';

    await _testPrefixCopied(
      declarations: otherFileDeclarations,
      movingCode: movingCode,
    );
  }

  Future<void> test_imports_prefix_functionInvocationExpression() async {
    var otherFileDeclarations = '''
final f = () {};
''';

    var movingCode = '''
void mov^ing() {
  other.f();
}
''';

    await _testPrefixCopied(
      declarations: otherFileDeclarations,
      movingCode: movingCode,
    );
  }

  Future<void> test_imports_prefix_getterSetter() async {
    var otherFileDeclarations = '''
String get a => '';
set a(String value) {}
''';

    var movingCode = '''
void ^moving() {
  other.a = '';
  other.a;
}
''';

    await _testPrefixCopied(
      declarations: otherFileDeclarations,
      movingCode: movingCode,
    );
  }

  Future<void> test_imports_prefix_postfixIncrement() async {
    var otherFileDeclarations = '''
int a = 0;
''';

    var movingCode = '''
void ^moving() {
  other.a++;
}
''';

    await _testPrefixCopied(
      declarations: otherFileDeclarations,
      movingCode: movingCode,
    );
  }

  Future<void> test_imports_prefix_prefixIncrement() async {
    var otherFileDeclarations = '''
int a = 0;
''';

    var movingCode = '''
void ^moving() {
  ++other.a;
}
''';

    await _testPrefixCopied(
      declarations: otherFileDeclarations,
      movingCode: movingCode,
    );
  }

  Future<void> test_imports_prefix_staticGetterSetter() async {
    var otherFileDeclarations = '''
class A {
  static String get a => '';
  static set a(String value) {}
}
''';

    var movingCode = '''
void ^moving() {
  other.A.a = '';
  other.A.a;
}
''';

    await _testPrefixCopied(
      declarations: otherFileDeclarations,
      movingCode: movingCode,
    );
  }

  Future<void> test_imports_prefix_staticMethod() async {
    var otherFileDeclarations = '''
class A {
  static void f() {}
}
''';

    var movingCode = '''
void ^moving() {
  other.A.f();
}
''';

    await _testPrefixCopied(
      declarations: otherFileDeclarations,
      movingCode: movingCode,
    );
  }

  Future<void> test_imports_prefix_typeArgument() async {
    var otherFileDeclarations = '''
class A {}
''';

    var movingCode = '''
List<other.A>? ^moving;
''';

    await _testPrefixCopied(
      declarations: otherFileDeclarations,
      movingCode: movingCode,
    );
  }

  Future<void> test_imports_prefix_typeDefinition_source() async {
    var otherFileDeclarations = '''
typedef A = String;
''';

    var movingCode = '''
other.A? ^moving;
''';

    await _testPrefixCopied(
      declarations: otherFileDeclarations,
      movingCode: movingCode,
    );
  }

  Future<void> test_imports_prefix_typeDefinition_target() async {
    var otherFileDeclarations = '''
class A {}
''';

    var movingCode = '''
typedef ^Moving = other.A;
''';

    await _testPrefixCopied(
      declarations: otherFileDeclarations,
      movingDeclarationName: 'Moving',
      movingCode: movingCode,
    );
  }

  Future<void> test_imports_prefix_typeParameter() async {
    var otherFileDeclarations = '''
class A {}
''';

    var movingCode = '''
class Mov^ing<T extends other.A> {}
''';

    await _testPrefixCopied(
      declarations: otherFileDeclarations,
      movingDeclarationName: 'Moving',
      movingCode: movingCode,
    );
  }

  Future<void> test_imports_referenceFromMovingToImported() async {
    var originalSource = '''
import 'dart:io';

class A {}

class B^ {
  File? f;
}
''';
    var declarationName = 'B';

    var expected = '''
>>>>>>>>>> lib/b.dart created
import 'dart:io';

class B {
  File? f;
}
>>>>>>>>>> lib/main.dart
import 'dart:io';

class A {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  Future<void> test_imports_referenceFromMovingToStaying() async {
    var originalSource = '''
class A {}

class ClassToMove^ extends A {}
''';
    var declarationName = 'ClassToMove';

    var expected = '''
>>>>>>>>>> lib/class_to_move.dart created
import 'package:test/main.dart';

class ClassToMove extends A {}
>>>>>>>>>> lib/main.dart
class A {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  Future<void> test_imports_referenceFromStayingToMoving() async {
    var originalSource = '''
class A extends B {}

class B^ {}
''';
    var declarationName = 'B';

    var expected = '''
>>>>>>>>>> lib/b.dart created
class B {}
>>>>>>>>>> lib/main.dart
import 'package:test/b.dart';

class A extends B {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  Future<void> test_imports_referenceInThirdFile_noPrefix() async {
    var originalSource = '''
class A {}

class B^ {}
''';
    var declarationName = 'B';
    var otherFilePath = '$projectFolderPath/lib/c.dart';
    var otherFileContent = '''
import 'package:test/main.dart';

B? b;
''';

    var expected = '''
>>>>>>>>>> lib/b.dart created
class B {}
>>>>>>>>>> lib/c.dart
import 'package:test/b.dart';
import 'package:test/main.dart';

B? b;
>>>>>>>>>> lib/main.dart
class A {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
      otherFilePath: otherFilePath,
      otherFileContent: otherFileContent,
    );
  }

  Future<void> test_imports_referenceInThirdFile_topLevelFunction() async {
    var originalSource = '''
class A {}

void f^() {}
''';
    var declarationName = 'f';
    var otherFilePath = '$projectFolderPath/lib/c.dart';
    var otherFileContent = '''
import 'package:test/main.dart' as p;

void g() {
  p.f();
  var tearOff = p.f;
}
''';

    var expected = '''
>>>>>>>>>> lib/c.dart
import 'package:test/f.dart' as p;
import 'package:test/main.dart' as p;

void g() {
  p.f();
  var tearOff = p.f;
}
>>>>>>>>>> lib/f.dart created
void f() {}
>>>>>>>>>> lib/main.dart
class A {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
      otherFilePath: otherFilePath,
      otherFileContent: otherFileContent,
    );
  }

  Future<void> test_imports_referenceInThirdFile_withMultiplePrefixes() async {
    var originalSource = '''
class A {}

class B^ {}
''';
    var declarationName = 'B';
    var otherFilePath = '$projectFolderPath/lib/c.dart';
    var otherFileContent = '''
import 'package:test/main.dart';
import 'package:test/main.dart' as p;
import 'package:test/main.dart' as q;

void f(p.B a, q.B b, B c) {}
''';

    var expected = '''
>>>>>>>>>> lib/b.dart created
class B {}
>>>>>>>>>> lib/c.dart
import 'package:test/b.dart';
import 'package:test/b.dart' as p;
import 'package:test/b.dart' as q;
import 'package:test/main.dart';
import 'package:test/main.dart' as p;
import 'package:test/main.dart' as q;

void f(p.B a, q.B b, B c) {}
>>>>>>>>>> lib/main.dart
class A {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
      otherFilePath: otherFilePath,
      otherFileContent: otherFileContent,
    );
  }

  Future<void> test_imports_referenceInThirdFile_withSinglePrefix() async {
    var originalSource = '''
class A {}

class B^ {}
''';
    var declarationName = 'B';
    var otherFilePath = '$projectFolderPath/lib/c.dart';
    var otherFileContent = '''
import 'package:test/main.dart' as p;

p.B? b;
''';

    var expected = '''
>>>>>>>>>> lib/b.dart created
class B {}
>>>>>>>>>> lib/c.dart
import 'package:test/b.dart' as p;
import 'package:test/main.dart' as p;

p.B? b;
>>>>>>>>>> lib/main.dart
class A {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
      otherFilePath: otherFilePath,
      otherFileContent: otherFileContent,
    );
  }

  Future<void>
  test_imports_referenceInThirdFile_withUnusedPrefixForDeclaration() async {
    var originalSource = '''
class A {}

class B^ {}
''';
    var declarationName = 'B';
    var otherFilePath = '$projectFolderPath/lib/c.dart';
    var otherFileContent = '''
import 'package:test/main.dart' as p;
import 'package:test/main.dart' as q;

void f(p.B b, q.A a) {}
''';

    var expected = '''
>>>>>>>>>> lib/b.dart created
class B {}
>>>>>>>>>> lib/c.dart
import 'package:test/b.dart' as p;
import 'package:test/main.dart' as p;
import 'package:test/main.dart' as q;

void f(p.B b, q.A a) {}
>>>>>>>>>> lib/main.dart
class A {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
      otherFilePath: otherFilePath,
      otherFileContent: otherFileContent,
    );
  }

  /// Test moving declarations to a file that imports a library that exports a
  /// referenced declaration, but currently hides it.
  Future<void> test_imports_showHide_destinationHides() async {
    var libFilePath = join(projectFolderPath, 'lib', 'a.dart');
    var srcFilePath = join(projectFolderPath, 'lib', 'src', 'a.dart');
    var destinationFileName = 'moving.dart';
    var destinationFilePath = join(
      projectFolderPath,
      'lib',
      destinationFileName,
    );
    newFile(libFilePath, 'export "src/a.dart";');
    newFile(srcFilePath, 'class A {}');
    newFile(destinationFilePath, '''
import 'package:test/a.dart' hide A;
''');
    var originalSource = '''
import 'package:test/a.dart';

A? staying;
A? mov^ing;
''';
    var declarationName = 'moving';

    var expected = '''
>>>>>>>>>> lib/main.dart
import 'package:test/a.dart';

A? staying;
>>>>>>>>>> lib/moving.dart
import 'package:test/a.dart';

A? moving;
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  /// Test moving declarations to a file that imports a library that exports a
  /// referenced declaration, but currently hides it.
  Future<void> test_imports_showHide_destinationHides_sourceShows() async {
    var libFilePath = join(projectFolderPath, 'lib', 'a.dart');
    var srcFilePath = join(projectFolderPath, 'lib', 'src', 'a.dart');
    var destinationFileName = 'moving.dart';
    var destinationFilePath = join(
      projectFolderPath,
      'lib',
      destinationFileName,
    );
    newFile(libFilePath, 'export "src/a.dart";');
    newFile(srcFilePath, 'class A {}');
    newFile(destinationFilePath, '''
import 'package:test/a.dart' hide A;
''');
    var originalSource = '''
import 'package:test/a.dart' show A;

A? staying;
A? mov^ing;
''';
    var declarationName = 'moving';

    var expected = '''
>>>>>>>>>> lib/main.dart
import 'package:test/a.dart' show A;

A? staying;
>>>>>>>>>> lib/moving.dart
import 'package:test/a.dart';

A? moving;
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  /// Test that if the moving declaration was imported with 'show' that any new
  /// import added to the destination also only shows it.
  Future<void> test_imports_showHide_sourceShows() async {
    var libFilePath = join(projectFolderPath, 'lib', 'a.dart');
    var srcFilePath = join(projectFolderPath, 'lib', 'src', 'a.dart');
    newFile(libFilePath, 'export "src/a.dart";');
    newFile(srcFilePath, 'class A {}');
    var originalSource = '''
import 'package:test/a.dart' show A;

A? staying;
A? mov^ing;
''';
    var declarationName = 'moving';

    var expected = '''
>>>>>>>>>> lib/main.dart
import 'package:test/a.dart' show A;

A? staying;
>>>>>>>>>> lib/moving.dart created
import 'package:test/a.dart' show A;

A? moving;
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  Future<void> test_kind_class() async {
    var originalSource = '''
class A {}

class ClassToMove^ {}

class B {}
''';
    var declarationName = 'ClassToMove';

    var expected = '''
>>>>>>>>>> lib/class_to_move.dart created
class ClassToMove {}
>>>>>>>>>> lib/main.dart
class A {}

class B {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  Future<void> test_kind_extensionType() async {
    var originalSource = '''
class A {}

extension type ExtensionTypeToMove^(int i) {}

class B {}
''';
    var declarationName = 'ExtensionTypeToMove';

    var expected = '''
>>>>>>>>>> lib/extension_type_to_move.dart created
extension type ExtensionTypeToMove(int i) {}
>>>>>>>>>> lib/main.dart
class A {}

class B {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  Future<void> test_logsAction() async {
    addTestSource(simpleClassContent);
    await initializeServer();
    var action = await expectCodeActionWithTitle(simpleClassRefactorTitle);
    await executeCommandForEdits(action.command!);

    expectCommandLogged('dart.refactor.move_top_level_to_file');
  }

  Future<void> test_multiple() async {
    var originalSource = '''
class A {}

class ClassTo[!Move1 {}

class ClassTo!]Move2 {}

class B {}
''';

    var expected = '''
>>>>>>>>>> lib/class_to_move1.dart created
class ClassToMove1 {}

class ClassToMove2 {}
>>>>>>>>>> lib/main.dart
class A {}

class B {}
''';
    await _multipleDeclarations(
      originalSource: originalSource,
      expected: expected,
      count: 2,
    );
  }

  Future<void> test_multiple_withUnnamedExtension() async {
    var originalSource = '''
class A {}

[!class ClassToMove1 {}
extension on int {}
class ClassToMove2 {}!]

class B {}
''';

    var expected = '''
>>>>>>>>>> lib/class_to_move1.dart created
class ClassToMove1 {}
extension on int {}
class ClassToMove2 {}
>>>>>>>>>> lib/main.dart
class A {}

class B {}
''';
    await _multipleDeclarations(
      originalSource: originalSource,
      expected: expected,
      count: 3,
    );
  }

  Future<void> test_none_comment() async {
    addTestSource('''
// Comm^ent

class A {}

''');
    await initializeServer();
    await expectNoCodeActionWithTitle(null);
  }

  Future<void> test_none_directive() async {
    addTestSource('''
imp^ort 'dart:core';

class A {}

''');
    await initializeServer();
    await expectNoCodeActionWithTitle(null);
  }

  Future<void> test_parts_crossLibrary_libraryToPart_importInLibrary() async {
    var originalSource = '''
import 'package:meta/meta.dart';

@experimental
class Clas^sToMove {}
''';
    var declarationName = 'ClassToMove';

    var targetLibraryFileName = 'target_library.dart';
    var targetLibraryFilePath = join(
      projectFolderPath,
      'lib',
      targetLibraryFileName,
    );
    newFile(targetLibraryFilePath, '''
import 'package:meta/meta.dart';

part 'target_part.dart';
''');

    var targetPartFileName = 'target_part.dart';
    var targetPartFilePath = join(projectFolderPath, 'lib', targetPartFileName);
    newFile(targetPartFilePath, '''
part of 'target_library.dart';
''');

    var expected = '''
>>>>>>>>>> lib/main.dart
import 'package:meta/meta.dart';
>>>>>>>>>> lib/target_library.dart
import 'package:meta/meta.dart';

part 'target_part.dart';
>>>>>>>>>> lib/target_part.dart
part of 'target_library.dart';

@experimental
class ClassToMove {}
''';

    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
      destinationFilePath: targetPartFilePath,
    );
  }

  Future<void> test_parts_crossLibrary_libraryToPart_importInPart() async {
    var originalSource = '''
import 'package:meta/meta.dart';

@experimental
class Clas^sToMove {}
''';
    var declarationName = 'ClassToMove';

    var targetLibraryFileName = 'target_library.dart';
    var targetLibraryFilePath = join(
      projectFolderPath,
      'lib',
      targetLibraryFileName,
    );
    newFile(targetLibraryFilePath, '''
part 'target_part.dart';
''');

    var targetPartFileName = 'target_part.dart';
    var targetPartFilePath = join(projectFolderPath, 'lib', targetPartFileName);
    newFile(targetPartFilePath, '''
part of 'target_library.dart';

import 'package:meta/meta.dart';
''');

    // TODO(brianwilkerson): Don't add an import in the library when there's
    //  already an import in the part.
    var expected = '''
>>>>>>>>>> lib/main.dart
import 'package:meta/meta.dart';
>>>>>>>>>> lib/target_library.dart
import 'package:meta/meta.dart';

part 'target_part.dart';
>>>>>>>>>> lib/target_part.dart
part of 'target_library.dart';

import 'package:meta/meta.dart';

@experimental
class ClassToMove {}
''';

    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
      destinationFilePath: targetPartFilePath,
    );
  }

  Future<void> test_parts_crossLibrary_libraryToPart_noImport() async {
    var originalSource = '''
import 'package:meta/meta.dart';

@experimental
class Clas^sToMove {}
''';
    var declarationName = 'ClassToMove';

    var targetLibraryFileName = 'target_library.dart';
    var targetLibraryFilePath = join(
      projectFolderPath,
      'lib',
      targetLibraryFileName,
    );
    newFile(targetLibraryFilePath, '''
part 'target_part.dart';
''');

    var targetPartFileName = 'target_part.dart';
    var targetPartFilePath = join(projectFolderPath, 'lib', targetPartFileName);
    newFile(targetPartFilePath, '''
part of 'target_library.dart';
''');

    var expected = '''
>>>>>>>>>> lib/main.dart
import 'package:meta/meta.dart';
>>>>>>>>>> lib/target_library.dart
import 'package:meta/meta.dart';

part 'target_part.dart';
>>>>>>>>>> lib/target_part.dart
part of 'target_library.dart';

@experimental
class ClassToMove {}
''';

    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
      destinationFilePath: targetPartFilePath,
    );
  }

  Future<void>
  test_parts_crossLibrary_libraryToPart_referencedInSource() async {
    var originalSource = '''
ClassToMove? c;

class Clas^sToMove {}
''';
    var declarationName = 'ClassToMove';

    var targetLibraryFileName = 'target_library.dart';
    var targetLibraryFilePath = join(
      projectFolderPath,
      'lib',
      targetLibraryFileName,
    );
    newFile(targetLibraryFilePath, '''
part 'target_part.dart';
''');

    var targetPartFileName = 'target_part.dart';
    var targetPartFilePath = join(projectFolderPath, 'lib', targetPartFileName);
    newFile(targetPartFilePath, '''
part of 'target_library.dart';
''');

    var expected = '''
>>>>>>>>>> lib/main.dart
import 'package:test/target_library.dart';

ClassToMove? c;
>>>>>>>>>> lib/target_part.dart
part of 'target_library.dart';

class ClassToMove {}
''';

    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
      destinationFilePath: targetPartFilePath,
    );
  }

  Future<void> test_parts_crossLibrary_partToLibrary_importInLibrary() async {
    var originalSource = '''
part of 'original_library.dart';

@experimental
class Clas^sToMove {}
''';
    var declarationName = 'ClassToMove';

    var originalLibraryFileName = 'original_library.dart';
    var originalLibraryFilePath = join(
      projectFolderPath,
      'lib',
      originalLibraryFileName,
    );
    newFile(originalLibraryFilePath, '''
import 'package:meta/meta.dart';

part 'main.dart';
''');

    var targetLibraryFileName = 'target_library.dart';
    var targetLibraryFilePath = join(
      projectFolderPath,
      'lib',
      targetLibraryFileName,
    );
    newFile(targetLibraryFilePath, '''
import 'package:meta/meta.dart';
''');

    var expected = '''
>>>>>>>>>> lib/main.dart
part of 'original_library.dart';
>>>>>>>>>> lib/target_library.dart
import 'package:meta/meta.dart';

@experimental
class ClassToMove {}
''';

    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
      destinationFilePath: targetLibraryFilePath,
    );
  }

  Future<void> test_parts_crossLibrary_partToLibrary_noImport() async {
    var originalSource = '''
part of 'original_library.dart';

@experimental
class Clas^sToMove {}
''';
    var declarationName = 'ClassToMove';

    var originalLibraryFileName = 'original_library.dart';
    var originalLibraryFilePath = join(
      projectFolderPath,
      'lib',
      originalLibraryFileName,
    );
    newFile(originalLibraryFilePath, '''
import 'package:meta/meta.dart';

part 'main.dart';
''');

    var targetLibraryFileName = 'target_library.dart';
    var targetLibraryFilePath = join(
      projectFolderPath,
      'lib',
      targetLibraryFileName,
    );
    newFile(targetLibraryFilePath, '''
''');

    // TODO(brianwilkerson): Don't produce an extra blank line.
    var expected = '''
>>>>>>>>>> lib/main.dart
part of 'original_library.dart';
>>>>>>>>>> lib/target_library.dart
import 'package:meta/meta.dart';


@experimental
class ClassToMove {}
''';

    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
      destinationFilePath: targetLibraryFilePath,
    );
  }

  Future<void> test_parts_crossLibrary_partToPart_importInLibrary() async {
    var originalSource = '''
part of 'original_library.dart';

@experimental
class Clas^sToMove {}
''';
    var declarationName = 'ClassToMove';

    var originalLibraryFileName = 'original_library.dart';
    var originalLibraryFilePath = join(
      projectFolderPath,
      'lib',
      originalLibraryFileName,
    );
    newFile(originalLibraryFilePath, '''
import 'package:meta/meta.dart';

part 'main.dart';
''');

    var targetLibraryFileName = 'target_library.dart';
    var targetLibraryFilePath = join(
      projectFolderPath,
      'lib',
      targetLibraryFileName,
    );
    newFile(targetLibraryFilePath, '''
import 'package:meta/meta.dart';

part 'target_part.dart';
''');

    var targetPartFileName = 'target_part.dart';
    var targetPartFilePath = join(projectFolderPath, 'lib', targetPartFileName);
    newFile(targetPartFilePath, '''
part of 'target_library.dart';
''');

    var expected = '''
>>>>>>>>>> lib/main.dart
part of 'original_library.dart';
>>>>>>>>>> lib/target_library.dart
import 'package:meta/meta.dart';

part 'target_part.dart';
>>>>>>>>>> lib/target_part.dart
part of 'target_library.dart';

@experimental
class ClassToMove {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
      destinationFilePath: targetPartFilePath,
    );
  }

  Future<void> test_parts_crossLibrary_partToPart_importInPart() async {
    var originalSource = '''
part of 'original_library.dart';

@experimental
class Clas^sToMove {}
''';
    var declarationName = 'ClassToMove';

    var originalLibraryFileName = 'original_library.dart';
    var originalLibraryFilePath = join(
      projectFolderPath,
      'lib',
      originalLibraryFileName,
    );
    newFile(originalLibraryFilePath, '''
import 'package:meta/meta.dart';

part 'main.dart';
''');

    var targetLibraryFileName = 'target_library.dart';
    var targetLibraryFilePath = join(
      projectFolderPath,
      'lib',
      targetLibraryFileName,
    );
    newFile(targetLibraryFilePath, '''
part 'target_part.dart';
''');

    var targetPartFileName = 'target_part.dart';
    var targetPartFilePath = join(projectFolderPath, 'lib', targetPartFileName);
    newFile(targetPartFilePath, '''
part of 'target_library.dart';

import 'package:meta/meta.dart';
''');

    // TODO(brianwilkerson): Don't add an import in the library when there's
    //  already an import in the part.
    var expected = '''
>>>>>>>>>> lib/main.dart
part of 'original_library.dart';
>>>>>>>>>> lib/target_library.dart
import 'package:meta/meta.dart';

part 'target_part.dart';
>>>>>>>>>> lib/target_part.dart
part of 'target_library.dart';

import 'package:meta/meta.dart';

@experimental
class ClassToMove {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
      destinationFilePath: targetPartFilePath,
    );
  }

  Future<void> test_parts_crossLibrary_partToPart_noImport() async {
    var originalSource = '''
part of 'original_library.dart';

@experimental
class Clas^sToMove {}
''';
    var declarationName = 'ClassToMove';

    var originalLibraryFileName = 'original_library.dart';
    var originalLibraryFilePath = join(
      projectFolderPath,
      'lib',
      originalLibraryFileName,
    );
    newFile(originalLibraryFilePath, '''
import 'package:meta/meta.dart';

part 'main.dart';
''');

    var targetLibraryFileName = 'target_library.dart';
    var targetLibraryFilePath = join(
      projectFolderPath,
      'lib',
      targetLibraryFileName,
    );
    newFile(targetLibraryFilePath, '''
part 'target_part.dart';
''');

    var targetPartFileName = 'target_part.dart';
    var targetPartFilePath = join(projectFolderPath, 'lib', targetPartFileName);
    newFile(targetPartFilePath, '''
part of 'target_library.dart';
''');

    var expected = '''
>>>>>>>>>> lib/main.dart
part of 'original_library.dart';
>>>>>>>>>> lib/target_library.dart
import 'package:meta/meta.dart';

part 'target_part.dart';
>>>>>>>>>> lib/target_part.dart
part of 'target_library.dart';

@experimental
class ClassToMove {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
      destinationFilePath: targetPartFilePath,
    );
  }

  Future<void> test_parts_singleLibrary_libraryToPart() async {
    var originalSource = '''
part 'class_to_move.dart';

class Clas^sToMove {}
''';
    var declarationName = 'ClassToMove';
    var destinationFileName = 'class_to_move.dart';
    var destinationFilePath = join(
      projectFolderPath,
      'lib',
      destinationFileName,
    );
    newFile(destinationFilePath, '''
part of 'main.dart';
''');

    var expected = '''
>>>>>>>>>> lib/class_to_move.dart
part of 'main.dart';

class ClassToMove {}
>>>>>>>>>> lib/main.dart
part 'class_to_move.dart';
''';

    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  Future<void>
  test_parts_singleLibrary_libraryToPart_referencedInSource() async {
    var originalSource = '''
part 'class_to_move.dart';

ClassToMove? c;

class Clas^sToMove {}
''';
    var declarationName = 'ClassToMove';
    var destinationFileName = 'class_to_move.dart';
    var destinationFilePath = join(
      projectFolderPath,
      'lib',
      destinationFileName,
    );
    newFile(destinationFilePath, '''
part of 'main.dart';
''');

    var expected = '''
>>>>>>>>>> lib/class_to_move.dart
part of 'main.dart';

class ClassToMove {}
>>>>>>>>>> lib/main.dart
part 'class_to_move.dart';

ClassToMove? c;
''';

    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  Future<void> test_parts_singleLibrary_partToLibrary() async {
    var originalSource = '''
part of 'class_to_move.dart';

class Clas^sToMove {}
''';
    var declarationName = 'ClassToMove';
    var destinationFileName = 'class_to_move.dart';
    var destinationFilePath = join(
      projectFolderPath,
      'lib',
      destinationFileName,
    );
    newFile(destinationFilePath, '''
part 'main.dart';
''');

    var expected = '''
>>>>>>>>>> lib/class_to_move.dart
part 'main.dart';

class ClassToMove {}
>>>>>>>>>> lib/main.dart
part of 'class_to_move.dart';
''';

    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  Future<void> test_parts_singleLibrary_partToPart() async {
    var originalSource = '''
part of 'containing_library.dart';

class Clas^sToMove {}
''';
    var declarationName = 'ClassToMove';

    var destinationFileName = 'class_to_move.dart';
    var destinationFilePath = join(
      projectFolderPath,
      'lib',
      destinationFileName,
    );
    newFile(destinationFilePath, '''
part of 'containing_library.dart';
''');
    var containingLibraryFilePath = join(
      projectFolderPath,
      'lib',
      'containing_library.dart',
    );
    var containingLibraryFileContent = '''
part 'main.dart';
part 'class_to_move.dart';
''';

    var expected = '''
>>>>>>>>>> lib/class_to_move.dart
part of 'containing_library.dart';

class ClassToMove {}
>>>>>>>>>> lib/main.dart
part of 'containing_library.dart';
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
      otherFilePath: containingLibraryFilePath,
      otherFileContent: containingLibraryFileContent,
    );
  }

  /// Test that references to getter/setters in different libraries used in
  /// a postfix increment are both imported into the destination file.
  Future<void> test_postfixIncrement_multipleLibraries() async {
    newFile('$projectFolderPath/lib/getter.dart', '''
    int get splitVariable => 0;
    ''');
    newFile('$projectFolderPath/lib/setter.dart', '''
    set splitVariable(num _) {}
    ''');

    var originalSource = '''
import 'package:test/getter.dart';
import 'package:test/setter.dart';

void function^ToMove() {
  splitVariable++;
}
''';
    var declarationName = 'functionToMove';

    var expected = '''
>>>>>>>>>> lib/function_to_move.dart created
import 'package:test/getter.dart';
import 'package:test/setter.dart';

void functionToMove() {
  splitVariable++;
}
>>>>>>>>>> lib/main.dart
import 'package:test/getter.dart';
import 'package:test/setter.dart';
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  Future<void> test_progress_clientProvided() async {
    var originalSource = 'class A^ {}';
    var declarationName = 'A';

    var expected = '''
>>>>>>>>>> lib/a.dart created
class A {}<<<<<<<<<<
>>>>>>>>>> lib/main.dart empty
''';

    // Expect begin/end progress updates without a create, since the
    // token was supplied by us (the client).
    expect(progressUpdates, emitsInOrder(['BEGIN', 'END']));

    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
      commandWorkDoneToken: clientProvidedTestWorkDoneToken,
    );
  }

  Future<void> test_progress_notSupported() async {
    var originalSource = 'class A^ {}';
    var declarationName = 'A';

    var expected = '''
>>>>>>>>>> lib/a.dart created
class A {}<<<<<<<<<<
>>>>>>>>>> lib/main.dart empty
''';

    var didGetProgressNotifications = false;
    progressUpdates.listen((_) => didGetProgressNotifications = true);

    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );

    expect(didGetProgressNotifications, isFalse);
  }

  Future<void> test_progress_serverGenerated() async {
    var originalSource = 'class A^ {}';
    var declarationName = 'A';

    var expected = '''
>>>>>>>>>> lib/a.dart created
class A {}<<<<<<<<<<
>>>>>>>>>> lib/main.dart empty
''';

    // Expect create/begin/end progress updates, because in this case the server
    // generates the token.
    expect(progressUpdates, emitsInOrder(['CREATE', 'BEGIN', 'END']));

    setWorkDoneProgressSupport();
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  Future<void> test_protocol_available() async {
    addTestSource(simpleClassContent);
    await initializeServer();
    // This refactor is available regardless of command parameter support
    // because it has a default value for the only field which is coded into
    // the arguments by default.
    await expectCodeActionWithTitle(simpleClassRefactorTitle);
  }

  Future<void> test_protocol_available_withoutExperimentalOptIn() async {
    addTestSource(simpleClassContent);
    await initializeServer(experimentalOptInFlag: false);
    await expectCodeActionWithTitle(simpleClassRefactorTitle);
  }

  Future<void> test_sealedClass_enumImplements() async {
    var originalSource = '''
sealed class [!Either!] {}

enum Left implements Either { v }
enum Right implements Either { v }

class Neither {}
''';

    var expected = '''
>>>>>>>>>> lib/either.dart created
sealed class Either {}

enum Left implements Either { v }
enum Right implements Either { v }
>>>>>>>>>> lib/main.dart

class Neither {}
''';
    await _multipleDeclarations(
      originalSource: originalSource,
      expected: expected,
      count: 3,
    );
  }

  Future<void> test_sealedClass_extends() async {
    var originalSource = '''
sealed class [!Either!] {}

class Left extends Either {}
class Right extends Either {}

class Neither {}
''';

    var expected = '''
>>>>>>>>>> lib/either.dart created
sealed class Either {}

class Left extends Either {}
class Right extends Either {}
>>>>>>>>>> lib/main.dart

class Neither {}
''';
    await _multipleDeclarations(
      originalSource: originalSource,
      expected: expected,
      count: 3,
    );
  }

  /// The code action is not available if you select a subclass of a sealed
  /// type.
  Future<void> test_sealedClass_extends_subclass() async {
    addTestSource('''
sealed class Either {}

class [!Left!] extends Either {}
class Right extends Either {}
''');

    await initializeServer();
    await expectNoCodeActionWithTitle(null);
  }

  Future<void>
  test_sealedClass_extends_superclass_withDirectSubclassInOtherPart() async {
    addTestSource('''
part 'part2.dart';

sealed class [!Either!] {}
''');
    var otherFilePath = '$projectFolderPath/lib/part2.dart';
    var otherFileContent = '''
part of 'main.dart';

class Left extends Either {}
''';

    newFile(otherFilePath, otherFileContent);

    await initializeServer();
    await expectNoCodeActionWithTitle(null);
  }

  Future<void>
  test_sealedClass_extends_superclass_withIndirectSubclass() async {
    var originalSource = '''
sealed class [!Either!] {}

class Left extends Either {}
class Right extends Either {}

class LeftSub extends Left {}

class Neither {}
''';

    // TODO(dantup): Track down where this extra newline is coming from.
    var expected = '''
>>>>>>>>>> lib/either.dart created
sealed class Either {}

class Left extends Either {}
class Right extends Either {}
>>>>>>>>>> lib/main.dart
import 'package:test/either.dart';


class LeftSub extends Left {}

class Neither {}
''';
    await _multipleDeclarations(
      originalSource: originalSource,
      expected: expected,
      count: 3,
    );
  }

  Future<void> test_sealedClass_extends_superclassAndSubclass() async {
    var originalSource = '''
sealed class [!Either {}

class Left!] extends Either {}
class Right extends Either {}

class Neither {}
''';

    var expected = '''
>>>>>>>>>> lib/either.dart created
sealed class Either {}

class Left extends Either {}
class Right extends Either {}
>>>>>>>>>> lib/main.dart

class Neither {}
''';
    await _multipleDeclarations(
      originalSource: originalSource,
      expected: expected,
      count: 3,
    );
  }

  Future<void> test_sealedClass_mixinImplements() async {
    var originalSource = '''
sealed class [!Either!] {}

mixin Left implements Either {}
mixin Right implements Either {}

class Neither {}
''';

    var expected = '''
>>>>>>>>>> lib/either.dart created
sealed class Either {}

mixin Left implements Either {}
mixin Right implements Either {}
>>>>>>>>>> lib/main.dart

class Neither {}
''';
    await _multipleDeclarations(
      originalSource: originalSource,
      expected: expected,
      count: 3,
    );
  }

  Future<void> test_sealedClass_sealedSubclass_extends_superclass() async {
    var originalSource = '''
sealed class [!SealedRoot!] {}

class Subclass extends SealedRoot {}
sealed class SealedSubclass extends SealedRoot {}

class SubSubclass extends SealedSubclass {}

class SubSubSubclass extends SubSubclass {}
''';

    var expected = '''
>>>>>>>>>> lib/main.dart
import 'package:test/sealed_root.dart';


class SubSubSubclass extends SubSubclass {}
>>>>>>>>>> lib/sealed_root.dart created
sealed class SealedRoot {}

class Subclass extends SealedRoot {}
sealed class SealedSubclass extends SealedRoot {}

class SubSubclass extends SealedSubclass {}
''';
    await _multipleDeclarations(
      originalSource: originalSource,
      expected: expected,
      count: 4,
    );
  }

  Future<void> test_single_class_atName_firstDartDoc() async {
    var originalSource = '''
///
class ^A {}

class B {}
''';
    var declarationName = 'A';

    var expected = '''
>>>>>>>>>> lib/a.dart created
///
class A {}
>>>>>>>>>> lib/main.dart

class B {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  Future<void> test_single_class_withTypeParameters() async {
    var originalSource = '''
class A {}

class ClassToMove^<T> {}

class B {}
''';
    var declarationName = 'ClassToMove';

    var expected = '''
>>>>>>>>>> lib/class_to_move.dart created
class ClassToMove<T> {}
>>>>>>>>>> lib/main.dart
class A {}

class B {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  Future<void> test_single_enum() async {
    var originalSource = '''
class A {}

enum EnumToMove^ { a, b }

class B {}
''';
    var declarationName = 'EnumToMove';

    var expected = '''
>>>>>>>>>> lib/enum_to_move.dart created
enum EnumToMove { a, b }
>>>>>>>>>> lib/main.dart
class A {}

class B {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  Future<void> test_single_extension() async {
    var originalSource = '''
class A {}

extension ExtensionToMove^ on int { }

class B {}
''';
    var declarationName = 'ExtensionToMove';

    var expected = '''
>>>>>>>>>> lib/extension_to_move.dart created
extension ExtensionToMove on int { }
>>>>>>>>>> lib/main.dart
class A {}

class B {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  Future<void> test_single_extensionType() async {
    var originalSource = '''
class A {}

extension type ExtensionTypeToMo^ve(String _) {}

class B {}
''';
    var declarationName = 'ExtensionTypeToMove';

    var expected = '''
>>>>>>>>>> lib/extension_type_to_move.dart created
extension type ExtensionTypeToMove(String _) {}
>>>>>>>>>> lib/main.dart
class A {}

class B {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  Future<void> test_single_function_endOfName() async {
    var originalSource = '''
class A {}

void functionToMove^() { }

class B {}
''';
    var declarationName = 'functionToMove';

    var expected = '''
>>>>>>>>>> lib/function_to_move.dart created
void functionToMove() { }
>>>>>>>>>> lib/main.dart
class A {}

class B {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  Future<void> test_single_function_middleOfName() async {
    var originalSource = '''
class A {}

void functionToMo^ve() { }

class B {}
''';
    var declarationName = 'functionToMove';

    var expected = '''
>>>>>>>>>> lib/function_to_move.dart created
void functionToMove() { }
>>>>>>>>>> lib/main.dart
class A {}

class B {}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  Future<void> test_single_mixin() async {
    var originalSource = '''
class A {}

mixin MixinToMove^ { }

class B {}
''';
    var declarationName = 'MixinToMove';

    var expected = '''
>>>>>>>>>> lib/main.dart
class A {}

class B {}
>>>>>>>>>> lib/mixin_to_move.dart created
mixin MixinToMove { }
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  /// https://github.com/dart-lang/sdk/issues/59968#issuecomment-2622191812
  Future<void> test_single_topLevelVariable_withReferenceToGetter() async {
    var originalSource = '''
class A {}


int variableT^oMove = 3;

class B {}
''';
    var otherFilePath = '$projectFolderPath/lib/other.dart';
    var otherFileContent = '''
import "main.dart";

void f() {
  print(variableToMove);
}
''';

    var declarationName = 'variableToMove';

    var expected = '''
>>>>>>>>>> lib/main.dart
class A {}

class B {}
>>>>>>>>>> lib/other.dart
import "package:test/variable_to_move.dart";

import "main.dart";

void f() {
  print(variableToMove);
}
>>>>>>>>>> lib/variable_to_move.dart created
int variableToMove = 3;
''';

    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
      otherFilePath: otherFilePath,
      otherFileContent: otherFileContent,
    );
  }

  Future<void> test_single_typedef() async {
    var originalSource = '''
class A {}

typedef TypeToMove^ = void Function();

class B {}
''';
    var declarationName = 'TypeToMove';

    var expected = '''
>>>>>>>>>> lib/main.dart
class A {}

class B {}
>>>>>>>>>> lib/type_to_move.dart created
typedef TypeToMove = void Function();
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  Future<void> test_topLevelVariable_multi_atName() async {
    var originalSource = '''
var ^a = 1, b = 2;
''';
    addTestSource(originalSource);
    await initializeServer();
    await expectNoCodeActionWithTitle(null);
  }

  Future<void> test_topLevelVariable_multi_whole() async {
    var originalSource = '''
class A {}

[!var a = 1, b = 2;!]

class B {}
''';

    var expected = '''
>>>>>>>>>> lib/main.dart
class A {}

class B {}
>>>>>>>>>> lib/newFile.dart created
var a = 1, b = 2;
''';

    await _multipleDeclarations(
      originalSource: originalSource,
      expected: expected,
      count: 2,
    );
  }

  Future<void> test_topLevelVariable_single_atName() async {
    var originalSource = '''
class A {}


int variableT^oMove = 3;

class B {}
''';
    var declarationName = 'variableToMove';

    var expected = '''
>>>>>>>>>> lib/main.dart
class A {}

class B {}
>>>>>>>>>> lib/variable_to_move.dart created
int variableToMove = 3;
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: declarationName,
    );
  }

  Future<void> test_unavailable_withoutFileCreateSupport() async {
    addTestSource(simpleClassContent);
    setFileCreateSupport(false);
    await initializeServer();
    await expectNoCodeActionWithTitle(simpleClassRefactorTitle);
  }

  Future<void> _multipleDeclarations({
    required String originalSource,
    required int count,
    required String expected,
    String? destinationFilePath,
    String? otherFilePath,
    String? otherFileContent,
  }) async {
    await assertRefactoring(
      originalSource: originalSource,
      expected: expected,
      refactoringTitle: 'Move $count declarations to file',
      commandArguments: [
        if (destinationFilePath != null) toUri(destinationFilePath).toString(),
      ],
      otherFilePath: otherFilePath,
      otherFileContent: otherFileContent,
    );
  }

  Future<void> _singleDeclaration({
    required String originalSource,
    required String declarationName,
    required String expected,
    String? destinationFilePath,
    String? otherFilePath,
    String? otherFileContent,
    ProgressToken? commandWorkDoneToken,
  }) async {
    await assertRefactoring(
      originalSource: originalSource,
      expected: expected,
      refactoringTitle: "Move '$declarationName' to file",
      commandArguments: [
        if (destinationFilePath != null) toUri(destinationFilePath).toString(),
      ],
      otherFilePath: otherFilePath,
      otherFileContent: otherFileContent,
      commandWorkDoneToken: commandWorkDoneToken,
    );
  }

  /// Tests that prefixes are included in imports copied to the new code.
  ///
  /// [declarations] will be written to 'package:test/other.dart' which will
  /// be imported into [movingCode] with the prefix 'other'.
  Future<void> _testPrefixCopied({
    required String declarations,
    required String movingCode,
    String movingDeclarationName = 'moving',
  }) async {
    var code = TestCode.parse(movingCode);
    var otherFilePath = '$projectFolderPath/lib/other.dart';
    var otherFileContent = declarations;

    var originalSource =
        '''
import 'package:test/other.dart' as other;

${code.markedCode}
''';

    var expected =
        '''
>>>>>>>>>> lib/main.dart
import 'package:test/other.dart' as other;
>>>>>>>>>> lib/moving.dart created
import 'package:test/other.dart' as other;

${code.code}
''';
    await _singleDeclaration(
      originalSource: originalSource,
      expected: expected,
      declarationName: movingDeclarationName,
      otherFilePath: otherFilePath,
      otherFileContent: otherFileContent,
    );
  }
}

/// Tests running using the original (Dart-specific) interactive refactors
/// implementation. Extends [MoveTopLevelToFileTest] for basic tests and add
/// protocol-specific tests.
@reflectiveTest
class OriginalInteractiveRefactorsMoveTopLevelToFileTest
    extends MoveTopLevelToFileTest {
  /// Replaces the "Save URI" argument in [action].
  void replaceSaveUriArgument(CodeAction action, Uri newFileUri) {
    var arguments = getRefactorCommandArguments(action.command!.arguments);
    // The filename is the first item we prompt for so is first in the
    // arguments.
    arguments[0] = newFileUri.toString();
  }

  Future<void> test_protocol_addsParametersToData() async {
    // data is on CodeAction so we need to support that, otherwise we'll get the
    // Command version (which would just execute with the default value).
    setSupportedCodeActionKinds([CodeActionKind.Refactor]);

    addTestSource(simpleClassContent);

    await initializeServer();
    var action = await expectCodeActionWithTitle(simpleClassRefactorTitle);
    var actionLiteral = action.asCodeActionLiteral;
    expect(actionLiteral.data, isNotNull);
    expect(actionLiteral.data, contains('parameters'));
  }

  Future<void> test_protocol_clientModifiedValues() async {
    addTestSource(simpleClassContent);

    /// Filename to inject to replace default.
    var newFilePath = join(projectFolderPath, 'lib', 'my_new_class.dart');
    var newFileUri = Uri.file(newFilePath);

    /// Expected new file content.
    const expected = '''
>>>>>>>>>> lib/main.dart empty
>>>>>>>>>> lib/my_new_class.dart created
class A {}
''';

    await initializeServer();
    var action = await expectCodeActionWithTitle(simpleClassRefactorTitle);
    // Replace the file URI argument with our custom path.
    replaceSaveUriArgument(action, newFileUri);
    await verifyCommandEdits(action.command!, expected);
  }
}
