// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:expect/expect.dart';

final Type customType = const CustomType();

void main() {
  Expect.isTrue(identical(customType, const CustomType()));

  final dynamic fn = int.parse('1') == 1 ? (int x) => x + 1 : null;
  Expect.equals(42, fn(41));
}

final class CustomType implements Type {
  const CustomType();
}
