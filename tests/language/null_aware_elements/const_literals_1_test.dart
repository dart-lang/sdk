// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that a null-aware element `?e` is accepted where a potentially
// constant expression is required: in the initializer list of a constant
// constructor, and in a branch of an `if` element that is not taken.
// The test fails if such an element is rejected as not constant.
//
// See https://github.com/dart-lang/sdk/issues/62117

import 'package:expect/expect.dart';

const int? one = 1;
const int? nullInt = null;
const bool no = false;

class InList {
  final List<int> list;
  const InList() : list = const [?one, ?nullInt];
}

class InSet {
  final Set<int> set;
  const InSet() : set = const {?one, ?nullInt};
}

const untakenInList = <int>[if (no) ?one];
const untakenInSet = <int>{if (no) ?one};

void main() {
  Expect.identical(const <int>[1], const InList().list);
  Expect.identical(const <int>{1}, const InSet().set);
  Expect.identical(const <int>[], untakenInList);
  Expect.identical(const <int>{}, untakenInSet);
}
