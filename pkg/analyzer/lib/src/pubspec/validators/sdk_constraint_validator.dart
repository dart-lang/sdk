// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/src/dart/analysis/language_version_support.dart';
import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:analyzer/src/pubspec/pubspec_validator.dart';
import 'package:pub_semver/pub_semver.dart';
import 'package:yaml/yaml.dart';

/// Validate the SDK constraint.
///
/// Reports the constraint if the package language version, which pub computes
/// from it, is before [LanguageVersionSupport.minimumNotDeprecated]. Earlier
/// versions that are also unsupported are reported the same way, because pub
/// already refuses to resolve such a package. Malformed constraints, and
/// constraints that no version satisfies, are left for pub to report.
void sdkConstraintValidator(PubspecValidationContext ctx) {
  var contents = ctx.contents;
  if (contents is! YamlMap) {
    return;
  }

  var environment = contents.nodes[PubspecField.ENVIRONMENT_FIELD];
  if (environment is! YamlMap) {
    return;
  }

  var sdkField = environment.nodes[PubspecField.SDK_FIELD];
  if (sdkField == null) {
    return;
  }

  var sdkText = ctx.asString(sdkField);
  if (sdkText == null) {
    return;
  }

  VersionConstraint sdkConstraint;
  try {
    sdkConstraint = VersionConstraint.parse(sdkText);
  } on FormatException {
    return;
  }

  if (sdkConstraint.isEmpty) {
    return;
  }

  var languageVersion = LanguageVersionSupport.ofPackageWithSdkConstraint(
    sdkConstraint,
  );
  var minimumNotDeprecated = LanguageVersionSupport.minimumNotDeprecated;
  if (languageVersion < minimumNotDeprecated) {
    ctx.reportErrorForNode(
      sdkField,
      diag.deprecatedPackageLanguageVersion.withArguments(
        languageVersion: '${languageVersion.major}.${languageVersion.minor}',
        minimumVersion: '$minimumNotDeprecated',
      ),
    );
  }
}
