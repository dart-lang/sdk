// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Verifies where single stepping pauses for stores whose value is `this`, a
// captured variable or an unchecked cast. Stores pause before evaluating the
// value only if loading the value is not itself a pause point, and loads
// from a context are not.

import 'common/service_test_common.dart';
import 'step_through_store_values_lib.dart' as testee_lib;

void main([args = const <String>[]]) =>
    IsolateTestHarness('step_through_store_values_lib.dart', args)
        // `this` in a method pauses before the store.
        .hasStoppedAtBreakpoint()
        .stoppedAtLine('LINE_0')
        .smartNext()
        .hasStoppedAtBreakpoint()
        .stoppedAtLine('LINE_A')
        .smartNext()
        .hasStoppedAtBreakpoint()
        .stoppedAtLine('LINE_B')
        .resumeIsolate()
        // `this` in a closure is loaded from the context.
        .hasStoppedAtBreakpoint()
        .stoppedAtLine('LINE_1')
        .smartNext()
        .hasStoppedAtBreakpoint()
        .stoppedAtLine('LINE_D')
        .resumeIsolate()
        // A captured variable is loaded from the context.
        .hasStoppedAtBreakpoint()
        .stoppedAtLine('LINE_2')
        .smartNext()
        .hasStoppedAtBreakpoint()
        .stoppedAtLine('LINE_F')
        .resumeIsolate()
        // An unchecked cast pauses only at the call that computes the value.
        .hasStoppedAtBreakpoint()
        .stoppedAtLine('LINE_3')
        .smartNext()
        .hasStoppedAtBreakpoint()
        .stoppedAtLine('LINE_G')
        .smartNext()
        .hasStoppedAtBreakpoint()
        .stoppedAtLine('LINE_H')
        .resumeIsolate()
        .hasStoppedAtBreakpoint()
        .stoppedAtLine('LINE_END')
        .resumeIsolate()
        .run(testeeMain: testee_lib.main);
