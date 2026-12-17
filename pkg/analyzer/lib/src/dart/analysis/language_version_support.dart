// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:pub_semver/pub_semver.dart';

/// The language versions that the analyzer supports.
///
/// Support for old language versions is removed in two steps. First they are
/// deprecated: still analyzed as before, but reported with an info, so that
/// users have time to migrate. Then they become unsupported, and are reported
/// with an error.
///
/// Language versions are represented as [Version]s with the patch number `0`.
abstract final class LanguageVersionSupport {
  /// The earliest supported language version.
  ///
  /// A language version override with an earlier version is reported with an
  /// error. A package with an earlier language version can't be resolved by
  /// pub, so its SDK constraint is reported only as deprecated.
  static final Version minimumSupported = Version(2, 12, 0);

  /// The earliest language version that is not deprecated.
  ///
  /// Code with an earlier language version, that is at least
  /// [minimumSupported], is reported with an info.
  static final Version minimumNotDeprecated = Version(3, 0, 0);

  /// The language version of a package with the [sdkConstraint].
  ///
  /// This is the major and minor version of the lower bound of the constraint,
  /// as pub computes it. Without a lower bound, pub uses the language version
  /// `2.7`.
  static Version ofPackageWithSdkConstraint(VersionConstraint sdkConstraint) {
    var lowerBound = switch (sdkConstraint) {
      VersionRange(:var min) => min,
      _ => null,
    };
    if (lowerBound == null) {
      return Version(2, 7, 0);
    }
    return Version(lowerBound.major, lowerBound.minor, 0);
  }
}
