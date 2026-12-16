// Copyright (c) 2020, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io' show File;
import 'dart:typed_data' show Uint8List;

import 'package:_fe_analyzer_shared/src/parser/class_member_parser.dart'
    show ClassMemberParser;
import 'package:_fe_analyzer_shared/src/parser/declaration_kind.dart'
    show DeclarationKind;
import 'package:_fe_analyzer_shared/src/parser/experimental_features.dart'
    show
        ExperimentalFeatures,
        ExperimentalFeaturesExtension,
        DefaultExperimentalFeatures;
import 'package:_fe_analyzer_shared/src/parser/identifier_context.dart';
import 'package:_fe_analyzer_shared/src/parser/listener.dart';
import 'package:_fe_analyzer_shared/src/scanner/abstract_scanner.dart'
    show ScannerConfiguration;
import 'package:_fe_analyzer_shared/src/scanner/scanner.dart'
    show ErrorToken, LanguageVersionToken, Scanner;
import 'package:_fe_analyzer_shared/src/scanner/token.dart' show Token;
import 'package:_fe_analyzer_shared/src/scanner/utf8_bytes_scanner.dart'
    show Utf8BytesScanner;
import 'package:front_end/src/codes/diagnostic.dart' as diag;
import 'package:kernel/ast.dart' show Version;

import '../api_prototype/experimental_flags.dart'
    show ExperimentalFeaturesFromVersion;
import '../base/messages.dart' show Message;

abstract class _Chunk {
  late int originalPosition;

  List<_MetadataChunk>? metadata;

  void _printNormalHeaderWithMetadata(
    StringBuffer sb,
    bool extraLine,
    String indent,
  ) {
    if (sb.isNotEmpty) {
      sb.write("\n");
      if (extraLine) sb.write("\n");
    }
    printMetadata(sb, indent);
    sb.write(indent);
  }

  int get charOffset;

  // Coverage-ignore(suite): Not run.
  String toText() {
    StringBuffer sb = new StringBuffer();
    printOn(sb);
    return sb.toString();
  }

  void printOn(StringBuffer sb, {String indent = "", bool extraLine = true});

  void printMetadata(StringBuffer sb, String indent) {
    if (metadata != null) {
      for (_MetadataChunk m in metadata!) {
        m.printMetadataOn(sb, indent);
      }
    }
  }

  /// Merge and sort this chunk internally (e.g. a class might merge and sort
  /// its members).
  /// The provided [sb] should be clean and be thought of as dirty after this
  /// call.
  void internalMergeAndSort(StringBuffer sb);

  /// Prints tokens from [fromToken] to [toToken] into [sb].
  ///
  /// Adds space as "normal" given the tokens start and end.
  ///
  /// If [skipContentOnEndGroupUntilToToken] is true, upon meeting a token that
  /// has an endGroup where the endGroup is [toToken] the Tokens between that
  /// and [toToken] is skipped, i.e. it jumps directly to [toToken].
  void printTokenRange(
    Token fromToken,
    Token toToken,
    StringBuffer sb, {
    bool skipContentOnEndGroupUntilToToken = false,
    bool includeToToken = true,
  }) {
    int endOfLast = fromToken.end;
    Token token = fromToken;
    Token afterEnd = toToken;
    if (includeToToken) afterEnd = toToken.next!;
    bool nextTokenIsEndGroup = false;
    while (token != afterEnd) {
      if (token.offset > endOfLast && !nextTokenIsEndGroup) {
        sb.write(" ");
      }

      sb.write(token.lexeme);
      endOfLast = token.end;
      if (skipContentOnEndGroupUntilToToken &&
          token.endGroup != null &&
          token.endGroup == toToken) {
        token = token.endGroup!;
        nextTokenIsEndGroup = true;
      } else {
        token = token.next!;
        nextTokenIsEndGroup = false;
      }
    }
  }
}

class _LanguageVersionChunk extends _Chunk {
  @override
  final int charOffset;
  final int major;
  final int minor;

  new({required this.charOffset, required this.major, required this.minor});

  @override
  void printOn(StringBuffer sb, {String indent = "", bool extraLine = true}) {
    _printNormalHeaderWithMetadata(sb, extraLine, indent);
    sb.write("// @dart = ${major}.${minor}");
  }

  @override
  void internalMergeAndSort(StringBuffer sb) {
    // Cannot be sorted.
    assert(sb.isEmpty);
  }
}

