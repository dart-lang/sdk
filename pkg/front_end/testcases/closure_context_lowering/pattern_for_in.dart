// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

main() {
  method([(1, "2"), (3, "4")]);
}

void method(List<(int, String)> list) {
  for (var (a, b) in list) {
    print('$a: $b');
  }
}
