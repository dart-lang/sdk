// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:math' deferred as math;
import 'dart:math' deferred as math2;

Future<double> loadAndUse(double x) async {
  await math.loadLibrary();
  return math.sin(x) + math.cos(x);
}

void unusedLoadLibrary() {
  math.loadLibrary();
}

double twoPrefixes(double x) {
  return math.sin(x) + math2.cos(x) + math.cos(x) + math2.sin(x);
}

void conditionalAndCatch(bool cond, double x) {
  if (cond) {
    print(math.sin(x));
  }
  try {
    print(math.cos(x));
  } catch (e) {
    print(e);
  }
  print(math.sin(x));
}

Future<dynamic> closurizedLoadLibrary() {
  var f = math.loadLibrary;
  return f();
}

void main() {}