abstract class _TokenChunk extends _Chunk {
  final Token startToken;
  final Token endToken;

  new(this.startToken, this.endToken);

  @override
  int get charOffset => startToken.charOffset;

  void _printOnWithoutHeaderAndMetadata(StringBuffer sb) {
    printTokenRange(startToken, endToken, sb);
  }

  @override
  void printOn(StringBuffer sb, {String indent = "", bool extraLine = true}) {
    _printNormalHeaderWithMetadata(sb, extraLine, indent);
    _printOnWithoutHeaderAndMetadata(sb);
  }

  @override
  void internalMergeAndSort(StringBuffer sb) {
    // Generally cannot be sorted.
    assert(sb.isEmpty);
  }
}

abstract class _SortableChunk extends _TokenChunk {
  new(Token startToken, Token endToken) : super(startToken, endToken);
}

class _ImportExportChunk extends _Chunk {
  @override
  final int charOffset;
  final List<_SingleImportExportChunk> content;

  new({
    required this.charOffset,
    required this.content,
    required int originalPosition,
  }) {
    this.originalPosition = originalPosition;
  }

  @override
  void printOn(StringBuffer sb, {String indent = "", bool extraLine = true}) {
    if (sb.isNotEmpty) {
      sb.write("\n");
    }

    for (int i = 0; i < content.length; i++) {
      _SingleImportExportChunk chunk = content[i];
      chunk.printOn(
        sb,
        indent: indent,
        // add extra space if there's metadata
        extraLine: chunk.metadata != null,
      );
    }
  }

  @override
  void internalMergeAndSort(StringBuffer sb) {
    assert(sb.isEmpty);
    _sortChunks(content);
  }
}

abstract class _SingleImportExportChunk extends _SortableChunk {
  final Token? firstShowOrHide;
  final List<_NamespaceCombinator>? combinators;
  String? sortedShowAndHide;

  new(Token startToken, Token endToken, this.firstShowOrHide, this.combinators)
    : super(startToken, endToken);

  @override
  void internalMergeAndSort(StringBuffer sb) {
    assert(sb.isEmpty);
    if (firstShowOrHide == null) return;
    for (int i = 0; i < combinators!.length; i++) {
      sb.write(" ");
      _NamespaceCombinator combinator = combinators![i];
      sb.write(combinator.isShow ? "show " : "hide ");
      List<String> sorted = combinator.names.toList()..sort();
      sb.writeAll(sorted, ", ");
    }
    sb.write(";");
    sortedShowAndHide = sb.toString();
  }

  @override
  void _printOnWithoutHeaderAndMetadata(StringBuffer sb) {
    if (sortedShowAndHide == null) {
      return super._printOnWithoutHeaderAndMetadata(sb);
    }
    printTokenRange(startToken, firstShowOrHide!, sb, includeToToken: false);
    sb.write(sortedShowAndHide);
  }
}

class _ImportChunk extends _SingleImportExportChunk {
  new(
    Token startToken,
    Token endToken,
    Token? firstShowOrHide,
    List<_NamespaceCombinator>? combinators,
  ) : super(startToken, endToken, firstShowOrHide, combinators);
}

class _ExportChunk extends _SingleImportExportChunk {
  new(
    Token startToken,
    Token endToken,
    Token? firstShowOrHide,
    List<_NamespaceCombinator>? combinators,
  ) : super(startToken, endToken, firstShowOrHide, combinators);
}

class _NamespaceCombinator {
  final bool isShow;
  final Set<String> names;

  new hide(List<String> names) : isShow = false, names = names.toSet();

  new show(List<String> names) : isShow = true, names = names.toSet();
}

class _LibraryNameChunk extends _TokenChunk {
  new(Token startToken, Token endToken) : super(startToken, endToken);
}

class _PartChunk extends _TokenChunk {
  new(Token startToken, Token endToken) : super(startToken, endToken);
}

class _PartOfChunk extends _TokenChunk {
  new(Token startToken, Token endToken) : super(startToken, endToken);
}

abstract class _ClassChunk extends _SortableChunk {
  List<_Chunk> content = <_Chunk>[];
  Token? headerEnd;
  Token? footerStart;

  new(Token startToken, Token endToken) : super(startToken, endToken);

