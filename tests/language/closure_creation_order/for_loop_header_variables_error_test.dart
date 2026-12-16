// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// SharedOptions=--enable-experiment=closure-creation-order

// Tests that when the `closure-creation-order` experiment
// (https://github.com/dart-lang/language/issues/1536) is enabled, a closure
// created in the updater part of a `for` loop (`for (D; E; U) S`) doesn't
// keep the promotion of a variable declared in `D` that is written in `E` or
// `S`. Such a closure refers to the next iteration's copy of the variable,
// which that iteration's `E` and `S` operate on.
//
// This is the example from the feature specification. See
// `closureInUpdater_writeInBody` in `for_loop_header_variables_test.dart` for
// its runtime counterpart.

void f(List<void Function()> callbacks) {
  bool add(void Function() callback) {
    callbacks.add(callback);
    return true;
  }

  for (Object x = 0; x != 'done'; x is int && add(() => x.isEven)) {
    //                                                    ^^^^^^
    // [analyzer] COMPILE_TIME_ERROR.UNDEFINED_INSTANCE_MEMBER_READ
    // [cfe] The getter 'isEven' isn't defined for the type 'Object'.

    // Error: `x` has type `Object` inside the closure.
    x = x == 0 ? 1 : 'done';
  }
}

main() {
  f([]);
}
