// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that `#this` is considered captured by closures that use it through
// an implicit `this` property access in an extension or extension type member.

class A {
  int field = 0;
  int? nullableField;
  void method() {}
}

extension E on A {
  notCapturedPropertyGet() {
    field;
  }

  notCapturedPropertySet() {
    field = 0;
  }

  notCapturedMethodCall() {
    method();
  }

  capturedPropertyGet() {
    return () => field;
  }

  capturedPropertySet() {
    return () {
      field = 0;
    };
  }

  capturedPropertyIfNullAssignment() {
    return () => (nullableField ??= 0);
  }

  capturedPropertyCompoundAssignment() {
    return () => (field += 1);
  }

  capturedPropertyPostfix() {
    return () => field++;
  }

  capturedMethodCall() {
    return () => method();
  }
}

extension type ET(int representation) {
  notCapturedRepresentationGet() {
    representation;
  }

  notCapturedMethodCall() {
    representation.isEven;
  }

  capturedRepresentationGet() {
    return () => representation;
  }

  capturedMethodCall() {
    return () => representation.isEven;
  }
}
