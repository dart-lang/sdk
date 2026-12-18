// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:cfg/front_end/recognized_methods.dart';
import 'package:cfg/ir/constant_value.dart';
import 'package:cfg/ir/field.dart';
import 'package:cfg/ir/flow_graph_builder.dart';
import 'package:cfg/ir/functions.dart';
import 'package:cfg/ir/global_context.dart';
import 'package:cfg/ir/instructions.dart';
import 'package:cfg/ir/local_variable.dart';
import 'package:cfg/ir/simd_operations.dart';
import 'package:cfg/ir/types.dart';
import 'package:kernel/ast.dart' as ast;
import 'package:kernel/external_name.dart' show getExternalName;
import 'package:native_compiler/configuration.dart';
import 'package:native_compiler/front_end/ffi_utils.dart';
import 'package:native_compiler/runtime/constant_objects.dart';
import 'package:native_compiler/runtime/object_layout.dart';
import 'package:native_compiler/runtime/vm_defs.dart';
import 'package:vm/modular/transformations/pragma.dart';
import 'package:vm/modular/transformations/ffi/abi.dart' as ffi_abi;

/// Build IR for native methods.
void buildNativeMethod(
  FlowGraphBuilder builder,
  FunctionRegistry functionRegistry,
  CFunction function,
) {
  // Reserve extra argument slot for return value.
  builder.addNullConstant();

  final functionNode = function.functionNode!;
  final argsShape = functionRegistry.getArgumentsShape(
    (function.hasReceiverParameter ? 1 : 0) +
        functionNode.positionalParameters.length +
        1,
    types: function.numberOfFunctionTypeParameters,
    named: functionNode.namedParameters.map((p) => p.parameterName).toList(),
  );
  builder.addExternalCall(
    function,
    function.numberOfParameters + 1,
    argsShape,
    function.returnType,
  );
}

/// Build IR for static getters returning constants.
void buildConstantGetter(FlowGraphBuilder builder, ConstantValue value) {
  builder.addConstant(value);
}

/// Build IR for instance field getters.
void buildInstanceGetter(FlowGraphBuilder builder, CField field) {
  builder.addLoadInstanceField(field, checkInitialized: field.isLate);
}

/// Build IR for instance field setters.
void buildInstanceSetter(FlowGraphBuilder builder, CField field) {
  builder.addStoreInstanceField(
    field,
    checkNotInitialized: field.isLate && field.isFinal,
  );
  builder.addNullConstant();
}

/// Build IR for unary int operations
void buildUnaryIntOp(FlowGraphBuilder builder, UnaryIntOpcode op) {
  builder.addUnaryIntOp(op);
}

/// Build IR for binary double operations
void buildBinaryDoubleOp(FlowGraphBuilder builder, BinaryDoubleOpcode op) {
  builder.addBinaryDoubleOp(op);
}

/// Build IR for unary double operations
void buildUnaryDoubleOp(FlowGraphBuilder builder, UnaryDoubleOpcode op) {
  builder.addUnaryDoubleOp(op);
}

/// Build IR for comparison operations
void buildComparisonOp(FlowGraphBuilder builder, ComparisonOpcode op) {
  builder.addComparison(op);
}

/// Build IR for SIMD operations
void buildSimdOp(FlowGraphBuilder builder, SimdOpcode op) {
  switch (op) {
    case .float32x4Shuffle ||
        .float32x4ShuffleMix ||
        .int32x4Shuffle ||
        .int32x4ShuffleMix:
      // Intentionally reuse IndexCheck to verify `0 <= mask < 256`. On failure
      // this throws a RangeError via RangeErrorUnboxedInt64 (with argument name
      // "length" rather than "mask").
      builder.addIntConstant(256);
      builder.addIndexCheck();
    default:
      break;
  }
  builder.addSimdOp(op);
}

void buildDoubleIsNaN(FlowGraphBuilder builder) {
  final x = builder.pop();
  builder.push(x);
  builder.push(x);
  builder.addComparison(.doubleNotEqual);
}

/// Build IR for indexed load of an array element.
void buildArrayElementGetter(
  FlowGraphBuilder builder,
  ArrayKind kind,
  CField? lengthField, // For index check.
  CType elemType, {
  CField? indirectDataField,
  bool checkIndex = true,
}) {
  assert(lengthField != null || !checkIndex);
  final index = builder.pop();
  final array = builder.pop();
  builder.push(array);
  if (indirectDataField != null) {
    builder.addLoadInstanceField(indirectDataField);
  }
  builder.push(index);
  if (checkIndex) {
    builder.push(array);
    builder.addLoadInstanceField(lengthField!);
    builder.addIndexCheck();
  }
  builder.addLoadArrayElement(kind, elemType);
}

/// Build IR for indexed store to an array element.
void buildArrayElementSetter(
  FlowGraphBuilder builder,
  ArrayKind kind,
  CField? lengthField, { // For index check.
  CField? indirectDataField,
  bool checkIndex = true,
}) {
  assert(lengthField != null || !checkIndex);
  final value = builder.pop();
  final index = builder.pop();
  final array = builder.pop();
  builder.push(array);
  if (indirectDataField != null) {
    builder.addLoadInstanceField(indirectDataField);
  }
  builder.push(index);
  if (checkIndex) {
    builder.push(array);
    builder.addLoadInstanceField(lengthField!);
    builder.addIndexCheck();
  }
  builder.push(value);
  builder.addStoreArrayElement(kind);
  builder.addNullConstant();
}

/// Build IR for factory constructors of typed data lists and built-in _List.
void buildArrayFactory(
  FlowGraphBuilder builder,
  ArrayKind kind,
  ast.Class cls,
) {
  final hasTypeArguments = kind == .fixedLengthList;
  final coreTypes = GlobalContext.instance.coreTypes;
  final type = switch (kind) {
    .oneByteString ||
    .twoByteString => StringType(coreTypes.nonNullableRawType(cls)),
    _ => StaticType(
      hasTypeArguments
          ? coreTypes.thisInterfaceType(cls, .nonNullable)
          : coreTypes.nonNullableRawType(cls),
    ),
  };
  builder.addAllocateArray(kind, type, hasTypeArguments: hasTypeArguments);
}

void buildStringBaseCodeUnitAt(
  FlowGraphBuilder builder,
  ObjectLayout objectLayout,
) {
  final index = builder.pop();
  final string = builder.pop();
  builder.push(index);
  builder.push(string);
  builder.addLoadInstanceField(objectLayout.StringBase_length);
  builder.addIndexCheck();
  final checkedIndex = builder.pop();

  builder.push(string);
  builder.addLoadInstanceField(objectLayout.Object_classId);
  builder.addIntConstant(ClassId.OneByteStringCid.index);
  builder.addComparison(.intEqual);

  final oneByteStringBlock = builder.newTargetBlock();
  final twoByteStringBlock = builder.newTargetBlock();
  builder.addBranch(oneByteStringBlock, twoByteStringBlock);

  final joinBlock = builder.newJoinBlock();
  final resultVar = builder.declareLocalVariable(
    '#result',
    null,
    const IntType(),
  );

  builder.startBlock(oneByteStringBlock);
  builder.push(string);
  builder.push(checkedIndex);
  builder.addLoadArrayElement(.oneByteString, const IntType());
  builder.addStoreLocal(resultVar);
  builder.addGoto(joinBlock);

  builder.startBlock(twoByteStringBlock);
  builder.push(string);
  builder.push(checkedIndex);
  builder.addLoadArrayElement(.twoByteString, const IntType());
  builder.addStoreLocal(resultVar);
  builder.addGoto(joinBlock);

  builder.startBlock(joinBlock);
  builder.addLoadLocal(resultVar);
}

void buildStringBaseCharAt(
  FlowGraphBuilder builder,
  FunctionRegistry functionRegistry,
  ObjectLayout objectLayout,
  CFunction function,
) {
  final index = builder.pop();
  final string = builder.pop();
  builder.push(index);
  builder.push(string);
  builder.addLoadInstanceField(objectLayout.StringBase_length);
  builder.addIndexCheck();
  final checkedIndex = builder.pop();

  builder.push(string);
  builder.addLoadInstanceField(objectLayout.Object_classId);
  builder.addIntConstant(ClassId.OneByteStringCid.index);
  builder.addComparison(.intEqual);

  final oneByteStringBlock = builder.newTargetBlock();
  final twoByteStringBlock = builder.newTargetBlock();
  builder.addBranch(oneByteStringBlock, twoByteStringBlock);

  final joinBlock = builder.newJoinBlock();
  final resultVar = builder.declareLocalVariable(
    '#result',
    null,
    const StringType(),
  );

  builder.startBlock(oneByteStringBlock);
  builder.addLoadExternalField(
    objectLayout.Thread_predefined_symbols_address,
    hasObject: false,
  );
  builder.push(string);
  builder.push(checkedIndex);
  builder.addLoadArrayElement(.oneByteString, const IntType());
  assert(objectLayout.vmOffsets.Symbols_kNumberOfOneCharCodeSymbols >= 256);
  builder.addLoadExternalArrayElement(const StringType());
  builder.addStoreLocal(resultVar);
  builder.addGoto(joinBlock);

  builder.startBlock(twoByteStringBlock);
  builder.push(string);
  builder.push(checkedIndex);
  final codeUnit = builder.addLoadArrayElement(.twoByteString, const IntType());
  builder.addIntConstant(
    objectLayout.vmOffsets.Symbols_kNumberOfOneCharCodeSymbols,
  );
  builder.addComparison(.intLess);

  final oneByteCodeUnitBlock = builder.newTargetBlock();
  final twoByteCodeUnitBlock = builder.newTargetBlock();
  builder.addBranch(oneByteCodeUnitBlock, twoByteCodeUnitBlock);

  builder.startBlock(oneByteCodeUnitBlock);
  builder.addLoadExternalField(
    objectLayout.Thread_predefined_symbols_address,
    hasObject: false,
  );
  builder.push(codeUnit);
  builder.addLoadExternalArrayElement(const StringType());
  builder.addStoreLocal(resultVar);
  builder.addGoto(joinBlock);

  builder.startBlock(twoByteCodeUnitBlock);
  builder.push(string);
  builder.push(index);
  buildNativeMethod(builder, functionRegistry, function);
  builder.addStoreLocal(resultVar);
  builder.addGoto(joinBlock);

  builder.startBlock(joinBlock);
  builder.addLoadLocal(resultVar);
}

void buildOneByteStringSubstringUnchecked(
  FlowGraphBuilder builder,
  ObjectLayout objectLayout,
) {
  final endIndex = builder.pop();
  final startIndex = builder.pop();
  final src = builder.pop();
  final type = StringType(
    GlobalContext.instance.coreTypes.nonNullableRawType(
      GlobalContext.instance.coreLibraries.getClass(
        'dart:core',
        '_OneByteString',
      ),
    ),
  );

  builder.push(endIndex);
  builder.push(startIndex);
  final len = builder.addBinaryIntOp(.sub);
  final dst = builder.addAllocateArray(.oneByteString, type);

  builder.push(src);
  builder.push(startIndex);
  builder.push(dst);
  builder.addIntConstant(0);
  builder.push(len);
  builder.addCopyArrayElements(.oneByteString, canOverlap: false);
}