  @override
  void printOn(StringBuffer sb, {String indent = "", bool extraLine = true}) {
    _printNormalHeaderWithMetadata(sb, extraLine, indent);

    // Header.
    printTokenRange(startToken, headerEnd!, sb);

    // Content.
    for (int i = 0; i < content.length; i++) {
      _Chunk chunk = content[i];
      chunk.printOn(sb, indent: "  $indent", extraLine: false);
    }

    // Footer.
    if (footerStart != null) {
      if (content.isNotEmpty) {
        sb.write("\n");
      }
      sb.write(indent);

      printTokenRange(footerStart!, endToken, sb);
    }
  }

  @override
  void internalMergeAndSort(StringBuffer sb) {
    assert(sb.isEmpty);
    content = _mergeAndSort(content);
  }
}

class _ClassDeclarationChunk extends _ClassChunk {
  new(Token startToken, Token endToken) : super(startToken, endToken);
}

class _MixinDeclarationChunk extends _ClassChunk {
  new(Token startToken, Token endToken) : super(startToken, endToken);
}

class _ExtensionDeclarationChunk extends _ClassChunk {
  new(Token startToken, Token endToken) : super(startToken, endToken);
}

class _ExtensionTypeDeclarationChunk extends _ClassChunk {
  new(Token startToken, Token endToken) : super(startToken, endToken);
}

class _NamedMixinApplicationChunk extends _ClassChunk {
  new(Token startToken, Token endToken) : super(startToken, endToken);
}

abstract class _ProcedureEtcChunk extends _SortableChunk {
  new(Token startToken, Token endToken) : super(startToken, endToken);

  @override
  void _printOnWithoutHeaderAndMetadata(StringBuffer sb) {
    printTokenRange(
      startToken,
      endToken,
      sb,
      skipContentOnEndGroupUntilToToken: true,
    );
  }
}

class _PrimaryConstructorBodyChunk extends _ProcedureEtcChunk {
  new(Token startToken, Token endToken) : super(startToken, endToken);
}

class _ClassMethodChunk extends _ProcedureEtcChunk {
  new(Token startToken, Token endToken) : super(startToken, endToken);
}

class _TopLevelMethodChunk extends _ProcedureEtcChunk {
  new(Token startToken, Token endToken) : super(startToken, endToken);
}

class _ClassFactoryMethodChunk extends _ProcedureEtcChunk {
  new(Token startToken, Token endToken) : super(startToken, endToken);
}

class _ClassFieldsChunk extends _ProcedureEtcChunk {
  new(Token startToken, Token endToken) : super(startToken, endToken);
}

class _TopLevelFieldsChunk extends _ProcedureEtcChunk {
  new(Token startToken, Token endToken) : super(startToken, endToken);
}

class _FunctionTypeAliasChunk extends _ProcedureEtcChunk {
  new(Token startToken, Token endToken) : super(startToken, endToken);
}

class _EnumChunk extends _SortableChunk {
  new(Token startToken, Token endToken) : super(startToken, endToken);
}

class _MetadataChunk extends _TokenChunk {
  new(Token startToken, Token endToken) : super(startToken, endToken);

  void printMetadataOn(StringBuffer sb, String indent) {
    sb.write(indent);
    printTokenRange(startToken, endToken, sb);
    sb.write("\n");
  }
}

// Coverage-ignore(suite): Not run.
class _ScriptTagChunk extends _TokenChunk {
  new(Token token) : super(token, token);
}

// Coverage-ignore(suite): Not run.
class _UnknownChunk extends _TokenChunk {
  new(Token startToken, Token endToken) : super(startToken, endToken);
}

// Coverage-ignore(suite): Not run.
class _RecoveredImportChunk extends _TokenChunk {
  new(Token startToken, Token endToken) : super(startToken, endToken);
}

class _UnknownTokenBuilder {
  Token? start;
  Token? interimEnd;
}

class BoxedInt {
  int value;
  new(this.value);
}

// TODO(jensj): Better support for not caring about preexisting spaces, e.g.
//              "foo(int a, int b)" will be different from "foo(int a,int b)".
// TODO(jensj): Specify scanner settings to match that of the compiler.
// TODO(jensj): Canonicalize show/hides on imports/exports. E.g.
//              "show A hide B" could just be "show A".
//              "show A show B" could just be "show A, B".
//              "show A, B, C hide A show A" would be empty.

