// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

const int? nullVal = null;
const dynamic badKey = "not an int";

const Map<int, int> m1 = <int, int>{1 ~/ 0: ?nullVal};
const Map<int, int> m2 = <int, int>{badKey: ?nullVal};
