// Copyright (c) 2018, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:pub_semver/pub_semver.dart';

import '../analyzer.dart';

final unnecessaryAwaitInReturn = RemovedAnalysisRule(
  name: LintNames.unnecessary_await_in_return,
  description: r'Unnecessary `await` keyword in return.',
  since: Version(3, 15, 0),
);
