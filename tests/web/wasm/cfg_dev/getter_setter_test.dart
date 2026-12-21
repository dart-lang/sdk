// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Equivalent of Expect.equals until package:expect is supported.
void expectEquals(int expected, int actual) {
  if (expected != actual) {
    print('expectEquals failed');
    _trap();
  }
}

void _trap() => _trap();

// Setters throw to make their calls observable without using fields.
int get topLevel => 1;

set topLevel(int value) {
  if (value < 0) throw 'negative';
}

class Base {
  static int get staticValue => 2;

  static set staticValue(int value) {
    if (value < 0) throw 'negative';
  }

  int get value => 10;

  set value(int value) {
    if (value < 0) throw 'negative';
  }

  int get doubled => value * 2;
}

class Sub extends Base {
  @override
  int get value => super.value + 1;

  @override
  set value(int value) {
    if (value == 0) throw 'zero';
    super.value = value;
  }
}

// A method with the same name as a getter of an unrelated class.
class Method {
  int value() => 30;
}

int getValue(Base o) => o.value;

/// Returns 1 if setting [o.value] to [value] throws, and 0 otherwise.
int setValueThrows(Base o, int value) {
  try {
    o.value = value;
    return 0;
  } catch (e) {
    return 1;
  }
}

int setTopLevelThrows(int value) {
  try {
    topLevel = value;
    return 0;
  } catch (e) {
    return 1;
  }
}

int setStaticThrows(int value) {
  try {
    Base.staticValue = value;
    return 0;
  } catch (e) {
    return 1;
  }
}

void main() {
  // Top-level and static getters and setters.
  expectEquals(1, topLevel);
  expectEquals(0, setTopLevelThrows(1));
  expectEquals(1, setTopLevelThrows(-1));
  expectEquals(2, Base.staticValue);
  expectEquals(0, setStaticThrows(1));
  expectEquals(1, setStaticThrows(-1));

  // Instance getters dispatch on the receiver's class and can call super.
  expectEquals(10, getValue(Base()));
  expectEquals(11, getValue(Sub()));
  expectEquals(20, Base().doubled);
  expectEquals(22, Sub().doubled);

  // Instance setters dispatch on the receiver's class and can call super.
  expectEquals(0, setValueThrows(Base(), 0));
  expectEquals(1, setValueThrows(Base(), -1));
  expectEquals(0, setValueThrows(Sub(), 1));
  expectEquals(1, setValueThrows(Sub(), 0));
  expectEquals(1, setValueThrows(Sub(), -1));

  // Getters and methods with the same name don't collide.
  expectEquals(30, Method().value());
}
