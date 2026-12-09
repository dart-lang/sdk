// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'type.dart';

class Types {
  /// Recursion groups defined in this module, in valid topological order.
  final List<RecGroup> groups;

  /// Flat list of all types in [groups], indexed by their Wasm type index.
  final List<DefType> defined;

  Types(this.groups) : defined = [for (final group in groups) ...group.types];

  DefType operator [](int index) => defined[index];

  int get length => defined.length;
}
