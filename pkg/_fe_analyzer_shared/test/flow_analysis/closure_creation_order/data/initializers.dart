// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests for the "closure-creation-order" experiment (see
// https://github.com/dart-lang/language/issues/1536) involving late variable
// initializers and constructor initializers.

void lateInitializer_writeBefore(Object x) {
  x = 'a';
  if (x is int) {
    late var y =
        /*int*/
        x;
  }
}

void lateInitializer_writeAfter(Object x) {
  if (x is int) {
    late var y = x;
  }
  x = 'a';
}

class C {
  final Object? a;
  final void Function()? f;

  C.writeInEarlierInitializer(Object x)
    : a = (x = 'a'),
      f = (x is int
          ? () {
              /*int*/
              x;
            }
          : null);

  C.writeInLaterInitializer(Object x)
    : f = (x is int
          ? () {
              x;
            }
          : null),
      a = (x = 'a');

  C.writeInBody(Object x)
    : a = null,
      f = (x is int
          ? () {
              x;
            }
          : null) {
    x = 'a';
  }

  C.writeInClosureInBody(Object x)
    : a = null,
      f = (x is int
          ? () {
              x;
            }
          : null) {
    () {
      x = 'a';
    };
  }
}
