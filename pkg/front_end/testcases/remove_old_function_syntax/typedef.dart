// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

typedef void F1();

typedef int F2(String s);

typedef F3(x);

typedef T F4<T>(T t);

void f(F1 f1, F2 f2, F3 f3, F4<int> f4) {}

main() {}
