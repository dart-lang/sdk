// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Implicit `this` property accesses in extension and extension type members
// read the lowered `#this` parameter, so the CFE's pre-pass records reads of
// it. (The analyzer has no such variable, so it reports no data for these
// members.)

class C {
  int field = 0;
  int? nullableField;
  void method() {}
  int Function() functionField = () => 0;
}

extension E on C {
  /*cfe.member: E|read:declared={#this}, read={#this}*/
  void read() {
    field;
  }

  /*cfe.member: E|write:declared={#this}, read={#this}*/
  void write() {
    field = 0;
  }

  /*cfe.member: E|compoundAssignment:declared={#this}, read={#this}*/
  void compoundAssignment() {
    field += 1;
  }

  /*cfe.member: E|ifNullAssignment:declared={#this}, read={#this}*/
  void ifNullAssignment() {
    nullableField ??= 0;
  }

  /*cfe.member: E|increment:declared={#this}, read={#this}*/
  void increment() {
    field++;
  }

  /*cfe.member: E|invocation:declared={#this}, read={#this}*/
  void invocation() {
    method();
  }

  /*cfe.member: E|propertyInvocation:declared={#this}, read={#this}*/
  void propertyInvocation() {
    functionField();
  }

  /*cfe.member: E|forIn:declared={#this, list}, read={#this, list}*/
  void forIn(List<int> list) {
    for (field in list) {}
  }

  /*cfe.member: E|capture:declared={#this}, read={#this}, readCaptured={#this}*/
  int Function() capture() => /*cfe.read={#this}*/
      () => field;
}

extension type ET(int representation) {
  /*cfe.member: ET|read:declared={#this}, read={#this}*/
  int read() => representation;

  /*cfe.member: ET|capture:declared={#this}, read={#this}, readCaptured={#this}*/
  int Function() capture() => /*cfe.read={#this}*/
      () => representation;

  /*cfe.member: ET|invocation:declared={#this}, read={#this}*/
  bool invocation() => representation.isEven;
}
