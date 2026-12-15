// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// functionFilter=useD
// functionFilter=checkIdentical
// globalFilter=short_shared
// globalFilter=long_shared
// tableFilter=cross-module-funcs
// typeFilter=NoMatch
// compilerOption=--enable-deferred-loading
// compilerOption=--no-minify

import '' deferred as D1;
import '' deferred as D2;

const _shortShared = 'short_shared';
const _longShared =
    'long_shared_string_constant_that_exceeds_the_minimum_length_'
    'threshold_so_it_is_deduplicated_into_a_single_shared_deferred_'
    'wasm_module_across_deferred_imports';

void main() async {
  await D1.loadLibrary();
  await D2.loadLibrary();
  print(checkIdentical(D1.useD1Short(), D2.useD2Short()));
  print(checkIdentical(D1.useD1Long(), D2.useD2Long()));
}

@pragma('wasm:never-inline')
String useD1Short() => _shortShared;

@pragma('wasm:never-inline')
String useD2Short() => _shortShared;

@pragma('wasm:never-inline')
String useD1Long() => _longShared;

@pragma('wasm:never-inline')
String useD2Long() => _longShared;

@pragma('wasm:never-inline')
bool checkIdentical(String a, String b) => identical(a, b);
