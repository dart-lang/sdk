// Copyright (c) 2012, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#include "bin/platform.h"

#include "bin/dart_io_ffi.h"
#include "bin/dartutils.h"
#include "bin/file.h"
#include "bin/utils.h"
#include "include/dart_api.h"

namespace dart {
namespace bin {

AcqRelAtomic<const char*> Platform::resolved_executable_name_ = nullptr;

extern "C" intptr_t DartIo_Platform_NumberOfProcessors() {
  return Platform::NumberOfProcessors();
}

extern "C" Dart_Handle DartIo_Platform_OperatingSystem() {
  Dart_Handle str = DartUtils::NewString(Platform::OperatingSystem());
  ThrowIfError(str);
  return str;
}

extern "C" Dart_Handle DartIo_Platform_OperatingSystemVersion() {
  const char* version = Platform::OperatingSystemVersion();
  if (version == nullptr) {
    return DartUtils::NewDartOSError();
  } else {
    Dart_Handle str = DartUtils::NewString(version);
    ThrowIfError(str);
    return str;
  }
}

extern "C" Dart_Handle DartIo_Platform_PathSeparator() {
  Dart_Handle str = DartUtils::NewString(File::PathSeparator());
  ThrowIfError(str);
  return str;
}

extern "C" Dart_Handle DartIo_Platform_LocalHostname() {
  const intptr_t HOSTNAME_LENGTH = 256;
  char hostname[HOSTNAME_LENGTH];
  if (Platform::LocalHostname(hostname, HOSTNAME_LENGTH)) {
    Dart_Handle str = DartUtils::NewString(hostname);
    ThrowIfError(str);
    return str;
  } else {
    return DartUtils::NewDartOSError();
  }
}

extern "C" Dart_Handle DartIo_Platform_ExecutableName() {
  if (Platform::GetExecutableName() != nullptr) {
    return Dart_NewStringFromCString(Platform::GetExecutableName());
  } else {
    return Dart_Null();
  }
}

extern "C" Dart_Handle DartIo_Platform_ResolvedExecutableName() {
  if (Platform::GetResolvedExecutableName() != nullptr) {
    return Dart_NewStringFromCString(Platform::GetResolvedExecutableName());
  } else {
    return Dart_Null();
  }
}

extern "C" Dart_Handle DartIo_Platform_ExecutableArguments() {
  int end = Platform::GetScriptIndex();
  char** argv = Platform::GetArgv();
  Dart_Handle string_type = DartUtils::GetDartType("dart:core", "String");
  ThrowIfError(string_type);
  Dart_Handle result =
      Dart_NewListOfTypeFilled(string_type, Dart_EmptyString(), end - 1);
  for (intptr_t i = 1; i < end; i++) {
    Dart_Handle str = DartUtils::NewString(argv[i]);
    ThrowIfError(str);
    ThrowIfError(Dart_ListSetAt(result, i - 1, str));
  }
  return result;
}

extern "C" Dart_Handle DartIo_Platform_Environment() {
  intptr_t count = 0;
  char** env = Platform::Environment(&count);
  if (env == nullptr) {
    OSError error(-1, "Failed to retrieve environment variables.",
                  OSError::kUnknown);
    return DartUtils::NewDartOSError(&error);
  } else {
    Dart_Handle result = Dart_NewList(count);
    ThrowIfError(result);
    intptr_t result_idx = 0;
    for (intptr_t env_idx = 0; env_idx < count; env_idx++) {
      Dart_Handle str = DartUtils::NewString(env[env_idx]);
      if (Dart_IsError(str)) {
        // Silently skip over environment entries that are not valid UTF8
        // strings.
        continue;
      }
      Dart_Handle error = Dart_ListSetAt(result, result_idx, str);
      ThrowIfError(error);
      result_idx++;
    }
    return result;
  }
}

extern "C" Dart_Handle DartIo_Platform_GetVersion() {
  return Dart_NewStringFromCString(Dart_VersionString());
}

extern "C" Dart_Handle DartIo_Platform_LocaleName() {
  const char* locale = Platform::LocaleName();
  if (locale == nullptr) {
    return DartUtils::NewDartOSError();
  } else {
    return Dart_NewStringFromCString(locale);
  }
}

}  // namespace bin
}  // namespace dart
