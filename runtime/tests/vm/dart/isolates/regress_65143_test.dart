// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regression test for https://github.com/dart-lang/sdk/issues/65143.
// Exercises concurrent MegamorphicCallStub lookups, insertions, table resizes,
// and Smi receivers across isolates.

import 'dart:async';
import 'dart:isolate';

import 'package:expect/expect.dart';

@pragma('vm:never-inline')
int callCompareTo(dynamic r) => r.compareTo(0);

@pragma('vm:never-inline')
int callAbs(dynamic r) => r.abs();

@pragma('vm:never-inline')
int callRemainder(dynamic r) => r.remainder(10);

@pragma('vm:never-inline')
int callToSigned(dynamic r) => r.toSigned(16);

@pragma('vm:never-inline')
int callM0(dynamic r) => r.m0();

@pragma('vm:never-inline')
int callM1(dynamic r) => r.m1();

@pragma('vm:never-inline')
int callM2(dynamic r) => r.m2();

@pragma('vm:never-inline')
int callM3(dynamic r) => r.m3();

@pragma('vm:never-inline')
int callM4(dynamic r) => r.m4();

@pragma('vm:never-inline')
int callM5(dynamic r) => r.m5();

@pragma('vm:never-inline')
int callM6(dynamic r) => r.m6();

@pragma('vm:never-inline')
int callM7(dynamic r) => r.m7();

@pragma('vm:never-inline')
int callM8(dynamic r) => r.m8();

@pragma('vm:never-inline')
int callM9(dynamic r) => r.m9();

@pragma('vm:never-inline')
int callM10(dynamic r) => r.m10();

@pragma('vm:never-inline')
int callM11(dynamic r) => r.m11();

// Two unrelated mixins (and unrelated to num/Comparable) ensure dynamic calls
// have multiple unrelated target functions and dispatch through
// MegamorphicCallStub in both JIT and AOT while assigning each C* its own cid.
mixin EvenOps {
  int get id;
  int compareTo(int other) => id;
  int abs() => id;
  int remainder(int other) => id;
  int toSigned(int width) => id;
  int m0() => id;
  int m1() => id;
  int m2() => id;
  int m3() => id;
  int m4() => id;
  int m5() => id;
  int m6() => id;
  int m7() => id;
  int m8() => id;
  int m9() => id;
  int m10() => id;
  int m11() => id;
}

mixin OddOps {
  int get id;
  int compareTo(int other) => id;
  int abs() => id;
  int remainder(int other) => id;
  int toSigned(int width) => id;
  int m0() => id;
  int m1() => id;
  int m2() => id;
  int m3() => id;
  int m4() => id;
  int m5() => id;
  int m6() => id;
  int m7() => id;
  int m8() => id;
  int m9() => id;
  int m10() => id;
  int m11() => id;
}

class C0 with EvenOps {
  @override
  int get id => 0;
}

class C1 with OddOps {
  @override
  int get id => 1;
}

class C2 with EvenOps {
  @override
  int get id => 2;
}

class C3 with OddOps {
  @override
  int get id => 3;
}

class C4 with EvenOps {
  @override
  int get id => 4;
}

class C5 with OddOps {
  @override
  int get id => 5;
}

class C6 with EvenOps {
  @override
  int get id => 6;
}

class C7 with OddOps {
  @override
  int get id => 7;
}

class C8 with EvenOps {
  @override
  int get id => 8;
}

class C9 with OddOps {
  @override
  int get id => 9;
}

class C10 with EvenOps {
  @override
  int get id => 10;
}

class C11 with OddOps {
  @override
  int get id => 11;
}

class C12 with EvenOps {
  @override
  int get id => 12;
}

class C13 with OddOps {
  @override
  int get id => 13;
}

class C14 with EvenOps {
  @override
  int get id => 14;
}

class C15 with OddOps {
  @override
  int get id => 15;
}

class C16 with EvenOps {
  @override
  int get id => 16;
}

class C17 with OddOps {
  @override
  int get id => 17;
}

class C18 with EvenOps {
  @override
  int get id => 18;
}

class C19 with OddOps {
  @override
  int get id => 19;
}

class C20 with EvenOps {
  @override
  int get id => 20;
}

class C21 with OddOps {
  @override
  int get id => 21;
}

class C22 with EvenOps {
  @override
  int get id => 22;
}

class C23 with OddOps {
  @override
  int get id => 23;
}