String? textualOutline(
  Uint8List rawBytes,
  ScannerConfiguration configuration, {
  bool throwOnUnexpected = false,
  bool performModelling = false,
  bool returnNullOnError = true,
  required ExperimentalFeatures experimentalFeatures,
  TextualOutlineInfoForTesting? infoForTesting,
}) {
  List<_Chunk> parsedChunks = <_Chunk>[];

  BoxedInt originalPosition = new BoxedInt(0);

  Utf8BytesScanner scanner = new Utf8BytesScanner(
    rawBytes,
    includeComments: false,
    configuration: configuration,
    languageVersionChanged:
        (Scanner scanner, LanguageVersionToken languageVersionToken) {
          Version languageVersion = new Version(
            languageVersionToken.major,
            languageVersionToken.minor,
          );
          experimentalFeatures = new ExperimentalFeaturesFromVersion(
            languageVersion,
          );
          parsedChunks.add(
            new _LanguageVersionChunk(
              charOffset: languageVersionToken.charOffset,
              major: languageVersionToken.major,
              minor: languageVersionToken.minor,
            )..originalPosition = originalPosition.value++,
          );
          // Coverage-ignore-block(suite): Not run.
          infoForTesting?.languageVersionTokens.add(languageVersionToken);
        },
    allowLazyStrings: false,
  );
  Token firstToken = scanner.tokenize();
  TextualOutlineListener listener = new TextualOutlineListener();
  ClassMemberParser classMemberParser = new ClassMemberParser(
    listener,
    experimentalFeatures: experimentalFeatures,
  );
  classMemberParser.parseUnit(firstToken);
  // Coverage-ignore(suite): Not run.
  infoForTesting?.hasParserErrors = listener.gotError;
  if (listener.gotError && returnNullOnError) {
    return null;
  }

  Token? nextToken = firstToken;
  _UnknownTokenBuilder currentUnknown = new _UnknownTokenBuilder();
  while (nextToken != null) {
    if (nextToken is ErrorToken) {
      return null;
    }
    if (nextToken.isEof) break;

    nextToken = _textualizeTokens(
      listener,
      nextToken,
      currentUnknown,
      parsedChunks,
      originalPosition,
      infoForTesting,
    );
  }
  outputUnknownChunk(
    currentUnknown,
    parsedChunks,
    originalPosition,
    infoForTesting,
  );

  if (nextToken == null) return null;

  if (performModelling) {
    parsedChunks = _mergeAndSort(parsedChunks);
  }

  StringBuffer sb = new StringBuffer();
  for (_Chunk chunk in parsedChunks) {
    chunk.printOn(sb);
  }

  return sb.toString();
}

List<_Chunk> _mergeAndSort(List<_Chunk> chunks) {
  List<_Chunk> result = [];
  List<_MetadataChunk>? metadataChunks;
  List<_SingleImportExportChunk>? importExportChunks;
  StringBuffer sb = new StringBuffer();
  for (_Chunk chunk in chunks) {
    if (chunk is _MetadataChunk) {
      metadataChunks ??= <_MetadataChunk>[];
      metadataChunks.add(chunk);
    } else {
      chunk.metadata = metadataChunks;
      metadataChunks = null;
      chunk.internalMergeAndSort(sb);
      sb.clear();

      if (chunk is _SingleImportExportChunk) {
        importExportChunks ??= <_SingleImportExportChunk>[];
        importExportChunks.add(chunk);
      } else {
        if (importExportChunks != null) {
          _ImportExportChunk importExportChunk = new _ImportExportChunk(
            charOffset: importExportChunks.first.charOffset,
            content: importExportChunks,
            originalPosition: importExportChunks.first.originalPosition,
          );
          importExportChunk.internalMergeAndSort(sb);
          sb.clear();
          result.add(importExportChunk);
          importExportChunks = null;
        }
        result.add(chunk);
      }
    }
  }
  if (metadataChunks != null) {
    // Coverage-ignore-block(suite): Not run.
    for (_MetadataChunk metadata in metadataChunks) {
      result.add(metadata);
    }
  }
  if (importExportChunks != null) {
    _ImportExportChunk importExportChunk = new _ImportExportChunk(
      charOffset: importExportChunks.first.charOffset,
      content: importExportChunks,
      originalPosition: importExportChunks.first.originalPosition,
    );
    importExportChunk.internalMergeAndSort(sb);
    sb.clear();
    result.add(importExportChunk);
    importExportChunks = null;
  }

  _sortChunks(result);
  return result;
}

