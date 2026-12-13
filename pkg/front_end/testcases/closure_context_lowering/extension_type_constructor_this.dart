// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Tests that `#this` is captured by closures in an extension type constructor
// body, whether `this` is used implicitly or explicitly.

extension type ET(int representation) {
  ET.implicitProperty(int x) : representation = x {
    var f = () => representation;
  }

  ET.explicitProperty(int x) : representation = x {
    var f = () => this.representation;
  }

  ET.explicitThis(int x) : representation = x {
    var f = () => this;
  }
}
