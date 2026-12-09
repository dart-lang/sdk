// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

part of 'deferred_prefix_shadowing_test.dart';

import 'src/lib_x.dart' as p2;
import 'src/lib_xy.dart' deferred as p3;

String part2NonDeferredP2() => p2.x2;

Future<void> part2LoadP3() => p3.loadLibrary();
String part2DeferredP3() => p3.x3;
