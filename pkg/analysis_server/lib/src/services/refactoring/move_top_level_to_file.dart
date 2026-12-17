// Copyright (c) 2022, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/lsp/constants.dart';
import 'package:analysis_server/src/lsp/error_or.dart';
import 'package:analysis_server/src/services/interactive_forms/interactive_forms.dart';
import 'package:analysis_server/src/services/refactoring/framework/refactoring_producer.dart';
import 'package:analysis_server/src/utilities/extensions/ast.dart';
import 'package:analysis_server/src/utilities/extensions/string.dart';
import 'package:analysis_server/src/utilities/import_analyzer.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/source/line_info.dart';
import 'package:analyzer/source/source_range.dart';
import 'package:analyzer/src/utilities/extensions/element.dart';
import 'package:analyzer_plugin/src/utilities/change_builder/change_builder_dart.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_dart.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';
import 'package:language_server_protocol/protocol_custom_generated.dart'
    hide Element;
import 'package:language_server_protocol/protocol_generated.dart';

/// A refactoring that will move one or more top-level declarations to a
/// different file. The destination file can either be a new file or an existing
/// file.
class MoveTopLevelToFile extends ParameterizedRefactoringProducer {
  /// Return the name used for this command when communicating with the client
  /// (and for analytics).
  static const String commandName = 'dart.refactor.move_top_level_to_file';

  @override
  late String title;

  /// The default path of the file to which the declarations should be moved.
  late String defaultFilePath;

  /// Initialize a newly created refactoring producer to use the given
  /// [context].
  new(super.context);

  @override
  bool get isExperimental => false;

  @override
  CodeActionKind get kind => DartCodeActionKind.refactorMove;

  @override
  List<CommandParameter> get parameters => [
    SaveUriCommandParameter(
      parameterLabel: 'Move to:',
      parameterTitle: 'Select a file to move to',
      actionLabel: 'Move',
      // defaultValue is a String URI.
      defaultValue: refactoringContext.server.pathContext
          .toUri(defaultFilePath)
          .toString(),
      filters: {
        'Dart': ['dart'],
      },
    ),
  ];

  /// Builds the [InteractiveForm] to collect input for this refactor.
  @override
  ErrorOr<InteractiveForm> buildInteractiveForm() {
    var destinationUriField = FormField(
      id: 'destinationUri',
      description: 'Move to file',
      required: true,
      defaultValue: refactoringContext.server.pathContext
          .toUri(defaultFilePath)
          .toString(),
      type: FormFieldTypeFile(type: .Regular, filters: ['dart']),
    );

    var form = createForm([destinationUriField]);

    return success(form);
  }

