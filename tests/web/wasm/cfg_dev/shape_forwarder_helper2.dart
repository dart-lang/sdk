// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'shape_forwarder_helper1.dart';

// Widens a method declared in another library.
class HelperSub extends HelperBase {
  @override
  int crossLibrary(int x, {int y = 2}) => x + 10 * y;
}
