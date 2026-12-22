// Copyright (c) 2012, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#include "bin/crypto.h"

#include "bin/dart_io_ffi.h"
#include "bin/dartutils.h"
#include "include/dart_api.h"

namespace dart {
namespace bin {

extern "C" Dart_Handle DartIo_Crypto_GetRandomBytes(intptr_t count) {
  const intptr_t kMaxRandomBytes = 4096;
  if ((count < 0) || (count > kMaxRandomBytes)) {
    Dart_Handle error = DartUtils::NewString(
        "Invalid argument: count must be a positive int "
        "less than or equal to 4096.");
    Dart_ThrowException(error);
  }
  uint8_t* buffer = Dart_ScopeAllocate(count);
  ASSERT(buffer != nullptr);
  if (!Crypto::GetRandomBytes(count, buffer)) {
    Dart_ThrowException(DartUtils::NewDartOSError());
    UNREACHABLE();
  }
  Dart_Handle result = Dart_NewTypedData(Dart_TypedData_kUint8, count);
  if (Dart_IsError(result)) {
    Dart_Handle error = DartUtils::NewString("Failed to allocate storage.");
    Dart_ThrowException(error);
    UNREACHABLE();
  }
  Dart_ListSetAsBytes(result, 0, buffer, count);
  return result;
}

}  // namespace bin
}  // namespace dart