/// Parses a chunk of tokens and returns the next - unparsed - token or null
/// on error.
Token? _textualizeTokens(
  TextualOutlineListener listener,
  Token token,
  _UnknownTokenBuilder currentUnknown,
  List<_Chunk> parsedChunks,
  BoxedInt originalPosition,
  TextualOutlineInfoForTesting? infoForTesting,
) {
  _ClassChunk? classChunk = listener.classStartToChunk[token];
  if (classChunk != null) {
    outputUnknownChunk(
      currentUnknown,
      parsedChunks,
      originalPosition,
      infoForTesting,
    );
    parsedChunks.add(classChunk..originalPosition = originalPosition.value++);
    return _textualizeClass(
      listener,
      classChunk,
      originalPosition,
      infoForTesting,
    );
  }

  _SingleImportExportChunk? singleImportExport =
      listener.importExportsStartToChunk[token];
  if (singleImportExport != null) {
    outputUnknownChunk(
      currentUnknown,
      parsedChunks,
      originalPosition,
      infoForTesting,
    );
    parsedChunks.add(
      singleImportExport..originalPosition = originalPosition.value++,
    );
    return singleImportExport.endToken.next;
  }

  _TokenChunk? knownUnsortableChunk =
      listener.unsortableElementStartToChunk[token];
  if (knownUnsortableChunk != null) {
    outputUnknownChunk(
      currentUnknown,
      parsedChunks,
      originalPosition,
      infoForTesting,
    );
    parsedChunks.add(
      knownUnsortableChunk..originalPosition = originalPosition.value++,
    );
    return knownUnsortableChunk.endToken.next;
  }

  _TokenChunk? elementChunk = listener.elementStartToChunk[token];
  if (elementChunk != null) {
    outputUnknownChunk(
      currentUnknown,
      parsedChunks,
      originalPosition,
      infoForTesting,
    );
    parsedChunks.add(elementChunk..originalPosition = originalPosition.value++);
    return elementChunk.endToken.next;
  }

  _MetadataChunk? metadataChunk = listener.metadataStartToChunk[token];
  if (metadataChunk != null) {
    outputUnknownChunk(
      currentUnknown,
      parsedChunks,
      originalPosition,
      infoForTesting,
    );
    parsedChunks.add(
      metadataChunk..originalPosition = originalPosition.value++,
    );
    return metadataChunk.endToken.next;
  }

  // Coverage-ignore-block(suite): Not run.
  // This token --- and whatever else tokens until we reach a start token we
  // know is an unknown chunk. We don't yet know the end.
  if (currentUnknown.start == null) {
    // Start of unknown chunk.
    currentUnknown.start = token;
    currentUnknown.interimEnd = token;
  } else {
    // Continued unknown chunk.
    currentUnknown.interimEnd = token;
  }
  return token.next;
}

Token _textualizeClass(
  TextualOutlineListener listener,
  _ClassChunk classChunk,
  BoxedInt originalPosition,
  TextualOutlineInfoForTesting? infoForTesting,
) {
  Token? token = classChunk.startToken;
  // Class header.
  while (token != classChunk.endToken) {
    if (token!.endGroup == classChunk.endToken) {
      break;
    }
    token = token.next;
  }
  classChunk.headerEnd = token;

  if (token == classChunk.endToken) {
    // This for instance happens on named mixins, e.g.
    // class C<T> = Object with A<Function(T)>;
    // or when the class has no content, e.g.
    // class C { }
    // either way, output the end token right away to avoid a weird line break.
  } else {
    token = token!.next;
    // "Normal" class with (possibly) content.
    _UnknownTokenBuilder currentUnknown = new _UnknownTokenBuilder();
    while (token != classChunk.endToken) {
      token = _textualizeTokens(
        listener,
        token!,
        currentUnknown,
        classChunk.content,
        originalPosition,
        infoForTesting,
      );
    }
    outputUnknownChunk(
      currentUnknown,
      classChunk.content,
      originalPosition,
      infoForTesting,
    );
    classChunk.footerStart = classChunk.endToken;
  }

  return classChunk.endToken.next!;
}

/// Outputs an unknown chunk if one has been started.
///
/// Resets the given builder.
void outputUnknownChunk(
  _UnknownTokenBuilder _currentUnknown,
  List<_Chunk> parsedChunks,
  BoxedInt originalPosition,
  TextualOutlineInfoForTesting? infoForTesting,
) {
  if (_currentUnknown.start == null) return;
  // Coverage-ignore-block(suite): Not run.
  _UnknownChunk _unknownChunk = new _UnknownChunk(
    _currentUnknown.start!,
    _currentUnknown.interimEnd!,
  )..originalPosition = originalPosition.value++;
  infoForTesting?.addUnknownChunk(_unknownChunk);
  parsedChunks.add(_unknownChunk);
  _currentUnknown.start = null;
  _currentUnknown.interimEnd = null;
}