  @override
  Future<ComputeStatus> compute(
    List<Object?> commandArguments,
    ChangeBuilder builder,
  ) async {
    var members = _membersToMove();
    if (members == null) {
      return ComputeStatusFailure();
    }
    _initializeFromMembers(members);
    var pathContext = refactoringContext.server.resourceProvider.pathContext;
    var sourcePath = members.containingFile;
    // Fields are validated as part of resolve(). We'll keep showing the
    // form inputs until all the fields have valid answers.
    var destinationUri = Uri.parse(commandArguments[0] as String);
    var destinationFilePath = pathContext.fromUri(destinationUri);

    var (destinationLibrary, destinationImportUri) =
        await _destinationImportInfo(destinationFilePath);
    if (destinationImportUri == null) {
      return ComputeStatusFailure();
    }
    var destinationFile = session.resourceProvider.getFile(destinationFilePath);
    var destinationExists = destinationFile.exists;
    var isSameLibraryMove = destinationImportUri == libraryResult.element.uri;
    var insertOffset = 0;
    var insertLeadingNewline = false;
    String? fileHeader;
    if (!destinationExists) {
      var headerTokens = unitResult.unit.fileHeader;
      if (headerTokens.isNotEmpty) {
        var offset = headerTokens.first.offset;
        var end = headerTokens.last.end;
        fileHeader = utils.getText(offset, end - offset);
      }
    } else {
      // If the file exists, insert at the end because there may be directives
      // at the start.
      insertOffset = destinationFile.lengthSync;
      insertLeadingNewline = true;
    }

    var lineInfo = unitResult.lineInfo;
    var ranges = members.groups
        .map(
          (group) => group.sourceRange(lineInfo, includePreceedingLine: false),
        )
        .toList();
    var analyzer = ImportAnalyzer(libraryResult, sourcePath, ranges);

    // Split the source library's exported names into those that are moving and
    // those that stay so files that export the source library can be updated.
    // Names are only removed if nothing else keeps exporting them
    // (for ex. an staying declaration with the same name).
    var movingExportNames = <String>{};
    var removedExportNames = <String>{};
    var exportingUnits = <ResolvedUnitResult>[];
    if (!isSameLibraryMove) {
      var stayingExportNames = <String>{};
      for (var element
          in libraryResult.element.exportNamespace.definedNames2.values) {
        if (element.name case var name? when name.isNotEmpty) {
          var isMoving = analyzer.movingDeclarations.contains(
            element.nonSynthetic,
          );
          if (isMoving) {
            movingExportNames.add(name);
          } else {
            stayingExportNames.add(name);
          }
        }
      }
      removedExportNames = movingExportNames.difference(stayingExportNames);

      if (movingExportNames.isNotEmpty) {
        var resolved = await _findExportingUnits();
        if (resolved == null) {
          return ComputeStatusFailure();
        }
        exportingUnits = resolved;
      }
    }

    // Group referenced declarations by library for import analysis.
    var elementsByReferencingLibrary = <LibraryElement, Set<Element>>{};
    for (var element in analyzer.movingDeclarations) {
      var matches = await searchEngine.searchReferences(element);
      for (var match in matches) {
        if (match.isResolved) {
          elementsByReferencingLibrary
              .putIfAbsent(match.libraryElement, () => {})
              .add(element);
        }
      }
    }

    // References in the source library are handled separately below.
    elementsByReferencingLibrary.remove(libraryResult.element);
    // The destination library shouldn't import itself.
    elementsByReferencingLibrary.removeWhere(
      (library, _) => library.uri == destinationImportUri,
    );

    // Resolve each library once to find imports for moved declarations.
    var prefixesByReferencingLibrary = <LibraryElement, Set<String>>{};
    for (var entry in elementsByReferencingLibrary.entries) {
      var referencingLibrary = entry.key;
      var resolvedLibrary = await session.getResolvedLibraryByElement(
        referencingLibrary,
      );
      if (resolvedLibrary is! ResolvedLibraryResult) {
        return ComputeStatusFailure();
      }
      var referenceAnalyzer = ImportAnalyzer.referencesIn(resolvedLibrary);
      var prefixes = <String>{};
      for (var element in entry.value) {
        for (var import in referenceAnalyzer.importsUsedToReference(element)) {
          // Libraries that access a moved declaration through a re-exporting
          // barrel don't need an import added.
          if (import.importedLibrary?.uri != libraryResult.element.uri) {
            continue;
          }
          prefixes.add(import.prefix?.element.name ?? '');
        }
      }
      if (prefixes.isNotEmpty) {
        prefixesByReferencingLibrary[referencingLibrary] = prefixes;
      }
    }

    await builder.addDartFileEdit(destinationFilePath, (builder) {
      // TODO(dantup): Ensure the range inserted and deleted match (allowing for
      //  whitespace), including handling of leading/trailing comments etc.
      if (fileHeader != null) {
        builder.fileHeader = fileHeader + utils.endOfLine;
      }
      builder.addInsertion(insertOffset, (builder) {
        if (insertLeadingNewline) {
          builder.writeln();
        }
        for (var i = 0; i < members.groups.length; i++) {
          var group = members.groups[i];
          var sourceRange = group.sourceRange(
            lineInfo,
            includePreceedingLine: i > 0,
          );
          builder.write(utils.getRangeText(sourceRange));
        }
      });
      if (!isSameLibraryMove &&
          analyzer.hasMovingReferenceToStayingDeclaration) {
        builder.importLibrary(libraryResult.element.uri);
      }
      _addImportsForMovingDeclarations(builder, analyzer);
    });
    await builder.addDartFileEdit(sourcePath, (builder) {
      if (!isSameLibraryMove &&
          analyzer.hasStayingReferenceToMovingDeclaration) {
        builder.importLibrary(destinationImportUri);
      }
      for (var group in members.groups) {
        var sourceRange = group.sourceRange(
          lineInfo,
          includePreceedingLine: true,
        );
        builder.addDeletion(sourceRange);
      }
    });

    // Update exports in each unit that exported the source.
    var destinationHasExportedNames =
        destinationLibrary?.exportNamespace.definedNames2.isNotEmpty ?? false;
    for (var unit in exportingUnits) {
      await _updateExportsInUnit(
        builder,
        unit,
        destinationUri: destinationImportUri,
        destinationHasExportedNames: destinationHasExportedNames,
        movingNames: movingExportNames,
        removedNames: removedExportNames,
      );
    }
    for (var entry in prefixesByReferencingLibrary.entries) {
      await builder.addDartFileEdit(entry.key.firstFragment.source.fullName, (
        builder,
      ) {
        for (var prefix in entry.value) {
          builder.importLibrary(destinationImportUri, prefix: prefix);
        }
      });
    }

    return ComputeStatusSuccess();
  }