class C24 with EvenOps {
  @override
  int get id => 24;
}

class C25 with OddOps {
  @override
  int get id => 25;
}

class C26 with EvenOps {
  @override
  int get id => 26;
}

class C27 with OddOps {
  @override
  int get id => 27;
}

class C28 with EvenOps {
  @override
  int get id => 28;
}

class C29 with OddOps {
  @override
  int get id => 29;
}

class C30 with EvenOps {
  @override
  int get id => 30;
}

class C31 with OddOps {
  @override
  int get id => 31;
}

class C32 with EvenOps {
  @override
  int get id => 32;
}

class C33 with OddOps {
  @override
  int get id => 33;
}

class C34 with EvenOps {
  @override
  int get id => 34;
}

class C35 with OddOps {
  @override
  int get id => 35;
}

class C36 with EvenOps {
  @override
  int get id => 36;
}

class C37 with OddOps {
  @override
  int get id => 37;
}

class C38 with EvenOps {
  @override
  int get id => 38;
}

class C39 with OddOps {
  @override
  int get id => 39;
}

class C40 with EvenOps {
  @override
  int get id => 40;
}

class C41 with OddOps {
  @override
  int get id => 41;
}

class C42 with EvenOps {
  @override
  int get id => 42;
}

class C43 with OddOps {
  @override
  int get id => 43;
}

class C44 with EvenOps {
  @override
  int get id => 44;
}

class C45 with OddOps {
  @override
  int get id => 45;
}

class C46 with EvenOps {
  @override
  int get id => 46;
}

class C47 with OddOps {
  @override
  int get id => 47;
}

class C48 with EvenOps {
  @override
  int get id => 48;
}

class C49 with OddOps {
  @override
  int get id => 49;
}

class C50 with EvenOps {
  @override
  int get id => 50;
}

class C51 with OddOps {
  @override
  int get id => 51;
}

class C52 with EvenOps {
  @override
  int get id => 52;
}

class C53 with OddOps {
  @override
  int get id => 53;
}

class C54 with EvenOps {
  @override
  int get id => 54;
}

class C55 with OddOps {
  @override
  int get id => 55;
}

class C56 with EvenOps {
  @override
  int get id => 56;
}

class C57 with OddOps {
  @override
  int get id => 57;
}

class C58 with EvenOps {
  @override
  int get id => 58;
}

class C59 with OddOps {
  @override
  int get id => 59;
}

class C60 with EvenOps {
  @override
  int get id => 60;
}

class C61 with OddOps {
  @override
  int get id => 61;
}

class C62 with EvenOps {
  @override
  int get id => 62;
}

class C63 with OddOps {
  @override
  int get id => 63;
}

class C64 with EvenOps {
  @override
  int get id => 64;
}

class C65 with OddOps {
  @override
  int get id => 65;
}

class C66 with EvenOps {
  @override
  int get id => 66;
}

class C67 with OddOps {
  @override
  int get id => 67;
}

class C68 with EvenOps {
  @override
  int get id => 68;
}

class C69 with OddOps {
  @override
  int get id => 69;
}

class C70 with EvenOps {
  @override
  int get id => 70;
}

class C71 with OddOps {
  @override
  int get id => 71;
}

class C72 with EvenOps {
  @override
  int get id => 72;
}

class C73 with OddOps {
  @override
  int get id => 73;
}

class C74 with EvenOps {
  @override
  int get id => 74;
}

class C75 with OddOps {
  @override
  int get id => 75;
}

class C76 with EvenOps {
  @override
  int get id => 76;
}

class C77 with OddOps {
  @override
  int get id => 77;
}

class C78 with EvenOps {
  @override
  int get id => 78;
}

class C79 with OddOps {
  @override
  int get id => 79;
}

class C80 with EvenOps {
  @override
  int get id => 80;
}

class C81 with OddOps {
  @override
  int get id => 81;
}

class C82 with EvenOps {
  @override
  int get id => 82;
}

class C83 with OddOps {
  @override
  int get id => 83;
}

class C84 with EvenOps {
  @override
  int get id => 84;
}

class C85 with OddOps {
  @override
  int get id => 85;
}

class C86 with EvenOps {
  @override
  int get id => 86;
}

class C87 with OddOps {
  @override
  int get id => 87;
}

class C88 with EvenOps {
  @override
  int get id => 88;
}

class C89 with OddOps {
  @override
  int get id => 89;
}

class C90 with EvenOps {
  @override
  int get id => 90;
}