// Coverage-ignore(suite): Not run.
void main(List<String> args) {
  File f = new File(args[0]);
  Uint8List data = f.readAsBytesSync();
  ExperimentalFeatures experimentalFeatures =
      const DefaultExperimentalFeatures();
  ScannerConfiguration scannerConfiguration = experimentalFeatures
      .buildScannerConfiguration();
  String outline = textualOutline(
    data,
    scannerConfiguration,
    throwOnUnexpected: true,
    performModelling: true,
    experimentalFeatures: experimentalFeatures,
  )!;
  if (args.length > 1 && args[1] == "--overwrite") {
    f.writeAsStringSync(outline);
  } else if (args.length > 1 && args[1] == "--benchmark") {
    Stopwatch stopwatch = new Stopwatch()..start();
    int numRuns = 100;
    for (int i = 0; i < numRuns; i++) {
      String? outline2 = textualOutline(
        data,
        scannerConfiguration,
        throwOnUnexpected: true,
        performModelling: true,
        experimentalFeatures: const DefaultExperimentalFeatures(),
      );
      if (outline2 != outline) throw "Not the same result every time";
    }
    stopwatch.stop();
    print(
      "First $numRuns took ${stopwatch.elapsedMilliseconds} ms "
      "(i.e. ${stopwatch.elapsedMilliseconds / numRuns}ms/iteration)",
    );
    stopwatch = new Stopwatch()..start();
    numRuns = 2500;
    for (int i = 0; i < numRuns; i++) {
      String? outline2 = textualOutline(
        data,
        scannerConfiguration,
        throwOnUnexpected: true,
        performModelling: true,
        experimentalFeatures: const DefaultExperimentalFeatures(),
      );
      if (outline2 != outline) throw "Not the same result every time";
    }
    stopwatch.stop();
    print(
      "Next $numRuns took ${stopwatch.elapsedMilliseconds} ms "
      "(i.e. ${stopwatch.elapsedMilliseconds / numRuns}ms/iteration)",
    );
  } else {
    print(outline);
  }
}

class TextualOutlineListener extends Listener {
  bool gotError = false;
  final Map<Token, _ClassChunk> classStartToChunk = {};
  final Map<Token, _TokenChunk> elementStartToChunk = {};
  final Map<Token, _MetadataChunk> metadataStartToChunk = {};
  final Map<Token, _SingleImportExportChunk> importExportsStartToChunk = {};
  final Map<Token, _TokenChunk> unsortableElementStartToChunk = {};

  @override
  // Coverage-ignore(suite): Not run.
  void handleScript(Token token) {
    unsortableElementStartToChunk[token] = new _ScriptTagChunk(token);
  }

  @override
  void endPrimaryConstructorBody(
    Token beginToken,
    Token thisToken,
    Token? beginInitializers,
    Token endToken,
  ) {
    elementStartToChunk[beginToken] = new _PrimaryConstructorBodyChunk(
      beginToken,
      endToken,
    );
  }

  @override
  void endConstructor(
    DeclarationKind kind,
    Token beginToken,
    Token? newToken,
    Token beginParam,
    Token? beginInitializers,
    Token endToken,
  ) {
    elementStartToChunk[beginToken] = new _ClassMethodChunk(
      beginToken,
      endToken,
    );
  }

  @override
  void endMethod(
    DeclarationKind kind,
    Token? getOrSet,
    Token beginToken,
    Token beginParam,
    Token? beginInitializers,
    Token endToken,
  ) {
    elementStartToChunk[beginToken] = new _ClassMethodChunk(
      beginToken,
      endToken,
    );
  }

  @override
  void endTopLevelMethod(Token beginToken, Token? getOrSet, Token endToken) {
    elementStartToChunk[beginToken] = new _TopLevelMethodChunk(
      beginToken,
      endToken,
    );
  }

  @override
  void endFactory(
    DeclarationKind kind,
    Token beginToken,
    Token factoryKeyword,
    Token endToken,
  ) {
    elementStartToChunk[beginToken] = new _ClassFactoryMethodChunk(
      beginToken,
      endToken,
    );
  }

  @override
  void handleNativeFunctionBodySkipped(Token nativeToken, Token semicolon) {
    // Allow native functions.
  }

