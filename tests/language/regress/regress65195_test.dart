// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regression test for https://github.com/dart-lang/sdk/issues/65195.
//
// A `final` static or top-level field must throw a `LateInitializationError`
// when its initializer triggers a reentrant initialization that assigns the
// field before the outer initializer finishes.

import 'package:expect/expect.dart';
import 'package:expect/variations.dart';

bool isFieldADIError(Object? error, String fieldName) {
  if (error is! Error) return false;
  if (!preciseErrorsWithDetails) return true;
  if (const bool.fromEnvironment('dart.tool.dart2js.minify')) return true;
  final message = error.toString();
  return message.startsWith('LateInitializationError: Field ') &&
      message.contains(fieldName) &&
      message.endsWith(' has been assigned during initialization.');
}

// 1. Original repro: non-nullable ref type (uses null sentinel in dart2wasm).
var nStr = 0;
final String finalStr = nStr++ == 0
    ? 'outer, inner read saw $finalStr'
    : 'inner';

// 2. Primitive type (uses explicit initialized flag in dart2wasm).
var nInt = 0;
final int finalInt = nInt++ == 0 ? finalInt + 1 : 16;

// 3. Nullable ref type (uses explicit initialized flag, even when inner value
// is `null`).
var nNullable = 0;
final String? finalNullable = nNullable++ == 0
    ? (finalNullable ?? 'outer')
    : null;

// 4. Static final field inside a class.
class Holder {
  static var nStatic = 0;
  static final String staticFinal = nStatic++ == 0
      ? 'outer:$staticFinal'
      : 'inner';
}

// 5. Non-final `var` fields must still allow reentrant initialization.
var nVarStr = 0;
String varStr = nVarStr++ == 0 ? 'outer:$varStr' : 'inner';

var nVarInt = 0;
int varInt = nVarInt++ == 0 ? varInt + 1 : 16;

// 6. Throwing initializer leaves field uninitialized so a retry succeeds.
var shouldThrowStr = true;
final String retryStr = shouldThrowStr ? (throw 'boom-str') : 'ok-str';

var shouldThrowInt = true;
final int retryInt = shouldThrowInt ? (throw 'boom-int') : 42;

// 7. Reentrant read inside `try/catch`: inner initialization must succeed, and
// the outer assignment must throw `LateInitializationError`, leaving the inner
// value stored.
var nCatch = 0;
String? innerObserved;
final String catchReentrant = () {
  if (nCatch++ == 0) {
    try {
      innerObserved = catchReentrant;
    } catch (e) {
      Expect.fail('Inner read should not throw: $e');
    }
    return 'outer';
  }
  return 'inner';
}();

void main() {
  // 1. Non-nullable ref (`final String`).
  Expect.throws(() => finalStr, (e) => isFieldADIError(e, 'finalStr'));
  Expect.equals('inner', finalStr);

  // 2. Primitive (`final int`).
  Expect.throws(() => finalInt, (e) => isFieldADIError(e, 'finalInt'));
  Expect.equals(16, finalInt);

  // 3. Nullable ref (`final String?`) initialized to `null` by inner call.
  Expect.throws(
    () => finalNullable,
    (e) => isFieldADIError(e, 'finalNullable'),
  );
  Expect.equals(null, finalNullable);

  // 4. Static final field.
  Expect.throws(
    () => Holder.staticFinal,
    (e) => isFieldADIError(e, 'staticFinal'),
  );
  Expect.equals('inner', Holder.staticFinal);

  // 5. Non-final `var` fields succeed without throwing.
  Expect.equals('outer:inner', varStr);
  Expect.equals(17, varInt);

  // 6. Throwing initializer retries cleanly once error condition clears.
  Expect.throws<String>(() => retryStr);
  shouldThrowStr = false;
  Expect.equals('ok-str', retryStr);

  Expect.throws<String>(() => retryInt);
  shouldThrowInt = false;
  Expect.equals(42, retryInt);

  // 7. Inner read succeeds, outer assignment throws, field retains inner value.
  Expect.throws(
    () => catchReentrant,
    (e) => isFieldADIError(e, 'catchReentrant'),
  );
  Expect.equals('inner', innerObserved);
  Expect.equals('inner', catchReentrant);
}