  @override
  bool isAvailable() {
    if (supportsFileCreation) {
      var members = _membersToMove();
      if (members != null) {
        _initializeFromMembers(members);
        return true;
      }
    }
    return false;
  }

  /// Use the [builder] to add the imports that need to be added to the library
  /// to which the code is being moved based on the information in the import
  /// [analyzer].
  void _addImportsForMovingDeclarations(
    DartFileEditBuilder builder,
    ImportAnalyzer analyzer,
  ) {
    for (var entry in analyzer.movingReferences.entries) {
      var element = entry.key;
      var imports = entry.value;
      for (var import in imports) {
        var library = import.importedLibrary;
        if (library == null || library.isDartCore) {
          continue;
        }
        var hasShowCombinator = import.showCombinators.isNotEmpty;
        builder.importLibrary(
          library.uri,
          prefix: import.prefix?.element.name,
          showName: element.name,
          useShow: hasShowCombinator,
        );
      }
    }
  }

  /// Return the library and URI to import for declarations in the file at
  /// [filePath], or `null` if it can't be determined.
  ///
  /// If [filePath] is a part, this will be the URI of its library.
  Future<(LibraryElement?, Uri?)> _destinationImportInfo(
    String filePath,
  ) async {
    var unit = await session.getUnitElement(filePath);
    var library = unit is UnitElementResult ? unit.fragment.element : null;
    var uri = unit is UnitElementResult
        ? unit.fragment.element.uri
        : session.uriConverter.pathToUri(filePath);
    return (library, uri);
  }

  /// Finds and resolves compilation units in other libraries that export the
  /// source library.
  ///
  /// Returns `null` if any unit fails to resolve.
  Future<List<ResolvedUnitResult>?> _findExportingUnits() async {
    var sourceLibrary = libraryResult.element;
    var matches = await searchEngine.searchLibraryFragmentReferences(
      sourceLibrary.firstFragment,
    );
    var units = <ResolvedUnitResult>[];
    var seenPaths = <String>{};
    for (var match in matches) {
      var fragment = match.libraryFragment;
      var path = fragment.source.fullName;
      if (!seenPaths.add(path) ||
          !refactoringContext.workspace.containsFile(path)) {
        continue;
      }
      // A file can have multiple references, but only needs resolving once.
      var exportsSourceLibrary = fragment.libraryExports.any(
        (export) => export.exportedLibrary?.uri == sourceLibrary.uri,
      );
      if (!exportsSourceLibrary) {
        continue;
      }
      var unit = await fragment.element.session.getResolvedUnit(path);
      if (unit is! ResolvedUnitResult) {
        return null;
      }
      units.add(unit);
    }
    return units;
  }

