// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#ifndef RUNTIME_VM_COMPILER_FFI_NATIVE_LOCATION_IL_H_
#define RUNTIME_VM_COMPILER_FFI_NATIVE_LOCATION_IL_H_

#if defined(DART_PRECOMPILED_RUNTIME)
#error "AOT runtime should not use compiler sources (including header files)"
#endif  // defined(DART_PRECOMPILED_RUNTIME)

#include "vm/compiler/assembler/assembler.h"
#include "vm/compiler/backend/locations.h"
#include "vm/compiler/ffi/native_location.h"

namespace dart {

namespace compiler {

namespace ffi {

// Conversions between native locations and the locations of IL.

bool LocationCanBeExpressed(Location loc, Representation rep);

NativeLocation& NativeLocationFromLocation(Zone* zone,
                                           Location loc,
                                           Representation rep);

NativeLocation& NativeLocationFromPairLocation(Zone* zone,
                                               Location pair_loc,
                                               Representation pair_rep,
                                               intptr_t index);

// The location of IL for a native location that is expressible as one.
Location AsLocation(const NativeLocation& loc);

// Return a memory operand for stack slot locations.
compiler::Address NativeLocationToStackSlotAddress(
    const NativeStackLocation& loc);

}  // namespace ffi

}  // namespace compiler

}  // namespace dart

#endif  // RUNTIME_VM_COMPILER_FFI_NATIVE_LOCATION_IL_H_
