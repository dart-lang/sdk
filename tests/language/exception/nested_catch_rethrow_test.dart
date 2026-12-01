// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:expect/async_helper.dart';
import 'package:expect/expect.dart';
import 'package:expect/variations.dart';

// Prevent inlining and Binaryen duplicate-function-elimination so `exception1`
// and `exception2` remain distinct frames in stack traces when unminified.
@pragma('wasm:never-inline')
void exception1(String e) {
  if (identical(e, '1')) return;
  throw e;
}

@pragma('wasm:never-inline')
void exception2(String e) {
  if (identical(e, '2')) return;
  throw e;
}

Future<void> doThrow1() async {
  try {
    exception1('outer');
  } on Object {
    try {
      exception2('inner');
    } on Object {
      // ignore
    }
    rethrow;
  }
}

Future<void> doThrow2() async {
  try {
    exception2('outer');
  } on Object {
    try {
      exception1('inner');
    } on Object {
      try {
        exception1('more inner');
      } on Object {
        // ignore
      }
    }
    rethrow;
  }
}

Future<void> doThrow3() async {
  try {
    exception1('outer');
  } on Object {
    try {
      // don't throw
    } on Object {
      try {
        // also don't throw
      } on Object {
        // ignore
      }
    }
    rethrow;
  }
}

Future<void> doThrow4() async {
  try {
    exception1('outer');
  } on Object {
    try {
      exception2('inner');
    } on bool {}
    rethrow;
  }
}

Future<void> doThrow5(int v) async {
  await Future.delayed(Duration(milliseconds: 10));
  throw StateError('error $v');
}

Stream<int> _readLoop() async* {
  try {
    while (true) {
      yield 1;
      await doThrow5(0);
    }
  } catch (e) {
    throw StateError('converted');
  } finally {
    try {
      await doThrow5(1);
    } catch (e) {
      Expect.isTrue('$e'.contains('error 1'));
    }
  }
}

@pragma('wasm:never-inline')
Future<void> _failAsync(String what) async {
  await Future<void>.delayed(Duration.zero);
  exception1(what);
}

// Regression test for https://github.com/dart-lang/sdk/issues/64892:
// `rethrow` after a nested try/catch inside an enclosing try/finally.
Future<void> rethrowAfterNestedCatchInTryFinally(List<String> log) async {
  try {
    try {
      await _failAsync('main');
    } catch (_) {
      try {
        exception2('inner');
      } catch (_) {
        log.add('inner-caught');
      }
      rethrow;
    }
  } finally {
    log.add('finally');
  }
}

// `rethrow` after a nested try/catch inside an enclosing try/catch.
Future<(Object, StackTrace)?> rethrowAfterNestedCatchInTryCatch() async {
  try {
    try {
      await _failAsync('main-enclosing-catch');
    } catch (_) {
      try {
        exception2('inner');
      } catch (_) {}
      rethrow;
    }
  } catch (e, s) {
    return (e, s);
  }
  return null;
}

// `rethrow` after a nested try/catch that suspends (`await`) inside the inner
// catch block (no enclosing try).
Future<void> rethrowAfterAwaitInInnerCatch() async {
  try {
    await _failAsync('outer-await-inner-catch');
  } catch (_) {
    try {
      exception2('inner');
    } catch (_) {
      await Future<void>.delayed(Duration.zero);
    }
    rethrow;
  }
}

// `rethrow` after a nested try/catch where the inner try has multiple CFG
// blocks and throws before an `await` (no enclosing try).
Future<void> rethrowAfterThrowBeforeAwaitInInnerTry(bool shouldThrow) async {
  try {
    await _failAsync('outer-multi-block-inner-try');
  } catch (_) {
    try {
      if (shouldThrow) {
        exception2('inner');
      }
      await Future<void>.delayed(Duration.zero);
    } catch (_) {}
    rethrow;
  }
}

// `rethrow` with unboxed primitive catch guards (`int`, `bool`) across nested
// try/catch and `await` inside enclosing try/finally.
@pragma('wasm:never-inline')
@pragma('vm:never-inline')
@pragma('dart2js:noInline')
void throwValue(Object value) {
  if (identical(value, '3')) return;
  throw value;
}

Future<void> rethrowUnboxedInt(List<String> log) async {
  try {
    try {
      await Future<void>.delayed(Duration.zero);
      throwValue(42);
    } on int {
      try {
        exception2('inner');
      } catch (_) {}
      await Future<void>.delayed(Duration.zero);
      rethrow;
    }
  } finally {
    log.add('int-finally');
  }
}

Future<void> rethrowUnboxedBool(List<String> log) async {
  try {
    try {
      await Future<void>.delayed(Duration.zero);
      throwValue(true);
    } on bool {
      try {
        exception2('inner');
      } catch (_) {}
      await Future<void>.delayed(Duration.zero);
      rethrow;
    }
  } finally {
    log.add('bool-finally');
  }
}

// Inner and outer `rethrow` together: inner catch rethrows after an `await`,
// middle try catches and verifies the inner exception, then outer catch
// rethrows the outer exception.
Future<void> innerAndOuterRethrow(List<String> log) async {
  try {
    try {
      await _failAsync('outer');
    } catch (_) {
      try {
        try {
          exception2('inner');
        } catch (_) {
          await Future<void>.delayed(Duration.zero);
          rethrow;
        }
      } catch (e, s) {
        Expect.equals('inner', e);
        if (symbolicUnminifiedStackTraces) {
          Expect.isTrue('$s'.contains('exception2'));
        }
        log.add('middle-caught-inner');
      }
      rethrow;
    }
  } finally {
    log.add('finally');
  }
}

