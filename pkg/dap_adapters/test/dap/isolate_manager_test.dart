// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:dap_adapters/src/isolate_manager.dart';
import 'package:test/test.dart';
import 'package:vm_service/vm_service.dart';

import 'mocks.dart';

void main() {
  group('IsolateManager', () {
    late MockDartCliDebugAdapter adapter;
    late IsolateManager isolateManager;

    setUp(() async {
      adapter = MockDartCliDebugAdapter();
      isolateManager = adapter.isolateManager;

      isolateManager.debug = true;
      isolateManager.debugSdkLibraries = false;
      isolateManager.debugExternalPackageLibraries = true;
      await isolateManager.registerIsolate(
        adapter.mockService.isolate1,
        EventKind.kIsolateStart,
      );
      await isolateManager.registerIsolate(
        adapter.mockService.isolate2,
        EventKind.kIsolateStart,
      );
    });

    test('sends only changes to SDK libraries debuggable flag', () async {
      // Default is false, so should not send anything.
      isolateManager.debugSdkLibraries = false;
      await isolateManager.applyDebugOptions();
      expect(
        adapter.mockService.requests,
        isNot(contains(startsWith('setLibraryDebuggable(isolate1, libSdk,'))),
      );

      // Changing to non-default should send a request.
      isolateManager.debugSdkLibraries = true;
      await isolateManager.applyDebugOptions();
      expect(
        adapter.mockService.requests,
        contains('setLibraryDebuggable(isolate1, libSdk, true)'),
      );

      // Setting back to default should now send.
      isolateManager.debugSdkLibraries = false;
      await isolateManager.applyDebugOptions();
      expect(
        adapter.mockService.requests,
        contains('setLibraryDebuggable(isolate1, libSdk, false)'),
      );
    });

    test(
      'sends only changes to external package libraries debuggable flag',
      () async {
        // Default is true, so should not send anything.
        isolateManager.debugExternalPackageLibraries = true;
        await isolateManager.applyDebugOptions();
        expect(
          adapter.mockService.requests,
          isNot(
            contains(
              startsWith('setLibraryDebuggable(isolate1, libPkgExternal,'),
            ),
          ),
        );

        // Changing to non-default should send a request.
        isolateManager.debugExternalPackageLibraries = false;
        await isolateManager.applyDebugOptions();
        expect(
          adapter.mockService.requests,
          contains('setLibraryDebuggable(isolate1, libPkgExternal, false)'),
        );

        // Setting back to default should now send.
        isolateManager.debugExternalPackageLibraries = true;
        await isolateManager.applyDebugOptions();
        expect(
          adapter.mockService.requests,
          contains('setLibraryDebuggable(isolate1, libPkgExternal, true)'),
        );
      },
    );

    /// Local packages are always debuggable, in the VM and because we have no
    /// settings. No changes should ever cause requests for them.
    test(
      'never sends values for local package libraries debuggable flag',
      () async {
        isolateManager.debugSdkLibraries = true;
        isolateManager.debugExternalPackageLibraries = true;
        await isolateManager.applyDebugOptions();

        isolateManager.debugSdkLibraries = false;
        isolateManager.debugExternalPackageLibraries = false;
        await isolateManager.applyDebugOptions();

        expect(
          adapter.mockService.requests,
          isNot(
            contains(startsWith('setLibraryDebuggable(isolate1, libPkgLocal,')),
          ),
        );
      },
    );

    test('clears thread data on resume', () async {
      final thread1 = isolateManager.threads[0];
      final thread2 = isolateManager.threads[1];

      // Store some data in both threads.
      final ref1 = thread1.storeData('test1');
      final ref2 = thread2.storeData('test2');

      // Resume thread1
      thread1.paused = true; // Fake pause to allow resume.
      await isolateManager.resumeThread(thread1.threadId);

      // Ensure thread1 had data cleared, but thread2 did not.
      expect(isolateManager.getStoredData(ref1), isNull);
      expect(isolateManager.getStoredData(ref2), isNotNull);
    });

    test('uses uri converter to convert resolved uri', () async {
      String? receivedUri;
      adapter.setUriConverter((String? uri) {
        receivedUri = uri;
        return '/returned/file/path.dart';
      });

      adapter.mockService.lookupResolvedPackageUrisResponse = UriList(
        uris: ['scheme://file/path.dart'],
      );

      final thread = isolateManager.threads[0];
      final resolved = await thread.resolveUriToPath(
        Uri.parse('package:pkg/path.dart'),
      );

      expect(adapter.mockService.receivedLookupResolvedPackageUris, [
        'package:pkg/path.dart',
      ]);
      expect(receivedUri, 'scheme://file/path.dart');
      expect(resolved, Uri.file('/returned/file/path.dart'));
    });

    test('sends resume after kPausePostRequest', () async {
      // Trigger initial startup.
      await adapter.isolateManager.handleEvent(
        Event(
          isolate: adapter.mockService.isolate1,
          kind: EventKind.kIsolateRunnable,
        ),
      );
      isolateManager.threads[0].startupHandled = true;

      // Clear any previously called methods.
      adapter.mockService.calledMethods.clear();

      // Now simulate a hot reload causing the isolate to pause again.
      await adapter.isolateManager.handleEvent(
        Event(
          isolate: adapter.mockService.isolate1,
          kind: EventKind.kPausePostRequest,
        ),
      );

      // Ensure we called readyToResume.
      expect(
        adapter.mockService.calledMethods.map((cm) => cm.method),
        contains('readyToResume'),
      );

      // Expect it was resumed.
    });

    /// Batching package lib resolution should send only one URI per uncached
    /// package to the VM Service and reuse the cached `lib/` folder on future
    /// calls.
    test(
      'resolveUrisToPackageLibPathsBatch requests only one URI per package',
      () async {
        final thread = isolateManager.threads[0];
        adapter.mockService.lookupResolvedPackageUrisResponse = UriList(
          uris: ['file:///path/to/pkg1/lib/a.dart'],
        );

        final results = await thread.resolveUrisToPackageLibPathsBatch([
          Uri.parse('package:pkg1/a.dart'),
          Uri.parse('package:pkg1/b.dart'),
        ]);
        expect(adapter.mockService.receivedLookupResolvedPackageUris, [
          'package:pkg1/a.dart',
        ]);
        expect(results, [
          Uri.parse('file:///path/to/pkg1/lib'),
          Uri.parse('file:///path/to/pkg1/lib'),
        ]);

        // Subsequent calls for other files in the same package reuse the cache.
        adapter.mockService.receivedLookupResolvedPackageUris = null;
        final cached = await thread.resolveUrisToPackageLibPathsBatch([
          Uri.parse('package:pkg1/c.dart'),
        ]);
        expect(adapter.mockService.receivedLookupResolvedPackageUris, isNull);
        expect(cached, [Uri.parse('file:///path/to/pkg1/lib')]);
      },
    );

    /// Cached package `lib/` mappings should remain available via
    /// [IsolateManager.resolveUriFromCache] after isolates exit (for example,
    /// when `stderr` stack traces are processed after `IsolateExit`).
    test('retains cached package lib paths after isolates exit', () async {
      await isolateManager.registerIsolate(
        adapter.mockService.isolate1,
        EventKind.kIsolateRunnable,
      );
      await isolateManager.registerIsolate(
        adapter.mockService.isolate2,
        EventKind.kIsolateRunnable,
      );
      final thread1 = isolateManager.threads[0];
      final thread2 = isolateManager.threads[1];

      adapter.mockService.lookupResolvedPackageUrisResponse = UriList(
        uris: ['file:///path/to/pkg1/lib/a.dart'],
      );
      await thread1.resolveUrisToPackageLibPathsBatch([
        Uri.parse('package:pkg1/a.dart'),
      ]);

      adapter.mockService.lookupResolvedPackageUrisResponse = UriList(
        uris: ['file:///path/to/pkg2/lib/x.dart'],
      );
      await thread2.resolveUrisToPackageLibPathsBatch([
        Uri.parse('package:pkg2/x.dart'),
      ]);

      await isolateManager.handleEvent(
        Event(
          isolate: adapter.mockService.isolate1,
          kind: EventKind.kIsolateExit,
        ),
      );
      await isolateManager.handleEvent(
        Event(
          isolate: adapter.mockService.isolate2,
          kind: EventKind.kIsolateExit,
        ),
      );
      expect(isolateManager.threads, isEmpty);

      // Both resolved and other files in cached packages should resolve from
      // the session fallback cache without hitting the VM Service.
      adapter.mockService.receivedLookupResolvedPackageUris = null;
      expect(
        isolateManager.resolveUriFromCache(Uri.parse('package:pkg1/a.dart')),
        Uri.parse('file:///path/to/pkg1/lib/a.dart'),
      );
      expect(
        isolateManager.resolveUriFromCache(
          Uri.parse('package:pkg1/other.dart'),
        ),
        Uri.parse('file:///path/to/pkg1/lib/other.dart'),
      );
      expect(
        isolateManager.resolveUriFromCache(
          Uri.parse('package:pkg2/other.dart'),
        ),
        Uri.parse('file:///path/to/pkg2/lib/other.dart'),
      );
      expect(adapter.mockService.receivedLookupResolvedPackageUris, isNull);
    });

    /// Files in the same package can map to different directories (such as
    /// generated files or custom `uriConverter` mappings), so live
    /// `resolveUriToPath` calls must still query the VM Service instead of
    /// synthesizing paths from the cached package `lib/` folder.
    test(
      'resolves other files in a cached package via VM Service while isolate '
      'is alive',
      () async {
        adapter.setUriConverter((String uri) {
          return switch (uri) {
            'scheme://a.dart' => '/dir1/a.dart',
            'scheme://b.dart' => '/dir2/b.dart',
            _ => null,
          };
        });

        final thread = isolateManager.threads[0];
        adapter.mockService.lookupResolvedPackageUrisResponse = UriList(
          uris: ['scheme://a.dart'],
        );
        expect(
          await thread.resolveUriToPath(Uri.parse('package:pkg/a.dart')),
          Uri.file('/dir1/a.dart'),
        );

        adapter.mockService.receivedLookupResolvedPackageUris = null;
        adapter.mockService.lookupResolvedPackageUrisResponse = UriList(
          uris: ['scheme://b.dart'],
        );
        expect(
          await thread.resolveUriToPath(Uri.parse('package:pkg/b.dart')),
          Uri.file('/dir2/b.dart'),
        );
        expect(adapter.mockService.receivedLookupResolvedPackageUris, [
          'package:pkg/b.dart',
        ]);
      },
    );

    /// A `null` lookup on one isolate (for example when a library is not loaded
    /// in that isolate group) must not prevent another isolate from querying
    /// the VM Service and resolving the URI for itself.
    test('does not share null resolution results across isolates', () async {
      final thread1 = isolateManager.threads[0];
      final thread2 = isolateManager.threads[1];

      // First thread returns null (e.g. script not loaded in that isolate).
      expect(
        await thread1.resolveUriToPath(Uri.parse('package:pkg/a.dart')),
        isNull,
      );

      // Second live thread must still query the VM Service for itself.
      adapter.mockService.receivedLookupResolvedPackageUris = null;
      adapter.mockService.lookupResolvedPackageUrisResponse = UriList(
        uris: ['file:///path/to/pkg/lib/a.dart'],
      );
      expect(
        await thread2.resolveUriToPath(Uri.parse('package:pkg/a.dart')),
        Uri.parse('file:///path/to/pkg/lib/a.dart'),
      );
      expect(adapter.mockService.receivedLookupResolvedPackageUris, [
        'package:pkg/a.dart',
      ]);
    });

    /// When a resolved `file:` path is shorter than or does not end with the
    /// package-relative path, no package `lib/` root should be derived or
    /// cached (and no `RangeError` thrown).
    test('does not cache package lib root when resolved path does not match '
        'package path', () async {
      final thread = isolateManager.threads[0];

      // Case A: resolved file path has fewer segments than package-relative
      // path.
      adapter.mockService.lookupResolvedPackageUrisResponse = UriList(
        uris: ['file:///short.dart'],
      );
      expect(
        await thread.resolveUriToPath(Uri.parse('package:pkg/a/b/c.dart')),
        Uri.parse('file:///short.dart'),
      );
      expect(
        isolateManager.resolveUriFromCache(Uri.parse('package:pkg/a/b/c.dart')),
        isNull,
      );
      expect(
        isolateManager.resolveUriFromCache(Uri.parse('package:pkg/other.dart')),
        isNull,
      );

      // Case B: resolved file path segments do not match package-relative
      // path.
      adapter.mockService.lookupResolvedPackageUrisResponse = UriList(
        uris: ['file:///custom/remapped.dart'],
      );
      expect(
        await thread.resolveUriToPath(Uri.parse('package:pkg2/sub/a.dart')),
        Uri.parse('file:///custom/remapped.dart'),
      );
      expect(
        isolateManager.resolveUriFromCache(
          Uri.parse('package:pkg2/sub/a.dart'),
        ),
        isNull,
      );
      expect(
        isolateManager.resolveUriFromCache(
          Uri.parse('package:pkg2/other.dart'),
        ),
        isNull,
      );
    });

    /// Package `lib/` paths should be pre-cached on `IsolateRunnable` even when
    /// `debugExternalPackageLibraries` is `true`, so stack traces printed on
    /// exit can still be resolved from the session cache.
    test('pre-caches package lib paths on IsolateRunnable when '
        'debugExternalPackageLibraries is true', () async {
      isolateManager.debugExternalPackageLibraries = true;
      adapter.mockService.lookupResolvedPackageUrisResponse = UriList(
        uris: [
          'file:///path/to/external/lib/foo.dart',
          'file:///path/to/local/lib/foo.dart',
        ],
      );

      await isolateManager.registerIsolate(
        adapter.mockService.isolate1,
        EventKind.kIsolateRunnable,
      );
      expect(adapter.mockService.receivedLookupResolvedPackageUris, [
        'package:external/foo.dart',
        'package:local/foo.dart',
      ]);
      await isolateManager.handleEvent(
        Event(
          isolate: adapter.mockService.isolate1,
          kind: EventKind.kIsolateExit,
        ),
      );

      expect(
        isolateManager.resolveUriFromCache(
          Uri.parse('package:external/bar.dart'),
        ),
        Uri.parse('file:///path/to/external/lib/bar.dart'),
      );
      expect(
        isolateManager.resolveUriFromCache(Uri.parse('package:local/bar.dart')),
        Uri.parse('file:///path/to/local/lib/bar.dart'),
      );
    });

    /// When resolving a package returns `null`, subsequent package lib lookups
    /// on the same isolate should reuse the cached `null` instead of querying
    /// the VM Service again.
    test(
      'resolveUrisToPackageLibPathsBatch caches null results per package',
      () async {
        final thread = isolateManager.threads[0];

        expect(
          await thread.resolveUriToPackageLibPath(
            Uri.parse('package:pkg/a.dart'),
          ),
          isNull,
        );
        expect(adapter.mockService.receivedLookupResolvedPackageUris, [
          'package:pkg/a.dart',
        ]);

        adapter.mockService.receivedLookupResolvedPackageUris = null;
        expect(
          await thread.resolveUriToPackageLibPath(
            Uri.parse('package:pkg/b.dart'),
          ),
          isNull,
        );
        expect(adapter.mockService.receivedLookupResolvedPackageUris, isNull);
      },
    );

    /// [IsolateManager.resolveUriFromCache] should handle Windows drive
    /// letters, case-insensitive path matching, percent-encoded segments, and
    /// nested subpaths.
    test('resolveUriFromCache handles Windows casing, encoded paths, and '
        'nested subpaths', () async {
      final thread = isolateManager.threads[0];

      adapter.mockService.lookupResolvedPackageUrisResponse = UriList(
        uris: ['file:///C:/my%20app/lib/Sub/Foo.dart'],
      );
      await thread.resolveUriToPath(Uri.parse('package:pkg/sub/foo.dart'));

      expect(
        isolateManager.resolveUriFromCache(
          Uri.parse('package:pkg/src/sub/other.dart'),
        ),
        Uri.parse('file:///C:/my%20app/lib/src/sub/other.dart'),
      );
    });
  });
}