/// Build IR for _GrowableList._withData factory constructor.
void buildGrowableListWithData(
  FlowGraphBuilder builder,
  ObjectLayout objectLayout,
  ast.Class cls,
) {
  final data = builder.pop();
  final typeArgs = builder.pop();
  final coreTypes = GlobalContext.instance.coreTypes;
  final type = StaticType(coreTypes.thisInterfaceType(cls, .nonNullable));
  final obj = builder.addAllocateObject(type, typeArguments: typeArgs);
  builder.push(obj);
  builder.push(data);
  builder.addStoreInstanceField(objectLayout.GrowableList_data);
  builder.push(obj);
  builder.addIntConstant(0);
  builder.addStoreInstanceField(objectLayout.GrowableList_length);
}

/// Build IR for _GrowableList._capacity getter.
void buildGrowableListCapacity(
  FlowGraphBuilder builder,
  ObjectLayout objectLayout,
) {
  builder.addLoadInstanceField(objectLayout.GrowableList_data);
  builder.addLoadInstanceField(objectLayout.Array_length);
}

/// Build IR for hashCode fast-path.
void buildHashCodeFastPath(
  FlowGraphBuilder builder,
  FunctionRegistry functionRegistry,
  CField hashField,
  CFunction function,
) {
  final object = builder.pop();

  builder.push(object);
  final hash = builder.addLoadInstanceField(hashField);
  builder.addIntConstant(0);
  builder.addComparison(.intEqual);

  final computedBlock = builder.newTargetBlock();
  final notComputedBlock = builder.newTargetBlock();
  builder.addBranch(notComputedBlock, computedBlock);

  final joinBlock = builder.newJoinBlock();
  final resultVar = builder.declareLocalVariable(
    '#result',
    null,
    const IntType(),
  );

  builder.startBlock(computedBlock);
  builder.push(hash);
  builder.addStoreLocal(resultVar);
  builder.addGoto(joinBlock);

  builder.startBlock(notComputedBlock);
  builder.push(object);
  buildNativeMethod(builder, functionRegistry, function);
  builder.addStoreLocal(resultVar);
  builder.addGoto(joinBlock);

  builder.startBlock(joinBlock);
  builder.addLoadLocal(resultVar);
}

/// Build IR for operator== fast-path.
void buildEqualsWithSameObjectFastPath(
  FlowGraphBuilder builder,
  FunctionRegistry functionRegistry,
  ObjectLayout objectLayout,
  CFunction function,
) {
  final right = builder.pop();
  final left = builder.pop();

  builder.push(left);
  builder.push(right);
  builder.addComparison(.equal);

  final sameObjectsBlock = builder.newTargetBlock();
  final differentObjectsBlock = builder.newTargetBlock();
  builder.addBranch(sameObjectsBlock, differentObjectsBlock);

  final joinBlock = builder.newJoinBlock();
  final resultVar = builder.declareLocalVariable(
    '#result',
    null,
    const BoolType(),
  );

  builder.startBlock(sameObjectsBlock);
  builder.addBoolConstant(true);
  builder.addStoreLocal(resultVar);
  builder.addGoto(joinBlock);

  builder.startBlock(differentObjectsBlock);
  builder.push(left);
  builder.push(right);
  buildNativeMethod(builder, functionRegistry, function);
  builder.addStoreLocal(resultVar);
  builder.addGoto(joinBlock);

  builder.startBlock(joinBlock);
  builder.addLoadLocal(resultVar);
}

void buildFinalizerBaseGetIsolateFinalizers(
  FlowGraphBuilder builder,
  ObjectLayout objectLayout,
) {
  builder.addLoadExternalField(objectLayout.Thread_isolate, hasObject: false);
  builder.addLoadExternalField(
    objectLayout.Isolate_finalizers,
    hasObject: true,
  );
}

void buildFinalizerBaseSetIsolateFinalizers(
  FlowGraphBuilder builder,
  ObjectLayout objectLayout,
) {
  final value = builder.pop();
  builder.addLoadExternalField(objectLayout.Thread_isolate, hasObject: false);
  builder.push(value);
  builder.addStoreExternalField(
    objectLayout.Isolate_finalizers,
    hasObject: true,
  );
  builder.addNullConstant();
}

void buildFinalizerBaseSetIsolate(
  FlowGraphBuilder builder,
  ObjectLayout objectLayout,
) {
  builder.addLoadExternalField(objectLayout.Thread_isolate, hasObject: false);
  builder.addStoreInstanceField(objectLayout.FinalizerBase_isolate);
  builder.addNullConstant();
}

/// Build IR for FinalizerBase._exchangeEntriesCollectedWithNull.
void buildFinalizerBaseExchangeEntriesCollectedWithNull(
  FlowGraphBuilder builder,
  ObjectLayout objectLayout,
) {
  final finalizer = builder.pop();
  builder.push(finalizer);
  // No GC from here until the store.
  // Loaded value is left on the stack as a result.
  builder.addLoadInstanceField(objectLayout.FinalizerBase_entriesCollected);
  builder.push(finalizer);
  builder.addNullConstant();
  builder.addStoreInstanceField(objectLayout.FinalizerBase_entriesCollected);
}

void buildFinalizerEntryAllocate(
  FlowGraphBuilder builder,
  ObjectLayout objectLayout,
  ast.Class cls,
) {
  final finalizer = builder.pop();
  final detach = builder.pop();
  final token = builder.pop();
  final value = builder.pop();
  final type = StaticType(
    GlobalContext.instance.coreTypes.nonNullableRawType(cls),
  );

  final obj = builder.addAllocateObject(type);

  builder.push(obj);
  builder.push(value);
  builder.addStoreInstanceField(objectLayout.FinalizerEntry_value);

  builder.push(obj);
  builder.push(detach);
  builder.addStoreInstanceField(objectLayout.FinalizerEntry_detach);

  builder.push(obj);
  builder.push(token);
  builder.addStoreInstanceField(objectLayout.FinalizerEntry_token);

  builder.push(obj);
  builder.push(finalizer);
  builder.addStoreInstanceField(objectLayout.FinalizerEntry_finalizer);

  builder.push(obj);
  builder.addIntConstant(0);
  builder.addStoreInstanceField(objectLayout.FinalizerEntry_externalSize);
}

void buildReachabilityFence(FlowGraphBuilder builder) {
  builder.addReachabilityFence();
  builder.addNullConstant();
}

/// Build IR for factory constructors of typed data view classes.
void buildTypedDataViewFactory(
  FlowGraphBuilder builder,
  ObjectLayout objectLayout,
  ast.Class cls,
) {
  final length = builder.pop();
  final offsetInBytes = builder.pop();
  final buffer = builder.pop();
  final type = StaticType(
    GlobalContext.instance.coreTypes.nonNullableRawType(cls),
  );

  final obj = builder.addAllocateObject(type);

  builder.push(obj);
  builder.push(buffer);
  builder.addStoreInstanceField(objectLayout.TypedListView_typedData);

  builder.push(obj);
  builder.push(offsetInBytes);
  builder.addStoreInstanceField(objectLayout.TypedListView_offsetInBytes);

  builder.push(obj);
  builder.push(length);
  builder.addStoreInstanceField(objectLayout.TypedListBase_length);

  builder.push(obj);
  builder.push(buffer);
  builder.addLoadInstanceField(objectLayout.PointerBase_data);
  builder.push(offsetInBytes);
  builder.addBinaryIntOp(.add);
  builder.addStoreInstanceField(objectLayout.PointerBase_data);
}

/// Build IR for _TypedListBase._memMove{1,2,4,8,16}
void buildTypedDataMemMove(FlowGraphBuilder builder, ArrayKind kind) {
  final skipCount = builder.pop();
  final src = builder.pop();
  final count = builder.pop();
  final start = builder.pop();
  final dst = builder.pop();

  builder.push(src);
  builder.push(skipCount);
  builder.push(dst);
  builder.push(start);
  builder.push(count);
  builder.addCopyArrayElements(kind, canOverlap: true);

  builder.addNullConstant();
}

/// Build IR for dart:developer::_getNextTaskId.
void buildTimelineGetNextTaskId(
  FlowGraphBuilder builder,
  ObjectLayout objectLayout,
) {
  final id = builder.addLoadExternalField(
    objectLayout.Thread_nextTaskId,
    hasObject: false,
  );
  builder.push(id);
  builder.addIntConstant(1);
  builder.addBinaryIntOp(.add);
  builder.addStoreExternalField(
    objectLayout.Thread_nextTaskId,
    hasObject: false,
  );
}

/// Build IR for dart:developer::_isDartStreamEnabled.
void buildTimelineIsDartStreamEnabled(
  FlowGraphBuilder builder,
  ObjectLayout objectLayout,
) {
  builder.addLoadExternalField(
    objectLayout.Thread_dartStream,
    hasObject: false,
  );
  builder.addLoadExternalField(
    objectLayout.TimelineStream_enabled,
    hasObject: true,
  );
  builder.addIntConstant(0);
  builder.addComparison(.intNotEqual);
}

/// Build IR for dart:developer::extensionStreamHasListener.
void buildExtensionStreamHasListener(
  FlowGraphBuilder builder,
  ObjectLayout objectLayout,
) {
  builder.addLoadExternalField(
    objectLayout.Thread_serviceExtensionStream,
    hasObject: false,
  );
  builder.addLoadExternalField(
    objectLayout.StreamInfo_enabled,
    hasObject: true,
  );
  builder.addIntConstant(0);
  builder.addComparison(.intNotEqual);
}

/// Allocate `Pointer<Never>` instance with an address
/// taken from the expression stack.
void buildAllocatePointer(
  FlowGraphBuilder builder,
  ObjectLayout objectLayout,
  ast.Class pointerClass,
) {
  final ptr = builder.pop();

  builder.addTypeArguments(const [ast.NeverType.nonNullable()]);
  final typeArgs = builder.pop();
  final type = StaticType(
    ast.InterfaceType(
      pointerClass,
      .nonNullable,
      ast.DartTypeList(const ast.NeverType.nonNullable()),
    ),
  );
  final obj = builder.addAllocateObject(type, typeArguments: typeArgs);

  builder.push(obj);
  builder.push(ptr);
  builder.addStoreInstanceField(objectLayout.PointerBase_data);
}

/// Build IR for dart:ffi::_fromAddress.
void buildPointerFromAddress(
  FlowGraphBuilder builder,
  ObjectLayout objectLayout,
  ast.Class pointerClass,
) {
  final ptr = builder.pop();
  builder.pop(); // Drop passed type arguments.
  builder.push(ptr);
  buildAllocatePointer(builder, objectLayout, pointerClass);
}

ArrayKind _pointerByteDataArrayKind(ObjectLayout objectLayout) =>
    switch (objectLayout.wordSize) {
      4 => ArrayKind.uint32ByteData,
      8 => ArrayKind.uint64ByteData,
      _ => throw 'Unexpected wordSize ${objectLayout.wordSize}',
    };

/// Build IR for dart:ffi::_loadPointer.
void buildFfiLoadPointer(
  FlowGraphBuilder builder,
  ObjectLayout objectLayout,
  ast.Class pointerClass,
) {
  final offsetInBytes = builder.pop();
  final typedDataBase = builder.pop();
  builder.pop(); // Drop passed type arguments.
  builder.push(typedDataBase);
  builder.push(offsetInBytes);
  builder.addLoadArrayElement(
    _pointerByteDataArrayKind(objectLayout),
    const IntType(),
  );
  buildAllocatePointer(builder, objectLayout, pointerClass);
}

