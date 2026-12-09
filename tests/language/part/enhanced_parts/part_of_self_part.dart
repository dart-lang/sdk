// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Is its own parent, so not a part of any library. No errors are reported
// here, only at the `part` directive that includes this file.
part of 'part_of_self_part.dart';

part 'part_of_self_part.dart';

int x = 42;
