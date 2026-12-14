// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#ifndef RUNTIME_VM_COMPILER_FFI_NATIVE_TYPE_IL_H_
#define RUNTIME_VM_COMPILER_FFI_NATIVE_TYPE_IL_H_

#if defined(DART_PRECOMPILED_RUNTIME)
#error "AOT runtime should not use compiler sources (including header files)"
#endif  // defined(DART_PRECOMPILED_RUNTIME)

#include "vm/compiler/backend/locations.h"
#include "vm/ffi/native_type.h"

namespace dart {

namespace compiler {

namespace ffi {

// Conversions between native types and the unboxed representations of IL.

// Whether the native type is available as an unboxed representation.
bool IsExpressibleAsRepresentation(const dart::ffi::NativeType& type);

// The unboxed representation of the native type, which must exist.
Representation AsRepresentation(const dart::ffi::NativeType& type);

// The unboxed representation of the native type, over approximating 8 and
// 16 bit integers and integers with sizes that aren't powers of two.
Representation AsRepresentationOverApprox(Zone* zone,
                                          const dart::ffi::NativeType& type);

dart::ffi::NativePrimitiveType& NativeTypeFromRepresentation(
    Zone* zone,
    Representation rep);

const dart::ffi::NativeFunctionType* NativeFunctionTypeFromRepresentations(
    Zone* zone,
    Representation return_representation,
    const ZoneGrowableArray<Representation>& argument_representations);

}  // namespace ffi

}  // namespace compiler

}  // namespace dart

#endif  // RUNTIME_VM_COMPILER_FFI_NATIVE_TYPE_IL_H_