/// Build IR for dart:ffi::_storePointer.
void buildFfiStorePointer(FlowGraphBuilder builder, ObjectLayout objectLayout) {
  final value = builder.pop();
  final offsetInBytes = builder.pop();
  final typedDataBase = builder.pop();
  builder.pop(); // Drop passed type arguments.
  builder.push(typedDataBase);
  builder.push(offsetInBytes);
  builder.push(value);
  builder.addLoadInstanceField(objectLayout.PointerBase_data);
  builder.addStoreArrayElement(_pointerByteDataArrayKind(objectLayout));
  builder.addNullConstant();
}

/// Build IR for dart:ffi::_loadAbiSpecificInt, _loadAbiSpecificIntAtIndex,
/// _storeAbiSpecificInt and _storeAbiSpecificIntAtIndex.
///
/// These methods should be expanded at call sites as they require
/// a constant AbiSpecificInteger type argument.
void buildFfiLoadStoreAbiSpecificInt(
  FlowGraphBuilder builder,
  FfiUtils ffiUtils,
  ffi_abi.Abi targetAbi, {
  required bool isStore,
  required bool atIndex,
}) {
  final value = isStore ? builder.pop() : null;
  final index = atIndex ? builder.pop() : null;
  final offsetInBytes = builder.pop();
  final typedDataBase = builder.pop();
  final typeArgs = builder.pop();

  final typeArg = switch (typeArgs) {
    Constant(
      value: ConstantValue(constant: TypeArgumentsConstant(:var types)),
    ) =>
      types.single,
    _ =>
      throw 'Expected constant type argument for AbiSpecificInteger load/store, got $typeArgs',
  };
  if (typeArg is! ast.InterfaceType) {
    throw 'Unexpected AbiSpecificInteger type argument ${typeArg.runtimeType} $typeArg';
  }
  final ffiType = ffiUtils.getFfiType(typeArg.classNode, targetAbi);
  final arrayKind = switch (ffiType) {
    .int8 => ArrayKind.int8ByteData,
    .uint8 => ArrayKind.uint8ByteData,
    .int16 => ArrayKind.int16ByteData,
    .uint16 => ArrayKind.uint16ByteData,
    .int32 => ArrayKind.int32ByteData,
    .uint32 => ArrayKind.uint32ByteData,
    .int64 => ArrayKind.int64ByteData,
    .uint64 => ArrayKind.uint64ByteData,
    _ =>
      throw "AbiSpecificInteger '${typeArg.classNode.name}' is missing mapping for '$targetAbi'.",
  };

  builder.push(typedDataBase);
  builder.push(offsetInBytes);
  if (atIndex) {
    builder.push(index!);
    builder.addIntConstant(arrayKind.elementSize);
    builder.addBinaryIntOp(.mul);
    builder.addBinaryIntOp(.add);
  }
  if (isStore) {
    builder.push(value!);
    builder.addStoreArrayElement(arrayKind);
    builder.addNullConstant();
  } else {
    builder.addLoadArrayElement(arrayKind, const IntType());
  }
}

/// Build IR for dart:ffi::_asExternalTypedData*.
void buildFfiAsExternalTypedData(
  FlowGraphBuilder builder,
  ObjectLayout objectLayout,
  ast.Class cls,
) {
  final length = builder.pop();
  final ptr = builder.pop();
  final type = StaticType(
    GlobalContext.instance.coreTypes.nonNullableRawType(cls),
  );

  final obj = builder.addAllocateObject(type);

  builder.push(obj);
  builder.push(length);
  builder.addStoreInstanceField(objectLayout.TypedListBase_length);

  builder.push(obj);
  builder.push(ptr);
  builder.addLoadInstanceField(objectLayout.PointerBase_data);
  builder.addStoreInstanceField(objectLayout.PointerBase_data);
}

/// Build IR for dart:ffi::_memCopy.
void buildFfiMemCopy(FlowGraphBuilder builder) {
  final lengthInBytes = builder.pop();
  final sourceOffsetInBytes = builder.pop();
  final source = builder.pop();
  final targetOffsetInBytes = builder.pop();
  final target = builder.pop();

  builder.push(source);
  builder.push(sourceOffsetInBytes);
  builder.push(target);
  builder.push(targetOffsetInBytes);
  builder.push(lengthInBytes);
  // Both Pointer and TypedData objects provide access to their bytes
  // indirectly through the 'data' field, similarly to
  // _loadUint8 / _storeUint8.
  builder.addCopyArrayElements(.uint8ByteData, canOverlap: true);

  builder.addNullConstant();
}

/// Build IR for dart:ffi::Native._addressOf.
///
/// FFI kernel transformation (pkg/vm/lib/modular/transformations/ffi/use_sites.dart)
/// replaces `Native.addressOf(f)` with `Native._addressOf(annotation)`, where
/// `annotation` is a constant `Native` annotation of `f`.
/// This method should be expanded at call sites as it requires
/// a constant argument.
void buildFfiNativeAddressOf(
  FlowGraphBuilder builder,
  ObjectLayout objectLayout,
  ast.Class pointerClass,
) {
  final annotation = builder.pop();
  builder.pop(); // Drop passed type arguments.
  if (annotation is! Constant) {
    throw 'Native._addressOf expects a constant argument, got $annotation';
  }
  builder.addFfiNativeAddress(annotation.value);
  buildAllocatePointer(builder, objectLayout, pointerClass);
}

/// Build IR for FFI call with given [signature].
///
/// Takes target address and arguments (in their Dart representation)
/// from the expression stack.
void buildFfiCall(
  FlowGraphBuilder builder,
  ObjectLayout objectLayout,
  CFunction function,
  FfiSignature signature,
  ast.Class pointerClass,
) {
  final (:argumentTypes, :returnType, :isLeaf, :varArgsIndex) = signature;
  final numArguments = argumentTypes.length;
  final arguments = builder.take(numArguments);
  final targetAddress = builder.pop();

  final hasHandles =
      argumentTypes.contains(FfiType.handle) || returnType == FfiType.handle;

  CatchBlock? catchBlock;
  if (hasHandles) {
    assert(!isLeaf);
    final tryBody = builder.newTargetBlock();
    catchBlock = builder.newCatchBlock(const [
      ast.DynamicType(),
    ], isSynthetic: true);
    builder.addTryEntry(tryBody, catchBlock);

    builder.enterTryBlock(catchBlock);
    builder.startBlock(tryBody);
    builder.addFfiHandleScope(.enter);
  }

  builder.push(targetAddress);

  // Convert pointer arguments to their FFI call representation.
  // TODO: support compound arguments.
  for (var i = 0; i < numArguments; ++i) {
    builder.push(arguments[i]);
    if (argumentTypes[i] == .pointer) {
      builder.addLoadInstanceField(objectLayout.PointerBase_data);
    }
  }

  final result = builder.addFfiCall(
    function,
    argumentTypes,
    returnType,
    isLeaf: isLeaf,
    varArgsIndex: varArgsIndex,
  );

  if (hasHandles) {
    builder.pop();
    final doneBlock = builder.newTargetBlock();
    builder.addGoto(doneBlock);
    builder.leaveTryBlock();

    builder.startBlock(catchBlock!);
    final exceptionLocal = builder.declareLocalVariable(
      LocalVariable.exceptionVariableName,
      null,
      const ObjectType(),
    );
    final stackTraceLocal = builder.declareLocalVariable(
      LocalVariable.stackTraceVariableName,
      null,
      StaticType(GlobalContext.instance.coreTypes.stackTraceNonNullableRawType),
    );
    final exception = builder.addParameter(exceptionLocal);
    final stackTrace = builder.addParameter(stackTraceLocal);
    builder.addFfiHandleScope(.exit);
    builder.push(exception);
    builder.push(stackTrace);
    builder.addThrow(.rethrowException, 2);

    builder.startBlock(doneBlock);
    builder.addFfiHandleScope(.exit);
    builder.push(result);
  }

  // Convert result to Dart.
  // TODO: support compound return values.
  if (returnType == .pointer) {
    buildAllocatePointer(builder, objectLayout, pointerClass);
  }
}

/// Build IR for FFI native function (`@Native` external function).
///
/// FFI kernel transformation (pkg/vm/lib/modular/transformations/ffi/native.dart)
/// ensures that such functions are static, have only positional parameters
/// and do not need any wrapping/unwrapping of arguments and return value
/// besides conversions between Dart and native types.
void buildFfiNativeCall(
  FlowGraphBuilder builder,
  ObjectLayout objectLayout,
  FfiUtils ffiUtils,
  CFunction function,
  ffi_abi.Abi targetAbi,
  ast.Class pointerClass,
) {
  final signature = ffiUtils.getFfiNativeSignature(function, targetAbi);
  final arguments = builder.take(signature.argumentTypes.length);

  // Target address.
  builder.addFfiNativeAddress(
    ConstantValue(ffiUtils.getFfiNativePragma(function.member)!),
  );

  // Arguments.
  for (final arg in arguments) {
    builder.push(arg);
  }

  buildFfiCall(builder, objectLayout, function, signature, pointerClass);
}

/// Build IR for dart:ffi::_ffiCall inside FFI call closure.
///
/// FFI kernel transformation (pkg/vm/lib/modular/transformations/ffi/use_sites.dart)
/// replaces `Pointer.asFunction` and `DynamicLibrary.lookupFunction` with
/// a closure annotated with 'vm:ffi:call-closure' pragma:
///
/// ```
/// final #ffiTarget = <pointer>;
/// @pragma('vm:ffi:call-closure', _FfiCall<NativeSignature>(isLeaf: <isLeaf>))
/// ReturnType #ffiClosure(Arg1 arg1, ..., ArgN argN) {
///   _nativeEffect(arg1);
///   ...
///   _nativeEffect(argN);
///   return _ffiCall<ReturnType>(#ffiTarget);
/// }
/// ```
///
/// `_ffiCall` performs an FFI call to the given target, passing
/// parameters of the enclosing FFI call closure as arguments.
/// Native signature of the call is taken from the 'vm:ffi:call-closure' pragma.
void buildFfiCallClosureCall(
  FlowGraphBuilder builder,
  ObjectLayout objectLayout,
  FfiUtils ffiUtils,
  ffi_abi.Abi targetAbi,
  ast.Class pointerClass,
) {
  final target = builder.pop();
  builder.pop(); // Drop passed type arguments.

  final function = builder.graph.function;
  if (function is! LocalFunction || !ffiUtils.isFfiCallClosure(function)) {
    throw '_ffiCall should only be used in FFI call closures, got $function';
  }
  assert(!function.hasFunctionTypeParameters);
  assert(!function.hasOptionalPositionalParameters);
  assert(!function.hasNamedParameters);
  final signature = ffiUtils.getFfiCallClosureSignature(function, targetAbi);

  // Target address.
  builder.push(target);
  builder.addLoadInstanceField(objectLayout.PointerBase_data);

  // Arguments are taken from the parameters of the closure
  // (following implicit closure parameter).
  final localVariables = builder.graph.localVariables;
  for (
    var i = function.numberOfImplicitParameters,
        n = function.numberOfParameters;
    i < n;
    ++i
  ) {
    builder.addLoadLocal(localVariables[i]);
  }

  buildFfiCall(builder, objectLayout, function, signature, pointerClass);
}

