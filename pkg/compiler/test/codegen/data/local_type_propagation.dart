// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Data for a `../codegen_shard*_test.dart` test.

/*member: main:ignore*/
void main() {
  print(testIntLoopInTry(10));
  print(testIntLoopInTry(100));

  print(testClassLocalInTry(5));
  print(testClassLocalInTry(0));
  print(Other().read());

  Base b = DateTime.now().millisecondsSinceEpoch > 0 ? Sub() : Base();
  b.test('not an int');
  Sub().test(1);

  print(testNullableLocalWidenedInLoop(5));
  print(testNullableLocalWidenedInLoop(100));
}

// Mutable int locals inside a try/catch should specialize arithmetic and
// comparisons to JS primitives instead of dynamic interceptor calls.
@pragma('dart2js:never-inline')
/*member: testIntLoopInTry:function(n) {
  var i, exception, sum = 0;
  try {
    for (i = 0; i < n; ++i)
      sum += A.step(i);
  } catch (exception) {
    ++sum;
  }
  return sum;
}*/
int testIntLoopInTry(int n) {
  int sum = 0;
  try {
    for (int i = 0; i < n; i++) {
      sum += step(i);
    }
  } catch (e) {
    sum += 1;
  }
  return sum;
}

@pragma('dart2js:never-inline')
/*member: step:ignore*/
int step(int x) {
  if (x == 99) throw 'boom';
  return x;
}

// A mutable local holding a concrete class inside a try/catch should allow
// devirtualization and inlining even when another class implements the same
// method.
@pragma('dart2js:never-inline')
/*member: testClassLocalInTry:function(n) {
  var exception,
    box = new A.Box(1);
  try {
    box = A.nextBox(n);
  } catch (exception) {
    box = new A.Box(2);
  }
  return box.value;
}*/
int testClassLocalInTry(int n) {
  Box box = Box(1);
  try {
    box = nextBox(n);
  } catch (e) {
    box = Box(2);
  }
  return box.read();
}

@pragma('dart2js:never-inline')
/*member: nextBox:ignore*/
Box nextBox(int x) {
  if (x == 0) throw 'boom';
  return Box(x);
}

class Box {
  int value;
  Box(this.value);
  int read() => value;
}

class Other {
  int read() => 999;
}

// A covariant parameter mutated inside a try/catch starts with its pre-check
// parameter type so the prologue type check is preserved in spec and canary
// modes. In prod mode the parameter type is trusted and the increment
// specializes directly.
class Base {
  /*member: Base.test:ignore*/
  void test(Object x) {
    print(x);
  }
}

class Sub extends Base {
  @override
  @pragma('dart2js:never-inline')
  /*spec|canary.member: Sub.test:function(x) {
  var t1, exception;
  x = A._asInt(x);
  try {
    t1 = x;
    if (typeof t1 !== "number")
      return t1.$add();
    x = t1 + 1;
  } catch (exception) {
    x = 0;
  }
  A.print(x);
}*/
  /*prod.member: Sub.test:function(x) {
  var exception;
  x = x;
  try {
    ++x;
  } catch (exception) {
    x = 0;
  }
  A.print(x);
}*/
  void test(covariant int x) {
    try {
      x = x + 1;
    } catch (e) {
      x = 0;
    }
    print(x);
  }
}

// A nullable local initialized to a non-null value and later assigned null in a
// loop must widen its HLocalGet type on the worklist so the null check stays,
// while the guarded addition still specializes.
@pragma('dart2js:never-inline')
/*member: testNullableLocalWidenedInLoop:function(n) {
  var i, exception, x = 1, sum = 0;
  try {
    for (i = 0; i < n; ++i) {
      if (x != null)
        sum += x;
      A.maybeThrow(i);
      if (i === 2)
        x = null;
    }
  } catch (exception) {
    sum = -1;
  }
  return sum;
}*/
int testNullableLocalWidenedInLoop(int n) {
  int? x = 1;
  int sum = 0;
  try {
    for (int i = 0; i < n; i++) {
      if (x != null) {
        sum += x;
      }
      maybeThrow(i);
      if (i == 2) x = null;
    }
  } catch (e) {
    sum = -1;
  }
  return sum;
}

@pragma('dart2js:never-inline')
/*member: maybeThrow:ignore*/
void maybeThrow(int x) {
  if (x == 99) throw 'boom';
}
