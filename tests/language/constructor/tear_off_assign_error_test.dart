// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that it is an error to assign to a constructor tear-off.

class A<T> {
  A();
  A.named();
}

typedef B<T> = A<T>;

void main() {
  A.named = 0;
  //^^^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_STATIC_MEMBER_WRITE
  //      ^
  // [cfe] Can't assign to this.

  A.named += 1;
  //^^^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_STATIC_MEMBER_WRITE
  //      ^
  // [cfe] Can't assign to this.

  A.named ??= 0;
  //^^^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_STATIC_MEMBER_WRITE
  //      ^
  // [cfe] Can't assign to this.

  A.named++;
  // [error column 3]
  // [cfe] Can't assign to this.
  //^^^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_STATIC_MEMBER_WRITE

  ++A.named;
  //^
  // [cfe] Can't assign to this.
  //  ^^^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_STATIC_MEMBER_WRITE

  A.new = 0;
  //^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_STATIC_MEMBER_WRITE
  //    ^
  // [cfe] Can't assign to this.

  A.new += 1;
  //^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_STATIC_MEMBER_WRITE
  //    ^
  // [cfe] Can't assign to this.

  A.new ??= 0;
  //^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_STATIC_MEMBER_WRITE
  //    ^
  // [cfe] Can't assign to this.

  A.new++;
  // [error column 3]
  // [cfe] Can't assign to this.
  //^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_STATIC_MEMBER_WRITE

  ++A.new;
  //^
  // [cfe] Can't assign to this.
  //  ^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_STATIC_MEMBER_WRITE

  A<int>.named = 0;
  //     ^^^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_STATIC_MEMBER_WRITE
  //           ^
  // [cfe] Can't assign to this.

  A<int>.named += 1;
  //     ^^^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_STATIC_MEMBER_WRITE
  //           ^
  // [cfe] Can't assign to this.

  A<int>.named ??= 0;
  //     ^^^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_STATIC_MEMBER_WRITE
  //           ^
  // [cfe] Can't assign to this.

  A<int>.named++;
  // [error column 3]
  // [cfe] Can't assign to this.
  //     ^^^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_STATIC_MEMBER_WRITE

  ++A<int>.named;
  //^
  // [cfe] Can't assign to this.
  //       ^^^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_STATIC_MEMBER_WRITE

  A<int>.new = 0;
  //     ^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_STATIC_MEMBER_WRITE
  //         ^
  // [cfe] Can't assign to this.

  A<int>.new += 1;
  //     ^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_STATIC_MEMBER_WRITE
  //         ^
  // [cfe] Can't assign to this.

  A<int>.new ??= 0;
  //     ^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_STATIC_MEMBER_WRITE
  //         ^
  // [cfe] Can't assign to this.

  A<int>.new++;
  // [error column 3]
  // [cfe] Can't assign to this.
  //     ^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_STATIC_MEMBER_WRITE

  ++A<int>.new;
  //^
  // [cfe] Can't assign to this.
  //       ^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_STATIC_MEMBER_WRITE

  B.named = 0;
  //^^^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_STATIC_MEMBER_WRITE
  //      ^
  // [cfe] Can't assign to this.

  B.new = 0;
  //^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_STATIC_MEMBER_WRITE
  //    ^
  // [cfe] Can't assign to this.

  B<int>.named = 0;
  //     ^^^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_STATIC_MEMBER_WRITE
  //           ^
  // [cfe] Can't assign to this.

  B<int>.new = 0;
  //     ^^^
  // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_STATIC_MEMBER_WRITE
  //         ^
  // [cfe] Can't assign to this.
}
