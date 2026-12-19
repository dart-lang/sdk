// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:io';

import 'package:pub_formats/pub_formats.dart';
import 'package:pub_semver/pub_semver.dart';

import '../install/pub_formats.dart';

typedef TargetPackageTelemetry = ({
  String package,
  String version,
  String? constraint,
});

typedef OnTargetPackageResolved =
    void Function(
      TargetPackageTelemetry telemetry,
    );

/// Returns `true` only for the canonical public `https://pub.dev` registry root
/// (including trailing slash, default port 443, and legacy `pub.dartlang.org`).
bool isCanonicalPubDevUrl(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.port != 443 ||
      uri.userInfo.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment) {
    return false;
  }
  if (uri.path.isNotEmpty && uri.path != '/') {
    return false;
  }
  return uri.host == 'pub.dev' || uri.host == 'pub.dartlang.org';
}

/// Parses a requested constraint into its canonical `pub_semver` string form,
/// returning `null` if omitted, invalid, or unconstrained
/// (`VersionConstraint.any`).
String? canonicalizeVersionConstraint(Object? rawConstraintOrDescriptor) {
  final String? raw = switch (rawConstraintOrDescriptor) {
    final String value => value,
    {'version': final String value} => value,
    _ => null,
  };
  if (raw == null) return null;
  try {
    final parsed = VersionConstraint.parse(raw);
    return parsed.isAny ? null : parsed.toString();
  } on FormatException {
    return null;
  }
}

/// Extracts verified public `https://pub.dev` target package telemetry from
/// a parsed [lockFile] for [packageName].
///
/// Returns `null` if [packageName] is missing, not hosted, hosted on a
/// non-`pub.dev` server, or if reading fields fails.
TargetPackageTelemetry? extractTargetPackageTelemetryFromLockFile(
  PubspecLockFileSyntax lockFile,
  String packageName, {
  Object? rawConstraintOrDescriptor,
}) {
  try {
    final resolved = lockFile.packages?[packageName];
    if (resolved == null || resolved.source != PackageSourceSyntax.hosted) {
      return null;
    }
    final description = HostedPackageDescriptionSyntax.fromJson(
      resolved.description.json,
    );
    if (description.name != packageName ||
        !isCanonicalPubDevUrl(description.url)) {
      return null;
    }
    return (
      package: packageName,
      version: resolved.version,
      constraint: canonicalizeVersionConstraint(rawConstraintOrDescriptor),
    );
  } catch (_) {
    return null;
  }
}

/// Extracts verified public `https://pub.dev` target package telemetry from
/// [lockFile] for [packageName].
///
/// Returns `null` if [packageName] is missing, not hosted, hosted on a
/// non-`pub.dev` server, or if reading/parsing fails.
TargetPackageTelemetry? extractTargetPackageTelemetry(
  File lockFile,
  String packageName, {
  Object? rawConstraintOrDescriptor,
}) {
  try {
    return extractTargetPackageTelemetryFromLockFile(
      PubspecLockFile.loadSync(lockFile),
      packageName,
      rawConstraintOrDescriptor: rawConstraintOrDescriptor,
    );
  } catch (_) {
    return null;
  }
}