/// Build IR for ThreadLocal._hasValue.
void buildThreadLocalHasValue(
  FlowGraphBuilder builder,
  ObjectLayout objectLayout,
) {
  // if (id >= Thread.threadLocals.length) return false;
  final id = builder.stackTop;
  final array = builder.addLoadExternalField(
    objectLayout.Thread_threadLocals,
    hasObject: false,
  );
  builder.addLoadInstanceField(objectLayout.Array_length);
  builder.addComparison(.intGreaterOrEqual);

  final failBlock = builder.newTargetBlock();
  final continueBlock = builder.newTargetBlock();
  builder.addBranch(failBlock, continueBlock);

  final joinBlock = builder.newJoinBlock();
  final resultVar = builder.declareLocalVariable(
    '#result',
    null,
    const BoolType(),
  );

  // return (Thread.threadLocals[id] != sentinel);
  builder.startBlock(continueBlock);
  builder.push(array);
  builder.push(id);
  builder.addLoadArrayElement(.fixedLengthList, const LateValueType());
  builder.addSentinelConstant();
  builder.addComparison(.notEqual);
  builder.addStoreLocal(resultVar);
  builder.addGoto(joinBlock);

  builder.startBlock(failBlock);
  builder.addBoolConstant(false);
  builder.addStoreLocal(resultVar);
  builder.addGoto(joinBlock);

  builder.startBlock(joinBlock);
  builder.addLoadLocal(resultVar);
}

/// Build IR for ThreadLocal._getValue.
void buildThreadLocalGetValue(
  FlowGraphBuilder builder,
  ObjectLayout objectLayout,
) {
  // return Thread.threadLocals[id];
  final id = builder.pop();
  builder.addLoadExternalField(
    objectLayout.Thread_threadLocals,
    hasObject: false,
  );
  builder.push(id);
  builder.addLoadArrayElement(.fixedLengthList, const LateValueType());
  builder.addTypeCast(const TopType(), isChecked: false);
}

/// Build IR for _Record._numFields getter.
void buildRecordNumFields(FlowGraphBuilder builder, ObjectLayout objectLayout) {
  // return _shape & RecordShape::kNumFieldsMask;
  builder.addLoadInstanceField(objectLayout.Record_shape);
  builder.addIntConstant(objectLayout.vmOffsets.RecordShape_kNumFieldsMask);
  builder.addBinaryIntOp(.bitAnd);
}

/// Build IR for _Record._fieldNames getter.
void buildRecordFieldNames(
  FlowGraphBuilder builder,
  ObjectLayout objectLayout,
  ast.Class arrayClass,
) {
  final vmOffsets = objectLayout.vmOffsets;
  final record = builder.pop();

  // return ObjectStore::record_field_names[
  //   (_shape >> RecordShape::kFieldNamesIndexShift) &
  //       RecordShape::kFieldNamesIndexMask];
  builder.addLoadExternalField(
    objectLayout.Thread_isolateGroup,
    hasObject: false,
  );
  builder.addLoadExternalField(
    objectLayout.IsolateGroup_objectStore,
    hasObject: true,
  );
  builder.addLoadExternalField(
    objectLayout.ObjectStore_recordFieldNames,
    hasObject: true,
  );

  builder.push(record);
  builder.addLoadInstanceField(objectLayout.Record_shape);
  builder.addIntConstant(vmOffsets.RecordShape_kFieldNamesIndexShift);
  builder.addBinaryIntOp(.shiftRight);
  builder.addIntConstant(vmOffsets.RecordShape_kFieldNamesIndexMask);
  builder.addBinaryIntOp(.bitAnd);

  builder.addLoadArrayElement(
    .fixedLengthList,
    StaticType(GlobalContext.instance.coreTypes.nonNullableRawType(arrayClass)),
  );
}

/// Build IR for unimplemented methods marked with 'vm:recognized' pragma.
void buildUnimplementedMethod(
  FlowGraphBuilder builder,
  CFunction function,
  String message,
) {
  // Drop parameters.
  for (var i = 0, n = function.numberOfParameters; i < n; ++i) {
    builder.pop();
  }
  builder.addConstant(ConstantValue.fromString(message));
  builder.addThrow(.exception, 1);
}

extension on ArrayKind {
  String get elementName => switch (this) {
    .int8List || .int8ListView || .int8ByteData => 'Int8',
    .uint8List || .uint8ListView || .uint8ByteData => 'Uint8',
    .uint8ClampedList || .uint8ClampedListView => 'Uint8Clamped',
    .int16List || .int16ListView || .int16ByteData => 'Int16',
    .uint16List || .uint16ListView || .uint16ByteData => 'Uint16',
    .int32List || .int32ListView || .int32ByteData => 'Int32',
    .uint32List || .uint32ListView || .uint32ByteData => 'Uint32',
    .int64List || .int64ListView || .int64ByteData => 'Int64',
    .uint64List || .uint64ListView || .uint64ByteData => 'Uint64',
    .float32List || .float32ListView || .float32ByteData => 'Float32',
    .float64List || .float64ListView || .float64ByteData => 'Float64',
    .float32x4List || .float32x4ListView || .float32x4ByteData => 'Float32x4',
    .float64x2List || .float64x2ListView || .float64x2ByteData => 'Float64x2',
    .int32x4List || .int32x4ListView || .int32x4ByteData => 'Int32x4',
    .fixedLengthList ||
    .record ||
    .oneByteString ||
    .twoByteString => throw 'ArrayKind.elementName is not defined for $this',
  };
  CType get elementType => switch (this) {
    .int8List ||
    .int8ListView ||
    .int8ByteData ||
    .uint8List ||
    .uint8ListView ||
    .uint8ByteData ||
    .uint8ClampedList ||
    .uint8ClampedListView ||
    .int16List ||
    .int16ListView ||
    .int16ByteData ||
    .uint16List ||
    .uint16ListView ||
    .uint16ByteData ||
    .int32List ||
    .int32ListView ||
    .int32ByteData ||
    .uint32List ||
    .uint32ListView ||
    .uint32ByteData ||
    .int64List ||
    .int64ListView ||
    .int64ByteData ||
    .uint64List ||
    .uint64ListView ||
    .uint64ByteData => const IntType(),
    .float32List ||
    .float32ListView ||
    .float32ByteData ||
    .float64List ||
    .float64ListView ||
    .float64ByteData => const DoubleType(),
    .float32x4List ||
    .float32x4ListView ||
    .float32x4ByteData => const Float32x4Type(),
    .float64x2List ||
    .float64x2ListView ||
    .float64x2ByteData => const Float64x2Type(),
    .int32x4List || .int32x4ListView || .int32x4ByteData => const Int32x4Type(),
    .fixedLengthList ||
    .record ||
    .oneByteString ||
    .twoByteString => throw 'ArrayKind.elementType is not defined for $this',
  };
  int get elementSize => switch (this) {
    .uint8List || .int8ByteData || .uint8ByteData => 1,
    .uint16List || .int16ByteData || .uint16ByteData => 2,
    .uint32List || .int32ByteData || .uint32ByteData => 4,
    .uint64List || .int64ByteData || .uint64ByteData => 8,
    .int32x4List => 16,
    _ => throw 'ArrayKind.elementSize is not defined for $this',
  };
}

extension on SimdOpcode {
  String get className => switch (this) {
    .float32x4Factory ||
    .float32x4Zero ||
    .float32x4Splat ||
    .float32x4FromInt32x4Bits ||
    .float32x4FromFloat64x2 => 'Float32x4',
    .float64x2Factory ||
    .float64x2Zero ||
    .float64x2Splat ||
    .float64x2FromFloat32x4 => 'Float64x2',
    .int32x4Factory ||
    .int32x4BoolFactory ||
    .int32x4Splat ||
    .int32x4FromFloat32x4Bits => 'Int32x4',
    .float32x4Add ||
    .float32x4Sub ||
    .float32x4Mul ||
    .float32x4Div ||
    .float32x4Negate ||
    .float32x4Abs ||
    .float32x4Sqrt ||
    .float32x4Reciprocal ||
    .float32x4ReciprocalSqrt ||
    .float32x4Scale ||
    .float32x4Min ||
    .float32x4Max ||
    .float32x4Equal ||
    .float32x4NotEqual ||
    .float32x4GreaterThan ||
    .float32x4GreaterThanOrEqual ||
    .float32x4LessThan ||
    .float32x4LessThanOrEqual ||
    .float32x4GetX ||
    .float32x4GetY ||
    .float32x4GetZ ||
    .float32x4GetW ||
    .float32x4GetSignMask ||
    .float32x4WithX ||
    .float32x4WithY ||
    .float32x4WithZ ||
    .float32x4WithW ||
    .float32x4Shuffle ||
    .float32x4ShuffleMix => '_Float32x4',
    .float64x2Add ||
    .float64x2Sub ||
    .float64x2Mul ||
    .float64x2Div ||
    .float64x2Negate ||
    .float64x2Abs ||
    .float64x2Sqrt ||
    .float64x2Scale ||
    .float64x2Min ||
    .float64x2Max ||
    .float64x2GetX ||
    .float64x2GetY ||
    .float64x2GetSignMask ||
    .float64x2WithX ||
    .float64x2WithY => '_Float64x2',
    .int32x4Add ||
    .int32x4Sub ||
    .int32x4Mul ||
    .int32x4BitAnd ||
    .int32x4BitOr ||
    .int32x4BitXor ||
    .int32x4AndNot ||
    .int32x4Not ||
    .int32x4Negate ||
    .int32x4Abs ||
    .int32x4Shl ||
    .int32x4ShrS ||
    .int32x4ShrU ||
    .int32x4Min ||
    .int32x4Max ||
    .int32x4Equal ||
    .int32x4NotEqual ||
    .int32x4GreaterThan ||
    .int32x4GreaterThanOrEqual ||
    .int32x4LessThan ||
    .int32x4LessThanOrEqual ||
    .int32x4GetX ||
    .int32x4GetY ||
    .int32x4GetZ ||
    .int32x4GetW ||
    .int32x4GetFlagX ||
    .int32x4GetFlagY ||
    .int32x4GetFlagZ ||
    .int32x4GetFlagW ||
    .int32x4GetSignMask ||
    .int32x4AnyTrue ||
    .int32x4AllTrue ||
    .int32x4WithX ||
    .int32x4WithY ||
    .int32x4WithZ ||
    .int32x4WithW ||
    .int32x4WithFlagX ||
    .int32x4WithFlagY ||
    .int32x4WithFlagZ ||
    .int32x4WithFlagW ||
    .int32x4Shuffle ||
    .int32x4ShuffleMix ||
    .int32x4Select => '_Int32x4',
  };
  String get memberName => switch (this) {
    .float32x4Factory || .float64x2Factory || .int32x4Factory => '',
    .int32x4BoolFactory => 'bool',
    .float32x4Zero || .float64x2Zero => 'zero',
    .float32x4Splat || .float64x2Splat || .int32x4Splat => 'splat',
    .float32x4FromInt32x4Bits => 'fromInt32x4Bits',
    .float32x4FromFloat64x2 => 'fromFloat64x2',
    .float64x2FromFloat32x4 => 'fromFloat32x4',
    .int32x4FromFloat32x4Bits => 'fromFloat32x4Bits',
    .float32x4Add || .float64x2Add || .int32x4Add => '+',
    .float32x4Sub || .float64x2Sub || .int32x4Sub => '-',
    .float32x4Mul || .float64x2Mul || .int32x4Mul => '*',
    .float32x4Div || .float64x2Div => '/',
    .int32x4BitAnd => '&',
    .int32x4BitOr => '|',
    .int32x4BitXor => '^',
    .int32x4AndNot => 'andNot',
    .int32x4Not => '~',
    .float32x4Negate || .float64x2Negate || .int32x4Negate => 'unary-',
    .float32x4Abs || .float64x2Abs || .int32x4Abs => 'abs',
    .float32x4Sqrt || .float64x2Sqrt => 'sqrt',
    .float32x4Reciprocal => 'reciprocal',
    .float32x4ReciprocalSqrt => 'reciprocalSqrt',
    .float32x4Scale || .float64x2Scale => 'scale',
    .int32x4Shl => '<<',
    .int32x4ShrS => '>>',
    .int32x4ShrU => '>>>',
    .float32x4Min || .float64x2Min || .int32x4Min => 'min',
    .float32x4Max || .float64x2Max || .int32x4Max => 'max',
    .float32x4Equal || .int32x4Equal => 'equal',
    .float32x4NotEqual || .int32x4NotEqual => 'notEqual',
    .float32x4GreaterThan || .int32x4GreaterThan => 'greaterThan',
    .float32x4GreaterThanOrEqual ||
    .int32x4GreaterThanOrEqual => 'greaterThanOrEqual',
    .float32x4LessThan || .int32x4LessThan => 'lessThan',
    .float32x4LessThanOrEqual || .int32x4LessThanOrEqual => 'lessThanOrEqual',
    .float32x4GetX || .float64x2GetX || .int32x4GetX => 'get:x',
    .float32x4GetY || .float64x2GetY || .int32x4GetY => 'get:y',
    .float32x4GetZ || .int32x4GetZ => 'get:z',
    .float32x4GetW || .int32x4GetW => 'get:w',
    .int32x4GetFlagX => 'get:flagX',
    .int32x4GetFlagY => 'get:flagY',
    .int32x4GetFlagZ => 'get:flagZ',
    .int32x4GetFlagW => 'get:flagW',
    .float32x4GetSignMask ||
    .float64x2GetSignMask ||
    .int32x4GetSignMask => 'get:signMask',
    .int32x4AnyTrue => 'get:anyTrue',
    .int32x4AllTrue => 'get:allTrue',
    .float32x4WithX || .float64x2WithX || .int32x4WithX => 'withX',
    .float32x4WithY || .float64x2WithY || .int32x4WithY => 'withY',
    .float32x4WithZ || .int32x4WithZ => 'withZ',
    .float32x4WithW || .int32x4WithW => 'withW',
    .int32x4WithFlagX => 'withFlagX',
    .int32x4WithFlagY => 'withFlagY',
    .int32x4WithFlagZ => 'withFlagZ',
    .int32x4WithFlagW => 'withFlagW',
    .float32x4Shuffle || .int32x4Shuffle => 'shuffle',
    .float32x4ShuffleMix || .int32x4ShuffleMix => 'shuffleMix',
    .int32x4Select => 'select',
  };
}

