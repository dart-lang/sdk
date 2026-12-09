// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:ffi';

@Native<Int32 Function(Int32, Double)>(symbol: 'foo')
external int nativeFoo(int a, double b);

int Function(int, double) asFunction(
  Pointer<NativeFunction<Int32 Function(Int32, Double)>> ptr,
) => ptr.asFunction();

Pointer<Void> Function(Pointer<Void>, int) asFunctionLeaf(
  Pointer<NativeFunction<Pointer<Void> Function(Pointer<Void>, IntPtr)>> ptr,
) => ptr.asFunction(isLeaf: true);

void asFunctionVoid(Pointer<NativeFunction<Void Function()>> ptr) {
  final f = ptr.asFunction<void Function()>();
  f();
}

@Native<Int64 Function(Handle, Int32)>(symbol: 'handle')
external int nativeHandle(Object a, int b);

int Function(Object) asFunctionHandleArg(
  Pointer<NativeFunction<Int64 Function(Handle)>> ptr,
) => ptr.asFunction();

@Native<Handle Function()>(symbol: 'returnHandle')
external String returnHandle();

Object Function() asFunctionHandleResult(
  Pointer<NativeFunction<Handle Function()>> ptr,
) => ptr.asFunction();

@Native<
  Int64 Function(
    Int64,
    Int64,
    Int64,
    Int64,
    Int64,
    Int64,
    Int64,
    Int64,
    Int64,
    Int64,
    Int64,
    Int64,
    Int64,
    Int64,
    Int64,
    Int64,
    Int64,
    Int64,
    Int64,
    Int64,
    Double,
    Double,
    Double,
    Double,
    Double,
    Double,
    Double,
    Double,
    Double,
    Double,
    Handle,
  )
>(symbol: 'manyArgs')
external int nativeManyArgs(
  int a0,
  int a1,
  int a2,
  int a3,
  int a4,
  int a5,
  int a6,
  int a7,
  int a8,
  int a9,
  int a10,
  int a11,
  int a12,
  int a13,
  int a14,
  int a15,
  int a16,
  int a17,
  int a18,
  int a19,
  double d0,
  double d1,
  double d2,
  double d3,
  double d4,
  double d5,
  double d6,
  double d7,
  double d8,
  double d9,
  Object h,
);

@Native<
  Int64 Function(
    Int64,
    Int64,
    Int64,
    Int64,
    Int64,
    Int64,
    Int64,
    Int64,
    Int64,
    Int64,
  )
>(symbol: 'manyArgsLeaf', isLeaf: true)
external int nativeManyArgsLeaf(
  int a0,
  int a1,
  int a2,
  int a3,
  int a4,
  int a5,
  int a6,
  int a7,
  int a8,
  int a9,
);

@Native<Int32 Function(Pointer<Void>, VarArgs<(Int32, Double, Int8)>)>(
  symbol: 'varargs',
)
external int nativeVarArgs(Pointer<Void> a, int b, double c, int d);

@Native<Void Function(Int64, VarArgs<()>)>(symbol: 'emptyVarargs')
external void nativeEmptyVarArgs(int a);

int Function(int, int, int, int, int, int, int, int, int, double)
asFunctionVarArgs(
  Pointer<
    NativeFunction<
      Int64 Function(
        Int64,
        VarArgs<
          (Int64, Int64, Int64, Int64, Int64, Int64, Int64, Int32, Double)
        >,
      )
    >
  >
  ptr,
) => ptr.asFunction(isLeaf: true);

@Packed(1)
final class PackedStruct extends Struct {
  @Int8()
  external int a;

  @Float()
  external double f;

  @Double()
  external double d;
}

int loadAbiSpecificInt(Pointer<Int> p) => p.value;

void storeAbiSpecificInt(Pointer<Int> p, int v) {
  p.value = v;
}

int loadAbiSpecificIntAtIndex(Pointer<IntPtr> p, int i) => p[i];

void storeAbiSpecificIntAtIndex(Pointer<IntPtr> p, int i, int v) {
  p[i] = v;
}

int loadCharAtIndex(Pointer<Char> p, int i) => p[i];

void main() {}
