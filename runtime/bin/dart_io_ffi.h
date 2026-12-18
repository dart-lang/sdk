// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#ifndef RUNTIME_BIN_DART_IO_FFI_H_
#define RUNTIME_BIN_DART_IO_FFI_H_

#include <stdint.h>

#include "include/dart_api.h"

#ifdef __cplusplus
extern "C" {
#endif

Dart_Handle DartIo_Crypto_GetRandomBytes(intptr_t count);

void DartIo_EventHandler_SendData(Dart_Handle sender,
                                  Dart_Handle port_handle,
                                  Dart_Handle data);
Dart_Handle DartIo_EventHandler_TimerMillisecondClock(void);

Dart_Handle DartIo_IOService_NewServicePort(void);

Dart_Handle DartIo_Namespace_Create(Dart_Handle namespc_obj,
                                    Dart_Handle native_namespc);
intptr_t DartIo_Namespace_GetDefault(void);
intptr_t DartIo_Namespace_GetPointer(Dart_Handle namespc_obj);

intptr_t DartIo_OSError_inProgressErrorCode(void);

intptr_t DartIo_Platform_NumberOfProcessors(void);
Dart_Handle DartIo_Platform_OperatingSystem(void);
Dart_Handle DartIo_Platform_OperatingSystemVersion(void);
Dart_Handle DartIo_Platform_PathSeparator(void);
Dart_Handle DartIo_Platform_LocalHostname(void);
Dart_Handle DartIo_Platform_ExecutableName(void);
Dart_Handle DartIo_Platform_ResolvedExecutableName(void);
Dart_Handle DartIo_Platform_ExecutableArguments(void);
Dart_Handle DartIo_Platform_Environment(void);
Dart_Handle DartIo_Platform_GetVersion(void);
Dart_Handle DartIo_Platform_LocaleName(void);

#ifdef __cplusplus
}
#endif

#endif  // RUNTIME_BIN_DART_IO_FFI_H_