class C91 with OddOps {
  @override
  int get id => 91;
}

class C92 with EvenOps {
  @override
  int get id => 92;
}

class C93 with OddOps {
  @override
  int get id => 93;
}

class C94 with EvenOps {
  @override
  int get id => 94;
}

class C95 with OddOps {
  @override
  int get id => 95;
}

class C96 with EvenOps {
  @override
  int get id => 96;
}

class C97 with OddOps {
  @override
  int get id => 97;
}

class C98 with EvenOps {
  @override
  int get id => 98;
}

class C99 with OddOps {
  @override
  int get id => 99;
}

class C100 with EvenOps {
  @override
  int get id => 100;
}

class C101 with OddOps {
  @override
  int get id => 101;
}

class C102 with EvenOps {
  @override
  int get id => 102;
}

class C103 with OddOps {
  @override
  int get id => 103;
}

class C104 with EvenOps {
  @override
  int get id => 104;
}

class C105 with OddOps {
  @override
  int get id => 105;
}

class C106 with EvenOps {
  @override
  int get id => 106;
}

class C107 with OddOps {
  @override
  int get id => 107;
}

class C108 with EvenOps {
  @override
  int get id => 108;
}

class C109 with OddOps {
  @override
  int get id => 109;
}

class C110 with EvenOps {
  @override
  int get id => 110;
}

class C111 with OddOps {
  @override
  int get id => 111;
}

class C112 with EvenOps {
  @override
  int get id => 112;
}

class C113 with OddOps {
  @override
  int get id => 113;
}

class C114 with EvenOps {
  @override
  int get id => 114;
}

class C115 with OddOps {
  @override
  int get id => 115;
}

class C116 with EvenOps {
  @override
  int get id => 116;
}

class C117 with OddOps {
  @override
  int get id => 117;
}

class C118 with EvenOps {
  @override
  int get id => 118;
}

class C119 with OddOps {
  @override
  int get id => 119;
}

class C120 with EvenOps {
  @override
  int get id => 120;
}

class C121 with OddOps {
  @override
  int get id => 121;
}

class C122 with EvenOps {
  @override
  int get id => 122;
}

class C123 with OddOps {
  @override
  int get id => 123;
}

class C124 with EvenOps {
  @override
  int get id => 124;
}

class C125 with OddOps {
  @override
  int get id => 125;
}

class C126 with EvenOps {
  @override
  int get id => 126;
}

class C127 with OddOps {
  @override
  int get id => 127;
}

List<dynamic> makeReceivers() => <dynamic>[
  C0(),
  C1(),
  C2(),
  C3(),
  C4(),
  C5(),
  C6(),
  C7(),
  C8(),
  C9(),
  C10(),
  C11(),
  C12(),
  C13(),
  C14(),
  C15(),
  C16(),
  C17(),
  C18(),
  C19(),
  C20(),
  C21(),
  C22(),
  C23(),
  C24(),
  C25(),
  C26(),
  C27(),
  C28(),
  C29(),
  C30(),
  C31(),
  C32(),
  C33(),
  C34(),
  C35(),
  C36(),
  C37(),
  C38(),
  C39(),
  C40(),
  C41(),
  C42(),
  C43(),
  C44(),
  C45(),
  C46(),
  C47(),
  C48(),
  C49(),
  C50(),
  C51(),
  C52(),
  C53(),
  C54(),
  C55(),
  C56(),
  C57(),
  C58(),
  C59(),
  C60(),
  C61(),
  C62(),
  C63(),
  C64(),
  C65(),
  C66(),
  C67(),
  C68(),
  C69(),
  C70(),
  C71(),
  C72(),
  C73(),
  C74(),
  C75(),
  C76(),
  C77(),
  C78(),
  C79(),
  C80(),
  C81(),
  C82(),
  C83(),
  C84(),
  C85(),
  C86(),
  C87(),
  C88(),
  C89(),
  C90(),
  C91(),
  C92(),
  C93(),
  C94(),
  C95(),
  C96(),
  C97(),
  C98(),
  C99(),
  C100(),
  C101(),
  C102(),
  C103(),
  C104(),
  C105(),
  C106(),
  C107(),
  C108(),
  C109(),
  C110(),
  C111(),
  C112(),
  C113(),
  C114(),
  C115(),
  C116(),
  C117(),
  C118(),
  C119(),
  C120(),
  C121(),
  C122(),
  C123(),
  C124(),
  C125(),
  C126(),
  C127(),
];

