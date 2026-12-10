// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

part of 'deferred_prefix_shadowing_test.dart';

import 'src/lib_xy.dart' deferred as p1;
import 'src/lib_x.dart' deferred as p3;

Future<void> part1LoadP1() => p1.loadLibrary();
String part1DeferredP1() => p1.x1;

Future<void> part1LoadP3() => p3.loadLibrary();
String part1DeferredP3() => p3.x3;