  /// Initialize the [title] and [defaultFilePath] based on the [members] being
  /// moved.
  void _initializeFromMembers(_MembersToMove members) {
    title = members.title;
    var sourcePath = members.containingFile;
    var context = session.resourceProvider.pathContext;
    defaultFilePath = context.join(
      context.dirname(sourcePath),
      members.defaultFileName,
    );
  }

  /// Return a description of the member to be moved.
  _MembersToMove? _membersToMove() {
    var unitPath = unitResult.path;
    var selectedNodes = _selectedNodes();
    if (selectedNodes == null) {
      return null;
    }
    var multipleSelected = selectedNodes.length > 1;
    bool validSelection(Token? token) {
      return multipleSelected || selectionIsInToken(token);
    }

    var candidateMembers = <CompilationUnitMember, String?>{};
    for (var node in selectedNodes) {
      Token? nameToken;
      switch (node) {
        case ClassDeclaration():
          nameToken = node.namePart.typeName;
          if (!validSelection(nameToken)) {
            return null;
          }
        case EnumDeclaration():
          nameToken = node.namePart.typeName;
          if (!validSelection(nameToken)) {
            return null;
          }
        case ExtensionDeclaration():
          nameToken = node.name;
          if (!validSelection(nameToken)) {
            return null;
          }
        case ExtensionTypeDeclaration():
          nameToken = node.namePart.typeName;
          if (!validSelection(nameToken)) {
            return null;
          }
        case FunctionDeclaration():
          nameToken = node.name;
          if (!validSelection(nameToken)) {
            return null;
          }
        case MixinDeclaration():
          nameToken = node.name;
          if (!validSelection(nameToken)) {
            return null;
          }
        case TopLevelVariableDeclaration():
          if (node.variables.variables.length == 1) {
            nameToken = node.variables.variables.first.name;
          }
        // No check for selection.
        case TypeAlias():
          nameToken = node.name;
          if (!validSelection(nameToken)) {
            return null;
          }
        default:
          return null;
      }
      candidateMembers[node] = nameToken?.lexeme;
    }

    var index = _SealedSubclassIndex(
      unitResult.unit,
      candidateElements: candidateMembers.keys
          .map((member) => member.declaredFragment?.element)
          .nonNulls
          .toSet(),
    );

    if (index.hasInvalidCandidateSet) {
      return null;
    }

    // Include any direct subclasses of any sealed candidate.
    for (var sub in index.findSubclassesOfSealedRecursively(
      candidateMembers.keys.toSet(),
    )) {
      candidateMembers[sub] ??= switch (sub) {
        ClassDeclaration() => sub.namePart.typeName.lexeme,
        EnumDeclaration() => sub.namePart.typeName.lexeme,
        MixinDeclaration() => sub.name.lexeme,
        _ => null,
      };
    }

    // Ensure there aren't any subclasses of sealed items in other parts of this
    // library that could result in invalid code.
    //
    // Technically we could allow this is moving to another part of the same
    // library but at this point we don't know the destination.
    if (_otherPartsContainDirectSubclassesOfSealedCandidates(
      candidateMembers.keys,
    )) {
      return null;
    }

    return _MembersToMove(unitPath, [
      _MemberGroup(
        candidateMembers.entries
            .map((entry) => _Member(entry.key, entry.value))
            .toList(),
      ),
    ]);
  }