const List<int Function(dynamic)> kSelectors = <int Function(dynamic)>[
  callCompareTo,
  callAbs,
  callRemainder,
  callToSigned,
  callM0,
  callM1,
  callM2,
  callM3,
  callM4,
  callM5,
  callM6,
  callM7,
  callM8,
  callM9,
  callM10,
  callM11,
];

// Number of classes used to pre-warm each call site past
// FLAG_max_polymorphic_checks before workers start.
const int kWarmupCount = 8;

void checkSmi(int selectorIndex, int smi) {
  switch (selectorIndex) {
    case 0:
      Expect.equals(smi, callCompareTo(smi));
    case 1:
      Expect.equals(smi.abs(), callAbs(smi));
    case 2:
      Expect.equals(smi, callRemainder(smi));
    case 3:
      Expect.equals(smi, callToSigned(smi));
  }
}

void warmUpMegamorphicSites(List<dynamic> receivers) {
  for (final call in kSelectors) {
    for (int i = 0; i < kWarmupCount; i++) {
      Expect.equals(i, call(receivers[i]));
    }
  }
}

// Writers and readers sweep through the same selectors together so that
// MegamorphicCallStub lookups continuously race with InsertLocked entry writes
// and bucket array resizes across all 16 caches.
void runWorker(int workerId) {
  final receivers = makeReceivers();
  final n = receivers.length;
  final isReader = workerId.isOdd;

  for (int s = 0; s < kSelectors.length; s++) {
    final call = kSelectors[s];
    if (isReader) {
      // Spin over already-populated and incoming entries while writers insert
      // and resize cache `s`.
      for (int pass = 0; pass < 4; pass++) {
        for (int i = 0; i < n; i++) {
          Expect.equals(i, call(receivers[i]));
        }
        if (s < 4) {
          checkSmi(s, (pass % 3) - 1);
        }
      }
    } else {
      // Writers contend on the same insertion & resize sequence across `s`,
      // probing recent entries between insertions to trigger concurrent reads.
      for (int i = kWarmupCount; i < n; i++) {
        Expect.equals(i, call(receivers[i]));
        Expect.equals(i - 1, call(receivers[i - 1]));
        if (s < 4 && (i & 15) == 0) {
          checkSmi(s, ((i >> 4) % 3) - 1);
        }
      }
    }
  }
}

Future<void> worker((int, SendPort) message) async {
  final (workerId, replyPort) = message;
  final startPort = ReceivePort();
  replyPort.send(startPort.sendPort);
  await startPort.first;
  startPort.close();
  runWorker(workerId);
  replyPort.send(null);
}

Future<void> main() async {
  // Pre-warm all call sites past FLAG_max_polymorphic_checks so every worker
  // enters MegamorphicCallStub immediately.
  warmUpMegamorphicSites(makeReceivers());

  const numWorkers = 4;
  final doneFutures = <Future<void>>[];
  final startPorts = <SendPort>[];

  for (int i = 0; i < numWorkers; i++) {
    final port = ReceivePort();
    final errorPort = ReceivePort();
    final exitPort = ReceivePort();
    final ready = Completer<SendPort>();
    final done = Completer<void>();
    doneFutures.add(done.future);

    void cleanup() {
      port.close();
      errorPort.close();
      exitPort.close();
    }

    port.listen((message) {
      if (!ready.isCompleted) {
        ready.complete(message as SendPort);
      } else {
        if (!done.isCompleted) done.complete();
        cleanup();
      }
    });
    errorPort.listen((error) {
      final list = error as List<dynamic>;
      final err = StateError('Worker $i failed: ${list[0]}\n${list[1]}');
      if (!ready.isCompleted) ready.completeError(err);
      if (!done.isCompleted) done.completeError(err);
      cleanup();
    });
    exitPort.listen((_) {
      if (!done.isCompleted) {
        final err = StateError('Worker $i exited before reporting completion');
        if (!ready.isCompleted) ready.completeError(err);
        done.completeError(err);
      }
      cleanup();
    });

    await Isolate.spawn(
      worker,
      (i, port.sendPort),
      onError: errorPort.sendPort,
      onExit: exitPort.sendPort,
    );
    startPorts.add(await ready.future);
  }

  for (final startPort in startPorts) {
    startPort.send(null);
  }
  runWorker(numWorkers);

  await Future.wait(doneFutures);
}
