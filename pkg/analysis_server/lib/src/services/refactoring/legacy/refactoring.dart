// Copyright (c) 2014, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/status.dart';
import 'package:analysis_server/src/services/refactoring/legacy/convert_getter_to_method.dart';
import 'package:analysis_server/src/services/refactoring/legacy/convert_method_to_getter.dart';
import 'package:analysis_server/src/services/refactoring/legacy/extract_local.dart';
import 'package:analysis_server/src/services/refactoring/legacy/extract_method.dart';
import 'package:analysis_server/src/services/refactoring/legacy/extract_widget.dart';
import 'package:analysis_server/src/services/refactoring/legacy/inline_local.dart';
import 'package:analysis_server/src/services/refactoring/legacy/inline_method.dart';
import 'package:analysis_server/src/services/refactoring/legacy/move_file.dart';
import 'package:analysis_server/src/services/refactoring/legacy/rename_class_member.dart';
import 'package:analysis_server/src/services/refactoring/legacy/rename_constructor.dart';
import 'package:analysis_server/src/services/refactoring/legacy/rename_extension_member.dart';
import 'package:analysis_server/src/services/refactoring/legacy/rename_import.dart';
import 'package:analysis_server/src/services/refactoring/legacy/rename_label.dart';
import 'package:analysis_server/src/services/refactoring/legacy/rename_library.dart';
import 'package:analysis_server/src/services/refactoring/legacy/rename_local.dart';
import 'package:analysis_server/src/services/refactoring/legacy/rename_parameter.dart';
import 'package:analysis_server/src/services/refactoring/legacy/rename_type_parameter.dart';
import 'package:analysis_server/src/services/refactoring/legacy/rename_unit_member.dart';
import 'package:analysis_server/src/services/search/search_engine.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/syntactic_entity.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/file_system/file_system.dart';
import 'package:analyzer/src/dart/analysis/driver.dart';
import 'package:analyzer/src/dart/analysis/session_helper.dart';
import 'package:analyzer/src/utilities/cancellation.dart';
import 'package:analyzer/src/utilities/extensions/element.dart';
import 'package:analyzer_plugin/protocol/protocol_common.dart'
    show RefactoringMethodParameter, SourceChange;
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';

/// [Refactoring] to convert getters into normal [MethodDeclaration]s.
abstract class ConvertGetterToMethodRefactoring implements Refactoring {
  /// Returns a new [ConvertGetterToMethodRefactoring] instance for converting
  /// [element] and all the corresponding hierarchy elements.
  factory(
    RefactoringWorkspace workspace,
    ResolvedUnitResult resolvedUnit,
    GetterElement element,
  ) {
    return ConvertGetterToMethodRefactoringImpl(
      workspace,
      resolvedUnit,
      element,
    );
  }

  /// Return `true` if refactoring is available, possibly without checking all
  /// initial conditions.
  ///
  /// This value may be used to control the visibility of the refactor in the UI
  /// so that it doesn't show up in locations that are obviously not
  /// appropriate. Initial conditions may perform additional checks (and provide
  /// user-friendly messages) for locations where a user might reasonably expect
  /// to see the refactor but it's not valid for a less obvious reason.
  bool isAvailable();
}

/// [Refactoring] to convert normal [MethodDeclaration]s into getters.
abstract class ConvertMethodToGetterRefactoring implements Refactoring {
  /// Returns a new [ConvertMethodToGetterRefactoring] instance for converting
  /// [element] and all the corresponding hierarchy elements.
  factory(
    RefactoringWorkspace workspace,
    ResolvedUnitResult resolvedUnit,
    ExecutableElement element,
  ) {
    return ConvertMethodToGetterRefactoringImpl(
      workspace,
      resolvedUnit,
      element,
    );
  }

