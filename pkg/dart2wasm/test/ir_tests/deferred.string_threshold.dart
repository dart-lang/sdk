// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// functionFilter=useD
// functionFilter=checkIdentical
// functionFilter=\$boxString
// globalFilter=short_shared
// globalFilter=short_main
// globalFilter=short_single
// globalFilter=long_shared
// tableFilter=cross-module-funcs
// typeFilter=NoMatch
// compilerOption=--enable-deferred-loading
// compilerOption=--min-shared-string-length=13
// compilerOption=--no-minify

import '' deferred as D1;
import '' deferred as D2;

const _shortMain = 'short_main';
const _shortShared = 'short_shared'; // 12 code units, below the threshold.
const _longShared = 'long_shared13'; // 13 code units, at the threshold.

void main() async {
  await D1.loadLibrary();
  await D2.loadLibrary();
  print(checkIdentical(D1.useD1Short(), D2.useD2Short()));
  print(checkIdentical(D1.useD1Long(), D2.useD2Long()));
  print(checkIdentical(_shortMain, D1.useD1Main()));
  print(D1.useD1Single());
}

@pragma('wasm:never-inline')
String useD1Short() => _shortShared;

@pragma('wasm:never-inline')
String useD1Main() => _shortMain;

@pragma('wasm:never-inline')
String useD1Single() => 'short_single';

@pragma('wasm:never-inline')
String useD2Short() => _shortShared;

@pragma('wasm:never-inline')
String useD1Long() => _longShared;

@pragma('wasm:never-inline')
String useD2Long() => _longShared;

@pragma('wasm:never-inline')
bool checkIdentical(String a, String b) => identical(a, b);
