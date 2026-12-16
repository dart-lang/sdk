// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:cfg/ir/types.dart';

/// Dart SIMD operation code.
///
/// Each opcode specifies:
/// - [name]: human-readable name for IR printing,
/// - [inputTypes]: expected operand types in order (receiver first for
///   instance operations),
/// - [resultType]: result type of the operation.
enum SimdOpcode(
  final String name,
  final List<CType> inputTypes,
  final CType resultType,
) {
  // Float32x4
  float32x4Factory('Float32x4 factory', const [
    DoubleType(),
    DoubleType(),
    DoubleType(),
    DoubleType(),
  ], const Float32x4Type()),
  float32x4Zero('Float32x4.zero', const [], const Float32x4Type()),
  float32x4Splat('Float32x4.splat', const [
    DoubleType(),
  ], const Float32x4Type()),
  float32x4FromInt32x4Bits('Float32x4.fromInt32x4Bits', const [
    Int32x4Type(),
  ], const Float32x4Type()),
  float32x4FromFloat64x2('Float32x4.fromFloat64x2', const [
    Float64x2Type(),
  ], const Float32x4Type()),
  float32x4Add('Float32x4.+', const [
    Float32x4Type(),
    Float32x4Type(),
  ], const Float32x4Type()),
  float32x4Sub('Float32x4.-', const [
    Float32x4Type(),
    Float32x4Type(),
  ], const Float32x4Type()),
  float32x4Mul('Float32x4.*', const [
    Float32x4Type(),
    Float32x4Type(),
  ], const Float32x4Type()),
  float32x4Div('Float32x4./', const [
    Float32x4Type(),
    Float32x4Type(),
  ], const Float32x4Type()),
  float32x4Negate('Float32x4.unary-', const [
    Float32x4Type(),
  ], const Float32x4Type()),
  float32x4Abs('Float32x4.abs', const [Float32x4Type()], const Float32x4Type()),
  float32x4Sqrt('Float32x4.sqrt', const [
    Float32x4Type(),
  ], const Float32x4Type()),
  float32x4Reciprocal('Float32x4.reciprocal', const [
    Float32x4Type(),
  ], const Float32x4Type()),
  float32x4ReciprocalSqrt('Float32x4.reciprocalSqrt', const [
    Float32x4Type(),
  ], const Float32x4Type()),
  float32x4Scale('Float32x4.scale', const [
    Float32x4Type(),
    DoubleType(),
  ], const Float32x4Type()),
  float32x4Min('Float32x4.min', const [
    Float32x4Type(),
    Float32x4Type(),
  ], const Float32x4Type()),
  float32x4Max('Float32x4.max', const [
    Float32x4Type(),
    Float32x4Type(),
  ], const Float32x4Type()),
  float32x4Equal('Float32x4.equal', const [
    Float32x4Type(),
    Float32x4Type(),
  ], const Int32x4Type()),
  float32x4NotEqual('Float32x4.notEqual', const [
    Float32x4Type(),
    Float32x4Type(),
  ], const Int32x4Type()),
  float32x4GreaterThan('Float32x4.greaterThan', const [
    Float32x4Type(),
    Float32x4Type(),
  ], const Int32x4Type()),
  float32x4GreaterThanOrEqual('Float32x4.greaterThanOrEqual', const [
    Float32x4Type(),
    Float32x4Type(),
  ], const Int32x4Type()),
  float32x4LessThan('Float32x4.lessThan', const [
    Float32x4Type(),
    Float32x4Type(),
  ], const Int32x4Type()),
  float32x4LessThanOrEqual('Float32x4.lessThanOrEqual', const [
    Float32x4Type(),
    Float32x4Type(),
  ], const Int32x4Type()),
  float32x4GetX('Float32x4.x', const [Float32x4Type()], const DoubleType()),
  float32x4GetY('Float32x4.y', const [Float32x4Type()], const DoubleType()),
  float32x4GetZ('Float32x4.z', const [Float32x4Type()], const DoubleType()),
  float32x4GetW('Float32x4.w', const [Float32x4Type()], const DoubleType()),
  float32x4GetSignMask('Float32x4.signMask', const [
    Float32x4Type(),
  ], const IntType()),
  float32x4WithX('Float32x4.withX', const [
    Float32x4Type(),
    DoubleType(),
  ], const Float32x4Type()),
  float32x4WithY('Float32x4.withY', const [
    Float32x4Type(),
    DoubleType(),
  ], const Float32x4Type()),
  float32x4WithZ('Float32x4.withZ', const [
    Float32x4Type(),
    DoubleType(),
  ], const Float32x4Type()),
  float32x4WithW('Float32x4.withW', const [
    Float32x4Type(),
    DoubleType(),
  ], const Float32x4Type()),
  // Shuffle operations assume the mask input is already checked to be in 0..255.
  float32x4Shuffle('Float32x4.shuffle', const [
    Float32x4Type(),
    IntType(),
  ], const Float32x4Type()),
  float32x4ShuffleMix('Float32x4.shuffleMix', const [
    Float32x4Type(),
    Float32x4Type(),
    IntType(),
  ], const Float32x4Type()),

  // Float64x2
  float64x2Factory('Float64x2 factory', const [
    DoubleType(),
    DoubleType(),
  ], const Float64x2Type()),
  float64x2Zero('Float64x2.zero', const [], const Float64x2Type()),
  float64x2Splat('Float64x2.splat', const [
    DoubleType(),
  ], const Float64x2Type()),
  float64x2FromFloat32x4('Float64x2.fromFloat32x4', const [
    Float32x4Type(),
  ], const Float64x2Type()),
  float64x2Add('Float64x2.+', const [
    Float64x2Type(),
    Float64x2Type(),
  ], const Float64x2Type()),
  float64x2Sub('Float64x2.-', const [
    Float64x2Type(),
    Float64x2Type(),
  ], const Float64x2Type()),
  float64x2Mul('Float64x2.*', const [
    Float64x2Type(),
    Float64x2Type(),
  ], const Float64x2Type()),
  float64x2Div('Float64x2./', const [
    Float64x2Type(),
    Float64x2Type(),
  ], const Float64x2Type()),
  float64x2Negate('Float64x2.unary-', const [
    Float64x2Type(),
  ], const Float64x2Type()),
  float64x2Abs('Float64x2.abs', const [Float64x2Type()], const Float64x2Type()),
  float64x2Sqrt('Float64x2.sqrt', const [
    Float64x2Type(),
  ], const Float64x2Type()),
  float64x2Scale('Float64x2.scale', const [
    Float64x2Type(),
    DoubleType(),
  ], const Float64x2Type()),
  float64x2Min('Float64x2.min', const [
    Float64x2Type(),
    Float64x2Type(),
  ], const Float64x2Type()),
  float64x2Max('Float64x2.max', const [
    Float64x2Type(),
    Float64x2Type(),
  ], const Float64x2Type()),
  float64x2GetX('Float64x2.x', const [Float64x2Type()], const DoubleType()),
  float64x2GetY('Float64x2.y', const [Float64x2Type()], const DoubleType()),
  float64x2GetSignMask('Float64x2.signMask', const [
    Float64x2Type(),
  ], const IntType()),
  float64x2WithX('Float64x2.withX', const [
    Float64x2Type(),
    DoubleType(),
  ], const Float64x2Type()),
  float64x2WithY('Float64x2.withY', const [
    Float64x2Type(),
    DoubleType(),
  ], const Float64x2Type()),

  // Int32x4
  int32x4Factory('Int32x4 factory', const [
    IntType(),
    IntType(),
    IntType(),
    IntType(),
  ], const Int32x4Type()),
  // BoolType inputs are Dart bools mapped to -1 (true) or 0 (false).
  int32x4BoolFactory('Int32x4.bool', const [
    BoolType(),
    BoolType(),
    BoolType(),
    BoolType(),
  ], const Int32x4Type()),
  int32x4Splat('Int32x4.splat', const [IntType()], const Int32x4Type()),
  int32x4FromFloat32x4Bits('Int32x4.fromFloat32x4Bits', const [
    Float32x4Type(),
  ], const Int32x4Type()),
  int32x4Add('Int32x4.+', const [
    Int32x4Type(),
    Int32x4Type(),
  ], const Int32x4Type()),
  int32x4Sub('Int32x4.-', const [
    Int32x4Type(),
    Int32x4Type(),
  ], const Int32x4Type()),
  int32x4Mul('Int32x4.*', const [
    Int32x4Type(),
    Int32x4Type(),
  ], const Int32x4Type()),
  int32x4BitAnd('Int32x4.&', const [
    Int32x4Type(),
    Int32x4Type(),
  ], const Int32x4Type()),
  int32x4BitOr('Int32x4.|', const [
    Int32x4Type(),
    Int32x4Type(),
  ], const Int32x4Type()),
  int32x4BitXor('Int32x4.^', const [
    Int32x4Type(),
    Int32x4Type(),
  ], const Int32x4Type()),
  int32x4AndNot('Int32x4.andNot', const [
    Int32x4Type(),
    Int32x4Type(),
  ], const Int32x4Type()),
  int32x4Not('Int32x4.~', const [Int32x4Type()], const Int32x4Type()),
  int32x4Negate('Int32x4.unary-', const [Int32x4Type()], const Int32x4Type()),
  int32x4Abs('Int32x4.abs', const [Int32x4Type()], const Int32x4Type()),
  // Shift operations mask the shift count with & 31 and never throw.
  int32x4Shl('Int32x4.<<', const [
    Int32x4Type(),
    IntType(),
  ], const Int32x4Type()),
  int32x4ShrS('Int32x4.>>', const [
    Int32x4Type(),
    IntType(),
  ], const Int32x4Type()),
  int32x4ShrU('Int32x4.>>>', const [
    Int32x4Type(),
    IntType(),
  ], const Int32x4Type()),
  int32x4Min('Int32x4.min', const [
    Int32x4Type(),
    Int32x4Type(),
  ], const Int32x4Type()),
  int32x4Max('Int32x4.max', const [
    Int32x4Type(),
    Int32x4Type(),
  ], const Int32x4Type()),
  int32x4Equal('Int32x4.equal', const [
    Int32x4Type(),
    Int32x4Type(),
  ], const Int32x4Type()),
  int32x4NotEqual('Int32x4.notEqual', const [
    Int32x4Type(),
    Int32x4Type(),
  ], const Int32x4Type()),
  int32x4GreaterThan('Int32x4.greaterThan', const [
    Int32x4Type(),
    Int32x4Type(),
  ], const Int32x4Type()),
  int32x4GreaterThanOrEqual('Int32x4.greaterThanOrEqual', const [
    Int32x4Type(),
    Int32x4Type(),
  ], const Int32x4Type()),
  int32x4LessThan('Int32x4.lessThan', const [
    Int32x4Type(),
    Int32x4Type(),
  ], const Int32x4Type()),
  int32x4LessThanOrEqual('Int32x4.lessThanOrEqual', const [
    Int32x4Type(),
    Int32x4Type(),
  ], const Int32x4Type()),
  int32x4GetX('Int32x4.x', const [Int32x4Type()], const IntType()),
  int32x4GetY('Int32x4.y', const [Int32x4Type()], const IntType()),
  int32x4GetZ('Int32x4.z', const [Int32x4Type()], const IntType()),
  int32x4GetW('Int32x4.w', const [Int32x4Type()], const IntType()),
  // Flag getters and anyTrue/allTrue return Dart bools (non-zero lane is true).
  int32x4GetFlagX('Int32x4.flagX', const [Int32x4Type()], const BoolType()),
  int32x4GetFlagY('Int32x4.flagY', const [Int32x4Type()], const BoolType()),
  int32x4GetFlagZ('Int32x4.flagZ', const [Int32x4Type()], const BoolType()),
  int32x4GetFlagW('Int32x4.flagW', const [Int32x4Type()], const BoolType()),
  int32x4GetSignMask('Int32x4.signMask', const [
    Int32x4Type(),
  ], const IntType()),
  int32x4AnyTrue('Int32x4.anyTrue', const [Int32x4Type()], const BoolType()),
  int32x4AllTrue('Int32x4.allTrue', const [Int32x4Type()], const BoolType()),
  int32x4WithX('Int32x4.withX', const [
    Int32x4Type(),
    IntType(),
  ], const Int32x4Type()),
  int32x4WithY('Int32x4.withY', const [
    Int32x4Type(),
    IntType(),
  ], const Int32x4Type()),
  int32x4WithZ('Int32x4.withZ', const [
    Int32x4Type(),
    IntType(),
  ], const Int32x4Type()),
  int32x4WithW('Int32x4.withW', const [
    Int32x4Type(),
    IntType(),
  ], const Int32x4Type()),
  // BoolType input is a Dart bool mapped to -1 (true) or 0 (false).
  int32x4WithFlagX('Int32x4.withFlagX', const [
    Int32x4Type(),
    BoolType(),
  ], const Int32x4Type()),
  int32x4WithFlagY('Int32x4.withFlagY', const [
    Int32x4Type(),
    BoolType(),
  ], const Int32x4Type()),
  int32x4WithFlagZ('Int32x4.withFlagZ', const [
    Int32x4Type(),
    BoolType(),
  ], const Int32x4Type()),
  int32x4WithFlagW('Int32x4.withFlagW', const [
    Int32x4Type(),
    BoolType(),
  ], const Int32x4Type()),
  // Shuffle operations assume the mask input is already checked to be in 0..255.
  int32x4Shuffle('Int32x4.shuffle', const [
    Int32x4Type(),
    IntType(),
  ], const Int32x4Type()),
  int32x4ShuffleMix('Int32x4.shuffleMix', const [
    Int32x4Type(),
    Int32x4Type(),
    IntType(),
  ], const Int32x4Type()),
  int32x4Select('Int32x4.select', const [
    Int32x4Type(),
    Float32x4Type(),
    Float32x4Type(),
  ], const Float32x4Type());

  int get inputCount => inputTypes.length;
}