  /// Return `true` if refactoring is available, possibly without checking all
  /// initial conditions.
  ///
  /// This value may be used to control the visibility of the refactor in the UI
  /// so that it doesn't show up in locations that are obviously not
  /// appropriate. Initial conditions may perform additional checks (and provide
  /// user-friendly messages) for locations where a user might reasonably expect
  /// to see the refactor but it's not valid for a less obvious reason.
  bool isAvailable();
}

/// [Refactoring] to extract an expression into a local variable declaration.
abstract class ExtractLocalRefactoring implements Refactoring {
  /// Returns a new [ExtractLocalRefactoring] instance.
  factory(
    ResolvedUnitResult resolveResult,
    int selectionOffset,
    int selectionLength,
  ) = ExtractLocalRefactoringImpl;

  /// The lengths of the expressions that cover the specified selection,
  /// from the down most to the up most.
  List<int> get coveringExpressionLengths;

  /// The offsets of the expressions that cover the specified selection,
  /// from the down most to the up most.
  List<int> get coveringExpressionOffsets;

  /// True if all occurrences of the expression within the scope in which the
  /// variable will be defined should be replaced by a reference to the local
  /// variable. The expression used to initiate the refactoring will always be
  /// replaced.
  set extractAll(bool extractAll);

  /// The lengths of the expressions that would be replaced by a reference to
  /// the variable. The lengths correspond to the offsets. In other words, for a
  /// given expression, if the offset of that expression is `offsets[i]`, then
  /// the length of that expression is `lengths[i]`.
  List<int> get lengths;

  /// The name that the local variable should be given.
  set name(String name);

  /// The proposed names for the local variable.
  ///
  /// The first proposal should be used as the "best guess" (if it exists).
  List<String> get names;

  /// The offsets of the expressions that would be replaced by a reference to
  /// the variable.
  List<int> get offsets;

  /// Validates that the [name] is a valid identifier and is appropriate for
  /// local variable.
  ///
  /// It does not perform all the checks (such as checking for conflicts with
  /// any existing names in any of the scopes containing the current name), as
  /// many of these checks require search engine. Use [checkFinalConditions] for
  /// this level of checking.
  RefactoringStatus checkName();

  /// Return `true` if refactoring is available, possibly without checking all
  /// initial conditions.
  ///
  /// This value may be used to control the visibility of the refactor in the UI
  /// so that it doesn't show up in locations that are obviously not
  /// appropriate. Initial conditions may perform additional checks (and provide
  /// user-friendly messages) for locations where a user might reasonably expect
  /// to see the refactor but it's not valid for a less obvious reason.
  bool isAvailable();
}

/// [Refactoring] to extract an [Expression] or [Statement]s into a new method.
abstract class ExtractMethodRefactoring implements Refactoring {
  /// Returns a new [ExtractMethodRefactoring] instance.
  factory(
    SearchEngine searchEngine,
    ResolvedUnitResult resolveResult,
    int selectionOffset,
    int selectionLength,
  ) {
    return ExtractMethodRefactoringImpl(
      searchEngine,
      resolveResult,
      selectionOffset,
      selectionLength,
    );
  }

  /// True if a getter could be created rather than a method.
  bool get canCreateGetter;

  /// True if a getter should be created rather than a method.
  set createGetter(bool createGetter);

  /// True if all occurrences of the expression or statements should be replaced
  /// by an invocation of the method. The expression or statements used to
  /// initiate the refactoring will always be replaced.
  set extractAll(bool extractAll);

  /// The lengths of the expressions or statements that would be replaced by an
  /// invocation of the method. The lengths correspond to the offsets.
  /// In other words, for a given expression (or block of statements), if the
  /// offset of that expression is `offsets[i]`, then the length of that
  /// expression is `lengths[i]`.
  List<int> get lengths;

  /// The name that the method should be given.
  set name(String name);

  /// The proposed names for the method.
  ///
  /// The first proposal should be used as the "best guess" (if it exists).
  List<String> get names;

  /// The offsets of the expressions or statements that would be replaced by an
  /// invocation of the method.
  List<int> get offsets;

  /// The proposed parameters for the method.
  List<RefactoringMethodParameter> get parameters;

