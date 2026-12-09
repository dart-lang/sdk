// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// DRY_RUN: 18, 'dart:html' is deprecated
import 'dart:async' if (dart.library.html) 'dart:html' as i1;
// DRY_RUN: 18, 'dart:indexed_db' is deprecated
import 'dart:async' if (dart.library.indexed_db) 'dart:indexed_db' as i2;
// DRY_RUN: 18, 'dart:js' is deprecated
import 'dart:async' if (dart.library.js) 'dart:js' as i3;
// DRY_RUN: 18, 'dart:js_util' is deprecated
export 'dart:async' if (dart.library.js_util) 'dart:js_util';
// DRY_RUN: 18, 'dart:svg' is deprecated
import 'dart:async' if (dart.library.svg) 'dart:svg' as i4;
// DRY_RUN: 18, 'dart:web_audio' is deprecated
import 'dart:async' if (dart.library.web_audio) 'dart:web_audio' as i5;
// DRY_RUN: 18, 'dart:web_gl' is deprecated
import 'dart:async' if (dart.library.web_gl) 'dart:web_gl' as i6;

// Multi-branch configuration with a deprecated web branch.
import 'dart:async'
    if (dart.library.io) 'dart:io'
    // DRY_RUN: 18, 'dart:html' is deprecated
    if (dart.library.html) 'dart:html'
    as i7;

// Users are allowed to ignore warnings still.
// ignore: deprecated_web_configuration
import 'dart:collection' if (dart.library.js) 'dart:js';

// Non-deprecated web configuration should not be reported.
import 'dart:convert' if (dart.library.js_interop) 'dart:js_interop';

// Preceding supported Wasm web configurations exempt trailing fallbacks.
import 'dart:async'
    if (dart.library.js_interop) 'dart:js_interop'
    if (dart.library.html) 'dart:html'
    as i8;

// Deprecated configurations preceding dart.library.js_interop are still reported.
import 'dart:async'
    if (dart.library.isolate) 'dart:async'
    // DRY_RUN: 18, 'dart:js_util' is deprecated
    if (dart.library.js_util) 'dart:js_util'
    if (dart.library.js_interop) 'dart:js_interop'
    as i9;

export 'dart:math'
    if (dart.library.js_interop) 'dart:js_interop'
    if (dart.library.js) 'dart:js';

import 'dart:async'
    if (dart.library.js_interop_unsafe) 'dart:js_interop_unsafe'
    if (dart.library.js_util) 'dart:js_util'
    as i10;

import 'dart:async'
    if (dart.library.js_interop == 'true') 'dart:js_interop'
    if (dart.library.html) 'dart:html'
    if (dart.library.js) 'dart:js'
    as i11;

// Unsatisfied js_interop condition does not exempt deprecated configurations.
import 'dart:async'
    if (dart.library.js_interop == 'false') 'dart:async'
    // DRY_RUN: 18, 'dart:html' is deprecated
    if (dart.library.html) 'dart:html'
    as i12;

// dart.library.ui_web also exempts deprecated web configurations.
import 'dart:async'
    if (dart.library.ui_web) 'dart:async'
    if (dart.library.html) 'dart:html'
    as i13;

// Coexisting js_interop exempts E18 even when its branch targets pure Dart.
import 'dart:async'
    if (dart.library.js_interop) 'dart:async'
    if (dart.library.html) 'dart:html'
    as i14;

// Coexisting js_interop exempts E18, while a disallowed target still emits E0.
// DRY_RUN: 0, dart:html unsupported
import 'dart:async'
    if (dart.library.js_interop) 'dart:html'
    if (dart.library.html) 'dart:html'
    as i15;

void main() {}
