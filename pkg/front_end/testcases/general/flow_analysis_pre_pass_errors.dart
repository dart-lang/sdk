// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that the flow analysis pre-traversal checker (which is enabled when
// assertions are enabled) doesn't report disagreements caused by error
// recovery, when the error is reported outside the function being analyzed.
// In each case, error recovery drops reads or writes of variables inside the
// function, because a declaration it refers to is erroneous. (See also
// flow_analysis_pre_pass_errors_cross_file.dart.)

// A duplicate top-level variable assigned in a function.
int topLevel = 0;
int topLevel = 0;

void assignTopLevel(int y) {
  topLevel = y;
}

class C {
  // A duplicate field assigned in a method, a constructor initializer, and an
  // initializing formal.
  int? field;
  int? field;

  void assignField(int y) {
    field = y;
  }

  C(int y) : field = y {}

  C.initializingFormal(this.field) {}

  // A dropped write after a closure, in a function that also has an error
  // inside it.
  void writeAfterClosure(int y) {
    int z = '';
    () => y;
    field = (y = 1);
  }
}

// An initializing formal referring to an (erroneous) extension type instance
// field.
extension type ET(int a) {
  int? b;
  ET.named(this.a, this.b) {}
}

main() {}
