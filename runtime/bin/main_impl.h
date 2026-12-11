// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#ifndef RUNTIME_BIN_MAIN_IMPL_H_
#define RUNTIME_BIN_MAIN_IMPL_H_

namespace dart {

namespace bin {

// Entry point for the Dart standalone runtime. Expects argv to be UTF-8
// encoded.
void main(int argc, char** argv);

}  // namespace bin

}  // namespace dart

#endif  // RUNTIME_BIN_MAIN_IMPL_H_
