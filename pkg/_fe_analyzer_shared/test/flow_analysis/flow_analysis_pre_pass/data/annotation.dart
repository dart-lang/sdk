// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// The CFE infers annotations inside a body only after the body's flow analysis
// has finished, so its flow analysis never sees reads of variables inside
// them, and its pre-pass doesn't record them. The analyzer resolves
// annotations in place, so its flow analysis does see these reads, and its
// pre-pass records them.

class Ann {
  const Ann(Object? o);
}

class GenericAnn<T> {
  const GenericAnn(Object? o);
}

/*cfe.member: directRead:declared={x, z}, read={x}*/
/*analyzer.member: directRead:declared={x, z}, read={x, z}*/
int directRead() {
  const z = 0;
  @z
  var x = 0;
  return x;
}

/*cfe.member: readInArguments:declared={x, z}, read={x}*/
/*analyzer.member: readInArguments:declared={x, z}, read={x, z}*/
int readInArguments() {
  const z = 0;
  @Ann(z)
  var x = 0;
  return x;
}

/*cfe.member: readOnLocalFunctionParameter:declared={z}*/
/*analyzer.member: readOnLocalFunctionParameter:declared={z}, read={z}, readCaptured={z}*/
void readOnLocalFunctionParameter() {
  const z = 0;
  /*cfe.declared={p}*/
  /*analyzer.declared={p}, read={z}*/
  void f(@z int p) {}
  f(0);
}

/*cfe.member: readInClosure:declared={z}, read={x}*/
/*analyzer.member: readInClosure:declared={z}, read={x, z}, readCaptured={z}*/
int Function() readInClosure() {
  const z = 0;
  return /*cfe.declared={x}*/ /*analyzer.declared={x}, read={z}*/ () {
    @z
    var x = 0;
    return x;
  };
}

// The inner annotation ends before the outer annotation's arguments are
// built.
/*cfe.member: readInNestedAnnotation:declared={x, z}, read={x}*/
/*analyzer.member: readInNestedAnnotation:declared={x, z}, read={x, z}*/
int readInNestedAnnotation() {
  const z = 0;
  @GenericAnn<void Function(@z int)>(z)
  var x = 0;
  return x;
}

/*cfe.member: readOnClosureParameter:declared={f, z}, read={f, p}*/
/*analyzer.member: readOnClosureParameter:declared={f, z}, read={f, p, z}, readCaptured={z}*/
int readOnClosureParameter() {
  const z = 0;
  var f = /*cfe.declared={p}*/ /*analyzer.declared={p}, read={z}*/ (@z int p) =>
      p;
  return f(0);
}

/*cfe.member: readOnLocalFunctionTypeParameter:declared={z}*/
/*analyzer.member: readOnLocalFunctionTypeParameter:declared={z}, read={z}, readCaptured={z}*/
void readOnLocalFunctionTypeParameter() {
  const z = 0;
  /*cfe.none*/
  /*analyzer.read={z}*/
  void f<@z T>() {}
  f<int>();
}

/*cfe.member: readOnForLoopVariable:declared={i, sum, z}, read={i, sum}, assigned={i, sum}*/
/*analyzer.member: readOnForLoopVariable:declared={i, sum, z}, read={i, sum, z}, assigned={i, sum}*/
int readOnForLoopVariable() {
  const z = 0;
  var sum = 0;
  /*read={i, sum}, assigned={i, sum}*/
  for (@z var i = 0; i < 1; i++) {
    sum += i;
  }
  return sum;
}

/*cfe.member: readOnForInLoopVariable:declared={sum, z}, read={i, sum}, assigned={sum}*/
/*analyzer.member: readOnForInLoopVariable:declared={sum, z}, read={i, sum, z}, assigned={sum}*/
int readOnForInLoopVariable() {
  const z = 0;
  var sum = 0;
  /*declared={i}, read={sum}, assigned={sum}*/
  for (@z var i in [0]) {
    sum += i;
  }
  return sum;
}

/*cfe.member: readOnPatternVariableDeclaration:declared={a, b, z}, read={a, b}*/
/*analyzer.member: readOnPatternVariableDeclaration:declared={a, b, z}, read={a, b, z}*/
int readOnPatternVariableDeclaration() {
  const z = 0;
  @z
  var (a, b) = (0, 1);
  return a + b;
}
