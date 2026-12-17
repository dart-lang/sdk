// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#ifndef RUNTIME_BIN_DART_IO_FFI_H_
#define RUNTIME_BIN_DART_IO_FFI_H_

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

intptr_t DartIo_Platform_NumberOfProcessors(void);

#ifdef __cplusplus
}
#endif

#endif  // RUNTIME_BIN_DART_IO_FFI_H_
