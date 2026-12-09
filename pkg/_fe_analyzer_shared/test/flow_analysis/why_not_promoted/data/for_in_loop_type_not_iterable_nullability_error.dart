// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// This test contains a test case for each condition that can lead to the front
// end's `ForInLoopTypeNotIterableNullability` or
// `ForInLoopTypeNotIterablePartNullability` errors, for which we wish to report
// "why not promoted" context information.

class C1 {
  List<int>? bad;
}

forStatement(C1 c) {
  if (c.bad == null) return;
  for (var x
      in c
          .
          /*notPromoted(propertyNotPromotedForInherentReason(target: member:C1.bad))*/ bad) {}
}

forElementInList(C1 c) {
  if (c.bad == null) return;
  [
    for (var x
        in c
            .
            /*notPromoted(propertyNotPromotedForInherentReason(target: member:C1.bad))*/ bad)
      null,
  ];
}

forElementInSet(C1 c) {
  if (c.bad == null) return;
  <dynamic>{
    for (var x
        in c
            .
            /*notPromoted(propertyNotPromotedForInherentReason(target: member:C1.bad))*/ bad)
      null,
  };
}

forElementInMap(C1 c) {
  if (c.bad == null) return;
  <dynamic, dynamic>{
    for (var x
        in c
            .
            /*notPromoted(propertyNotPromotedForInherentReason(target: member:C1.bad))*/ bad)
      null: null,
  };
}

forElementInAmbiguousSet_resolvableDuringParsing(C1 c) {
  if (c.bad == null) return;
  ({
    for (var x
        in c
            .
            /*notPromoted(propertyNotPromotedForInherentReason(target: member:C1.bad))*/ bad)
      null,
  });
}

forElementInAmbiguousMap_resolvableDuringParsing(C1 c) {
  if (c.bad == null) return;
  ({
    for (var x
        in c
            .
            /*notPromoted(propertyNotPromotedForInherentReason(target: member:C1.bad))*/ bad)
      null: null,
  });
}

forElementInAmbiguousSet_notResolvableDuringParsing(C1 c, List list) {
  if (c.bad == null) return;
  ({
    for (var x
        in c
            .
            /*notPromoted(propertyNotPromotedForInherentReason(target: member:C1.bad))*/ bad)
      ...list,
  });
}

forElementInAmbiguousMap_notResolvableDuringParsing(C1 c, Map map) {
  if (c.bad == null) return;
  ({
    for (var x
        in c
            .
            /*notPromoted(propertyNotPromotedForInherentReason(target: member:C1.bad))*/ bad)
      ...map,
  });
}

abstract class MyList implements List<(int,)> {}

patternForStatement(List<(int,)>? x, List<(int,)>? y) {
  if (x == null) return;
  /*cfe.update: explicitWrite*/ /*analyzer.explicitWrite*/
  x = y;
  // The loop body changes the flow analysis state of `x`, but this doesn't
  // affect the "why not promoted" information for the iterable.
  for (var (a,) in /*notPromoted(explicitWrite)*/ x) {
    if (x == null) return;
    if (x is MyList) {}
  }
}

patternForElement(List<(int,)>? x, List<(int,)>? y) {
  if (x == null) return;
  /*cfe.update: explicitWrite*/ /*analyzer.explicitWrite*/
  x = y;
  // The loop body changes the flow analysis state of `x`, but this doesn't
  // affect the "why not promoted" information for the iterable.
  [
    for (var (a,) in /*notPromoted(explicitWrite)*/ x)
      if (x != null)
        if (x is MyList) 1 else 2
      else
        throw '',
  ];
}