  /// The parameters that should be defined for the method.
  set parameters(List<RefactoringMethodParameter> parameters);

  /// The proposed return type for the method.
  String get returnType;

  /// The return type that should be defined for the method.
  set returnType(String returnType);

  /// Validates that the [name] is a valid identifier and is appropriate for a
  /// method.
  ///
  /// It does not perform all the checks (such as checking for conflicts with
  /// any existing names in any of the scopes containing the current name), as
  /// many of these checks require search engine. Use [checkFinalConditions] for
  /// this level of checking.
  RefactoringStatus checkName();

  /// Return `true` if refactoring is available, possibly without checking all
  /// initial conditions.
  ///
  /// This value may be used to control the visibility of the refactor in the UI
  /// so that it doesn't show up in locations that are obviously not
  /// appropriate. Initial conditions may perform additional checks (and provide
  /// user-friendly messages) for locations where a user might reasonably expect
  /// to see the refactor but it's not valid for a less obvious reason.
  bool isAvailable();
}

/// [Refactoring] to extract a widget creation expression or a method returning
/// a widget, into a new stateless or stateful widget.
abstract class ExtractWidgetRefactoring implements Refactoring {
  /// Returns a new [ExtractWidgetRefactoring] instance.
  factory(
    SearchEngine searchEngine,
    ResolvedUnitResult resolveResult,
    int offset,
    int length,
  ) {
    return ExtractWidgetRefactoringImpl(
      searchEngine,
      resolveResult,
      offset,
      length,
    );
  }

  /// The name that the class should be given.
  set name(String name);

  /// Validates that the [name] is a valid identifier and is appropriate for a
  /// class.
  ///
  /// It does not perform all the checks (such as checking for conflicts with
  /// any existing names in any of the scopes containing the current name), as
  /// many of these checks require search engine. Use [checkFinalConditions] for
  /// this level of checking.
  RefactoringStatus checkName();

  /// Return `true` if refactoring is available, possibly without checking all
  /// initial conditions.
  ///
  /// This value may be used to control the visibility of the refactor in the UI
  /// so that it doesn't show up in locations that are obviously not
  /// appropriate. Initial conditions may perform additional checks (and provide
  /// user-friendly messages) for locations where a user might reasonably expect
  /// to see the refactor but it's not valid for a less obvious reason.
  bool isAvailable();
}

/// [Refactoring] to inline a local variable.
abstract class InlineLocalRefactoring implements Refactoring {
  /// Returns a new [InlineLocalRefactoring] instance.
  factory(
    SearchEngine searchEngine,
    ResolvedUnitResult resolveResult,
    int offset,
  ) {
    return InlineLocalRefactoringImpl(searchEngine, resolveResult, offset);
  }

  /// Returns the number of references to the variable.
  int get referenceCount;

  /// Returns the name of the variable being inlined.
  String? get variableName;

  /// Return `true` if refactoring is available, possibly without checking all
  /// initial conditions.
  ///
  /// This value may be used to control the visibility of the refactor in the UI
  /// so that it doesn't show up in locations that are obviously not
  /// appropriate. Initial conditions may perform additional checks (and provide
  /// user-friendly messages) for locations where a user might reasonably expect
  /// to see the refactor but it's not valid for a less obvious reason.
  bool isAvailable();
}

/// [Refactoring] to inline an executable element.
abstract class InlineMethodRefactoring implements Refactoring {
  /// Returns a new [InlineMethodRefactoring] instance.
  factory(
    SearchEngine searchEngine,
    ResolvedUnitResult resolveResult,
    int offset, {
    ChangeBuilder? builder,
  }) {
    return InlineMethodRefactoringImpl(
      searchEngine,
      resolveResult,
      offset,
      builder: builder,
    );
  }

  /// The name of the class enclosing the method being inlined.
  /// If not a class member is being inlined, then `null`.
  String? get className;