/// VM-specific recognized methods.
final class VmRecognizedMethods(
  final FunctionRegistry functionRegistry,
  final FfiUtils ffiUtils,
  final ObjectLayout objectLayout,
  final TargetCPU targetCPU,
  final TargetOS targetOS,
) extends CommonRecognizedMethods {
  final coreTypes = GlobalContext.instance.coreTypes;

  @override
  BuildIR? getRecognizedFunctionBody(CFunction function) {
    final commonBuilder = super.getRecognizedFunctionBody(function);
    if (commonBuilder != null) {
      return commonBuilder;
    }
    final member = function.member;
    if (member.isRecognized(coreTypes)) {
      final builder = _recognizedMembers[member];
      if (builder != null) {
        return builder;
      }
      if (member.isExternal) {
        return (FlowGraphBuilder builder) {
          buildUnimplementedMethod(
            builder,
            function,
            'Unimplemented recognized method: $function',
          );
        };
      }
    }
    if (member.isExternal) {
      if (getExternalName(coreTypes, member) != null) {
        return (FlowGraphBuilder builder) {
          buildNativeMethod(builder, functionRegistry, function);
        };
      }
      if (member.isFfiNative(coreTypes)) {
        return (FlowGraphBuilder builder) {
          buildFfiNativeCall(
            builder,
            objectLayout,
            ffiUtils,
            function,
            _targetAbi,
            _ffiPointerClass,
          );
        };
      }
    }
    return null;
  }

  late final ffi_abi.Abi _targetAbi = switch ((targetOS, targetCPU)) {
    (.macos, .arm64) => ffi_abi.Abi.macosArm64,
    (.ios, .arm64) => ffi_abi.Abi.iosArm64,
  };

  late final ast.Class _ffiPointerClass = index.getClass('dart:ffi', 'Pointer');

  @override
  late final staticInvocations = <ast.Member, RecognizedCallMatcher>{
    ...super.staticInvocations,
    for (final MapEntry(key: member, value: builder)
        in _recognizedMembers.entries)
      if (member is ast.Procedure &&
          member.isStatic &&
          !member.isGetter &&
          !member.isSetter &&
          member.isPreferInline(coreTypes))
        member: AnyArgsMatcher(builder),

    // dart:ffi
    index.getProcedure('dart:ffi', 'Native', '_addressOf'): AnyArgsMatcher((
      FlowGraphBuilder builder,
    ) {
      buildFfiNativeAddressOf(builder, objectLayout, _ffiPointerClass);
    }),
    index.getTopLevelProcedure('dart:ffi', '_ffiCall'): AnyArgsMatcher((
      FlowGraphBuilder builder,
    ) {
      buildFfiCallClosureCall(
        builder,
        objectLayout,
        ffiUtils,
        _targetAbi,
        _ffiPointerClass,
      );
    }),
    index.getTopLevelProcedure(
      'dart:ffi',
      '_loadAbiSpecificInt',
    ): AnyArgsMatcher((FlowGraphBuilder builder) {
      buildFfiLoadStoreAbiSpecificInt(
        builder,
        ffiUtils,
        _targetAbi,
        isStore: false,
        atIndex: false,
      );
    }),
    index.getTopLevelProcedure(
      'dart:ffi',
      '_loadAbiSpecificIntAtIndex',
    ): AnyArgsMatcher((FlowGraphBuilder builder) {
      buildFfiLoadStoreAbiSpecificInt(
        builder,
        ffiUtils,
        _targetAbi,
        isStore: false,
        atIndex: true,
      );
    }),
    index.getTopLevelProcedure(
      'dart:ffi',
      '_storeAbiSpecificInt',
    ): AnyArgsMatcher((FlowGraphBuilder builder) {
      buildFfiLoadStoreAbiSpecificInt(
        builder,
        ffiUtils,
        _targetAbi,
        isStore: true,
        atIndex: false,
      );
    }),
    index.getTopLevelProcedure(
      'dart:ffi',
      '_storeAbiSpecificIntAtIndex',
    ): AnyArgsMatcher((FlowGraphBuilder builder) {
      buildFfiLoadStoreAbiSpecificInt(
        builder,
        ffiUtils,
        _targetAbi,
        isStore: true,
        atIndex: true,
      );
    }),
  };

  late final _recognizedMembers = <ast.Member, BuildIR>{
    // dart:core
    index.getProcedure(
      'dart:core',
      'Object',
      '==',
    ): (FlowGraphBuilder builder) {
      buildComparisonOp(builder, .equal);
    },
    index.getProcedure(
      'dart:core',
      'Object',
      'get:runtimeType',
    ): (FlowGraphBuilder builder) {
      buildNativeMethod(builder, functionRegistry, builder.graph.function);
    },
    index.getProcedure(
      'dart:core',
      '_Smi',
      'get:hashCode',
    ): (FlowGraphBuilder builder) {
      buildUnaryIntOp(builder, .hash);
    },
    index.getProcedure('dart:core', '_Smi', '~'): (FlowGraphBuilder builder) {
      buildUnaryIntOp(builder, .bitNot);
    },
    index.getProcedure(
      'dart:core',
      '_Smi',
      'get:bitLength',
    ): (FlowGraphBuilder builder) {
      buildUnaryIntOp(builder, .bitLength);
    },
    index.getProcedure(
      'dart:core',
      '_Mint',
      'get:hashCode',
    ): (FlowGraphBuilder builder) {
      buildUnaryIntOp(builder, .hash);
    },
    index.getProcedure('dart:core', '_Mint', '~'): (FlowGraphBuilder builder) {
      buildUnaryIntOp(builder, .bitNot);
    },
    index.getProcedure(
      'dart:core',
      '_Mint',
      'get:bitLength',
    ): (FlowGraphBuilder builder) {
      buildUnaryIntOp(builder, .bitLength);
    },
    index.getProcedure(
      'dart:core',
      '_IntegerImplementation',
      'toDouble',
    ): (FlowGraphBuilder builder) {
      buildUnaryIntOp(builder, .toDouble);
    },
    // TODO: implement 'operator ==' instead of '_equalToInteger'
    index.getProcedure(
      'dart:core',
      '_IntegerImplementation',
      '_equalToInteger',
    ): (FlowGraphBuilder builder) {
      buildComparisonOp(builder, .intEqual);
    },
    index.getProcedure(
      'dart:core',
      '_Double',
      '_add',
    ): (FlowGraphBuilder builder) {
      buildBinaryDoubleOp(builder, .add);
    },
    index.getProcedure(
      'dart:core',
      '_Double',
      '_sub',
    ): (FlowGraphBuilder builder) {
      buildBinaryDoubleOp(builder, .sub);
    },
    index.getProcedure(
      'dart:core',
      '_Double',
      '_mul',
    ): (FlowGraphBuilder builder) {
      buildBinaryDoubleOp(builder, .mul);
    },
    index.getProcedure(
      'dart:core',
      '_Double',
      '_div',
    ): (FlowGraphBuilder builder) {
      buildBinaryDoubleOp(builder, .div);
    },
    index.getProcedure(
      'dart:core',
      '_Double',
      '_modulo',
    ): (FlowGraphBuilder builder) {
      buildBinaryDoubleOp(builder, .mod);
    },
    index.getProcedure(
      'dart:core',
      '_Double',
      '_remainder',
    ): (FlowGraphBuilder builder) {
      buildBinaryDoubleOp(builder, .rem);
    },
    index.getProcedure(
      'dart:core',
      '_Double',
      'fromInteger',
    ): (FlowGraphBuilder builder) {
      buildUnaryIntOp(builder, .toDouble);
    },
    index.getProcedure(
      'dart:core',
      '_Double',
      'get:isNaN',
    ): (FlowGraphBuilder builder) {
      buildDoubleIsNaN(builder);
    },
    index.getProcedure(
      'dart:core',
      '_Double',
      'get:isNegative',
    ): (FlowGraphBuilder builder) {
      buildUnaryDoubleOp(builder, .isNegative);
    },
    index.getProcedure(
      'dart:core',
      '_Double',
      'get:isInfinite',
    ): (FlowGraphBuilder builder) {
      buildUnaryDoubleOp(builder, .isInfinite);
    },
    index.getProcedure(
      'dart:core',
      '_Double',
      'abs',
    ): (FlowGraphBuilder builder) {
      buildUnaryDoubleOp(builder, .abs);
    },
    index.getProcedure(
      'dart:core',
      '_Double',
      'get:hashCode',
    ): (FlowGraphBuilder builder) {
      buildUnaryDoubleOp(builder, .hash);
    },
    index.getProcedure(
      'dart:core',
      '_Double',
      'unary-',
    ): (FlowGraphBuilder builder) {
      buildUnaryDoubleOp(builder, .neg);
    },
    index.getProcedure(
      'dart:core',
      '_Double',
      'floor',
    ): (FlowGraphBuilder builder) {
      buildUnaryDoubleOp(builder, .floor);
    },
    index.getProcedure(
      'dart:core',
      '_Double',
      'ceil',
    ): (FlowGraphBuilder builder) {
      buildUnaryDoubleOp(builder, .ceil);
    },
    index.getProcedure(
      'dart:core',
      '_Double',
      'toInt',
    ): (FlowGraphBuilder builder) {
      buildUnaryDoubleOp(builder, .truncate);
    },
    index.getProcedure(
      'dart:core',
      '_Double',
      'roundToDouble',
    ): (FlowGraphBuilder builder) {
      buildUnaryDoubleOp(builder, .roundToDouble);
    },
    index.getProcedure(
      'dart:core',
      '_Double',
      'floorToDouble',
    ): (FlowGraphBuilder builder) {
      buildUnaryDoubleOp(builder, .floorToDouble);
    },
    index.getProcedure(
      'dart:core',
      '_Double',
      'ceilToDouble',
    ): (FlowGraphBuilder builder) {
      buildUnaryDoubleOp(builder, .ceilToDouble);
    },
    index.getProcedure(
      'dart:core',
      '_Double',
      'truncateToDouble',
    ): (FlowGraphBuilder builder) {
      buildUnaryDoubleOp(builder, .truncateToDouble);
    },
    index.getProcedure(
      'dart:core',
      '_StringBase',
      'get:hashCode',
    ): (FlowGraphBuilder builder) {
      buildHashCodeFastPath(
        builder,
        functionRegistry,
        objectLayout.StringBase_hash,
        builder.graph.function,
      );
    },
    index.getProcedure(
      'dart:core',
      '_StringBase',
      'get:_identityHashCode',
    ): (FlowGraphBuilder builder) {
      buildHashCodeFastPath(
        builder,
        functionRegistry,
        objectLayout.StringBase_hash,
        builder.graph.function,
      );
    },
    index.getProcedure(
      'dart:core',
      '_StringBase',
      'get:length',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.StringBase_length);
    },
    index.getProcedure(
      'dart:core',
      '_StringBase',
      'codeUnitAt',
    ): (FlowGraphBuilder builder) {
      buildStringBaseCodeUnitAt(builder, objectLayout);
    },
    index.getProcedure(
      'dart:core',
      '_StringBase',
      '[]',
    ): (FlowGraphBuilder builder) {
      buildStringBaseCharAt(
        builder,
        functionRegistry,
        objectLayout,
        builder.graph.function,
      );
    },
    index.getProcedure(
      'dart:core',
      '_OneByteString',
      '_substringUncheckedNative',
    ): (FlowGraphBuilder builder) {
      buildOneByteStringSubstringUnchecked(builder, objectLayout);
    },

    index.getProcedure(
      'dart:core',
      '_Array',
      'get:length',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.Array_length);
    },
    index.getProcedure(
      'dart:core',
      '_Array',
      '[]',
    ): (FlowGraphBuilder builder) {
      buildArrayElementGetter(
        builder,
        .fixedLengthList,
        objectLayout.Array_length,
        StaticType(
          ast.TypeParameterType.withDefaultNullability(
            index.getClass('dart:core', '_Array').typeParameters.single,
          ),
        ),
      );
    },
    index.getProcedure('dart:core', '_List', ''): (FlowGraphBuilder builder) {
      buildArrayFactory(
        builder,
        .fixedLengthList,
        index.getClass('dart:core', '_List'),
      );
    },
    index.getProcedure(
      'dart:core',
      '_List',
      '[]=',
    ): (FlowGraphBuilder builder) {
      buildArrayElementSetter(
        builder,
        .fixedLengthList,
        objectLayout.Array_length,
      );
    },
    index.getProcedure(
      'dart:core',
      '_GrowableList',
      '_withData',
    ): (FlowGraphBuilder builder) {
      buildGrowableListWithData(
        builder,
        objectLayout,
        index.getClass('dart:core', '_GrowableList'),
      );
    },
    index.getProcedure(
      'dart:core',
      '_GrowableList',
      'get:_emptyList',
    ): (FlowGraphBuilder builder) {
      buildConstantGetter(
        builder,
        ConstantValue(RuntimeConstantObject(.mutableEmptyList)),
      );
    },
    index.getProcedure(
      'dart:core',
      '_GrowableList',
      'get:length',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.GrowableList_length);
    },
    index.getProcedure(
      'dart:core',
      '_GrowableList',
      '_setLength',
    ): (FlowGraphBuilder builder) {
      buildInstanceSetter(builder, objectLayout.GrowableList_length);
    },
    index.getProcedure(
      'dart:core',
      '_GrowableList',
      'get:_capacity',
    ): (FlowGraphBuilder builder) {
      buildGrowableListCapacity(builder, objectLayout);
    },
    index.getProcedure(
      'dart:core',
      '_GrowableList',
      '_setData',
    ): (FlowGraphBuilder builder) {
      buildInstanceSetter(builder, objectLayout.GrowableList_data);
    },
    index.getProcedure(
      'dart:core',
      '_GrowableList',
      '[]',
    ): (FlowGraphBuilder builder) {
      buildArrayElementGetter(
        builder,
        .fixedLengthList, // Backing store array.
        objectLayout.GrowableList_length,
        StaticType(
          ast.TypeParameterType.withDefaultNullability(
            index.getClass('dart:core', '_GrowableList').typeParameters.single,
          ),
        ),
        indirectDataField: objectLayout.GrowableList_data,
      );
    },
    index.getProcedure(
      'dart:core',
      '_GrowableList',
      '[]=',
    ): (FlowGraphBuilder builder) {
      buildArrayElementSetter(
        builder,
        .fixedLengthList, // Backing store array.
        objectLayout.GrowableList_length,
        indirectDataField: objectLayout.GrowableList_data,
      );
    },
    index.getProcedure(
      'dart:core',
      '_GrowableList',
      '_setIndexed',
    ): (FlowGraphBuilder builder) {
      buildArrayElementSetter(
        builder,
        .fixedLengthList, // Backing store array.
        objectLayout.GrowableList_length,
        indirectDataField: objectLayout.GrowableList_data,
      );
    },
    index.getProcedure(
      'dart:core',
      '_Closure',
      'get:_hash',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.Closure_hash);
    },
    index.getProcedure(
      'dart:core',
      '_AbstractType',
      'get:hashCode',
    ): (FlowGraphBuilder builder) {
      buildHashCodeFastPath(
        builder,
        functionRegistry,
        objectLayout.AbstractType_hash,
        builder.graph.function,
      );
    },
    index.getProcedure(
      'dart:core',
      '_AbstractType',
      '==',
    ): (FlowGraphBuilder builder) {
      buildEqualsWithSameObjectFastPath(
        builder,
        functionRegistry,
        objectLayout,
        builder.graph.function,
      );
    },
    index.getProcedure('dart:core', '_Type', '=='): (FlowGraphBuilder builder) {
      // TODO: add more detailed fast path
      buildEqualsWithSameObjectFastPath(
        builder,
        functionRegistry,
        objectLayout,
        builder.graph.function,
      );
    },
    index.getProcedure(
      'dart:core',
      '_WeakProperty',
      'get:key',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.WeakProperty_key);
    },
    index.getProcedure(
      'dart:core',
      '_WeakProperty',
      'set:key',
    ): (FlowGraphBuilder builder) {
      buildInstanceSetter(builder, objectLayout.WeakProperty_key);
    },
    index.getProcedure(
      'dart:core',
      '_WeakProperty',
      'get:value',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.WeakProperty_value);
    },
    index.getProcedure(
      'dart:core',
      '_WeakProperty',
      'set:value',
    ): (FlowGraphBuilder builder) {
      buildInstanceSetter(builder, objectLayout.WeakProperty_value);
    },
    index.getProcedure(
      'dart:core',
      '_WeakReference',
      'get:target',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.WeakReference_target);
    },
    index.getProcedure(
      'dart:core',
      '_WeakReference',
      'set:_target',
    ): (FlowGraphBuilder builder) {
      buildInstanceSetter(builder, objectLayout.WeakReference_target);
    },
    index.getProcedure(
      'dart:core',
      '_FinalizerImpl',
      'get:_callback',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.FinalizerImpl_callback);
    },
    index.getProcedure(
      'dart:core',
      '_FinalizerImpl',
      'set:_callback',
    ): (FlowGraphBuilder builder) {
      buildInstanceSetter(builder, objectLayout.FinalizerImpl_callback);
    },
    index.getProcedure(
      'dart:core',
      '_Record',
      'get:_shape',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.Record_shape);
    },
    index.getProcedure(
      'dart:core',
      '_Record',
      'get:_numFields',
    ): (FlowGraphBuilder builder) {
      buildRecordNumFields(builder, objectLayout);
    },
    index.getProcedure(
      'dart:core',
      '_Record',
      'get:_fieldNames',
    ): (FlowGraphBuilder builder) {
      buildRecordFieldNames(
        builder,
        objectLayout,
        index.getClass('dart:core', '_Array'),
      );
    },
    index.getProcedure(
      'dart:core',
      '_Record',
      '_fieldAt',
    ): (FlowGraphBuilder builder) {
      buildArrayElementGetter(
        builder,
        .record,
        null,
        const TopType(),
        checkIndex: false,
      );
    },

    // dart:_compact_hash
    index.getTopLevelProcedure(
      'dart:_compact_hash',
      'get:_uninitializedIndex',
    ): (FlowGraphBuilder builder) {
      buildConstantGetter(
        builder,
        ConstantValue(RuntimeConstantObject(.uninitializedIndex)),
      );
    },
    index.getTopLevelProcedure(
      'dart:_compact_hash',
      'get:_uninitializedData',
    ): (FlowGraphBuilder builder) {
      buildConstantGetter(
        builder,
        ConstantValue(RuntimeConstantObject(.uninitializedData)),
      );
    },
    index.getProcedure(
      'dart:_compact_hash',
      '_LinkedHashBase',
      'get:_index',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.LinkedHashBase_index);
    },
    index.getProcedure(
      'dart:_compact_hash',
      '_LinkedHashBase',
      'set:_index',
    ): (FlowGraphBuilder builder) {
      buildInstanceSetter(builder, objectLayout.LinkedHashBase_index);
    },
    index.getProcedure(
      'dart:_compact_hash',
      '_LinkedHashBase',
      'get:_hashMask',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.LinkedHashBase_hashMask);
    },
    index.getProcedure(
      'dart:_compact_hash',
      '_LinkedHashBase',
      'set:_hashMask',
    ): (FlowGraphBuilder builder) {
      buildInstanceSetter(builder, objectLayout.LinkedHashBase_hashMask);
    },
    index.getProcedure(
      'dart:_compact_hash',
      '_LinkedHashBase',
      'get:_data',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.LinkedHashBase_data);
    },
    index.getProcedure(
      'dart:_compact_hash',
      '_LinkedHashBase',
      'set:_data',
    ): (FlowGraphBuilder builder) {
      buildInstanceSetter(builder, objectLayout.LinkedHashBase_data);
    },
    index.getProcedure(
      'dart:_compact_hash',
      '_LinkedHashBase',
      'get:_usedData',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.LinkedHashBase_usedData);
    },
    index.getProcedure(
      'dart:_compact_hash',
      '_LinkedHashBase',
      'set:_usedData',
    ): (FlowGraphBuilder builder) {
      buildInstanceSetter(builder, objectLayout.LinkedHashBase_usedData);
    },
    index.getProcedure(
      'dart:_compact_hash',
      '_LinkedHashBase',
      'get:_deletedKeys',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.LinkedHashBase_deletedKeys);
    },
    index.getProcedure(
      'dart:_compact_hash',
      '_LinkedHashBase',
      'set:_deletedKeys',
    ): (FlowGraphBuilder builder) {
      buildInstanceSetter(builder, objectLayout.LinkedHashBase_deletedKeys);
    },
    index.getProcedure(
      'dart:_compact_hash',
      '_LinkedHashImmutableBase',
      'get:_data',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.LinkedHashBase_data);
    },
    index.getProcedure(
      'dart:_compact_hash',
      '_LinkedHashImmutableBase',
      'get:_indexNullable',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.LinkedHashImmutableBase_index);
    },
    index.getProcedure(
      'dart:_compact_hash',
      '_LinkedHashImmutableBase',
      'set:_index',
    ): (FlowGraphBuilder builder) {
      buildInstanceSetter(builder, objectLayout.LinkedHashImmutableBase_index);
    },

    // dart:_internal
    index.getTopLevelProcedure(
      'dart:_internal',
      'get:has63BitSmis',
    ): (FlowGraphBuilder builder) {
      final totalSmiBits =
          smiBits(objectLayout.compressedWordSize) + 1; // Including sign bit.
      final has63BitSmis = totalSmiBits >= 63;
      buildConstantGetter(builder, ConstantValue.fromBool(has63BitSmis));
    },
    index.getTopLevelProcedure(
      'dart:_internal',
      'allocateOneByteString',
    ): (FlowGraphBuilder builder) {
      buildArrayFactory(
        builder,
        .oneByteString,
        index.getClass('dart:core', '_OneByteString'),
      );
    },
    index.getTopLevelProcedure(
      'dart:_internal',
      'allocateTwoByteString',
    ): (FlowGraphBuilder builder) {
      buildArrayFactory(
        builder,
        .twoByteString,
        index.getClass('dart:core', '_TwoByteString'),
      );
    },
    index.getTopLevelProcedure(
      'dart:_internal',
      'writeIntoOneByteString',
    ): (FlowGraphBuilder builder) {
      buildArrayElementSetter(
        builder,
        .oneByteString,
        objectLayout.StringBase_length,
        checkIndex: false,
      );
    },
    index.getTopLevelProcedure(
      'dart:_internal',
      'writeIntoTwoByteString',
    ): (FlowGraphBuilder builder) {
      buildArrayElementSetter(
        builder,
        .twoByteString,
        objectLayout.StringBase_length,
        checkIndex: false,
      );
    },
    index.getProcedure(
      'dart:_internal',
      'ClassID',
      'getID',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.Object_classId);
    },
    index.getProcedure(
      'dart:_internal',
      'FinalizerBase',
      'get:_isolateFinalizers',
    ): (FlowGraphBuilder builder) {
      buildFinalizerBaseGetIsolateFinalizers(builder, objectLayout);
    },
    index.getProcedure(
      'dart:_internal',
      'FinalizerBase',
      'set:_isolateFinalizers',
    ): (FlowGraphBuilder builder) {
      buildFinalizerBaseSetIsolateFinalizers(builder, objectLayout);
    },
    index.getProcedure(
      'dart:_internal',
      'FinalizerBase',
      '_setIsolate',
    ): (FlowGraphBuilder builder) {
      buildFinalizerBaseSetIsolate(builder, objectLayout);
    },
    index.getProcedure(
      'dart:_internal',
      'FinalizerBase',
      'get:_allEntries',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.FinalizerBase_allEntries);
    },
    index.getProcedure(
      'dart:_internal',
      'FinalizerBase',
      'set:_allEntries',
    ): (FlowGraphBuilder builder) {
      buildInstanceSetter(builder, objectLayout.FinalizerBase_allEntries);
    },
    index.getProcedure(
      'dart:_internal',
      'FinalizerBase',
      'get:_detachments',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.FinalizerBase_detachments);
    },
    index.getProcedure(
      'dart:_internal',
      'FinalizerBase',
      'set:_detachments',
    ): (FlowGraphBuilder builder) {
      buildInstanceSetter(builder, objectLayout.FinalizerBase_detachments);
    },
    index.getProcedure(
      'dart:_internal',
      'FinalizerBase',
      '_exchangeEntriesCollectedWithNull',
    ): (FlowGraphBuilder builder) {
      buildFinalizerBaseExchangeEntriesCollectedWithNull(builder, objectLayout);
    },
    index.getProcedure(
      'dart:_internal',
      'FinalizerEntry',
      'allocate',
    ): (FlowGraphBuilder builder) {
      buildFinalizerEntryAllocate(
        builder,
        objectLayout,
        index.getClass('dart:_internal', 'FinalizerEntry'),
      );
    },
    index.getProcedure(
      'dart:_internal',
      'FinalizerEntry',
      'get:value',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.FinalizerEntry_value);
    },
    index.getProcedure(
      'dart:_internal',
      'FinalizerEntry',
      'get:detach',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.FinalizerEntry_detach);
    },
    index.getProcedure(
      'dart:_internal',
      'FinalizerEntry',
      'get:token',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.FinalizerEntry_token);
    },
    index.getProcedure(
      'dart:_internal',
      'FinalizerEntry',
      'set:token',
    ): (FlowGraphBuilder builder) {
      buildInstanceSetter(builder, objectLayout.FinalizerEntry_token);
    },
    index.getProcedure(
      'dart:_internal',
      'FinalizerEntry',
      'get:next',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.FinalizerEntry_next);
    },
    index.getProcedure(
      'dart:_internal',
      'FinalizerEntry',
      'get:externalSize',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.FinalizerEntry_externalSize);
    },
    index.getTopLevelProcedure('dart:_internal', 'reachabilityFence'):
        buildReachabilityFence,

    // dart:async
    index.getProcedure(
      'dart:async',
      '_SuspendState',
      'get:_functionData',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.SuspendState_functionData);
    },
    index.getProcedure(
      'dart:async',
      '_SuspendState',
      'set:_functionData',
    ): (FlowGraphBuilder builder) {
      buildInstanceSetter(builder, objectLayout.SuspendState_functionData);
    },
    index.getProcedure(
      'dart:async',
      '_SuspendState',
      'get:_thenCallback',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.SuspendState_thenCallback);
    },
    index.getProcedure(
      'dart:async',
      '_SuspendState',
      'set:_thenCallback',
    ): (FlowGraphBuilder builder) {
      buildInstanceSetter(builder, objectLayout.SuspendState_thenCallback);
    },
    index.getProcedure(
      'dart:async',
      '_SuspendState',
      'get:_errorCallback',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.SuspendState_errorCallback);
    },
    index.getProcedure(
      'dart:async',
      '_SuspendState',
      'set:_errorCallback',
    ): (FlowGraphBuilder builder) {
      buildInstanceSetter(builder, objectLayout.SuspendState_errorCallback);
    },

    // dart:isolate
    index.getProcedure(
      'dart:isolate',
      '_RawReceivePort',
      'get:_handler',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.RawReceivePort_handler);
    },
    index.getProcedure(
      'dart:isolate',
      '_RawReceivePort',
      'set:_handler',
    ): (FlowGraphBuilder builder) {
      buildInstanceSetter(builder, objectLayout.RawReceivePort_handler);
    },
    index.getProcedure(
      'dart:isolate',
      '_RawReceivePort',
      'get:sendPort',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.RawReceivePort_sendPort);
    },

    // dart:math
    index.getTopLevelProcedure(
      'dart:math',
      '_doublePow',
    ): (FlowGraphBuilder builder) {
      buildBinaryDoubleOp(builder, .pow);
    },
    index.getTopLevelProcedure(
      'dart:math',
      '_atan2',
    ): (FlowGraphBuilder builder) {
      buildBinaryDoubleOp(builder, .atan2);
    },
    index.getTopLevelProcedure(
      'dart:math',
      '_sin',
    ): (FlowGraphBuilder builder) {
      buildUnaryDoubleOp(builder, .sin);
    },
    index.getTopLevelProcedure(
      'dart:math',
      '_cos',
    ): (FlowGraphBuilder builder) {
      buildUnaryDoubleOp(builder, .cos);
    },
    index.getTopLevelProcedure(
      'dart:math',
      '_tan',
    ): (FlowGraphBuilder builder) {
      buildUnaryDoubleOp(builder, .tan);
    },
    index.getTopLevelProcedure(
      'dart:math',
      '_asin',
    ): (FlowGraphBuilder builder) {
      buildUnaryDoubleOp(builder, .asin);
    },
    index.getTopLevelProcedure(
      'dart:math',
      '_acos',
    ): (FlowGraphBuilder builder) {
      buildUnaryDoubleOp(builder, .acos);
    },
    index.getTopLevelProcedure(
      'dart:math',
      '_atan',
    ): (FlowGraphBuilder builder) {
      buildUnaryDoubleOp(builder, .atan);
    },
    index.getTopLevelProcedure(
      'dart:math',
      '_sqrt',
    ): (FlowGraphBuilder builder) {
      buildUnaryDoubleOp(builder, .sqrt);
    },
    index.getTopLevelProcedure(
      'dart:math',
      '_exp',
    ): (FlowGraphBuilder builder) {
      buildUnaryDoubleOp(builder, .exp);
    },
    index.getTopLevelProcedure(
      'dart:math',
      '_log',
    ): (FlowGraphBuilder builder) {
      buildUnaryDoubleOp(builder, .log);
    },

    // dart:typed_data
    index.getProcedure(
      'dart:typed_data',
      '_TypedListBase',
      'get:length',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.TypedListBase_length);
    },
    index.getProcedure(
      'dart:typed_data',
      '_TypedListView',
      'get:_typedData',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.TypedListView_typedData);
    },
    index.getProcedure(
      'dart:typed_data',
      '_TypedListView',
      'get:offsetInBytes',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.TypedListView_offsetInBytes);
    },
    index.getProcedure(
      'dart:typed_data',
      '_ByteDataView',
      'get:length',
    ): (FlowGraphBuilder builder) {
      // _ByteDataView has the same layout as _TypedListView.
      buildInstanceGetter(builder, objectLayout.TypedListBase_length);
    },
    index.getProcedure(
      'dart:typed_data',
      '_ByteDataView',
      'get:_typedData',
    ): (FlowGraphBuilder builder) {
      // _ByteDataView has the same layout as _TypedListView.
      buildInstanceGetter(builder, objectLayout.TypedListView_typedData);
    },
    index.getProcedure(
      'dart:typed_data',
      '_ByteDataView',
      'get:offsetInBytes',
    ): (FlowGraphBuilder builder) {
      // _ByteDataView has the same layout as _TypedListView.
      buildInstanceGetter(builder, objectLayout.TypedListView_offsetInBytes);
    },

    for (ArrayKind arrayKind in [
      .int8List,
      .uint8List,
      .uint8ClampedList,
      .int16List,
      .uint16List,
      .int32List,
      .uint32List,
      .int64List,
      .uint64List,
      .float32List,
      .float64List,
      .float32x4List,
      .float64x2List,
      .int32x4List,
    ])
      index.getProcedure(
        'dart:typed_data',
        '_${arrayKind.elementName}List',
        '[]',
      ): (FlowGraphBuilder builder) {
        buildArrayElementGetter(
          builder,
          arrayKind,
          objectLayout.TypedListBase_length,
          arrayKind.elementType,
        );
      },
    for (ArrayKind arrayKind in [
      .int8ListView,
      .uint8ListView,
      .uint8ClampedListView,
      .int16ListView,
      .uint16ListView,
      .int32ListView,
      .uint32ListView,
      .int64ListView,
      .uint64ListView,
      .float32ListView,
      .float64ListView,
      .float32x4ListView,
      .float64x2ListView,
      .int32x4ListView,
    ])
      index.getProcedure(
        'dart:typed_data',
        '_${arrayKind.elementName}ArrayViewBase',
        '[]',
      ): (FlowGraphBuilder builder) {
        buildArrayElementGetter(
          builder,
          arrayKind,
          objectLayout.TypedListBase_length,
          arrayKind.elementType,
        );
      },
    for (ArrayKind arrayKind in [
      .int8ListView,
      .uint8ListView,
      .uint8ClampedListView,
      .int16ListView,
      .uint16ListView,
      .int32ListView,
      .uint32ListView,
      .int64ListView,
      .uint64ListView,
      .float32ListView,
      .float64ListView,
      .float32x4ListView,
      .float64x2ListView,
      .int32x4ListView,
    ])
      index.getProcedure(
        'dart:typed_data',
        '_External${arrayKind.elementName}Array',
        '[]',
      ): (FlowGraphBuilder builder) {
        buildArrayElementGetter(
          builder,
          arrayKind,
          objectLayout.TypedListBase_length,
          arrayKind.elementType,
        );
      },

    for (ArrayKind arrayKind in [
      .int8List,
      .uint8List,
      .uint8ClampedList,
      .int16List,
      .uint16List,
      .int32List,
      .uint32List,
      .int64List,
      .uint64List,
      .float32List,
      .float64List,
      .float32x4List,
      .float64x2List,
      .int32x4List,
    ])
      index.getProcedure(
        'dart:typed_data',
        '_${arrayKind.elementName}List',
        '[]=',
      ): (FlowGraphBuilder builder) {
        buildArrayElementSetter(
          builder,
          arrayKind,
          objectLayout.TypedListBase_length,
        );
      },

    for (ArrayKind arrayKind in [
      .int8ByteData,
      .uint8ByteData,
      .int16ByteData,
      .uint16ByteData,
      .int32ByteData,
      .uint32ByteData,
      .int64ByteData,
      .uint64ByteData,
      .float32ByteData,
      .float64ByteData,
      .float32x4ByteData,
      .float64x2ByteData,
      .int32x4ByteData,
    ])
      index.getProcedure(
        'dart:typed_data',
        '_TypedList',
        '_get${arrayKind.elementName}',
      ): (FlowGraphBuilder builder) {
        buildArrayElementGetter(
          builder,
          arrayKind,
          objectLayout.TypedListBase_length,
          arrayKind.elementType,
          checkIndex: false,
        );
      },

    for (ArrayKind arrayKind in [
      .int8ByteData,
      .uint8ByteData,
      .int16ByteData,
      .uint16ByteData,
      .int32ByteData,
      .uint32ByteData,
      .int64ByteData,
      .uint64ByteData,
      .float32ByteData,
      .float64ByteData,
      .float32x4ByteData,
      .float64x2ByteData,
      .int32x4ByteData,
    ])
      index.getProcedure(
        'dart:typed_data',
        '_TypedList',
        '_set${arrayKind.elementName}',
      ): (FlowGraphBuilder builder) {
        buildArrayElementSetter(
          builder,
          arrayKind,
          objectLayout.TypedListBase_length,
          checkIndex: false,
        );
      },
    for (ArrayKind arrayKind in [
      .int8List,
      .uint8List,
      .uint8ClampedList,
      .int16List,
      .uint16List,
      .int32List,
      .uint32List,
      .int64List,
      .uint64List,
      .float32List,
      .float64List,
      .float32x4List,
      .float64x2List,
      .int32x4List,
    ])
      index.getProcedure(
        'dart:typed_data',
        '${arrayKind.elementName}List',
        '',
      ): (FlowGraphBuilder builder) {
        buildArrayFactory(
          builder,
          arrayKind,
          index.getClass('dart:typed_data', '${arrayKind.elementName}List'),
        );
      },
    for (String className in [
      '_Int8ArrayView',
      '_Uint8ArrayView',
      '_Uint8ClampedArrayView',
      '_Int16ArrayView',
      '_Uint16ArrayView',
      '_Int32ArrayView',
      '_Uint32ArrayView',
      '_Int64ArrayView',
      '_Uint64ArrayView',
      '_Float32ArrayView',
      '_Float64ArrayView',
      '_Float32x4ArrayView',
      '_Float64x2ArrayView',
      '_Int32x4ArrayView',
      '_ByteDataView',
      '_UnmodifiableInt8ArrayView',
      '_UnmodifiableUint8ArrayView',
      '_UnmodifiableUint8ClampedArrayView',
      '_UnmodifiableInt16ArrayView',
      '_UnmodifiableUint16ArrayView',
      '_UnmodifiableInt32ArrayView',
      '_UnmodifiableUint32ArrayView',
      '_UnmodifiableInt64ArrayView',
      '_UnmodifiableUint64ArrayView',
      '_UnmodifiableFloat32ArrayView',
      '_UnmodifiableFloat64ArrayView',
      '_UnmodifiableFloat32x4ArrayView',
      '_UnmodifiableFloat64x2ArrayView',
      '_UnmodifiableInt32x4ArrayView',
      '_UnmodifiableByteDataView',
    ])
      index.getProcedure(
        'dart:typed_data',
        className,
        '_',
      ): (FlowGraphBuilder builder) {
        buildTypedDataViewFactory(
          builder,
          objectLayout,
          index.getClass('dart:typed_data', className),
        );
      },

    for (ArrayKind arrayKind in [
      .uint8List,
      .uint16List,
      .uint32List,
      .uint64List,
      .int32x4List,
    ])
      index.getProcedure(
        'dart:typed_data',
        '_TypedListBase',
        '_memMove${arrayKind.elementSize}',
      ): (FlowGraphBuilder builder) {
        buildTypedDataMemMove(builder, arrayKind);
      },

    for (SimdOpcode op in SimdOpcode.values)
      index.getProcedure(
        'dart:typed_data',
        op.className,
        op.memberName,
      ): (FlowGraphBuilder builder) {
        buildSimdOp(builder, op);
      },

    // dart:developer
    index.getTopLevelProcedure(
      'dart:developer',
      '_getNextTaskId',
    ): (FlowGraphBuilder builder) {
      buildTimelineGetNextTaskId(builder, objectLayout);
    },
    index.getTopLevelProcedure(
      'dart:developer',
      '_isDartStreamEnabled',
    ): (FlowGraphBuilder builder) {
      buildTimelineIsDartStreamEnabled(builder, objectLayout);
    },
    index.getTopLevelProcedure(
      'dart:developer',
      'get:extensionStreamHasListener',
    ): (FlowGraphBuilder builder) {
      buildExtensionStreamHasListener(builder, objectLayout);
    },

    // dart:ffi
    index.getTopLevelProcedure('dart:ffi', '_abi'): (FlowGraphBuilder builder) {
      final targetAbiIndex = ffi_abi.Abi.values.indexOf(_targetAbi);
      assert(targetAbiIndex >= 0);
      buildConstantGetter(builder, ConstantValue.fromInt(targetAbiIndex));
    },
    index.getProcedure(
      'dart:ffi',
      'Pointer',
      'get:address',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.PointerBase_data);
    },
    index.getTopLevelProcedure(
      'dart:ffi',
      '_fromAddress',
    ): (FlowGraphBuilder builder) {
      buildPointerFromAddress(builder, objectLayout, _ffiPointerClass);
    },
    index.getProcedure(
      'dart:ffi',
      '_NativeFinalizer',
      'get:_callback',
    ): (FlowGraphBuilder builder) {
      buildInstanceGetter(builder, objectLayout.NativeFinalizer_callback);
    },
    index.getProcedure(
      'dart:ffi',
      '_NativeFinalizer',
      'set:_callback',
    ): (FlowGraphBuilder builder) {
      buildInstanceSetter(builder, objectLayout.NativeFinalizer_callback);
    },
    index.getTopLevelProcedure(
      'dart:ffi',
      '_checkNotDeeplyImmutable',
    ): (FlowGraphBuilder builder) {
      // TODO: implement check that argument is not deeply immutable.
      builder.pop();
      builder.addNullConstant();
    },
    for (final (name, arrayKind) in const [
      ('Int8', ArrayKind.int8ByteData),
      ('Uint8', ArrayKind.uint8ByteData),
      ('Int16', ArrayKind.int16ByteData),
      ('Uint16', ArrayKind.uint16ByteData),
      ('Int32', ArrayKind.int32ByteData),
      ('Uint32', ArrayKind.uint32ByteData),
      ('Int64', ArrayKind.int64ByteData),
      ('Uint64', ArrayKind.uint64ByteData),
      ('Float', ArrayKind.float32ByteData),
      ('FloatUnaligned', ArrayKind.float32ByteData),
      ('Double', ArrayKind.float64ByteData),
      ('DoubleUnaligned', ArrayKind.float64ByteData),
    ]) ...{
      index.getTopLevelProcedure(
        'dart:ffi',
        '_load$name',
      ): (FlowGraphBuilder builder) {
        buildArrayElementGetter(
          builder,
          arrayKind,
          null,
          arrayKind.elementType,
          checkIndex: false,
        );
      },
      index.getTopLevelProcedure(
        'dart:ffi',
        '_store$name',
      ): (FlowGraphBuilder builder) {
        buildArrayElementSetter(builder, arrayKind, null, checkIndex: false);
      },
    },
    index.getTopLevelProcedure(
      'dart:ffi',
      '_loadPointer',
    ): (FlowGraphBuilder builder) {
      buildFfiLoadPointer(builder, objectLayout, _ffiPointerClass);
    },
    index.getTopLevelProcedure(
      'dart:ffi',
      '_storePointer',
    ): (FlowGraphBuilder builder) {
      buildFfiStorePointer(builder, objectLayout);
    },
    for (final (name, className) in const [
      ('Int8', '_ExternalInt8Array'),
      ('Int16', '_ExternalInt16Array'),
      ('Int32', '_ExternalInt32Array'),
      ('Int64', '_ExternalInt64Array'),
      ('Uint8', '_ExternalUint8Array'),
      ('Uint16', '_ExternalUint16Array'),
      ('Uint32', '_ExternalUint32Array'),
      ('Uint64', '_ExternalUint64Array'),
      ('Float', '_ExternalFloat32Array'),
      ('Double', '_ExternalFloat64Array'),
    ])
      index.getTopLevelProcedure(
        'dart:ffi',
        '_asExternalTypedData$name',
      ): (FlowGraphBuilder builder) {
        buildFfiAsExternalTypedData(
          builder,
          objectLayout,
          index.getClass('dart:typed_data', className),
        );
      },
    index.getTopLevelProcedure('dart:ffi', '_memCopy'): buildFfiMemCopy,

    // dart:_vm
    index.getProcedure(
      'dart:_vm',
      'ThreadLocal',
      '_hasValue',
    ): (FlowGraphBuilder builder) {
      buildThreadLocalHasValue(builder, objectLayout);
    },

    index.getProcedure(
      'dart:_vm',
      'ThreadLocal',
      '_getValue',
    ): (FlowGraphBuilder builder) {
      buildThreadLocalGetValue(builder, objectLayout);
    },
  };
}
