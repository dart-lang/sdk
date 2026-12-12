// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

class C {
  /*member: C.constructor:declared={a, b}, assigned={a}*/
  C.constructor(int a, int b) {
    a = 0;
  }
}

class D {
  const D(bool b) : assert(b);
}

class E {
  final String a;
  final String? b;

  const E(this.a, {this.b});
}

class F {
  final int _;

  /*cfe.member: F.:declared={_#wc0#formal}, read={_#wc0#formal}*/
  /*analyzer.member: F.new:declared={_}*/
  F(this._);
}

class G {
  const G(int x, int y);
}

class H extends G {
  /*cfe.member: H.:declared={_#wc1#formal, x}, read={_#wc1#formal, x}*/
  /*analyzer.member: H.new:declared={_, x}*/
  H(super.x, super._);
}

// The initializers of a const constructor are also built for the outline,
// without the parameters being parsed again.

class J {
  final int _;

  /*cfe.member: J.:declared={_#wc2#formal}, read={_#wc2#formal}*/
  /*analyzer.member: J.new:declared={_}*/
  const J(this._);
}

class K extends G {
  /*cfe.member: K.:declared={_#wc3#formal, x}, read={_#wc3#formal, x}*/
  /*analyzer.member: K.new:declared={_, x}*/
  const K(super.x, super._);
}
