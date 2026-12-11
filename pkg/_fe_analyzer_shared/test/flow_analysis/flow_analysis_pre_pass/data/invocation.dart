// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that invoking a local variable or formal parameter directly (e.g.
// `f()`) is recorded as a read of it.

/*member: topLevelFunction:none*/
topLevelFunction() {}

/*member: invokeLocalVariable:declared={f, g}, read={f, g}*/
invokeLocalVariable(void Function() Function() g) {
  var f = g();
  f();
}

/*member: invokeParameter:declared={p}, read={p}*/
invokeParameter(void Function() p) {
  p();
}

/*member: invokeGeneric:declared={f, g}, read={f, g}*/
invokeGeneric(void Function<T>() Function() g) {
  var f = g();
  f<int>();
}

/*member: invokeInClosure:declared={f, g}, read={f, g}, readCaptured={f}*/
invokeInClosure(void Function() Function() g) {
  var f = g();
  /*read={f}*/
  () {
    f();
  };
}

/*member: invokeWithArguments:declared={f, x, y}, read={f, x}, readCaptured={x}, assigned={y}*/
invokeWithArguments(void Function(Object?) f, Object? x, Object? y) {
  f(x);
  f(y = null);
  f(/*read={x}*/ () => x);
}

// Invoking a local function isn't recorded as a read, since local functions
// aren't promotable.
/*member: invokeLocalFunction:none*/
invokeLocalFunction() {
  /*none*/
  localFunction() {}
  localFunction();
}

/*member: invokeTopLevelFunction:none*/
invokeTopLevelFunction() {
  topLevelFunction();
}
