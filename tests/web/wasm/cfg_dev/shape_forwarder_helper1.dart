// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Declares a method that shape_forwarder_helper2.dart widens.
class HelperBase {
  int crossLibrary(int x) => x;
}

// Implements a method for a class in another library.
class HelperWide {
  int wide(int x, [int y = 2]) => x + 10 * y;
}
