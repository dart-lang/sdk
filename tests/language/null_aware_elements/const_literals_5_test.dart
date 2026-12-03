// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Constant lists with the same element type and the same elements are
// identical, whether the record type of the elements is written or inferred.
//
// See https://github.com/dart-lang/sdk/issues/65102

import 'package:expect/expect.dart';

class ConstAssert {
  const ConstAssert(bool ok) : assert(ok);
}

const record = (a: 1, b: 2);
const ({int a, int b})? nullableRecord = (a: 1, b: 2);
const ({int b, int a})? nullableRecord2 = (a: 1, b: 2);

const inferred = [record];
const written = <({int a, int b})>[record];
const nullAware = [?nullableRecord];
const nullAware2 = [?nullableRecord2];

void main() {
  const ConstAssert(identical(written, inferred));
  const ConstAssert(identical(nullAware, inferred));
  const ConstAssert(identical(nullAware2, inferred));
  Expect.identical(inferred, written);
  Expect.identical(inferred, nullAware);
  Expect.identical(inferred, nullAware2);
}