// Multi-clause try/catch with `rethrow` in a later clause after a nested
// try/catch and `await`.
Future<void> rethrowInLaterCatchClause(List<String> log) async {
  const error = FormatException('later-clause');
  try {
    try {
      await Future<void>.delayed(Duration.zero);
      throwValue(error);
    } on StateError {
      Expect.fail('should not match StateError');
    } on FormatException catch (e) {
      Expect.identical(error, e);
      try {
        exception2('inner');
      } catch (_) {
        log.add('inner-caught');
      }
      await Future<void>.delayed(Duration.zero);
      rethrow;
    }
  } finally {
    log.add('finally');
  }
}

// Guard failure on the last catch clause inside an enclosing try/finally.
Future<void> unmatchedCatchGuardInTryFinally(List<String> log) async {
  try {
    try {
      await _failAsync('unmatched');
    } on int {
      Expect.fail('should not match int');
    }
  } finally {
    log.add('unmatched-finally');
  }
}

// `rethrow` after nested try/catch inside a loop (loop context capture).
Future<void> rethrowInLoop(List<String> log) async {
  for (int i = 0; i < 2; i++) {
    try {
      try {
        await _failAsync('loop-$i');
      } catch (_) {
        try {
          exception2('inner-$i');
        } catch (_) {
          await Future<void>.delayed(Duration.zero);
        }
        rethrow;
      }
    } catch (e, s) {
      log.add('$e');
      if (symbolicUnminifiedStackTraces) {
        Expect.isTrue('$s'.contains('exception1'));
      }
    }
  }
}

// `sync*` equivalent with `yield` and nested try/catch + rethrow inside
// enclosing try/finally.
Iterable<int> syncStarRethrowAfterNestedCatch(List<String> log) sync* {
  try {
    try {
      yield 1;
      exception1('sync-star-outer');
    } catch (_) {
      try {
        yield 2;
        exception2('sync-star-inner');
      } catch (_) {
        yield 3;
        log.add('sync-star-inner-caught');
      }
      rethrow;
    }
  } finally {
    yield 4;
    log.add('sync-star-finally');
  }
}

Future<void> expectThrows(
  Future<void> Function() fn,
  Object expectedError,
  String expectedFrame,
) async {
  try {
    await fn();
    Expect.fail('should throw');
  } catch (e, s) {
    Expect.equals(expectedError, e);
    if (symbolicUnminifiedStackTraces) {
      Expect.isTrue('$s'.contains(expectedFrame));
    }
  }
}

void main() async {
  asyncStart();

  await expectThrows(doThrow1, 'outer', 'exception1');
  await expectThrows(doThrow2, 'outer', 'exception2');
  await expectThrows(doThrow3, 'outer', 'exception1');
  await expectThrows(doThrow4, 'inner', 'exception2');

  try {
    await for (var _ in _readLoop()) {}
  } catch (e) {
    Expect.isTrue('$e'.contains('converted'));
  }

  {
    final log = <String>[];
    await expectThrows(
      () => rethrowAfterNestedCatchInTryFinally(log),
      'main',
      'exception1',
    );
    Expect.listEquals(['inner-caught', 'finally'], log);
  }

  {
    final result = await rethrowAfterNestedCatchInTryCatch();
    Expect.isNotNull(result);
    final (e, s) = result!;
    Expect.equals('main-enclosing-catch', e);
    if (symbolicUnminifiedStackTraces) {
      Expect.isTrue('$s'.contains('exception1'));
    }
  }

  await expectThrows(
    rethrowAfterAwaitInInnerCatch,
    'outer-await-inner-catch',
    'exception1',
  );

  await expectThrows(
    () => rethrowAfterThrowBeforeAwaitInInnerTry(true),
    'outer-multi-block-inner-try',
    'exception1',
  );

  {
    final log = <String>[];
    await expectThrows(() => rethrowUnboxedInt(log), 42, 'throwValue');
    await expectThrows(() => rethrowUnboxedBool(log), true, 'throwValue');
    Expect.listEquals(['int-finally', 'bool-finally'], log);
  }

  {
    final log = <String>[];
    await expectThrows(() => innerAndOuterRethrow(log), 'outer', 'exception1');
    Expect.listEquals(['middle-caught-inner', 'finally'], log);
  }

  {
    final log = <String>[];
    await expectThrows(
      () => rethrowInLaterCatchClause(log),
      const FormatException('later-clause'),
      'throwValue',
    );
    Expect.listEquals(['inner-caught', 'finally'], log);
  }

  {
    final log = <String>[];
    await expectThrows(
      () => unmatchedCatchGuardInTryFinally(log),
      'unmatched',
      'exception1',
    );
    Expect.listEquals(['unmatched-finally'], log);
  }

  {
    final log = <String>[];
    await rethrowInLoop(log);
    Expect.listEquals(['loop-0', 'loop-1'], log);
  }

  {
    final log = <String>[];
    final yielded = <int>[];
    try {
      for (final x in syncStarRethrowAfterNestedCatch(log)) {
        yielded.add(x);
      }
      Expect.fail('should throw');
    } catch (e, s) {
      Expect.equals('sync-star-outer', e);
      if (symbolicUnminifiedStackTraces) {
        Expect.isTrue('$s'.contains('exception1'));
      }
    }
    Expect.listEquals([1, 2, 3, 4], yielded);
    Expect.listEquals(['sync-star-inner-caught', 'sync-star-finally'], log);
  }

  asyncEnd();
}
