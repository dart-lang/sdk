// Copyright (c) 2020, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#ifndef RUNTIME_VM_FFI_FRAME_REBASE_H_
#define RUNTIME_VM_FFI_FRAME_REBASE_H_

#include "vm/compiler/runtime_api.h"
#include "vm/ffi/native_location.h"

namespace dart {

namespace ffi {

// Describes a change of stack frame where the stack or base register or stack
// offset may change. This class allows easily rebasing stack locations across
// frame manipulations.
//
// If the stack offset register matches 'old_base', it is changed to 'new_base'
// and 'stack_delta_in_bytes' (# of bytes) is applied.
//
// This class can be used to rebase NativeLocations. The compiler rebases its
// Locations with RebaseLocation in vm/compiler/ffi/frame_rebase_il.h.
class FrameRebase : public ValueObject {
 public:
  FrameRebase(Zone* zone,
              const Register old_base,
              const Register new_base,
              intptr_t stack_delta_in_bytes)
      : zone_(zone),
        old_base_(old_base),
        new_base_(new_base),
        stack_delta_in_bytes_(stack_delta_in_bytes) {}

  const NativeLocation& Rebase(const NativeLocation& loc) const;

  Register old_base() const { return old_base_; }
  Register new_base() const { return new_base_; }
  intptr_t stack_delta_in_bytes() const { return stack_delta_in_bytes_; }

 private:
  Zone* zone_;
  const Register old_base_;
  const Register new_base_;
  const intptr_t stack_delta_in_bytes_;
};

}  // namespace ffi

}  // namespace dart

#endif  // RUNTIME_VM_FFI_FRAME_REBASE_H_
