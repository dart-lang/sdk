// Copyright (c) 2018, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:pub_semver/pub_semver.dart';

import '../analyzer.dart';

final avoidPrivateTypedefFunctions = RemovedAnalysisRule(
  name: LintNames.avoid_private_typedef_functions,
  description: r'Avoid private typedef functions.',
  since: Version(3, 15, 0),
);
