// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regression test for https://github.com/dart-lang/sdk/issues/65141.
// Tests that labeled `break` statements inside a `switch` (which itself has no
// `break` targeting the switch) preserve their label and break out of the
// enclosing loop or outer switch.

import 'package:expect/expect.dart';

enum Control { hit, visible, invisible }

int breakForFromSwitch(Control Function(int) work) {
  var calls = 0;
  outer:
  for (var i = 1; ; i++) {
    if (++calls > 5) return -1;
    switch (work(i)) {
      case Control.hit:
        return 100;
      case Control.invisible:
        break outer;
      case Control.visible:
    }
  }
  return calls;
}

int breakWhileFromSwitch(Control Function(int) work) {
  var calls = 0;
  outer:
  while (true) {
    if (++calls > 5) return -1;
    switch (work(calls)) {
      case Control.hit:
        return 100;
      case Control.invisible:
        break outer;
      case Control.visible:
    }
  }
  return calls;
}

int breakDoWhileFromSwitch(Control Function(int) work) {
  var calls = 0;
  outer:
  do {
    if (++calls > 5) return -1;
    switch (work(calls)) {
      case Control.hit:
        return 100;
      case Control.invisible:
        break outer;
      case Control.visible:
    }
  } while (true);
  return calls;
}

int breakForInFromSwitch(List<Control> items) {
  var calls = 0;
  outer:
  for (var item in items) {
    calls++;
    switch (item) {
      case Control.hit:
        return 100;
      case Control.invisible:
        break outer;
      case Control.visible:
    }
  }
  return calls;
}

int breakOuterSwitchFromInnerSwitch(Control outerControl, Control inner) {
  var result = 0;
  outer:
  switch (outerControl) {
    case Control.hit:
      switch (inner) {
        case Control.invisible:
          result = 1;
          break outer;
        case Control.hit:
          return 100;
        case Control.visible:
      }
      result = -1;
    case Control.invisible:
    case Control.visible:
      result = 2;
  }
  return result;
}

int breakLoopFromLabeledContinueSwitch(Control Function(int) work) {
  var calls = 0;
  outer:
  for (var i = 1; ; i++) {
    if (++calls > 5) return -1;
    switch (work(i)) {
      case Control.hit:
        continue target;
      target:
      case Control.invisible:
        break outer;
      case Control.visible:
    }
  }
  return calls;
}

int breakRestoredAfterSwitch(List<Control> items, bool breakAfter) {
  var calls = 0;
  outer:
  for (var item in items) {
    calls++;
    switch (item) {
      case Control.invisible:
        break outer;
      case Control.hit:
        continue;
      case Control.visible:
    }
    if (breakAfter) break;
  }
  return calls;
}

void main() {
  Expect.equals(1, breakForFromSwitch((_) => Control.invisible));
  Expect.equals(
    3,
    breakForFromSwitch((i) => i < 3 ? Control.visible : Control.invisible),
  );
  Expect.equals(100, breakForFromSwitch((_) => Control.hit));

  Expect.equals(1, breakWhileFromSwitch((_) => Control.invisible));
  Expect.equals(
    2,
    breakWhileFromSwitch((i) => i < 2 ? Control.visible : Control.invisible),
  );

  Expect.equals(1, breakDoWhileFromSwitch((_) => Control.invisible));
  Expect.equals(
    2,
    breakDoWhileFromSwitch((i) => i < 2 ? Control.visible : Control.invisible),
  );

  Expect.equals(
    1,
    breakForInFromSwitch([Control.invisible, Control.visible, Control.hit]),
  );
  Expect.equals(
    2,
    breakForInFromSwitch([Control.visible, Control.invisible, Control.hit]),
  );

  Expect.equals(
    1,
    breakOuterSwitchFromInnerSwitch(Control.hit, Control.invisible),
  );
  Expect.equals(
    -1,
    breakOuterSwitchFromInnerSwitch(Control.hit, Control.visible),
  );
  Expect.equals(100, breakOuterSwitchFromInnerSwitch(Control.hit, Control.hit));

  Expect.equals(1, breakLoopFromLabeledContinueSwitch((_) => Control.hit));
  Expect.equals(
    1,
    breakLoopFromLabeledContinueSwitch((_) => Control.invisible),
  );
  Expect.equals(
    2,
    breakLoopFromLabeledContinueSwitch(
      (i) => i < 2 ? Control.visible : Control.hit,
    ),
  );

  Expect.equals(
    1,
    breakRestoredAfterSwitch([Control.invisible, Control.visible], false),
  );
  Expect.equals(
    1,
    breakRestoredAfterSwitch([Control.visible, Control.visible], true),
  );
  Expect.equals(
    2,
    breakRestoredAfterSwitch([Control.hit, Control.visible, Control.hit], true),
  );
}