  @override
  void endFields(
    DeclarationKind kind,
    Token? abstractToken,
    Token? augmentToken,
    Token? externalToken,
    Token? staticToken,
    Token? covariantToken,
    Token? lateToken,
    Token? varFinalOrConst,
    int count,
    Token beginToken,
    Token endToken,
  ) {
    elementStartToChunk[beginToken] = new _ClassFieldsChunk(
      beginToken,
      endToken,
    );
  }

  @override
  void endTopLevelFields(
    Token? augmentToken,
    Token? abstractToken,
    Token? externalToken,
    Token? staticToken,
    Token? covariantToken,
    Token? lateToken,
    Token? varFinalOrConst,
    int count,
    Token beginToken,
    Token endToken,
  ) {
    elementStartToChunk[beginToken] = new _TopLevelFieldsChunk(
      beginToken,
      endToken,
    );
  }

  @override
  void endTypedef(
    Token? augmentToken,
    Token typedefKeyword,
    Token? equals,
    Token endToken,
  ) {
    elementStartToChunk[typedefKeyword] = new _FunctionTypeAliasChunk(
      typedefKeyword,
      endToken,
    );
  }

  @override
  void endEnumDeclaration(
    Token beginToken,
    Token enumKeyword,
    Token leftBrace,
    int memberCount,
    Token endToken,
  ) {
    elementStartToChunk[beginToken] = new _EnumChunk(beginToken, endToken);
  }

  @override
  void endLibraryName(Token libraryKeyword, Token semicolon, bool hasName) {
    unsortableElementStartToChunk[libraryKeyword] = new _LibraryNameChunk(
      libraryKeyword,
      semicolon,
    );
  }

  @override
  void endPart(Token partKeyword, Token semicolon) {
    unsortableElementStartToChunk[partKeyword] = new _PartChunk(
      partKeyword,
      semicolon,
    );
  }

  @override
  void endPartOf(
    Token partKeyword,
    Token ofKeyword,
    Token semicolon,
    bool hasName,
  ) {
    unsortableElementStartToChunk[partKeyword] = new _PartOfChunk(
      partKeyword,
      semicolon,
    );
  }

  @override
  void endMetadata(Token beginToken, Token? periodBeforeName, Token endToken) {
    metadataStartToChunk[beginToken] = new _MetadataChunk(beginToken, endToken);
  }

  @override
  void endClassDeclaration(Token beginToken, Token endToken) {
    classStartToChunk[beginToken] = new _ClassDeclarationChunk(
      beginToken,
      endToken,
    );
  }

  @override
  void endMixinDeclaration(Token beginToken, Token endToken) {
    classStartToChunk[beginToken] = new _MixinDeclarationChunk(
      beginToken,
      endToken,
    );
  }

  @override
  void endExtensionDeclaration(
    Token beginToken,
    Token extensionKeyword,
    Token? onKeyword,
    Token endToken,
  ) {
    classStartToChunk[beginToken] = new _ExtensionDeclarationChunk(
      beginToken,
      endToken,
    );
  }

  @override
  void endExtensionTypeDeclaration(
    Token beginToken,
    Token? augmentToken,
    Token extensionKeyword,
    Token typeKeyword,
    Token endToken,
  ) {
    classStartToChunk[beginToken] = new _ExtensionTypeDeclarationChunk(
      beginToken,
      endToken,
    );
  }

  @override
  void endNamedMixinApplication(
    Token beginToken,
    Token classKeyword,
    Token equals,
    Token? implementsKeyword,
    Token endToken,
  ) {
    classStartToChunk[beginToken] = new _NamedMixinApplicationChunk(
      beginToken,
      endToken,
    );
  }

  Token? firstShowOrHide;
  Token? rememberedImportKeyword;
  List<_NamespaceCombinator>? _combinators;
  List<String>? _combinatorNames;

  @override
  void beginExport(Token export) {
    _combinators = <_NamespaceCombinator>[];
  }

  @override
  void beginImport(Token import) {
    _combinators = <_NamespaceCombinator>[];
  }

  @override
  void beginShow(Token show) {
    if (firstShowOrHide == null) firstShowOrHide = show;
    _combinatorNames = <String>[];
  }

  @override
  void beginHide(Token hide) {
    if (firstShowOrHide == null) firstShowOrHide = hide;
    _combinatorNames = <String>[];
  }

  @override
  void endHide(Token hide) {
    _combinators!.add(new _NamespaceCombinator.hide(_combinatorNames!));
    _combinatorNames = null;
  }

