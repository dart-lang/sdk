// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#include "vm/compiler/ffi/marshaller_il.h"

#include "vm/compiler/ffi/native_location_il.h"
#include "vm/compiler/ffi/native_type_il.h"

namespace dart {

namespace compiler {

namespace ffi {

using dart::ffi::BaseMarshaller;
using dart::ffi::CallMarshaller;
using dart::ffi::NativeLocation;
using dart::ffi::NativeStackLocation;
using DefinitionKind = BaseMarshaller::DefinitionKind;

static Representation SelectRepresentationInIL(Zone* zone,
                                               const NativeLocation& location) {
  if (location.container_type().IsInt() && location.payload_type().IsFloat()) {
    // IL can only pass integers to integer Locations, so pass as integer if
    // the Location requires it to be an integer.
    return AsRepresentationOverApprox(zone, location.container_type());
  }
  // Representations do not support 8 or 16 bit ints, over approximate to 32
  // bits.
  return AsRepresentationOverApprox(zone, location.payload_type());
}

Representation RepInDart(const BaseMarshaller& marshaller, intptr_t arg_index) {
  // This should never be called on Pointers or Handles, which are specially
  // handled during marshalling/unmarshalling.
  ASSERT(!marshaller.IsHandleCType(arg_index));
  ASSERT(!marshaller.IsPointerPointer(arg_index));
  return AsRepresentationOverApprox(
      marshaller.zone(), marshaller.Location(arg_index).payload_type());
}

Representation RepInFfiCall(const BaseMarshaller& marshaller,
                            intptr_t def_index_global) {
  switch (marshaller.KindOfDefinition(def_index_global)) {
    case DefinitionKind::kObject:
      return kTagged;
    case DefinitionKind::kAddress:
      return kUntagged;
    case DefinitionKind::kOffsetInBytes:
      return kUnboxedUword;
    case DefinitionKind::kStackWord:
      return kUnboxedWord;
    case DefinitionKind::kNative:
      return SelectRepresentationInIL(
          marshaller.zone(),
          marshaller.NativeLocationOfDefinition(def_index_global));
  }
  UNREACHABLE();
}

void RepsInFfiCall(const BaseMarshaller& marshaller,
                   intptr_t arg_index,
                   GrowableArray<Representation>* out) {
  const intptr_t num_definitions = marshaller.NumDefinitions(arg_index);
  const intptr_t first_def = marshaller.FirstDefinitionIndex(arg_index);
  for (int i = 0; i < num_definitions; i++) {
    out->Add(RepInFfiCall(marshaller, first_def + i));
  }
}

// Helper method for `LocInFfiCall` to turn a stack location into either any
// location or a pair of two any locations.
static Location ConvertToAnyLocation(const NativeStackLocation& loc,
                                     Representation rep_in_ffi_call) {
  // Floating point values are never split: they are either in a single "FPU"
  // register or a contiguous 64-bit slot on the stack. Unboxed 64-bit integer
  // values, in contrast, can be split between any two registers on a 32-bit
  // system.
  //
  // There is an exception for iOS and Android 32-bit ARM, where
  // floating-point values are treated as integers as far as the calling
  // convention is concerned. However, the representation of these arguments
  // are set to kUnboxedInt32 or kUnboxedInt64 already, so we don't have to
  // account for that here.
  const bool is_atomic =
      rep_in_ffi_call == kUnboxedDouble || rep_in_ffi_call == kUnboxedFloat;

  if (loc.payload_type().IsPrimitive() &&
      loc.payload_type().SizeInBytes() == 2 * compiler::target::kWordSize &&
      !is_atomic) {
    return Location::Pair(Location::Any(), Location::Any());
  }
  return Location::Any();
}

static Location SelectFpuLocationInIL(Zone* zone,
                                      const NativeLocation& location) {
  ASSERT((location.IsFpuRegisters()));
#if defined(TARGET_ARCH_ARM)
  // Only pin FPU register if it is the lowest bits.
  const auto& fpu_loc = location.AsFpuRegisters();
  if (fpu_loc.IsLowestBits()) {
    return AsLocation(fpu_loc.WidenToQFpuRegister(zone));
  }
  return Location::Any();
#endif  // defined(TARGET_ARCH_ARM)

  return AsLocation(location);
}

Location LocInFfiCall(const CallMarshaller& marshaller,
                      intptr_t def_index_global) {
  Zone* const zone = marshaller.zone();
  const intptr_t arg_index = marshaller.ArgumentIndex(def_index_global);
  const NativeLocation& loc = marshaller.Location(arg_index);

  if (marshaller.ArgumentIndexIsReturn(arg_index)) {
    if (loc.IsRegisters() || loc.IsFpuRegisters()) {
      return AsLocation(loc);
    }
    ASSERT(marshaller.ReturnsCompound());
    // No location at all, because we store into TypedData passed to the
    // FfiCall instruction. But we have to supply a location.
    return Location::RegisterLocation(CallingConventions::kReturnReg);
  }

  // Force all handles to be Stack locations.
  if (marshaller.IsHandleCType(arg_index)) {
    return Location::RequiresStack();
  }

  if (loc.IsMultiple()) {
    const intptr_t def_index_in_arg =
        def_index_global - marshaller.FirstDefinitionIndex(arg_index);
    const auto& def_loc = *(loc.AsMultiple().locations()[def_index_in_arg]);
    if (def_loc.IsStack()) {
      // Don't pin stack locations, they need to be moved anyway.
      return ConvertToAnyLocation(def_loc.AsStack(),
                                  RepInFfiCall(marshaller, def_index_global));
    }

    if (def_loc.IsFpuRegisters()) {
      return SelectFpuLocationInIL(zone, def_loc);
    }

    return AsLocation(def_loc);
  }

  if (loc.IsPointerToMemory()) {
    const intptr_t def_index_in_arg =
        def_index_global - marshaller.FirstDefinitionIndex(arg_index);
    if (def_index_in_arg == CallMarshaller::kTypedDataBaseIndex) {
      const auto& pointer_location = loc.AsPointerToMemory().pointer_location();
      if (pointer_location.IsStack()) {
        // Don't pin stack locations, they need to be moved anyway.
        return ConvertToAnyLocation(pointer_location.AsStack(),
                                    RepInFfiCall(marshaller, def_index_global));
      }
      return AsLocation(pointer_location);
    } else {
      ASSERT_EQUAL(def_index_in_arg, CallMarshaller::kOffsetInBytesIndex);
      return Location::Any();
    }
  }

  if (marshaller.IsCompoundPointer(arg_index)) {
    const intptr_t def_index_in_arg =
        def_index_global - marshaller.FirstDefinitionIndex(arg_index);
    if (def_index_in_arg == CallMarshaller::kOffsetInBytesIndex) {
      // The typed data is passed in the location from the calling convention.
      // The offset in bytes can be passed in any location.
      return Location::Any();
    }
  }

  if (loc.IsStack()) {
    return ConvertToAnyLocation(loc.AsStack(),
                                RepInFfiCall(marshaller, def_index_global));
  }

  if (loc.IsFpuRegisters()) {
    return SelectFpuLocationInIL(zone, loc);
  }

  if (loc.IsBoth()) {
    const auto& fpu_reg_loc = loc.AsBoth().location(0).AsFpuRegisters();
    return SelectFpuLocationInIL(zone, fpu_reg_loc);
  }

  ASSERT(loc.IsRegisters());
  return AsLocation(loc);
}

}  // namespace ffi

}  // namespace compiler

}  // namespace dart
