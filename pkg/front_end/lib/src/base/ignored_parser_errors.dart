// Copyright (c) 2018, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_fe_analyzer_shared/src/scanner/token.dart'
    show TokenIsAExtension, Keyword, Token;
import 'package:front_end/src/codes/diagnostic.dart' as diag;

import '../codes/cfe_codes.dart' show Code;

bool isIgnoredParserError(Code code, Token token) {
  if (code == diag.nonPartOfDirectiveInPart) {
    // Ignored for a part directive, because the outline phase (part
    // resolution) reports it. Nothing there reports a part-of directive that
    // follows other directives, so it is kept for that.
    return token.isA(Keyword.PART) && !token.next!.isA(Keyword.OF);
  } else {
    return false;
  }
}
