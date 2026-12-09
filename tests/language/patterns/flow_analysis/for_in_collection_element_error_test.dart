// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import "package:expect/static_type_helper.dart";

test() {
  {
    // In a for-in collection element, if the element type of the iterable is
    // `dynamic`, then it's permissible for the pattern match to do a dynamic
    // downcast. But this does not promote the type of the iterable.
    var x = expr<List<dynamic>>();
    <Object>[for (var (int _) in x) expr<Object>()];
    x.expectStaticType<Exactly<List<dynamic>>>();
  }
  {
    // If matching the pattern can't complete normally, the element is
    // unreachable. But the code after the collection literal is reachable,
    // since if the iterable is empty, the pattern is never matched (see
    // https://github.com/dart-lang/sdk/issues/64689).
    int? reachability0 = 0;
    if (expr<bool>()) {
      <Object?>[for (var (_!) in expr<List<Null>>()) 0];
      reachability0 = null;
    }
    reachability0.expectStaticType<Exactly<int?>>();
  }
}

T expr<T>() => throw UnimplementedError();

main() {}
