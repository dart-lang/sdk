// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:js_interop';

import 'package:web/web.dart';

@JS(r'$dartRunMain')
external JSFunction get _dartRunMain;

/// Schedules `window.$dartRunMain()` via `queueMicrotask`.
///
/// We pass the raw JS function directly so that synchronous user exceptions
/// aren't accidentally caught in DWDS's `runZonedGuarded` error handler.
void runMain() {
  window.queueMicrotask(_dartRunMain);
}