  /// True if the method being inlined should be removed.
  /// It is an error if this field is `true` and [inlineAll] is `false`.
  set deleteSource(bool deleteSource);

  /// True if all invocations of the method should be inlined, or false if only
  /// the invocation site used to create this refactoring should be inlined.
  set inlineAll(bool inlineAll);

  /// True if the declaration of the method is selected.
  /// So, all references should be inlined.
  bool get isDeclaration;

  /// The name of the method (or function) being inlined.
  String? get methodName;

  /// Return `true` if refactoring is available, possibly without checking all
  /// initial conditions.
  ///
  /// This value may be used to control the visibility of the refactor in the UI
  /// so that it doesn't show up in locations that are obviously not
  /// appropriate. Initial conditions may perform additional checks (and provide
  /// user-friendly messages) for locations where a user might reasonably expect
  /// to see the refactor but it's not valid for a less obvious reason.
  bool isAvailable();
}

/// [Refactoring] to move/rename a file or folder.
abstract class MoveFileRefactoring implements Refactoring {
  /// Returns a new [MoveFileRefactoring] instance.
  factory(
    ResourceProvider resourceProvider,
    RefactoringWorkspace workspace,
    String oldFilePath,
  ) {
    return MoveFileRefactoringImpl(resourceProvider, workspace, oldFilePath);
  }

  /// The new file path to which the given file is being moved.
  set newFile(String newName);
}

/// Abstract interface for all refactorings.
abstract class Refactoring {
  set cancellationToken(CancellationToken token);

  /// Sets whether potential edits (see [potentialEditIds]) should be computed.
  ///
  /// If it is known in advance that potential edits will not be used, setting
  /// this flag will skip the work to locate the identifiers to include in
  /// potential edits.
  set includePotential(bool value);

  /// The ids of source edits that are not known to be valid.
  ///
  /// An edit is not known to be valid if there was insufficient type
  /// information for the server to be able to determine whether or not the code
  /// needs to be modified, such as when a member is being renamed and there is
  /// a reference to a member from an unknown type. This field will be omitted
  /// if the change field is omitted or if there are no potential edits for the
  /// refactoring.
  List<String> get potentialEditIds;

  /// Returns the human readable name of this [Refactoring].
  String get refactoringName;

  /// Checks all conditions - [checkInitialConditions] and
  /// [checkFinalConditions] to decide if refactoring can be performed.
  Future<RefactoringStatus> checkAllConditions();

  /// Validates environment to check if this refactoring can be performed.
  ///
  /// This check may be slow, because many refactorings use search engine.
  Future<RefactoringStatus> checkFinalConditions();

  /// Validates arguments to check if this refactoring can be performed.
  ///
  /// This check should be quick because it is used often as arguments change.
  Future<RefactoringStatus> checkInitialConditions();

  /// Returns the [SourceChange] to apply to perform this refactoring.
  ///
  /// If the optional [builder] is provided, and if this is one of the
  /// refactorings that has been converted to use the builder, it will be used
  /// to build the [SourceChange] so the return value can be ignored.
  ///
  /// The plan is to convert all refactorings to use the builder and to change
  /// the signature of this method to return `void`.
  Future<SourceChange> createChange({ChangeBuilder? builder});
}

/// Information about the workspace refactorings operate it.
class RefactoringWorkspace {
  final Iterable<AnalysisDriver> drivers;
  final SearchEngine searchEngine;

  new(this.drivers, this.searchEngine);

  /// Whether the [element] is defined in a file that is in a context root.
  bool containsElement(Element element) {
    if (element is MockLibraryImportElement) {
      return containsFile(element.libraryFragment.source.fullName);
    }
    var libraryFragment = element.firstFragment.libraryFragment;
    if (libraryFragment == null) {
      return false;
    }
    return containsFile(libraryFragment.source.fullName);
  }

  /// Whether the file with the given [path] is in a context root.
  bool containsFile(String path) {
    return drivers.any((driver) {
      return driver.analysisContext!.contextRoot.isAnalyzed(path);
    });
  }