  /// Checks whether any part files in [libraryResult] that aren't the source
  /// file contain direct subclasses of any sealed [candidates].
  bool _otherPartsContainDirectSubclassesOfSealedCandidates(
    Iterable<CompilationUnitMember> candidates,
  ) {
    return libraryResult.units
        // Exclude the source file.
        .where((unit) => unit != unitResult)
        // All sealed superclasses.
        .expand((unit) => unit.unit.declarations)
        .expand((declaration) => declaration.sealedSuperclassElements)
        // Check if any of them are in the source file.
        .map((element) => element.enclosingElement2)
        .contains(unitResult.unit.declaredFragment?.element);
  }

  /// Return a list containing the top-level declarations that are selected, or
  /// `null` if there are no such nodes.
  List<CompilationUnitMember>? _selectedNodes() {
    var selection = this.selection;
    if (selection == null) {
      return null;
    }
    var node = selection.coveringNode;
    if (node is CompilationUnit) {
      var nodes = selection.nodesInRange();
      if (nodes.isNotEmpty &&
          !nodes.any((element) => element is! CompilationUnitMember)) {
        return nodes.cast<CompilationUnitMember>();
      }
      return null;
    } else if (node is VariableDeclaration) {
      var declaration = node.parent?.parent;
      if (declaration is TopLevelVariableDeclaration &&
          declaration.variables.variables.length == 1 &&
          selectionIsInToken(node.name)) {
        return [declaration];
      }
    } else if (node is CompilationUnitMember) {
      return [node];
    } else if (node is ClassNamePart) {
      return [node.parent as CompilationUnitMember];
    }
    return null;
  }

  /// Update `export` directives referencing the source library in [unit].
  Future<void> _updateExportsInUnit(
    ChangeBuilder builder,
    ResolvedUnitResult unit, {
    required Uri destinationUri,
    required bool destinationHasExportedNames,
    required Set<String> movingNames,
    required Set<String> removedNames,
  }) async {
    var sourceUri = libraryResult.element.uri;
    var allExports = unit.unit.directives.whereType<ExportDirective>().toList();
    var sourceExports = [
      for (var directive in allExports)
        if (directive.configurations.isEmpty &&
            directive.referencedLibrary?.uri == sourceUri)
          directive,
    ];
    if (sourceExports.isEmpty) {
      return;
    }

    // Collect moved names exported through this file and check whether every
    // export exposing them uses an explicit `show` combinator.
    var exportedMovedNames = <String>{};
    var allHaveShow = true;
    for (var directive in sourceExports) {
      var export = directive.libraryExport!;
      var visible = export.visibleNamesFrom(movingNames);
      if (visible.isNotEmpty) {
        exportedMovedNames.addAll(visible);
        if (!export.hasShowCombinator) {
          allHaveShow = false;
        }
      }
    }

    // Export moved names from the destination unless this file is the
    // destination itself or already exports it unconditionally without
    // combinators.
    var alreadyExportsDestination = allExports.any(
      (directive) =>
          directive.configurations.isEmpty &&
          directive.combinators.isEmpty &&
          directive.referencedLibrary?.uri == destinationUri,
    );
    var needsDestinationExport =
        exportedMovedNames.isNotEmpty &&
        unit.libraryElement.uri != destinationUri &&
        !alreadyExportsDestination;
    var needsCombinatorUpdate =
        removedNames.isNotEmpty &&
        sourceExports.any(
          (directive) =>
              directive.libraryExport!.combinatorIncludesAnyName(removedNames),
        );
    if (!needsDestinationExport && !needsCombinatorUpdate) {
      return;
    }

    // Restrict the destination export with `show` to avoid leaking unrelated
    // symbols in an existing destination, exposing previously hidden moved
    // names, or widening a `show`-only barrel.
    var useShow =
        destinationHasExportedNames ||
        exportedMovedNames.length < movingNames.length ||
        allHaveShow;
    await builder.addDartFileEdit(unit.path, (builder) {
      if (needsCombinatorUpdate) {
        var dartBuilder = builder as DartFileEditBuilderImpl;
        for (var directive in sourceExports) {
          dartBuilder.removeNamesFromCombinators(directive, removedNames);
        }
      }
      if (needsDestinationExport) {
        for (var name in exportedMovedNames) {
          builder.exportLibrary(
            destinationUri,
            showName: name,
            useShow: useShow,
          );
        }
      }
    });
  }
}

