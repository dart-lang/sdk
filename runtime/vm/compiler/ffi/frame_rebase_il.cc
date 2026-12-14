// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#include "vm/compiler/ffi/frame_rebase_il.h"

namespace dart {

namespace compiler {

namespace ffi {

Location RebaseLocation(const dart::ffi::FrameRebase& rebase, Location loc) {
  if (loc.IsPairLocation()) {
    return Location::Pair(RebaseLocation(rebase, loc.Component(0)),
                          RebaseLocation(rebase, loc.Component(1)));
  }
  if (!loc.HasStackIndex() || loc.base_reg() != rebase.old_base()) {
    return loc;
  }

  const intptr_t new_stack_index =
      loc.stack_index() +
      rebase.stack_delta_in_bytes() / compiler::target::kWordSize;
  if (loc.IsStackSlot()) {
    return Location::StackSlot(new_stack_index, rebase.new_base());
  }
  if (loc.IsDoubleStackSlot()) {
    return Location::DoubleStackSlot(new_stack_index, rebase.new_base());
  }
  ASSERT(loc.IsQuadStackSlot());
  return Location::QuadStackSlot(new_stack_index, rebase.new_base());
}

}  // namespace ffi

}  // namespace compiler

}  // namespace dart