  /// Returns the drivers that have [path] in a context root.
  Iterable<AnalysisDriver> driversContaining(String path) {
    return drivers.where((driver) {
      return driver.analysisContext!.contextRoot.isAnalyzed(path);
    });
  }
}

/// Abstract [Refactoring] for renaming some element.
abstract class RenameRefactoring implements Refactoring {
  /// Returns the human-readable description of the kind of element being
  /// renamed (such as “class” or “function type alias”).
  String get elementKindName;

  /// Sets the new name for the element.
  set newName(String newName);

  /// Returns the old name of the element being renamed.
  String get oldName;

  /// Validates that the [newName] is a valid identifier and is appropriate for
  /// the type of the element being renamed.
  ///
  /// It does not perform all the checks (such as checking for conflicts with
  /// any existing names in any of the scopes containing the current name), as
  /// many of these checks require search engine. Use [checkFinalConditions] for
  /// this level of checking.
  RefactoringStatus checkNewName();

  /// Returns a new [RenameRefactoring] instance for renaming the [element].
  ///
  /// Returns `null` if there is no support for renaming elements of the given
  /// kind.
  static RenameRefactoring? create(
    RefactoringWorkspace workspace,
    ResolvedUnitResult resolvedUnit,
    Element? element,
  ) {
    if (element == null) {
      return null;
    }
    var session = resolvedUnit.session;
    var sessionHelper = AnalysisSessionHelper(session);
    element = element.baseElement;
    if (element is PropertyAccessorElement) {
      element = element.variable;
    }
    if (element is MockLibraryImportElement) {
      return RenameImportRefactoringImpl(
        workspace,
        sessionHelper,
        resolvedUnit,
        element.import,
      );
    }
    var enclosingElement = element.enclosingElement2;
    if (element is PrefixElement) {
      enclosingElement = element.library;
    }
    if (enclosingElement is LibraryElement) {
      return RenameUnitMemberRefactoringImpl(
        workspace,
        sessionHelper,
        resolvedUnit,
        element,
      );
    }
    if (element is ConstructorElement) {
      return RenameConstructorRefactoringImpl(
        workspace,
        sessionHelper,
        resolvedUnit,
        element,
      );
    }
    if (element is LabelElement) {
      return RenameLabelRefactoringImpl(
        workspace,
        sessionHelper,
        resolvedUnit,
        element,
      );
    }
    if (element is LibraryElement) {
      return RenameLibraryRefactoringImpl(
        workspace,
        sessionHelper,
        resolvedUnit,
        element,
      );
    }
    if (enclosingElement?.thisOrAncestorOfType<InterfaceElement>()
        case var enclosingElement?) {
      if (element case FieldFormalParameterElement(:var field?)) {
        return RenameClassMemberRefactoringImpl(
          workspace,
          sessionHelper,
          enclosingElement,
          field,
        );
      }
    }
    if (element is FormalParameterElement) {
      // A parameter of a function type that is reached through an invocation
      // (for example `f(name: 0)` where `f` has a function type) has no
      // declaration fragment, so it can't be renamed.
      // https://github.com/dart-lang/sdk/issues/53947
      if (element.firstFragment.libraryFragment == null) {
        return null;
      }
      return RenameParameterRefactoringImpl(
        workspace,
        sessionHelper,
        resolvedUnit,
        element,
      );
    }
    if (element is LocalElement) {
      return RenameLocalRefactoringImpl(
        workspace,
        sessionHelper,
        resolvedUnit,
        element,
      );
    }
    if (element is TypeParameterElement) {
      return RenameTypeParameterRefactoringImpl(
        workspace,
        sessionHelper,
        resolvedUnit,
        element,
      );
    }
    if (enclosingElement is InterfaceElement) {
      return RenameClassMemberRefactoringImpl(
        workspace,
        sessionHelper,
        enclosingElement,
        element,
      );
    }
    if (enclosingElement is ExtensionElement) {
      return RenameExtensionMemberRefactoringImpl(
        workspace,
        sessionHelper,
        resolvedUnit,
        enclosingElement,
        element,
      );
    }
    return null;
  }

