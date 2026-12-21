// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/analytics/analytics_manager.dart';
import 'package:analyzer/file_system/file_system.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';
import 'package:unified_analytics/unified_analytics.dart';

import '../../analysis_server_base.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ReportAnalysisAnalyticsTest);
  });
}

@reflectiveTest
class ReportAnalysisAnalyticsTest extends PubPackageAnalysisServerTest {
  final _RecordingAnalyticsManager _recordingManager =
      _RecordingAnalyticsManager();

  @override
  AnalyticsManager createAnalyticsManager() => _recordingManager;

  Future<void> test_immediateFiles_conditionalImport() async {
    newAnalysisOptionsYamlFile(testPackageRootPath, r'''
analyzer:
  exclude:
    - lib/excluded/**
''');
    var a = newFile('$testPackageLibPath/a.dart', r'''
import 'excluded/b.dart' if (dart.library.js_interop) 'excluded/c.dart';
''');
    newFile('$testPackageLibPath/excluded/b.dart', '');
    var c = newFile('$testPackageLibPath/excluded/c.dart', r'''
import 'd.dart';
''');
    var d = newFile('$testPackageLibPath/excluded/d.dart', '');

    await setRoots(included: [workspaceRootPath], excluded: []);
    await server.onAnalysisComplete;

    // `c.dart` is known only as the URI of the configuration that is not
    // selected, so analysis does not need its library cycle, or `d.dart`.
    var knownPaths = _knownPaths(a);
    expect(knownPaths, contains(c.path));
    expect(knownPaths, isNot(contains(d.path)));

    server.reportAnalysisAnalytics();
    expect(_knownPaths(a), isNot(contains(d.path)));
    expect(_recordingManager.immediateFileCount, 1);
    expect(_recordingManager.libraryCycleLibraryCounts, [1]);
  }

  Future<void> test_immediateFiles_docImport() async {
    newAnalysisOptionsYamlFile(testPackageRootPath, r'''
analyzer:
  exclude:
    - lib/excluded/**
''');
    var a = newFile('$testPackageLibPath/a.dart', r'''
import 'excluded/b.dart';
''');
    var b = newFile('$testPackageLibPath/excluded/b.dart', r'''
/// @docImport 'c.dart';
library;
''');
    var c = newFile('$testPackageLibPath/excluded/c.dart', r'''
import 'd.dart';
''');
    var d = newFile('$testPackageLibPath/excluded/d.dart', '');

    await setRoots(included: [workspaceRootPath], excluded: []);
    await server.onAnalysisComplete;

    // Discover the doc import of `b.dart` without computing the library
    // cycle of `c.dart`, which would also read `d.dart`.
    var driver = server.getAnalysisDriver(a.path)!;
    var bState = driver.fsState.getExistingFromPath(b.path)!;
    bState.kind.discoverReferencedFiles();

    var knownPaths = _knownPaths(a);
    expect(knownPaths, contains(c.path));
    expect(knownPaths, isNot(contains(d.path)));

    server.reportAnalysisAnalytics();
    expect(_knownPaths(a), isNot(contains(d.path)));
    expect(_recordingManager.immediateFileCount, 1);
    expect(_recordingManager.libraryCycleLibraryCounts, [1]);
  }

  Set<String> _knownPaths(File file) {
    var driver = server.getAnalysisDriver(file.path)!;
    return driver.fsState.knownFiles.map((file) => file.path).toSet();
  }
}

/// An [AnalyticsManager] that records the arguments of [analysisComplete].
class _RecordingAnalyticsManager extends AnalyticsManager {
  int? immediateFileCount;
  List<int>? libraryCycleLibraryCounts;

  new() : super(NoOpAnalytics());

  @override
  void analysisComplete({
    required int numberOfContexts,
    required int immediateFileCount,
    required int immediateFileLineCount,
    required int transitiveFileCount,
    required int transitiveFileLineCount,
    required int transitiveFileUniqueCount,
    required int transitiveFileUniqueLineCount,
    required List<int> libraryCycleLibraryCounts,
    required List<int> libraryCycleLineCounts,
    required List<int> numberOfPackagesInWorkspace,
    required List<int> contextWorkspaceType,
  }) {
    this.immediateFileCount = immediateFileCount;
    this.libraryCycleLibraryCounts = libraryCycleLibraryCounts;
    super.analysisComplete(
      numberOfContexts: numberOfContexts,
      immediateFileCount: immediateFileCount,
      immediateFileLineCount: immediateFileLineCount,
      transitiveFileCount: transitiveFileCount,
      transitiveFileLineCount: transitiveFileLineCount,
      transitiveFileUniqueCount: transitiveFileUniqueCount,
      transitiveFileUniqueLineCount: transitiveFileUniqueLineCount,
      libraryCycleLibraryCounts: libraryCycleLibraryCounts,
      libraryCycleLineCounts: libraryCycleLineCounts,
      numberOfPackagesInWorkspace: numberOfPackagesInWorkspace,
      contextWorkspaceType: contextWorkspaceType,
    );
  }
}