/// Information about a member to be moved.
class _Member {
  /// The member to be moved.
  final CompilationUnitMember member;

  /// The name of the member, or `null` if the member doesn't have a name, such
  /// as an unnamed extension or a variable declaration with multiple variables.
  final String? name;

  /// Initialize a newly created instance representing the [member] with the
  /// given [name].
  new(this.member, this.name);
}

/// Information about a contiguous group of members to be moved.
class _MemberGroup {
  /// The contiguous members to be moved.
  final List<_Member> members;

  /// Initialize a newly created instance representing a group of contiguous
  /// [members].
  new(this.members);

  /// Return the member representing the [declaration].
  _Member? memberFor(CompilationUnitMember declaration) {
    for (var member in members) {
      if (member.member == declaration) {
        return member;
      }
    }
    return null;
  }

  /// Return the source range that includes all of the members in this group.
  SourceRange sourceRange(
    LineInfo lineInfo, {
    required bool includePreceedingLine,
  }) {
    var firstMember = members.first.member;
    var start = firstMember.offset;
    if (includePreceedingLine) {
      var startLine = lineInfo.getLocation(start).lineNumber;
      var previous = firstMember.beginToken.previous;
      if (previous != null) {
        var previousLine = lineInfo.getLocation(previous.offset).lineNumber;
        if (previousLine + 1 < startLine) {
          start = lineInfo.getOffsetOfLine(previousLine);
        }
      }
    }

    var lastMember = members.last.member;
    var end = lastMember.end;
    var endLine = lineInfo.getLocation(end).lineNumber;
    var nextToken = lastMember.endToken.next!;
    if (nextToken.isEof) {
      end = nextToken.offset;
    } else {
      var nextLine = lineInfo.getLocation(nextToken.offset).lineNumber;
      if (endLine < nextLine - 1) {
        end = lineInfo.getOffsetOfLine(endLine);
      }
    }
    return range.startOffsetEndOffset(start, end);
  }
}

/// Information about the members to be moved.
class _MembersToMove {
  /// The absolute and normalized path of the file containing the members.
  final String containingFile;

  /// The members to be moved, in groups of contiguous members.
  final List<_MemberGroup> groups;

  /// Initialize a newly created instance representing [groups].
  new(this.containingFile, this.groups);

  /// Return the name that should be used for the file to which the members will
  /// be moved.
  String get defaultFileName {
    if (groups.isEmpty) {
      return 'newFile.dart';
    }
    var name = groups[0].members[0].name;
    if (name == null) {
      return 'newFile.dart';
    }
    return name.toFileName;
  }

  /// Return `true` if there are no members to be moved.
  bool get isEmpty => groups.isEmpty;

  /// Return the title to be used for the refactoring.
  String get title {
    var count = 0;
    for (var group in groups) {
      for (var member in group.members) {
        var node = member.member;
        if (node is TopLevelVariableDeclaration) {
          count += node.variables.variables.length;
        } else {
          count++;
        }
      }
    }
    if (count == 1) {
      return "Move '${groups[0].members[0].name}' to file";
    }
    return 'Move $count declarations to file';
  }
}

/// A helper to for matching sealed classes to their subclasses.
class _SealedSubclassIndex {
  final CompilationUnit unit;

  /// The set of initial candidate elements.
  final Set<Element> candidateElements;

  /// A map of sealed named classes/mixin elements to a set of their subclasses.
  final Map<Element, Set<CompilationUnitMember>> sealedTypeSubclasses = {};

