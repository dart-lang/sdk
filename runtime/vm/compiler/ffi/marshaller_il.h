// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#ifndef RUNTIME_VM_COMPILER_FFI_MARSHALLER_IL_H_
#define RUNTIME_VM_COMPILER_FFI_MARSHALLER_IL_H_

#if defined(DART_PRECOMPILED_RUNTIME)
#error "AOT runtime should not use compiler sources (including header files)"
#endif  // defined(DART_PRECOMPILED_RUNTIME)

#include "vm/compiler/backend/locations.h"
#include "vm/ffi/marshaller.h"

namespace dart {

namespace compiler {

namespace ffi {

// Unboxed representation on how the value is passed or received from regular
// Dart code.
Representation RepInDart(const dart::ffi::BaseMarshaller& marshaller,
                         intptr_t arg_index);

// Representation on how the value is passed to or received from the FfiCall
// instruction or StaticCall, NativeParameter, and NativeReturn instructions.
Representation RepInFfiCall(const dart::ffi::BaseMarshaller& marshaller,
                            intptr_t def_index_global);
void RepsInFfiCall(const dart::ffi::BaseMarshaller& marshaller,
                   intptr_t arg_index,
                   GrowableArray<Representation>* out);

// The location of the inputs to the IL FfiCall instruction.
Location LocInFfiCall(const dart::ffi::CallMarshaller& marshaller,
                      intptr_t def_index_global);

}  // namespace ffi

}  // namespace compiler

}  // namespace dart

#endif  // RUNTIME_VM_COMPILER_FFI_MARSHALLER_IL_H_
