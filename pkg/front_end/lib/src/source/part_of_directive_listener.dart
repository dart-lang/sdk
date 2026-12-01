// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_fe_analyzer_shared/src/parser/listener.dart';
import 'package:_fe_analyzer_shared/src/parser/quote.dart';
import 'package:_fe_analyzer_shared/src/scanner/token.dart' show Token;

/// Listener that records the part of uri.
class PartOfDirectiveListener extends Listener {
  bool _seenPartOf = false;
  bool _inPartOf = false;
  bool _error = false;
  String? _currentLiteralString;
  List<String>? _allStrings;
  String? _partOfUri;
  bool _partOfWithName = false;

  bool get seenPartOf => _seenPartOf;
  String? get getPartOfUri => _partOfUri;
  bool get partOfWithName => _partOfWithName;

  @override
  void beginPartOf(Token token) {
    if (_seenPartOf) return;
    _seenPartOf = true;
    _inPartOf = true;
  }

  @override
  void endPartOf(
    Token partKeyword,
    Token ofKeyword,
    Token semicolon,
    bool hasName,
  ) {
    if (!_inPartOf) return;
    _inPartOf = false;
    if (hasName) {
      _partOfWithName = true;
    }
    if (hasName || _error || _currentLiteralString == null) return;
    _partOfUri = _currentLiteralString!;
  }

  @override
  void beginLiteralString(Token token) {
    if (!_inPartOf || _error) return;
    if (_currentLiteralString != null) {
      // Coverage-ignore-block(suite): Not run.
      (_allStrings ??= []).add(_currentLiteralString!);
    }
    _currentLiteralString = unescapeString(token.lexeme, token, this);
  }

  @override
  void endLiteralString(int interpolationCount, Token endToken) {
    if (!_inPartOf) return;
    if (interpolationCount != 0) {
      // Coverage-ignore-block(suite): Not run.
      _error = true;
    }
  }

  @override
  // Coverage-ignore(suite): Not run.
  void handleAdjacentStringLiterals(Token startToken, int literalCount) {
    if (!_inPartOf) return;
    if (_error) return;
    if (_currentLiteralString == null || _allStrings == null) {
      _error = true;
      return;
    }
    _allStrings!.add(_currentLiteralString!);
    _currentLiteralString = _allStrings!.join("");
    _allStrings = null;
  }
}