  @override
  void endShow(Token show) {
    _combinators!.add(new _NamespaceCombinator.show(_combinatorNames!));
    _combinatorNames = null;
  }

  @override
  void handleIdentifier(Token token, IdentifierContext context) {
    if (_combinatorNames != null && context == IdentifierContext.combinator) {
      _combinatorNames!.add(token.lexeme);
    }
  }

  @override
  void endImport(Token importKeyword, Token? semicolon) {
    if (semicolon != null) {
      importExportsStartToChunk[importKeyword] = new _ImportChunk(
        importKeyword,
        semicolon,
        firstShowOrHide,
        _combinators,
      );
      _combinators = null;
      firstShowOrHide = null;
    } else {
      // Coverage-ignore-block(suite): Not run.
      rememberedImportKeyword = importKeyword;
    }
  }

  @override
  // Coverage-ignore(suite): Not run.
  void handleRecoverImport(Token? semicolon) {
    gotError = true;
    if (semicolon != null) {
      if (rememberedImportKeyword != null) {
        unsortableElementStartToChunk[rememberedImportKeyword!] =
            new _RecoveredImportChunk(rememberedImportKeyword!, semicolon);
      }
      _combinators = null;
      firstShowOrHide = null;
    }
  }

  @override
  void endExport(Token exportKeyword, Token semicolon) {
    importExportsStartToChunk[exportKeyword] = new _ExportChunk(
      exportKeyword,
      semicolon,
      firstShowOrHide,
      _combinators,
    );
    _combinators = null;
    firstShowOrHide = null;
  }

  @override
  void handleRecoverableError(
    Message message,
    Token startToken,
    Token endToken,
  ) {
    // We ignore this message, as done by stack_listener.dart.
    if (message.code == diag.nativeClauseShouldBeAnnotation) {
      return;
    }
    // Coverage-ignore-block(suite): Not run.
    gotError = true;
  }
}

// Coverage-ignore(suite): Not run.
class TextualOutlineInfoForTesting {
  bool hasParserErrors = false;
  List<LanguageVersionToken> languageVersionTokens = [];

  List<String> _unknownChunks = [];

  void addUnknownChunk(_Chunk chunk) {
    _unknownChunks.add('@${chunk.charOffset}:\n${chunk.toText()}');
  }

  bool get hasUnknownChunk => _unknownChunks.isNotEmpty;

  String get unknownChunks => _unknownChunks.join('\n');
}

/// Sorts chunks with unsortable chunks in source order,
/// sortable chunks between them ordered lexically.
void _sortChunks(List<_Chunk> chunks) {
  // First order all chunks by original position.
  chunks.sort((a, b) => a.originalPosition - b.originalPosition);

  int compareSortable(_Chunk a, _Chunk b) {
    // Compare lexemes from startToken and up most the next 11 tokens.
    // For valid code this should be more than enough. Note that this won't
    // sort as a text-sort would as for instance "C<Foo>" and "C2<Foo>" will
    // say "C" < "C2" where a text-sort would say "C<" > "C2". This doesn't
    // really matter as long as the sorting is consistent (i.e. the textual
    // outline always sorts like this).
    Token aToken = (a as _SortableChunk).startToken;
    Token bToken = (b as _SortableChunk).startToken;
    int steps = 12;
    do {
      int relation = aToken.lexeme.compareTo(bToken.lexeme);
      if (relation != 0) return relation;
      aToken = aToken.next!;
      bToken = bToken.next!;
    } while (--steps > 0);
    // Fallback in case no difference is found.
    return a.originalPosition - b.originalPosition;
  }

  // Find runs of `_SortableChunk`s and sort them lexically.
  int sortableCount = 0;
  for (int i = 0; i < chunks.length; i++) {
    if (chunks[i] is _SortableChunk) {
      sortableCount++;
    } else {
      if (sortableCount > 1) {
        // Coverage-ignore-block(suite): Not run.
        // Sort 2+ unsortable chunks between unsortable chunks.
        int start = i - sortableCount;
        // Platform libraries have no way to sort a range in-place.
        chunks.setRange(
          start,
          i,
          chunks.sublist(start, i)..sort(compareSortable),
        );
      }
      sortableCount = 0;
    }
  }
  if (sortableCount > 1) {
    int start = chunks.length - sortableCount;
    chunks.setRange(
      start,
      chunks.length,
      chunks.sublist(start)..sort(compareSortable),
    );
  }
}
