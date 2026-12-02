// Copyright (c) 2019, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_fe_analyzer_shared/src/sdk/allowed_experiments.dart';
import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/file_system/file_system.dart';
import 'package:analyzer/src/context/packages.dart';
import 'package:analyzer/src/generated/sdk.dart';
import 'package:analyzer/src/generated/source.dart';
import 'package:analyzer/src/util/uri.dart';
import 'package:pub_semver/pub_semver.dart';

class FeatureSetProvider {
  final Version sdkLanguageVersion;
  final AllowedExperiments _allowedExperiments;
  final ResourceProvider _resourceProvider;
  final Packages _packages;

  final Map<String, FeatureSet> _cachedFeatureSets = {};

  new _({
    required this.sdkLanguageVersion,
    required this._allowedExperiments,
    required this._resourceProvider,
    required this._packages,
  });

  FeatureSet featureSetForExperiments(List<String> experiments) {
    String key = experiments.join("|");
    return _cachedFeatureSets[key] ??= FeatureSet.fromEnableFlags2(
      sdkLanguageVersion: sdkLanguageVersion,
      flags: experiments,
    );
  }

  /// Returns the package to which the file belongs, with the [FeatureSet]
  /// and the default language [Version] of the file.
  ///
  /// The package config defines which package a file belongs to: a file with
  /// a `package:` URI belongs to the package with that name, any other file
  /// belongs to the inner-most package whose root folder contains it. SDK
  /// libraries don't belong to any package.
  ///
  /// SDK libraries use the experiments allowed for them. Files in a package
  /// use the experiments allowed for the package, or [contextFeatures]. Their
  /// language version is the language version of the package, or of the SDK
  /// if the package does not specify one. Files outside of any package use
  /// [contextFeatures] with the language version of the SDK.
  ///
  /// Note, that [Version] returns the default language version
  /// for libraries in the package, but that does not restrict the
  /// [FeatureSet]. The reason is that we allow libraries to
  /// "upgrade" to higher version than the default package language version,
  /// and want this to preserve experimental features.
  ///
  /// Each individual file might use `// @dart` to override this version, to
  /// be either lower, or higher than the package language version.
  ({Package? package, FeatureSet featureSet, Version languageVersion})
  getFeatureSetAndLanguageVersion(
    String path,
    Uri uri, {
    required FeatureSet contextFeatures,
  }) {
    if (uri.isScheme('dart')) {
      var pathSegments = uri.pathSegments;
      var experiments = pathSegments.isNotEmpty
          ? _allowedExperiments.forSdkLibrary(pathSegments.first)
          : const <String>[];
      return (
        package: null,
        featureSet: featureSetForExperiments(experiments),
        languageVersion: sdkLanguageVersion,
      );
    }

    var package = _findPackage(uri, path);
    if (package != null) {
      var experiments = _allowedExperiments.forPackage(package.name);
      return (
        package: package,
        featureSet: experiments != null
            ? featureSetForExperiments(experiments)
            : contextFeatures,
        languageVersion: package.languageVersion ?? sdkLanguageVersion,
      );
    }

    return (
      package: null,
      featureSet: contextFeatures,
      languageVersion: sdkLanguageVersion,
    );
  }

  /// Return the package corresponding to the [uri] or [path], `null` if none.
  ///
  /// For `package` and `asset` schemes the package name is retrieved from the
  /// first path segment of [uri].
  ///
  /// For `file` schemes this tries to look up by the normalized [uri] path.
  ///
  /// If unable to find a package through other mechanisms mechanisms, or it is
  /// an unrecognized uri scheme, then the package is looked up by [path].
  Package? _findPackage(Uri uri, String path) {
    if (uri.isScheme('package') || uri.isScheme('asset')) {
      var pathSegments = uri.pathSegments;
      if (pathSegments.isNotEmpty) {
        var packageName = pathSegments.first;
        var package = _packages[packageName];
        if (package != null) {
          return package;
        }
      }
    } else if (uri.isScheme('file')) {
      var uriPath = fileUriToNormalizedPath(_resourceProvider.pathContext, uri);
      var package = _packages.packageForPath(uriPath);
      if (package != null) {
        return package;
      }
    }

    return _packages.packageForPath(path);
  }

  static FeatureSetProvider build({
    required SourceFactory sourceFactory,
    required ResourceProvider resourceProvider,
    required Packages packages,
  }) {
    var sdk = sourceFactory.dartSdk!;
    var allowedExperiments = _experimentsForSdk(sdk);
    return FeatureSetProvider._(
      sdkLanguageVersion: sdk.languageVersion,
      allowedExperiments: allowedExperiments,
      resourceProvider: resourceProvider,
      packages: packages,
    );
  }

  static AllowedExperiments _experimentsForSdk(DartSdk sdk) {
    var experimentsContent = sdk.allowedExperimentsJson;
    if (experimentsContent != null) {
      try {
        return parseAllowedExperiments(experimentsContent);
      } catch (_) {}
    }

    return AllowedExperiments(
      sdkDefaultExperiments: [],
      sdkLibraryExperiments: {},
      packageExperiments: {},
    );
  }
}
