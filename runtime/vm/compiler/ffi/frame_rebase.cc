// Copyright (c) 2020, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#include "vm/compiler/ffi/frame_rebase.h"

namespace dart {

namespace compiler {

namespace ffi {

const NativeLocation& FrameRebase::Rebase(const NativeLocation& loc) const {
  if (!loc.IsStack() || loc.AsStack().base_register() != old_base_) {
    return loc;
  }

  return *new (zone_) NativeStackLocation(
      loc.payload_type(), loc.container_type(), new_base_,
      loc.AsStack().offset_in_bytes() + stack_delta_in_bytes_);
}

}  // namespace ffi

}  // namespace compiler

}  // namespace dart