  /// Whether or not the candidate set is invalid.
  ///
  /// It's valid to select a sealed class/mixin with or without it's subclasses
  /// because they will be moved automatically.
  ///
  /// It's not valid to select subclasses of sealed class/mixins as we won't
  /// expand the candidate set upwards.
  ///
  /// When the candidate set is invalid, other results produced by this class
  /// may be incomplete.
  bool hasInvalidCandidateSet = false;

  new(this.unit, {required this.candidateElements}) {
    var isCandidate = candidateElements.contains;

    // Index the declaration against each of its direct superclasses.
    for (var declaration in unit.declarations) {
      for (var superElement in declaration.sealedSuperclassElements) {
        sealedTypeSubclasses
            .putIfAbsent(superElement, () => {})
            .add(declaration);

        // If this declaration is a candidate but it's sealed super is not,
        // we have an invalid selection.
        if (isCandidate(declaration.declaredFragment?.element) &&
            !isCandidate(superElement)) {
          hasInvalidCandidateSet = true;
          return;
        }
      }
    }
  }

  /// Returns a set of that includes [members] and for each member that is
  /// sealed, it's direct subclasses.
  ///
  /// If any subclass is itself sealed, recursively includes it's direct
  /// subclasses.
  Set<CompilationUnitMember> findSubclassesOfSealedRecursively(
    Set<CompilationUnitMember> members,
  ) {
    return {
      ...members,
      ...members.whereType<CompilationUnitMember>().expand(
        (member) => findSubclassesOfSealedRecursively(
          sealedTypeSubclasses[member.declaredFragment?.element] ?? const {},
        ),
      ),
    };
  }
}

extension on CompilationUnitMember {
  /// Gets all sealed [ClassElement]s that are superclasses of this member.
  Iterable<ClassElement> get sealedSuperclassElements {
    return superclasses
        .map((type) => type?.element)
        .whereType<ClassElement>()
        .where((element) => element.isSealed);
  }

  /// Gets all [NamedType]s that are superclasses of this member.
  List<NamedType?> get superclasses {
    if (this is ClassDeclaration) {
      var extendsType = extendsClause?.superclass;
      var implementsTypes = implementsClause?.interfaces;
      var mixesInTypes = withClause?.mixinTypes;

      return [?extendsType, ...?implementsTypes, ...?mixesInTypes];
    } else if (this is EnumDeclaration) {
      var implementsTypes = implementsClause?.interfaces;
      var mixesInTypes = withClause?.mixinTypes;

      return [...?implementsTypes, ...?mixesInTypes];
    } else if (this is MixinDeclaration) {
      var interfaceTypes = implementsClause?.interfaces;
      var constraintTypes = onClause?.superclassConstraints;

      return [...?interfaceTypes, ...?constraintTypes];
    }

    return const [];
  }
}

extension on LibraryExport {
  /// Whether this export has a `show` combinator.
  bool get hasShowCombinator {
    return combinators.any((combinator) => combinator is ShowElementCombinator);
  }

  /// Whether any `show` or `hide` combinator on this export lists one of
  /// [names].
  bool combinatorIncludesAnyName(Set<String> names) {
    return combinators.any(
      (combinator) => switch (combinator) {
        ShowElementCombinator(:var shownNames) => shownNames.any(
          names.contains,
        ),
        HideElementCombinator(:var hiddenNames) => hiddenNames.any(
          names.contains,
        ),
      },
    );
  }

  /// Returns the subset of [names] that this export makes visible after
  /// applying its combinators in order.
  Set<String> visibleNamesFrom(Set<String> names) {
    var visible = names.toSet();
    for (var combinator in combinators) {
      switch (combinator) {
        case ShowElementCombinator(:var shownNames):
          visible.retainAll(shownNames);
        case HideElementCombinator(:var hiddenNames):
          visible.removeAll(hiddenNames);
      }
    }
    return visible;
  }
}
