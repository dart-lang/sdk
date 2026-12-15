// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:cfg/ir/global_context.dart';
import 'package:cfg/ir/types.dart';
import 'package:kernel/ast.dart' as ast;
import 'package:kernel/class_hierarchy.dart' show ClassHierarchy;
import 'package:kernel/core_types.dart' show CoreTypes;
import 'package:kernel/type_environment.dart';
import 'package:test/test.dart';

import '../test_helpers.dart';

void main() {
  final component = readVmPlatformKernelFile();
  final coreTypes = CoreTypes(component);
  final coreLibraries = coreTypes.index;
  final classHierarchy = ClassHierarchy(component, coreTypes);
  final typeEnvironment = TypeEnvironment(coreTypes, classHierarchy);
  final globalContext = GlobalContext(
    typeEnvironment: typeEnvironment,
    coreLibraries: coreLibraries,
  );

  setUp(() {
    GlobalContext.setCurrentContext(globalContext);
  });

  tearDown(() {
    GlobalContext.setCurrentContext(null);
  });

  test('int', () {
    final intDartType = coreTypes.intNonNullableRawType;
    expect(IntType(), equals(IntType(intDartType)));
    expect(IntType(), equals(CType.fromStaticType(intDartType)));

    expect(IntType().kind, equals(TypeKind.intType));
    expect(IntType().dartType, equals(intDartType));
    expect(IntType().canBeNull, isFalse);
    expect(IntType().isNullable, isFalse);
    expect(IntType().toNonNullableType, equals(IntType()));
    expect(IntType().hashCode, equals(IntType(intDartType).hashCode));
    expect(IntType().canBeInt, isTrue);
    expect(IntType().canBeDouble, isFalse);
    expect(IntType().canBeNum, isTrue);
    expect(IntType().canBeString, isFalse);
    expect(IntType().canBeFuture, isFalse);

    expect(IntType(intDartType).kind, equals(TypeKind.intType));
    expect(IntType(intDartType).dartType, equals(intDartType));
    expect(IntType(intDartType).canBeInt, isTrue);
    expect(IntType(intDartType).canBeDouble, isFalse);
    expect(IntType(intDartType).canBeNum, isTrue);
    expect(IntType(intDartType).canBeFuture, isFalse);

    final smiClass = coreTypes.index.getClass('dart:core', '_Smi');
    final smiDartType = ast.InterfaceType(
      smiClass,
      ast.Nullability.nonNullable,
    );
    expect(IntType(smiDartType), equals(CType.fromStaticType(smiDartType)));
    expect(IntType(smiDartType).kind, equals(TypeKind.intType));
    expect(IntType(smiDartType).dartType, equals(smiDartType));
    expect(IntType(smiDartType).canBeInt, isTrue);
    expect(IntType(smiDartType).canBeDouble, isFalse);
    expect(IntType(smiDartType).canBeNum, isTrue);
    expect(IntType(smiDartType).canBeFuture, isFalse);

    expect(IntType(smiDartType).isSubtypeOf(const IntType()), isTrue);
    expect(IntType().isSubtypeOf(IntType(smiDartType)), isFalse);
    expect(IntType().isSubtypeOf(DoubleType()), isFalse);
    expect(IntType().isSubtypeOf(BoolType()), isFalse);
    expect(IntType().isSubtypeOf(StringType()), isFalse);
    expect(IntType().isSubtypeOf(Float32x4Type()), isFalse);
    expect(IntType().isSubtypeOf(Float64x2Type()), isFalse);
    expect(IntType().isSubtypeOf(Int32x4Type()), isFalse);
    expect(IntType().isSubtypeOf(ObjectType()), isTrue);
    expect(IntType().isSubtypeOf(TopType()), isTrue);
    expect(IntType().isSubtypeOf(NullType()), isFalse);
    expect(IntType().isSubtypeOf(NeverType()), isFalse);
    expect(
      IntType().isSubtypeOf(StaticType(coreTypes.listNonNullableRawType)),
      isFalse,
    );
  });

  test('double', () {
    final doubleDartType = coreTypes.doubleNonNullableRawType;
    expect(DoubleType(), equals(DoubleType(doubleDartType)));
    expect(DoubleType(), equals(CType.fromStaticType(doubleDartType)));

    expect(DoubleType().kind, equals(TypeKind.doubleType));
    expect(DoubleType().dartType, equals(doubleDartType));
    expect(DoubleType().hashCode, equals(DoubleType(doubleDartType).hashCode));
    expect(DoubleType().canBeNull, isFalse);
    expect(DoubleType().isNullable, isFalse);
    expect(DoubleType().toNonNullableType, equals(DoubleType()));
    expect(DoubleType().canBeInt, isFalse);
    expect(DoubleType().canBeDouble, isTrue);
    expect(DoubleType().canBeNum, isTrue);
    expect(DoubleType().canBeString, isFalse);
    expect(DoubleType().canBeFuture, isFalse);

    expect(DoubleType(doubleDartType).kind, equals(TypeKind.doubleType));
    expect(DoubleType(doubleDartType).dartType, equals(doubleDartType));

    expect(DoubleType().isSubtypeOf(IntType()), isFalse);
    expect(DoubleType().isSubtypeOf(DoubleType()), isTrue);
    expect(DoubleType().isSubtypeOf(BoolType()), isFalse);
    expect(DoubleType().isSubtypeOf(StringType()), isFalse);
    expect(DoubleType().isSubtypeOf(Float32x4Type()), isFalse);
    expect(DoubleType().isSubtypeOf(Float64x2Type()), isFalse);
    expect(DoubleType().isSubtypeOf(Int32x4Type()), isFalse);
    expect(DoubleType().isSubtypeOf(ObjectType()), isTrue);
    expect(DoubleType().isSubtypeOf(TopType()), isTrue);
    expect(DoubleType().isSubtypeOf(NullType()), isFalse);
    expect(DoubleType().isSubtypeOf(NeverType()), isFalse);
    expect(
      DoubleType().isSubtypeOf(StaticType(coreTypes.listNonNullableRawType)),
      isFalse,
    );
  });

  test('bool', () {
    final boolDartType = coreTypes.boolNonNullableRawType;
    expect(BoolType(), equals(BoolType(boolDartType)));
    expect(BoolType(), equals(CType.fromStaticType(boolDartType)));

    expect(BoolType().kind, equals(TypeKind.boolType));
    expect(BoolType().dartType, equals(boolDartType));
    expect(BoolType().hashCode, equals(BoolType(boolDartType).hashCode));
    expect(BoolType().canBeNull, isFalse);
    expect(BoolType().isNullable, isFalse);
    expect(BoolType().toNonNullableType, equals(BoolType()));
    expect(BoolType().canBeInt, isFalse);
    expect(BoolType().canBeDouble, isFalse);
    expect(BoolType().canBeNum, isFalse);
    expect(BoolType().canBeString, isFalse);
    expect(BoolType().canBeFuture, isFalse);

    expect(BoolType(boolDartType).kind, equals(TypeKind.boolType));
    expect(BoolType(boolDartType).dartType, equals(boolDartType));

    expect(BoolType().isSubtypeOf(IntType()), isFalse);
    expect(BoolType().isSubtypeOf(DoubleType()), isFalse);
    expect(BoolType().isSubtypeOf(BoolType()), isTrue);
    expect(BoolType().isSubtypeOf(StringType()), isFalse);
    expect(BoolType().isSubtypeOf(Float32x4Type()), isFalse);
    expect(BoolType().isSubtypeOf(Float64x2Type()), isFalse);
    expect(BoolType().isSubtypeOf(Int32x4Type()), isFalse);
    expect(BoolType().isSubtypeOf(ObjectType()), isTrue);
    expect(BoolType().isSubtypeOf(TopType()), isTrue);
    expect(BoolType().isSubtypeOf(NullType()), isFalse);
    expect(BoolType().isSubtypeOf(NeverType()), isFalse);
    expect(
      BoolType().isSubtypeOf(StaticType(coreTypes.listNonNullableRawType)),
      isFalse,
    );
  });

  test('string', () {
    final stringDartType = coreTypes.stringNonNullableRawType;
    expect(StringType(), equals(StringType(stringDartType)));
    expect(StringType(), equals(CType.fromStaticType(stringDartType)));

    expect(StringType().kind, equals(TypeKind.stringType));
    expect(StringType().dartType, equals(stringDartType));
    expect(StringType().hashCode, equals(StringType(stringDartType).hashCode));
    expect(StringType().canBeNull, isFalse);
    expect(StringType().isNullable, isFalse);
    expect(StringType().toNonNullableType, equals(StringType()));
    expect(StringType().canBeInt, isFalse);
    expect(StringType().canBeDouble, isFalse);
    expect(StringType().canBeNum, isFalse);
    expect(StringType().canBeString, isTrue);
    expect(StringType().canBeFuture, isFalse);

    expect(StringType(stringDartType).kind, equals(TypeKind.stringType));
    expect(StringType(stringDartType).dartType, equals(stringDartType));

    expect(StringType().isSubtypeOf(IntType()), isFalse);
    expect(StringType().isSubtypeOf(DoubleType()), isFalse);
    expect(StringType().isSubtypeOf(BoolType()), isFalse);
    expect(StringType().isSubtypeOf(StringType()), isTrue);
    expect(StringType().isSubtypeOf(Float32x4Type()), isFalse);
    expect(StringType().isSubtypeOf(Float64x2Type()), isFalse);
    expect(StringType().isSubtypeOf(Int32x4Type()), isFalse);
    expect(StringType().isSubtypeOf(ObjectType()), isTrue);
    expect(StringType().isSubtypeOf(TopType()), isTrue);
    expect(StringType().isSubtypeOf(NullType()), isFalse);
    expect(StringType().isSubtypeOf(NeverType()), isFalse);
    expect(
      StringType().isSubtypeOf(StaticType(coreTypes.listNonNullableRawType)),
      isFalse,
    );
    final comparableClass = coreTypes.index.getClass('dart:core', 'Comparable');
    final comparableType = ast.InterfaceType(
      comparableClass,
      ast.Nullability.nonNullable,
      ast.DartTypeList.dynamic1,
    );
    expect(StringType().isSubtypeOf(StaticType(comparableType)), isTrue);
  });

  test('float32x4', () {
    final float32x4DartType = coreTypes.nonNullableRawType(
      coreTypes.index.getClass('dart:typed_data', 'Float32x4'),
    );
    expect(Float32x4Type(), equals(Float32x4Type(float32x4DartType)));
    expect(Float32x4Type(), equals(CType.fromStaticType(float32x4DartType)));

    expect(Float32x4Type().kind, equals(TypeKind.float32x4Type));
    expect(Float32x4Type().dartType, equals(float32x4DartType));
    expect(
      Float32x4Type().hashCode,
      equals(Float32x4Type(float32x4DartType).hashCode),
    );
    expect(Float32x4Type().canBeNull, isFalse);
    expect(Float32x4Type().isNullable, isFalse);
    expect(Float32x4Type().toNonNullableType, equals(Float32x4Type()));
    expect(Float32x4Type().canBeInt, isFalse);
    expect(Float32x4Type().canBeDouble, isFalse);
    expect(Float32x4Type().canBeNum, isFalse);
    expect(Float32x4Type().canBeFuture, isFalse);

    expect(
      Float32x4Type(float32x4DartType).kind,
      equals(TypeKind.float32x4Type),
    );
    expect(
      Float32x4Type(float32x4DartType).dartType,
      equals(float32x4DartType),
    );

    expect(Float32x4Type().isSubtypeOf(IntType()), isFalse);
    expect(Float32x4Type().isSubtypeOf(DoubleType()), isFalse);
    expect(Float32x4Type().isSubtypeOf(BoolType()), isFalse);
    expect(Float32x4Type().isSubtypeOf(StringType()), isFalse);
    expect(Float32x4Type().isSubtypeOf(Float32x4Type()), isTrue);
    expect(Float32x4Type().isSubtypeOf(Float64x2Type()), isFalse);
    expect(Float32x4Type().isSubtypeOf(Int32x4Type()), isFalse);
    expect(Float32x4Type().isSubtypeOf(ObjectType()), isTrue);
    expect(Float32x4Type().isSubtypeOf(TopType()), isTrue);
    expect(Float32x4Type().isSubtypeOf(NullType()), isFalse);
    expect(Float32x4Type().isSubtypeOf(NeverType()), isFalse);
    expect(
      Float32x4Type().isSubtypeOf(StaticType(coreTypes.listNonNullableRawType)),
      isFalse,
    );
  });

  test('float64x2', () {
    final float64x2DartType = coreTypes.nonNullableRawType(
      coreTypes.index.getClass('dart:typed_data', 'Float64x2'),
    );
    expect(Float64x2Type(), equals(Float64x2Type(float64x2DartType)));
    expect(Float64x2Type(), equals(CType.fromStaticType(float64x2DartType)));

    expect(Float64x2Type().kind, equals(TypeKind.float64x2Type));
    expect(Float64x2Type().dartType, equals(float64x2DartType));
    expect(
      Float64x2Type().hashCode,
      equals(Float64x2Type(float64x2DartType).hashCode),
    );
    expect(Float64x2Type().canBeNull, isFalse);
    expect(Float64x2Type().isNullable, isFalse);
    expect(Float64x2Type().toNonNullableType, equals(Float64x2Type()));
    expect(Float64x2Type().canBeInt, isFalse);
    expect(Float64x2Type().canBeDouble, isFalse);
    expect(Float64x2Type().canBeNum, isFalse);
    expect(Float64x2Type().canBeFuture, isFalse);

    expect(
      Float64x2Type(float64x2DartType).kind,
      equals(TypeKind.float64x2Type),
    );
    expect(
      Float64x2Type(float64x2DartType).dartType,
      equals(float64x2DartType),
    );

    expect(Float64x2Type().isSubtypeOf(IntType()), isFalse);
    expect(Float64x2Type().isSubtypeOf(DoubleType()), isFalse);
    expect(Float64x2Type().isSubtypeOf(BoolType()), isFalse);
    expect(Float64x2Type().isSubtypeOf(StringType()), isFalse);
    expect(Float64x2Type().isSubtypeOf(Float32x4Type()), isFalse);
    expect(Float64x2Type().isSubtypeOf(Float64x2Type()), isTrue);
    expect(Float64x2Type().isSubtypeOf(Int32x4Type()), isFalse);
    expect(Float64x2Type().isSubtypeOf(ObjectType()), isTrue);
    expect(Float64x2Type().isSubtypeOf(TopType()), isTrue);
    expect(Float64x2Type().isSubtypeOf(NullType()), isFalse);
    expect(Float64x2Type().isSubtypeOf(NeverType()), isFalse);
    expect(
      Float64x2Type().isSubtypeOf(StaticType(coreTypes.listNonNullableRawType)),
      isFalse,
    );
  });

  test('int32x4', () {
    final int32x4DartType = coreTypes.nonNullableRawType(
      coreTypes.index.getClass('dart:typed_data', 'Int32x4'),
    );
    expect(Int32x4Type(), equals(Int32x4Type(int32x4DartType)));
    expect(Int32x4Type(), equals(CType.fromStaticType(int32x4DartType)));

    expect(Int32x4Type().kind, equals(TypeKind.int32x4Type));
    expect(Int32x4Type().dartType, equals(int32x4DartType));
    expect(
      Int32x4Type().hashCode,
      equals(Int32x4Type(int32x4DartType).hashCode),
    );
    expect(Int32x4Type().canBeNull, isFalse);
    expect(Int32x4Type().isNullable, isFalse);
    expect(Int32x4Type().toNonNullableType, equals(Int32x4Type()));
    expect(Int32x4Type().canBeInt, isFalse);
    expect(Int32x4Type().canBeDouble, isFalse);
    expect(Int32x4Type().canBeNum, isFalse);
    expect(Int32x4Type().canBeFuture, isFalse);

    expect(Int32x4Type(int32x4DartType).kind, equals(TypeKind.int32x4Type));
    expect(Int32x4Type(int32x4DartType).dartType, equals(int32x4DartType));

    expect(Int32x4Type().isSubtypeOf(IntType()), isFalse);
    expect(Int32x4Type().isSubtypeOf(DoubleType()), isFalse);
    expect(Int32x4Type().isSubtypeOf(BoolType()), isFalse);
    expect(Int32x4Type().isSubtypeOf(StringType()), isFalse);
    expect(Int32x4Type().isSubtypeOf(Float32x4Type()), isFalse);
    expect(Int32x4Type().isSubtypeOf(Float64x2Type()), isFalse);
    expect(Int32x4Type().isSubtypeOf(Int32x4Type()), isTrue);
    expect(Int32x4Type().isSubtypeOf(ObjectType()), isTrue);
    expect(Int32x4Type().isSubtypeOf(TopType()), isTrue);
    expect(Int32x4Type().isSubtypeOf(NullType()), isFalse);
    expect(Int32x4Type().isSubtypeOf(NeverType()), isFalse);
    expect(
      Int32x4Type().isSubtypeOf(StaticType(coreTypes.listNonNullableRawType)),
      isFalse,
    );
  });

  test('record', () {
    final dartType1 = ast.RecordType(
      ast.DartTypeList(
        coreTypes.intNonNullableRawType,
        coreTypes.stringNullableRawType,
      ),
      ast.NamedDartTypeList.empty,
      .nonNullable,
    );
    final recordType1 = RecordType(dartType1);
    expect(recordType1.kind, equals(TypeKind.recordType));
    expect(recordType1.dartType, equals(dartType1));
    expect(recordType1.hashCode, equals(RecordType(dartType1).hashCode));
    expect(recordType1.canBeNull, isFalse);
    expect(recordType1.isNullable, isFalse);
    expect(recordType1.toNonNullableType, equals(recordType1));
    expect(recordType1.canBeInt, isFalse);
    expect(recordType1.canBeDouble, isFalse);
    expect(recordType1.canBeNum, isFalse);
    expect(recordType1.canBeFuture, isFalse);

    final dartType2 = ast.RecordType(
      ast.DartTypeList(coreTypes.intNonNullableRawType),
      ast.NamedDartTypeList(
        ast.NamedType('foo', coreTypes.boolNonNullableRawType),
      ),
      .nonNullable,
    );
    final recordType2 = RecordType(dartType2);
    expect(recordType2.kind, equals(TypeKind.recordType));
    expect(recordType2.dartType, equals(dartType2));
    expect(recordType2.hashCode, equals(RecordType(dartType2).hashCode));
    expect(recordType2.canBeNull, isFalse);
    expect(recordType2.isNullable, isFalse);
    expect(recordType2.toNonNullableType, equals(recordType2));
    expect(recordType2.canBeInt, isFalse);
    expect(recordType2.canBeDouble, isFalse);
    expect(recordType2.canBeNum, isFalse);
    expect(recordType2.canBeFuture, isFalse);

    expect(recordType1.isSubtypeOf(IntType()), isFalse);
    expect(recordType1.isSubtypeOf(DoubleType()), isFalse);
    expect(recordType1.isSubtypeOf(BoolType()), isFalse);
    expect(recordType1.isSubtypeOf(StringType()), isFalse);
    expect(recordType1.isSubtypeOf(Float32x4Type()), isFalse);
    expect(recordType1.isSubtypeOf(Float64x2Type()), isFalse);
    expect(recordType1.isSubtypeOf(Int32x4Type()), isFalse);
    expect(recordType1.isSubtypeOf(ObjectType()), isTrue);
    expect(recordType1.isSubtypeOf(TopType()), isTrue);
    expect(recordType1.isSubtypeOf(NullType()), isFalse);
    expect(recordType1.isSubtypeOf(NeverType()), isFalse);
    expect(recordType1.isSubtypeOf(recordType2), isFalse);

    final recordType3 = RecordType(
      ast.RecordType(
        ast.DartTypeList(
          coreTypes.intNullableRawType,
          coreTypes.objectNullableRawType,
        ),
        ast.NamedDartTypeList.empty,
        .nonNullable,
      ),
    );
    expect(recordType1.isSubtypeOf(recordType3), isTrue);
    expect(
      recordType1.isSubtypeOf(StaticType(coreTypes.recordNonNullableRawType)),
      isTrue,
    );
  });

  test('object', () {
    final objectDartType = coreTypes.objectNonNullableRawType;
    expect(ObjectType(), equals(ObjectType(objectDartType)));
    expect(ObjectType(), equals(CType.fromStaticType(objectDartType)));

    expect(ObjectType().kind, equals(TypeKind.objectType));
    expect(ObjectType().dartType, equals(objectDartType));
    expect(ObjectType().hashCode, equals(ObjectType(objectDartType).hashCode));
    expect(ObjectType().canBeNull, isFalse);
    expect(ObjectType().isNullable, isFalse);
    expect(ObjectType().toNonNullableType, equals(ObjectType()));
    expect(ObjectType().canBeInt, isTrue);
    expect(ObjectType().canBeDouble, isTrue);
    expect(ObjectType().canBeNum, isTrue);
    expect(ObjectType().canBeString, isTrue);
    expect(ObjectType().canBeFuture, isTrue);

    expect(ObjectType(objectDartType).kind, equals(TypeKind.objectType));
    expect(ObjectType(objectDartType).dartType, equals(objectDartType));

    expect(ObjectType().isSubtypeOf(IntType()), isFalse);
    expect(ObjectType().isSubtypeOf(DoubleType()), isFalse);
    expect(ObjectType().isSubtypeOf(BoolType()), isFalse);
    expect(ObjectType().isSubtypeOf(StringType()), isFalse);
    expect(ObjectType().isSubtypeOf(Float32x4Type()), isFalse);
    expect(ObjectType().isSubtypeOf(Float64x2Type()), isFalse);
    expect(ObjectType().isSubtypeOf(Int32x4Type()), isFalse);
    expect(ObjectType().isSubtypeOf(ObjectType()), isTrue);
    expect(ObjectType().isSubtypeOf(TopType()), isTrue);
    expect(ObjectType().isSubtypeOf(NullType()), isFalse);
    expect(ObjectType().isSubtypeOf(NeverType()), isFalse);
    expect(
      ObjectType().isSubtypeOf(StaticType(coreTypes.listNonNullableRawType)),
      isFalse,
    );
  });

  test('null', () {
    final nullDartType = const ast.NullType();
    expect(NullType(), equals(CType.fromStaticType(nullDartType)));
    expect(NullType(), equals(CType.fromStaticType(ast.NeverType.nullable())));

    expect(NullType().kind, equals(TypeKind.nullType));
    expect(NullType().dartType, equals(nullDartType));
    expect(NullType().canBeNull, isTrue);
    expect(NullType().isNullable, isTrue);
    expect(NullType().toNonNullableType, equals(NeverType()));
    expect(NullType().canBeInt, isFalse);
    expect(NullType().canBeDouble, isFalse);
    expect(NullType().canBeNum, isFalse);
    expect(NullType().canBeString, isFalse);
    expect(NullType().canBeFuture, isFalse);

    expect(NullType().isSubtypeOf(IntType()), isFalse);
    expect(NullType().isSubtypeOf(DoubleType()), isFalse);
    expect(NullType().isSubtypeOf(BoolType()), isFalse);
    expect(NullType().isSubtypeOf(StringType()), isFalse);
    expect(NullType().isSubtypeOf(Float32x4Type()), isFalse);
    expect(NullType().isSubtypeOf(Float64x2Type()), isFalse);
    expect(NullType().isSubtypeOf(Int32x4Type()), isFalse);
    expect(NullType().isSubtypeOf(ObjectType()), isFalse);
    expect(NullType().isSubtypeOf(TopType()), isTrue);
    expect(NullType().isSubtypeOf(NullType()), isTrue);
    expect(NullType().isSubtypeOf(NeverType()), isFalse);
    expect(
      NullType().isSubtypeOf(StaticType(coreTypes.listNonNullableRawType)),
      isFalse,
    );
    expect(
      NullType().isSubtypeOf(StaticType(coreTypes.listNullableRawType)),
      isTrue,
    );
  });

  test('never', () {
    final neverDartType = const ast.NeverType.nonNullable();
    expect(NeverType(), equals(CType.fromStaticType(neverDartType)));

    expect(NeverType().kind, equals(TypeKind.neverType));
    expect(NeverType().dartType, equals(neverDartType));
    expect(NeverType().canBeNull, isFalse);
    expect(NeverType().isNullable, isFalse);
    expect(NeverType().toNonNullableType, equals(NeverType()));
    expect(NeverType().canBeInt, isFalse);
    expect(NeverType().canBeDouble, isFalse);
    expect(NeverType().canBeNum, isFalse);
    expect(NeverType().canBeString, isFalse);
    expect(NeverType().canBeFuture, isFalse);

    expect(NeverType().isSubtypeOf(IntType()), isTrue);
    expect(NeverType().isSubtypeOf(DoubleType()), isTrue);
    expect(NeverType().isSubtypeOf(BoolType()), isTrue);
    expect(NeverType().isSubtypeOf(StringType()), isTrue);
    expect(NeverType().isSubtypeOf(Float32x4Type()), isTrue);
    expect(NeverType().isSubtypeOf(Float64x2Type()), isTrue);
    expect(NeverType().isSubtypeOf(Int32x4Type()), isTrue);
    expect(NeverType().isSubtypeOf(ObjectType()), isTrue);
    expect(NeverType().isSubtypeOf(TopType()), isTrue);
    expect(NeverType().isSubtypeOf(NullType()), isTrue);
    expect(NeverType().isSubtypeOf(NeverType()), isTrue);
    expect(
      NeverType().isSubtypeOf(StaticType(coreTypes.listNonNullableRawType)),
      isTrue,
    );
  });

  test('top', () {
    final dynamicDartType = const ast.DynamicType();
    final voidDartType = const ast.VoidType();
    final nullableObjDartType = coreTypes.objectNullableRawType;
    expect(TopType(), equals(TopType(dynamicDartType)));
    expect(TopType(), equals(CType.fromStaticType(dynamicDartType)));

    expect(TopType().kind, equals(TypeKind.top));
    expect(TopType().dartType, equals(dynamicDartType));
    expect(TopType().hashCode, equals(TopType(dynamicDartType).hashCode));
    expect(TopType().canBeNull, isTrue);
    expect(TopType().isNullable, isTrue);
    expect(TopType().toNonNullableType, equals(ObjectType()));
    expect(TopType().canBeInt, isTrue);
    expect(TopType().canBeDouble, isTrue);
    expect(TopType().canBeNum, isTrue);
    expect(TopType().canBeString, isTrue);
    expect(TopType().canBeFuture, isTrue);

    expect(TopType(voidDartType).kind, equals(TypeKind.top));
    expect(TopType(voidDartType).dartType, equals(voidDartType));
    expect(TopType(voidDartType).canBeNull, isTrue);
    expect(TopType(voidDartType).isNullable, isTrue);
    expect(TopType(voidDartType).toNonNullableType, equals(ObjectType()));

    expect(TopType(nullableObjDartType).kind, equals(TypeKind.top));
    expect(TopType(nullableObjDartType).dartType, equals(nullableObjDartType));
    expect(TopType(nullableObjDartType).canBeNull, isTrue);
    expect(TopType(nullableObjDartType).isNullable, isTrue);
    expect(
      TopType(nullableObjDartType).toNonNullableType,
      equals(ObjectType()),
    );

    expect(TopType().isSubtypeOf(IntType()), isFalse);
    expect(TopType().isSubtypeOf(DoubleType()), isFalse);
    expect(TopType().isSubtypeOf(BoolType()), isFalse);
    expect(TopType().isSubtypeOf(StringType()), isFalse);
    expect(TopType().isSubtypeOf(Float32x4Type()), isFalse);
    expect(TopType().isSubtypeOf(Float64x2Type()), isFalse);
    expect(TopType().isSubtypeOf(Int32x4Type()), isFalse);
    expect(TopType().isSubtypeOf(ObjectType()), isFalse);
    expect(TopType().isSubtypeOf(TopType()), isTrue);
    expect(TopType().isSubtypeOf(NullType()), isFalse);
    expect(TopType().isSubtypeOf(NeverType()), isFalse);
    expect(
      TopType().isSubtypeOf(StaticType(coreTypes.listNonNullableRawType)),
      isFalse,
    );
  });

  test('other', () {
    final listDartType = coreTypes.listNonNullableRawType;
    final listType = StaticType(listDartType);
    expect(listType, equals(CType.fromStaticType(listDartType)));

    expect(listType.kind, equals(TypeKind.otherDartType));
    expect(listType.dartType, equals(listDartType));
    expect(listType.canBeNull, isFalse);
    expect(listType.isNullable, isFalse);
    expect(listType.toNonNullableType, equals(listType));
    expect(listType.canBeInt, isFalse);
    expect(listType.canBeDouble, isFalse);
    expect(listType.canBeNum, isFalse);
    expect(listType.canBeString, isFalse);
    expect(listType.canBeFuture, isTrue);

    expect(listType.isSubtypeOf(IntType()), isFalse);
    expect(listType.isSubtypeOf(DoubleType()), isFalse);
    expect(listType.isSubtypeOf(BoolType()), isFalse);
    expect(listType.isSubtypeOf(StringType()), isFalse);
    expect(listType.isSubtypeOf(Float32x4Type()), isFalse);
    expect(listType.isSubtypeOf(Float64x2Type()), isFalse);
    expect(listType.isSubtypeOf(Int32x4Type()), isFalse);
    expect(listType.isSubtypeOf(ObjectType()), isTrue);
    expect(listType.isSubtypeOf(TopType()), isTrue);
    expect(listType.isSubtypeOf(NullType()), isFalse);
    expect(listType.isSubtypeOf(NeverType()), isFalse);
    expect(
      listType.isSubtypeOf(StaticType(coreTypes.listNonNullableRawType)),
      isTrue,
    );
    expect(
      listType.isSubtypeOf(StaticType(coreTypes.listNullableRawType)),
      isTrue,
    );
    expect(
      listType.isSubtypeOf(StaticType(coreTypes.iterableNonNullableRawType)),
      isTrue,
    );

    expect(StaticType(coreTypes.listNullableRawType).canBeNull, isTrue);
    expect(StaticType(coreTypes.listNullableRawType).isNullable, isTrue);
    expect(
      StaticType(coreTypes.listNullableRawType).toNonNullableType,
      equals(listType),
    );

    final undeterminedTypeParameter = ast.TypeParameterType(
      coreTypes.listClass.typeParameters[0],
      .undetermined,
    );
    expect(StaticType(undeterminedTypeParameter).canBeNull, isTrue);
    expect(StaticType(undeterminedTypeParameter).isNullable, isFalse);
    expect(StaticType(undeterminedTypeParameter).canBeInt, isTrue);
    expect(StaticType(undeterminedTypeParameter).canBeDouble, isTrue);
    expect(StaticType(undeterminedTypeParameter).canBeNum, isTrue);
    expect(StaticType(undeterminedTypeParameter).canBeString, isTrue);
    expect(StaticType(undeterminedTypeParameter).canBeFuture, isTrue);

    final nullableTypeParameter = ast.TypeParameterType(
      coreTypes.listClass.typeParameters[0],
      .nullable,
    );
    expect(StaticType(nullableTypeParameter).canBeNull, isTrue);
    expect(StaticType(nullableTypeParameter).isNullable, isTrue);
    expect(StaticType(nullableTypeParameter).canBeInt, isTrue);
    expect(StaticType(nullableTypeParameter).canBeDouble, isTrue);
    expect(StaticType(nullableTypeParameter).canBeNum, isTrue);
    expect(StaticType(nullableTypeParameter).canBeString, isTrue);
    expect(StaticType(nullableTypeParameter).canBeFuture, isTrue);

    final expandoClass = coreTypes.index.getClass('dart:core', 'Expando');
    final nonNullableTypeParameter =
        ast.TypeParameterType.withDefaultNullability(
          expandoClass.typeParameters[0],
        );
    expect(StaticType(nonNullableTypeParameter).canBeNull, isFalse);
    expect(StaticType(nonNullableTypeParameter).isNullable, isFalse);
    expect(StaticType(nonNullableTypeParameter).canBeInt, isTrue);
    expect(StaticType(nonNullableTypeParameter).canBeDouble, isTrue);
    expect(StaticType(nonNullableTypeParameter).canBeNum, isTrue);
    expect(StaticType(nonNullableTypeParameter).canBeString, isTrue);
    expect(StaticType(nonNullableTypeParameter).canBeFuture, isTrue);
  });

  test('nothing', () {
    expect(NothingType().kind, equals(TypeKind.nothing));
    expect(NothingType().canBeNull, isFalse);
    expect(NothingType().isNullable, isFalse);
    expect(NothingType().canBeInt, isFalse);
    expect(NothingType().canBeDouble, isFalse);
    expect(NothingType().canBeNum, isFalse);
    expect(NothingType().canBeString, isFalse);
    expect(NothingType().canBeFuture, isFalse);

    expect(NothingType().isSubtypeOf(IntType()), isFalse);
    expect(NothingType().isSubtypeOf(DoubleType()), isFalse);
    expect(NothingType().isSubtypeOf(BoolType()), isFalse);
    expect(NothingType().isSubtypeOf(StringType()), isFalse);
    expect(NothingType().isSubtypeOf(Float32x4Type()), isFalse);
    expect(NothingType().isSubtypeOf(Float64x2Type()), isFalse);
    expect(NothingType().isSubtypeOf(Int32x4Type()), isFalse);
    expect(NothingType().isSubtypeOf(ObjectType()), isFalse);
    expect(NothingType().isSubtypeOf(TopType()), isFalse);
    expect(NothingType().isSubtypeOf(NullType()), isFalse);
    expect(NothingType().isSubtypeOf(NeverType()), isFalse);
    expect(
      NothingType().isSubtypeOf(StaticType(coreTypes.listNonNullableRawType)),
      isFalse,
    );
    expect(NothingType().isSubtypeOf(NothingType()), isTrue);
    expect(NothingType().isSubtypeOf(TypeParametersType()), isFalse);
    expect(NothingType().isSubtypeOf(TypeArgumentsType()), isFalse);
  });

  test('late value type', () {
    expect(LateValueType().kind, equals(TypeKind.lateValue));
    expect(LateValueType().canBeNull, isFalse);
    expect(LateValueType().isNullable, isFalse);
    expect(LateValueType().canBeInt, isFalse);
    expect(LateValueType().canBeDouble, isFalse);
    expect(LateValueType().canBeNum, isFalse);
    expect(LateValueType().canBeString, isFalse);
    expect(LateValueType().canBeFuture, isFalse);

    expect(LateValueType().isSubtypeOf(IntType()), isFalse);
    expect(LateValueType().isSubtypeOf(DoubleType()), isFalse);
    expect(LateValueType().isSubtypeOf(BoolType()), isFalse);
    expect(LateValueType().isSubtypeOf(StringType()), isFalse);
    expect(LateValueType().isSubtypeOf(Float32x4Type()), isFalse);
    expect(LateValueType().isSubtypeOf(Float64x2Type()), isFalse);
    expect(LateValueType().isSubtypeOf(Int32x4Type()), isFalse);
    expect(LateValueType().isSubtypeOf(ObjectType()), isFalse);
    expect(LateValueType().isSubtypeOf(TopType()), isFalse);
    expect(LateValueType().isSubtypeOf(NullType()), isFalse);
    expect(LateValueType().isSubtypeOf(NeverType()), isFalse);
    expect(
      LateValueType().isSubtypeOf(StaticType(coreTypes.listNonNullableRawType)),
      isFalse,
    );
    expect(LateValueType().isSubtypeOf(NothingType()), isFalse);
    expect(LateValueType().isSubtypeOf(TypeParametersType()), isFalse);
    expect(LateValueType().isSubtypeOf(LateValueType()), isTrue);
  });

  test('type parameters', () {
    expect(TypeParametersType().kind, equals(TypeKind.typeParameters));
    expect(TypeParametersType().canBeNull, isFalse);
    expect(TypeParametersType().isNullable, isFalse);
    expect(TypeParametersType().canBeInt, isFalse);
    expect(TypeParametersType().canBeDouble, isFalse);
    expect(TypeParametersType().canBeNum, isFalse);
    expect(TypeParametersType().canBeFuture, isFalse);

    expect(TypeParametersType().isSubtypeOf(IntType()), isFalse);
    expect(TypeParametersType().isSubtypeOf(DoubleType()), isFalse);
    expect(TypeParametersType().isSubtypeOf(BoolType()), isFalse);
    expect(TypeParametersType().isSubtypeOf(StringType()), isFalse);
    expect(TypeParametersType().isSubtypeOf(Float32x4Type()), isFalse);
    expect(TypeParametersType().isSubtypeOf(Float64x2Type()), isFalse);
    expect(TypeParametersType().isSubtypeOf(Int32x4Type()), isFalse);
    expect(TypeParametersType().isSubtypeOf(ObjectType()), isFalse);
    expect(TypeParametersType().isSubtypeOf(TopType()), isFalse);
    expect(TypeParametersType().isSubtypeOf(NullType()), isFalse);
    expect(TypeParametersType().isSubtypeOf(NeverType()), isFalse);
    expect(
      TypeParametersType().isSubtypeOf(
        StaticType(coreTypes.listNonNullableRawType),
      ),
      isFalse,
    );
    expect(TypeParametersType().isSubtypeOf(NothingType()), isFalse);
    expect(TypeParametersType().isSubtypeOf(TypeParametersType()), isTrue);
    expect(TypeParametersType().isSubtypeOf(TypeArgumentsType()), isFalse);
  });

  test('type arguments', () {
    expect(TypeArgumentsType().kind, equals(TypeKind.typeArguments));
    expect(TypeArgumentsType().canBeNull, isFalse);
    expect(TypeArgumentsType().isNullable, isFalse);
    expect(TypeArgumentsType().canBeInt, isFalse);
    expect(TypeArgumentsType().canBeDouble, isFalse);
    expect(TypeArgumentsType().canBeNum, isFalse);
    expect(TypeArgumentsType().canBeFuture, isFalse);

    expect(TypeArgumentsType().isSubtypeOf(IntType()), isFalse);
    expect(TypeArgumentsType().isSubtypeOf(DoubleType()), isFalse);
    expect(TypeArgumentsType().isSubtypeOf(BoolType()), isFalse);
    expect(TypeArgumentsType().isSubtypeOf(StringType()), isFalse);
    expect(TypeArgumentsType().isSubtypeOf(Float32x4Type()), isFalse);
    expect(TypeArgumentsType().isSubtypeOf(Float64x2Type()), isFalse);
    expect(TypeArgumentsType().isSubtypeOf(Int32x4Type()), isFalse);
    expect(TypeArgumentsType().isSubtypeOf(ObjectType()), isFalse);
    expect(TypeArgumentsType().isSubtypeOf(TopType()), isFalse);
    expect(TypeArgumentsType().isSubtypeOf(NullType()), isFalse);
    expect(TypeArgumentsType().isSubtypeOf(NeverType()), isFalse);
    expect(
      TypeArgumentsType().isSubtypeOf(
        StaticType(coreTypes.listNonNullableRawType),
      ),
      isFalse,
    );
    expect(TypeArgumentsType().isSubtypeOf(NothingType()), isFalse);
    expect(TypeArgumentsType().isSubtypeOf(TypeParametersType()), isFalse);
    expect(TypeArgumentsType().isSubtypeOf(TypeArgumentsType()), isTrue);
  });

  test('context type', () {
    expect(ContextType().kind, equals(TypeKind.context));
    expect(ContextType().canBeNull, isFalse);
    expect(ContextType().isNullable, isFalse);
    expect(ContextType().canBeInt, isFalse);
    expect(ContextType().canBeDouble, isFalse);
    expect(ContextType().canBeNum, isFalse);
    expect(ContextType().canBeFuture, isFalse);

    expect(ContextType().isSubtypeOf(IntType()), isFalse);
    expect(ContextType().isSubtypeOf(DoubleType()), isFalse);
    expect(ContextType().isSubtypeOf(BoolType()), isFalse);
    expect(ContextType().isSubtypeOf(StringType()), isFalse);
    expect(ContextType().isSubtypeOf(Float32x4Type()), isFalse);
    expect(ContextType().isSubtypeOf(Float64x2Type()), isFalse);
    expect(ContextType().isSubtypeOf(Int32x4Type()), isFalse);
    expect(ContextType().isSubtypeOf(ObjectType()), isFalse);
    expect(ContextType().isSubtypeOf(TopType()), isFalse);
    expect(ContextType().isSubtypeOf(NullType()), isFalse);
    expect(ContextType().isSubtypeOf(NeverType()), isFalse);
    expect(
      ContextType().isSubtypeOf(StaticType(coreTypes.listNonNullableRawType)),
      isFalse,
    );
    expect(ContextType().isSubtypeOf(NothingType()), isFalse);
    expect(ContextType().isSubtypeOf(TypeParametersType()), isFalse);
    expect(ContextType().isSubtypeOf(ContextType()), isTrue);
  });
}
