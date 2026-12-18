// Copyright (c) 2012, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

part of "common_patch.dart";

@patch
@pragma("vm:entry-point")
class _Platform {
  @patch
  static int _numberOfProcessors() => _platformNumberOfProcessors();
  @patch
  static String _pathSeparator() => _platformPathSeparator() as String;
  @patch
  static String _operatingSystem() => _platformOperatingSystem() as String;
  @patch
  static _operatingSystemVersion() => _platformOperatingSystemVersion();
  @patch
  static _localHostname() => _platformLocalHostname();
  @patch
  static _executable() => _platformExecutableName();
  @patch
  static _resolvedExecutable() => _platformResolvedExecutableName();
  @patch
  static _environment() => _platformEnvironment();
  @patch
  static List<String> _executableArguments() =>
      _platformExecutableArguments() as List<String>;
  @patch
  static String _version() => _platformGetVersion() as String;

  @patch
  static String _localeName() {
    final result = _platformLocaleName();
    if (result is OSError) {
      throw result;
    }
    return result as String;
  }

  @patch
  static String? _packageConfig() => VMLibraryHooks.packageConfigString;

  @patch
  static Uri _script() => VMLibraryHooks.platformScript!;

  // This script singleton is written to by the embedder if applicable.
  @pragma("vm:entry-point")
  static void set _nativeScript(String path) {
    VMLibraryHooks.platformScript = (() {
      if (path.startsWith('http:') ||
          path.startsWith('https:') ||
          path.startsWith('package:') ||
          path.startsWith('dart:') ||
          path.startsWith('data:') ||
          path.startsWith('file:')) {
        return Uri.parse(path);
      } else {
        return Uri.base.resolveUri(Uri.file(path));
      }
    });
  }
}
