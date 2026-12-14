// Copyright (c) 2020, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#ifndef RUNTIME_VM_FFI_CALLBACK_H_
#define RUNTIME_VM_FFI_CALLBACK_H_

#include <platform/globals.h>

#include "vm/object.h"
#include "vm/raw_object.h"

namespace dart {

namespace ffi {

FunctionPtr NativeCallbackFunction(const FunctionType& c_signature,
                                   const Function& dart_target,
                                   const Instance& exceptional_return,
                                   FfiCallbackKind kind);

}  // namespace ffi

}  // namespace dart

#endif  // RUNTIME_VM_FFI_CALLBACK_H_
