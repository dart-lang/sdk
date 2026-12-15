// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#ifndef RUNTIME_VM_MODULE_SNAPSHOT_H_
#define RUNTIME_VM_MODULE_SNAPSHOT_H_

#if !defined(DART_PRECOMPILED_RUNTIME)

#include "platform/assert.h"
#include "vm/allocation.h"
#include "vm/globals.h"
#include "vm/snapshot.h"
#include "vm/thread.h"

namespace dart {
namespace module_snapshot {

// On success, returns nullptr. On failure, returns an error message that the
// caller must free.
char* ReadModuleSnapshot(Thread* thread,
                         const Snapshot* snapshot,
                         const uint8_t* instructions_buffer,
                         bool is_platform);

}  // namespace module_snapshot
}  // namespace dart

#endif  // !defined(DART_PRECOMPILED_RUNTIME)
#endif  // RUNTIME_VM_MODULE_SNAPSHOT_H_