  /// Returns the best element to rename based on the [node] and [element] (for
  /// example, the class when on the `new` keyword).
  static RenameRefactoringElement? getElementToRename(
    AstNode node,
    Element? element,
  ) {
    if (node
        case SimpleIdentifier(
          parent: Annotation(),
          element: TypeParameterizedElement typeParameterizedElement,
        )
        when element is ConstructorElement) {
      element = typeParameterizedElement;
    }
    if (node is ClassNamePart) {
      node = node.parent!;
    }

    // TODO(scheglov): This is bad code.
    SyntacticEntity? nameNode;
    if (node is AssignedVariablePattern) {
      nameNode = node.name;
    } else if (node is ConstructorDeclaration) {
      nameNode = node;
    } else if (node is ConstructorSelector) {
      nameNode = node;
    } else if (node is DeclaredIdentifier) {
      nameNode = node.name;
    } else if (node is DeclaredVariablePattern) {
      nameNode = node.name;
    } else if (node is DottedName) {
      nameNode = node;
    } else if (node is EnumConstantDeclaration) {
      nameNode = node.name;
    } else if (node is ExtensionDeclaration) {
      nameNode = node.name;
    } else if (node is ExtensionOverride) {
      nameNode = node.name;
    } else if (node is FieldFormalParameter) {
      nameNode = node.name;
    } else if (node is ImportDirective) {
      nameNode = node;
    } else if (node is ImportPrefixReference) {
      nameNode = node;
    } else if (node is InstanceCreationExpression) {
      nameNode = node;
    } else if (node is Label) {
      nameNode = node.name;
    } else if (node is LabelReference) {
      nameNode = node.name;
    } else if (node is LibraryDirective) {
      nameNode = node;
    } else if (node is MethodDeclaration) {
      nameNode = node.name;
    } else if (node is ClassDeclaration) {
      nameNode = node.namePart.typeName;
    } else if (node is EnumDeclaration) {
      nameNode = node.namePart.typeName;
    } else if (node is ExtensionTypeDeclaration) {
      nameNode = node.namePart.typeName;
    } else if (node is FunctionDeclaration) {
      nameNode = node.name;
    } else if (node is MixinDeclaration) {
      nameNode = node.name;
    } else if (node is TypeAlias) {
      nameNode = node.name;
    } else if (node is NamedType) {
      nameNode = node.name;
    } else if (node is NamedArgument) {
      nameNode = node.name;
    } else if (node is PrimaryConstructorName) {
      nameNode = node.name;
    } else if (node is FormalParameter) {
      nameNode = node.name;
    } else if (node is SimpleIdentifier) {
      nameNode = node.token;
    } else if (node is TypeParameter) {
      nameNode = node.name;
    } else if (node is VariableDeclaration) {
      nameNode = node.name;
    }
    if (nameNode == null) {
      return null;
    }
    var offset = nameNode.offset;
    var length = nameNode.length;

    // Use the prefix offset/length when renaming an import directive.
    if (element is MockLibraryImportElement) {
      if (node is ImportDirective) {
        var prefix = node.prefix;
        if (prefix != null) {
          offset = prefix.offset;
          length = prefix.length;
        } else {
          // -1 means the name does not exist yet.
          offset = -1;
          length = 0;
        }
      }
    }

    // Rename the class when on `new` in an instance creation.
    if (node is InstanceCreationExpression) {
      var namedType = node.constructorName.type;
      element = namedType.element;
      offset = namedType.name.offset;
      length = namedType.name.length;
    }

    if (element == null) {
      return null;
    }

    return RenameRefactoringElement(element, offset, length);
  }
}

class RenameRefactoringElement {
  final Element element;
  final int offset;
  final int length;

  new(this.element, this.offset, this.length);
}
