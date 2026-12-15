// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regression test ensuring `external` instance members with covariant
// parameters use a single normal entry point consistently between
// `DispatchTable.build` and `Translator.getFunctionEntry`.

import 'package:expect/expect.dart';

abstract class Base {
  String foo(Object x, {String? b});
}

class ExternalSub implements Base {
  @override
  external String foo(covariant String x, {String? b});
}

class ConcreteSub implements Base {
  @override
  String foo(Object x, {String? a, String? b}) => '$a:$b';
}

void main() {
  final list = <Base>[ConcreteSub(), ExternalSub()];
  // Passing a non-String through the selector keeps TFA from eliding the
  // covariant check on ExternalSub.foo (so needToCheckTypesFor is true).
  Expect.equals('null:ok', list[0].foo(123, b: 'ok'));
  Expect.throwsNoSuchMethodError(() => list[1].foo('x', b: 'ok'));
  Expect.throwsNoSuchMethodError(() => ExternalSub().foo('x', b: 'direct'));
  Expect.equals('hi:ok', ConcreteSub().foo(123, a: 'hi', b: 'ok'));
}
