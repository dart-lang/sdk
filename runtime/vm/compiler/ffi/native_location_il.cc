// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#include "vm/compiler/ffi/native_location_il.h"

#include "vm/compiler/ffi/native_type_il.h"

namespace dart {

namespace compiler {

namespace ffi {

using dart::ffi::kDouble;
using dart::ffi::kFloat;
using dart::ffi::NativeFpuRegistersLocation;
using dart::ffi::NativeLocation;
using dart::ffi::NativeRegistersLocation;
using dart::ffi::NativeStackLocation;
using dart::ffi::NativeType;

bool LocationCanBeExpressed(Location loc, Representation rep) {
  switch (loc.kind()) {
    case Location::Kind::kRegister:
    case Location::Kind::kFpuRegister:
    case Location::Kind::kStackSlot:
    case Location::Kind::kDoubleStackSlot:
      return true;
    default:
      break;
  }
  if (loc.IsPairLocation()) {
    return false;
  }
  return false;
}

NativeLocation& NativeLocationFromLocation(Zone* zone,
                                           Location loc,
                                           Representation rep) {
  ASSERT(LocationCanBeExpressed(loc, rep));

  const NativeType& native_rep = NativeTypeFromRepresentation(zone, rep);

  switch (loc.kind()) {
    case Location::Kind::kRegister:
      return *new (zone)
          NativeRegistersLocation(zone, native_rep, native_rep, loc.reg());
    case Location::Kind::kFpuRegister:
      return *new (zone)
          NativeFpuRegistersLocation(native_rep, native_rep, loc.fpu_reg());
    case Location::Kind::kStackSlot:
      return *new (zone)
          NativeStackLocation(native_rep, native_rep, loc.base_reg(),
                              loc.stack_index() * compiler::target::kWordSize);
    case Location::Kind::kDoubleStackSlot:
      return *new (zone)
          NativeStackLocation(native_rep, native_rep, loc.base_reg(),
                              loc.stack_index() * compiler::target::kWordSize);
    default:
      break;
  }

  UNREACHABLE();
}

NativeLocation& NativeLocationFromPairLocation(Zone* zone,
                                               Location pair_loc,
                                               Representation pair_rep,
                                               intptr_t index) {
  ASSERT(pair_loc.IsPairLocation());
  ASSERT(index == 0 || index == 1);
  const Representation rep = AsRepresentation(
      NativeTypeFromRepresentation(zone, pair_rep).Split(zone, index));
  const Location loc = pair_loc.AsPairLocation()->At(index);
  return NativeLocationFromLocation(zone, loc, rep);
}

static Location RegistersAsLocation(const NativeRegistersLocation& loc) {
  switch (loc.num_regs()) {
    case 1:
      return Location::RegisterLocation(loc.reg_at(0));
    case 2:
      return Location::Pair(Location::RegisterLocation(loc.reg_at(0)),
                            Location::RegisterLocation(loc.reg_at(1)));
  }
  UNREACHABLE();
}

static Location StackAsLocation(const NativeStackLocation& loc) {
  const auto& payload_type = loc.payload_type();
  if (payload_type.IsInt()) {
    const intptr_t size = payload_type.SizeInBytes();
    const intptr_t size_slots = size / compiler::target::kWordSize;
    switch (size_slots) {
      case 1:
        return Location::StackSlot(loc.offset_in_words(), loc.base_register());
      case 2:
        return Location::Pair(
            Location::StackSlot(loc.offset_in_words(), loc.base_register()),
            Location::StackSlot(loc.offset_in_words() + 1,
                                loc.base_register()));
    }
  } else {
    ASSERT(payload_type.IsFloat());
    if (payload_type.AsPrimitive().representation() == kFloat) {
      return Location::StackSlot(loc.offset_in_words(), loc.base_register());
    } else {
      ASSERT(payload_type.AsPrimitive().representation() == kDouble);
      return Location::DoubleStackSlot(loc.offset_in_words(),
                                       loc.base_register());
    }
  }
  UNREACHABLE();
}

Location AsLocation(const NativeLocation& loc) {
  ASSERT(loc.IsExpressibleAsLocation());
  if (loc.IsRegisters()) {
    return RegistersAsLocation(loc.AsRegisters());
  }
  if (loc.IsFpuRegisters()) {
    return Location::FpuRegisterLocation(loc.AsFpuRegisters().fpu_reg());
  }
  if (loc.IsStack()) {
    return StackAsLocation(loc.AsStack());
  }
  UNREACHABLE();
}

compiler::Address NativeLocationToStackSlotAddress(
    const NativeStackLocation& loc) {
  return compiler::Address(loc.base_register(), loc.offset_in_bytes());
}

}  // namespace ffi

}  // namespace compiler

}  // namespace dart
