// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import '' deferred as D1;
import '' deferred as D2;

const _shortShared = 'short_shared';
const _longShared =
    'this_string_constant_is_long_enough_to_be_deduplicated_into_a_'
    'shared_deferred_part_across_multiple_deferred_imports_in_partitioning';

void main() async {
  await D1.loadLibrary();
  D1.useD1();
  await D2.loadLibrary();
  D2.useD2();
}

void useD1() {
  print(_shortShared);
  print(_longShared);
}

void useD2() {
  print(_shortShared);
  print(_longShared);
}
