// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/error/error.dart';
import 'package:analyzer/src/diagnostic/diagnostic.dart' as diag;
import 'package:linter/src/lint_names.dart';
import 'package:pub_semver/pub_semver.dart';

/// A registry mapping target SDK versions to clean up lint rules that should be
/// applied and fixes *after* the SDK constraint is bumped.
///
/// Each registered lint rule must have exactly one bulk-fix enabled
/// correction producer associated with it.
final Map<Version, List<String>> cleanUpLintsRegistry = {
  Version(3, 0, 0): [LintNames.unnecessary_breaks],
  Version(3, 7, 0): [LintNames.unnecessary_underscores],
  Version(3, 8, 0): [LintNames.use_null_aware_elements],
  // TODO(kallentu): Once we have a lint that's migrating private named
  // parameters only, we should add that migration to 3.12.
  // Version(3, 12, 0): [LintNames.prefer_initializing_formals],
  Version(3, 13, 0): [
    LintNames.empty_container_bodies,
    LintNames.initialize_in_field_declaration,
    LintNames.unnecessary_const_in_enum_constructor,
    LintNames.unnecessary_primary_constructor_body,
  ],
  Version(3, 15, 0): [
    LintNames.unnecessary_this,
    LintNames.unnecessary_this_alias,
  ],
};

/// An ordered list of all supported SDK versions for migration.
final List<Version> knownSdkVersions = [
  // Dart 3.x releases
  Version(3, 0, 0),
  Version(3, 1, 0),
  Version(3, 2, 0),
  Version(3, 3, 0),
  Version(3, 4, 0),
  Version(3, 5, 0),
  Version(3, 6, 0),
  Version(3, 7, 0),
  Version(3, 8, 0),
  Version(3, 9, 0),
  Version(3, 10, 0),
  Version(3, 11, 0),
  Version(3, 12, 0),
  Version(3, 13, 0),
  Version(3, 14, 0),
  Version(3, 15, 0),
];

/// A registry mapping target SDK versions to non-lint preparatory diagnostics
/// that should be fixed *before* the SDK constraint is bumped.
///
/// Each registered diagnostic must have a bulk-fix-enabled correction producer
/// associated with it.
final Map<Version, List<DiagnosticCode>> preparatoryDiagnosticsRegistry = {
  Version(3, 15, 0): [diag.multipleCombinatorsDeprecated],
};

/// A registry mapping target SDK versions to preparatory lint rules that should
/// be applied and fixes *before* the SDK constraint is bumped.
///
/// Each registered lint rule must have exactly one bulk-fix enabled
/// correction producer associated with it.
final Map<Version, List<String>> preparatoryLintsRegistry = {
  Version(3, 13, 0): [
    LintNames.avoid_final_parameters,
    LintNames.var_with_no_type_annotation,
  ],
};

/// Returns the supported SDK version after [currentVersion] in
/// [knownSdkVersions], or `null` if there isn't one: [currentVersion] is
/// outside the supported range, or already at the latest.
Version? nextSdkVersion(Version currentVersion) {
  var supported = supportedSdkVersion(currentVersion);
  if (supported == null) return null;

  var index = knownSdkVersions.indexOf(supported);
  if (index + 1 < knownSdkVersions.length) {
    return knownSdkVersions[index + 1];
  }
  return null;
}

/// Returns all preparatory lint and diagnostic code names registered for
/// [targetVersion].
List<String> preparatoryCodesFor(Version targetVersion) => [
  ...?preparatoryLintsRegistry[targetVersion],
  if (preparatoryDiagnosticsRegistry[targetVersion] case var diagnostics?)
    for (var diagnostic in diagnostics) diagnostic.lowerCaseName,
];

/// Returns the supported SDK version that [version] belongs to, or `null` if
/// migration doesn't support it.
///
/// Migrations work at minor-version granularity, so `3.12.5` belongs to
/// `3.12.0`.
Version? supportedSdkVersion(Version version) {
  var minorVersion = version.truncatedToMinor;
  return knownSdkVersions.contains(minorVersion) ? minorVersion : null;
}

extension VersionExtension on Version {
  /// The minor release that this version belongs to, which is the granularity
  ///  migrations work at.
  Version get truncatedToMinor => Version(major, minor, 0);
}
