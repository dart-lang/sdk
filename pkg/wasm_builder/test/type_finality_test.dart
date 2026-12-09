// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:expect/expect.dart';
import 'package:wasm_builder/wasm_builder.dart';

void main() {
  testDefaultFinalAndRejectsSubtyping();
  testFunctionKeyIncludesFinality();
}

void testDefaultFinalAndRejectsSubtyping() {
  final types = TypesBuilder();
  final finalFn = types.defineFunction(const [], const []);
  final finalStruct = types.defineStruct(name: 'FinalStruct', brand: false);
  final finalArray = types.defineArray(
    name: 'FinalArray',
    elementType: FieldType(NumType.i32),
  );

  Expect.isTrue(finalFn.isFinal);
  Expect.isTrue(finalStruct.isFinal);
  Expect.isTrue(finalArray.isFinal);

  Expect.throws<StateError>(
    () => types.defineFunction(const [], const [], superType: finalFn),
  );
  Expect.throws<StateError>(
    () => types.defineStruct(name: 'Sub', superType: finalStruct, brand: false),
  );
  Expect.throws<StateError>(
    () => types.defineArray(
      name: 'SubArray',
      elementType: FieldType(NumType.i32),
      superType: finalArray,
    ),
  );
}

void testFunctionKeyIncludesFinality() {
  final types = TypesBuilder();
  final finalFn = types.defineFunction(const [NumType.i32], const []);
  final openFn = types.defineFunction(
    const [NumType.i32],
    const [],
    isFinal: false,
  );
  final openFnAgain = types.defineFunction(
    const [NumType.i32],
    const [],
    isFinal: false,
  );

  Expect.notIdentical(finalFn, openFn);
  Expect.identical(openFn, openFnAgain);
  Expect.isTrue(finalFn.isFinal);
  Expect.isFalse(openFn.isFinal);
}
