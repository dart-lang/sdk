// Copyright (c) 2018, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:kernel/kernel.dart' show Library, LibraryDependency;
import 'package:kernel/util/graph.dart' show Graph;

class LibraryGraph(final Map<Uri, Library> libraries) implements Graph<Uri> {
  @override
  // Coverage-ignore(suite): Not run.
  Iterable<Uri> get vertices => libraries.keys;

  @override
  Iterable<Uri> neighborsOf(Uri vertex) sync* {
    Library? library = libraries[vertex];
    if (library == null) {
      // Coverage-ignore-block(suite): Not run.
      throw "Library not found: $vertex";
    }

    // Imports and exports.
    for (LibraryDependency dependency in library.dependencies) {
      Uri uri1 = dependency.targetLibrary.importUri;
      Uri uri2 = dependency.targetLibrary.fileUri;
      if (libraries.containsKey(uri1)) {
        yield uri1;
      } else {
        if (libraries.containsKey(uri2)) {
          yield uri2;
        }
      }
    }

    // Parts are not included here: Including a part will not introduce a
    // library.
  }
}
