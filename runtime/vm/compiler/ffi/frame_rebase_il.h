// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#ifndef RUNTIME_VM_COMPILER_FFI_FRAME_REBASE_IL_H_
#define RUNTIME_VM_COMPILER_FFI_FRAME_REBASE_IL_H_

#if defined(DART_PRECOMPILED_RUNTIME)
#error "AOT runtime should not use compiler sources (including header files)"
#endif  // defined(DART_PRECOMPILED_RUNTIME)

#include "vm/compiler/backend/locations.h"
#include "vm/ffi/frame_rebase.h"

namespace dart {

namespace compiler {

namespace ffi {

// Rebases a location of IL across the frame change described by [rebase].
Location RebaseLocation(const dart::ffi::FrameRebase& rebase, Location loc);

}  // namespace ffi

}  // namespace compiler

}  // namespace dart

#endif  // RUNTIME_VM_COMPILER_FFI_FRAME_REBASE_IL_H_
