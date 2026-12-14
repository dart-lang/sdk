// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#include "vm/compiler/ffi/native_type_il.h"

#include "platform/assert.h"

namespace dart {

namespace compiler {

namespace ffi {

using enum dart::ffi::PrimitiveType;
using dart::ffi::kAddress;
using dart::ffi::NativeFunctionType;
using dart::ffi::NativePrimitiveType;
using dart::ffi::NativeType;
using dart::ffi::PrimitiveType;

bool IsExpressibleAsRepresentation(const NativeType& type) {
  if (!type.IsPrimitive()) return false;
  switch (type.AsPrimitive().representation()) {
    case kInt24:
    case kUint24:
    case kInt40:
    case kUint40:
    case kInt48:
    case kUint48:
    case kInt56:
    case kUint56:
    case kHalfDouble:
      return false;
    case kInt8:
    case kUint8:
    case kInt16:
    case kUint16:
    case kInt32:
    case kUint32:
    case kInt64:
    case kUint64:  // We don't actually have a kUnboxedUint64.
    case kFloat:
    case kDouble:
    case kVoid:
      return true;
    default:
      UNREACHABLE();  // Make MSVC happy.
  }
}

Representation AsRepresentation(const NativeType& type) {
  ASSERT(IsExpressibleAsRepresentation(type));
  switch (type.AsPrimitive().representation()) {
    case kInt8:
      return kUnboxedInt8;
    case kUint8:
      return kUnboxedUint8;
    case kInt16:
      return kUnboxedInt16;
    case kUint16:
      return kUnboxedUint16;
    case kInt32:
      return kUnboxedInt32;
    case kUint32:
      return kUnboxedUint32;
    case kInt64:
    case kUint64:
      return kUnboxedInt64;
    case kFloat:
      return kUnboxedFloat;
    case kDouble:
      return kUnboxedDouble;
    case kVoid:
      return kUnboxedIntPtr;
    default:
      UNREACHABLE();
  }
}

Representation AsRepresentationOverApprox(Zone* zone, const NativeType& type) {
  if (type.IsPrimitive()) {
    switch (type.AsPrimitive().representation()) {
      case kInt24:
        return kUnboxedInt32;
      case kUint24:
        return kUnboxedUint32;
      case kInt40:
      case kUint40:
      case kInt48:
      case kUint48:
      case kInt56:
      case kUint56:
        return kUnboxedInt64;
      default:
        break;
    }
  }
  return AsRepresentation(type.WidenTo4Bytes(zone));
}

static PrimitiveType fundamental_rep(Representation rep) {
  switch (rep) {
    case kUnboxedDouble:
      return kDouble;
    case kUnboxedFloat:
      return kFloat;
    case kUnboxedInt32:
      return kInt32;
    case kUnboxedUint32:
      return kUint32;
    case kUnboxedInt64:
      return kInt64;
    case kUntagged:
    case kTagged:
      return kAddress;
    default:
      break;
  }
  FATAL("Unhandled representation %u", rep);
}

NativePrimitiveType& NativeTypeFromRepresentation(Zone* zone,
                                                  Representation rep) {
  return *new (zone) NativePrimitiveType(fundamental_rep(rep));
}

const NativeFunctionType* NativeFunctionTypeFromRepresentations(
    Zone* zone,
    Representation return_representation,
    const ZoneGrowableArray<Representation>& argument_representations) {
  const auto& return_type =
      NativeTypeFromRepresentation(zone, return_representation);
  auto& argument_types = *new (zone) ZoneGrowableArray<const NativeType*>(
      zone, argument_representations.length());
  for (intptr_t i = 0; i < argument_representations.length(); i++) {
    argument_types.Add(
        &NativeTypeFromRepresentation(zone, argument_representations.At(i)));
  }
  return new (zone) NativeFunctionType(argument_types, return_type);
}

}  // namespace ffi

}  // namespace compiler

}  // namespace dart
