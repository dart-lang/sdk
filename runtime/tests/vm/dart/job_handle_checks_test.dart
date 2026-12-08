// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import "dart:io";

import "package:expect/expect.dart";

import "job_helpers.dart";

main(List<String> args) async {
  if (args.contains("--child")) {
    print("Hello, valid handles!");
    exit(42);
  }

  if (Platform.isFuchsia) {
    // All test runner jobs have handle checks enabled.
  }

  if (Platform.isLinux) {
    // ASAN has similar use-after-close checks.
  }

  if (Platform.isWindows) {
    var p = await runJobRun(["--handle-checks"]);
    Expect.equals(42, p.exitCode);
    Expect.contains("Hello, valid handles!", p.stdout);
  }
}
