// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';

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
      await isolateManager.registerIsolate(
        adapter.mockService.isolate1,
        EventKind.kIsolateRunnable,
      );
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
        await isolateManager.registerIsolate(
          adapter.mockService.isolate1,
          EventKind.kIsolateRunnable,
        );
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
        await isolateManager.registerIsolate(
          adapter.mockService.isolate1,
          EventKind.kIsolateRunnable,
        );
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

    group('isolate group library debuggable caching', () {
      const group1Id = 'isolateGroups/1';
      const group2Id = 'isolateGroups/2';

      late MockDartCliDebugAdapter groupAdapter;
      late IsolateManager groupIsolateManager;

      IsolateRef addIsolate(String id, {String? isolateGroupId}) {
        groupAdapter.mockService.validIsolateIds.add(id);
        return IsolateRef(id: id, isolateGroupId: isolateGroupId);
      }

      setUp(() {
        groupAdapter = MockDartCliDebugAdapter();
        groupIsolateManager = groupAdapter.isolateManager
          ..debug = true
          ..debugSdkLibraries = true
          ..debugExternalPackageLibraries = false;
      });

      test('skips library configuration for subsequent isolates '
          'in the same isolate group', () async {
        final isolateA1 = addIsolate('isolateA1', isolateGroupId: group1Id);
        final isolateA2 = addIsolate('isolateA2', isolateGroupId: group1Id);

        await groupIsolateManager.registerIsolate(
          isolateA1,
          EventKind.kIsolateRunnable,
        );
        expect(
          groupAdapter.mockService.requests,
          containsAll(<String>[
            'getIsolate(isolateA1)',
            'setLibraryDebuggable(isolateA1, libSdk, true)',
            'setLibraryDebuggable(isolateA1, libPkgExternal, false)',
          ]),
        );

        groupAdapter.mockService.requests.clear();

        await groupIsolateManager.registerIsolate(
          isolateA2,
          EventKind.kIsolateRunnable,
        );
        expect(groupAdapter.mockService.requests, isEmpty);
      });

      test('configures libraries for isolates in different groups', () async {
        final isolateA1 = addIsolate('isolateA1', isolateGroupId: group1Id);
        final isolateB1 = addIsolate('isolateB1', isolateGroupId: group2Id);

        await groupIsolateManager.registerIsolate(
          isolateA1,
          EventKind.kIsolateRunnable,
        );
        groupAdapter.mockService.requests.clear();

        await groupIsolateManager.registerIsolate(
          isolateB1,
          EventKind.kIsolateRunnable,
        );
        expect(
          groupAdapter.mockService.requests,
          containsAll(<String>[
            'getIsolate(isolateB1)',
            'setLibraryDebuggable(isolateB1, libSdk, true)',
            'setLibraryDebuggable(isolateB1, libPkgExternal, false)',
          ]),
        );
      });

      test('falls back to per-isolate tracking when isolateGroupId '
          'is null or empty', () async {
        final isolateNull1 = addIsolate('isolateNull1');
        final isolateNull2 = addIsolate('isolateNull2');
        final isolateEmpty1 = addIsolate('isolateEmpty1', isolateGroupId: '');
        final isolateEmpty2 = addIsolate('isolateEmpty2', isolateGroupId: '');

        for (final isolate in [
          isolateNull1,
          isolateNull2,
          isolateEmpty1,
          isolateEmpty2,
        ]) {
          groupAdapter.mockService.requests.clear();
          await groupIsolateManager.registerIsolate(
            isolate,
            EventKind.kIsolateRunnable,
          );
          expect(
            groupAdapter.mockService.requests,
            containsAll(<String>[
              'getIsolate(${isolate.id})',
              'setLibraryDebuggable(${isolate.id}, libSdk, true)',
              'setLibraryDebuggable(${isolate.id}, libPkgExternal, false)',
            ]),
          );
        }
      });

      test('applies dynamic debug option updates once per isolate group '
          'and preserves state while any isolate in the group lives', () async {
        final isolateA1 = addIsolate('isolateA1', isolateGroupId: group1Id);
        final isolateA2 = addIsolate('isolateA2', isolateGroupId: group1Id);
        final isolateA3 = addIsolate('isolateA3', isolateGroupId: group1Id);

        await groupIsolateManager.registerIsolate(
          isolateA1,
          EventKind.kIsolateRunnable,
        );
        await groupIsolateManager.registerIsolate(
          isolateA2,
          EventKind.kIsolateRunnable,
        );
        groupAdapter.mockService.requests.clear();

        // Exit isolateA1 while isolateA2 remains alive in group1.
        await groupIsolateManager.handleEvent(
          Event(isolate: isolateA1, kind: EventKind.kIsolateExit),
        );

        // A new isolate in group1 should still skip library configuration.
        await groupIsolateManager.registerIsolate(
          isolateA3,
          EventKind.kIsolateRunnable,
        );
        expect(groupAdapter.mockService.requests, isEmpty);

        // Changing debug options should send setLibraryDebuggable only once
        // for group1 (even though both isolateA2 and isolateA3 are alive), and
        // must know that libSdk was previously set to true by isolateA1.
        groupIsolateManager.debugSdkLibraries = false;
        await groupIsolateManager.applyDebugOptions();

        final getIsolateRequests = groupAdapter.mockService.requests
            .where((r) => r.startsWith('getIsolate('))
            .toList();
        final setSdkRequests = groupAdapter.mockService.requests
            .where((r) => r.contains('libSdk, false)'))
            .toList();
        expect(getIsolateRequests, hasLength(1));
        expect(setSdkRequests, hasLength(1));
      });

      test('cleans up isolate group state when all isolates exit', () async {
        final isolateA1 = addIsolate('isolateA1', isolateGroupId: group1Id);
        final isolateA2 = addIsolate('isolateA2', isolateGroupId: group1Id);

        await groupIsolateManager.registerIsolate(
          isolateA1,
          EventKind.kIsolateRunnable,
        );
        await groupIsolateManager.handleEvent(
          Event(isolate: isolateA1, kind: EventKind.kIsolateExit),
        );
        groupAdapter.mockService.requests.clear();

        // Once all isolates in group1 have exited, group1's cached state is
        // removed so a subsequent isolate with the same group ID is configured
        // fresh.
        await groupIsolateManager.registerIsolate(
          isolateA2,
          EventKind.kIsolateRunnable,
        );
        expect(
          groupAdapter.mockService.requests,
          containsAll(<String>[
            'getIsolate(isolateA2)',
            'setLibraryDebuggable(isolateA2, libSdk, true)',
            'setLibraryDebuggable(isolateA2, libPkgExternal, false)',
          ]),
        );
      });

      test('configures newly loaded libraries on kPausePostRequest '
          'without re-sending unchanged libraries', () async {
        final isolateA1 = addIsolate('isolateA1', isolateGroupId: group1Id);

        await groupIsolateManager.handleEvent(
          Event(isolate: isolateA1, kind: EventKind.kIsolateRunnable),
        );
        groupAdapter.mockService.requests.clear();

        // Simulate hot reload introducing a new external library.
        final newExternalLibrary = LibraryRef(
          id: 'libPkgExternal2',
          uri: 'package:external/bar.dart',
        );
        groupAdapter.mockService.libraries.add(newExternalLibrary);

        await groupIsolateManager.handleEvent(
          Event(isolate: isolateA1, kind: EventKind.kPausePostRequest),
        );

        expect(
          groupAdapter.mockService.requests,
          contains('setLibraryDebuggable(isolateA1, libPkgExternal2, false)'),
        );
        expect(
          groupAdapter.mockService.requests,
          isNot(contains('setLibraryDebuggable(isolateA1, libSdk, true)')),
        );
        expect(
          groupAdapter.mockService.requests,
          isNot(
            contains('setLibraryDebuggable(isolateA1, libPkgExternal, false)'),
          ),
        );
      });

      test('skips non-runnable isolates in applyDebugOptions', () async {
        final isolateA1 = addIsolate('isolateA1', isolateGroupId: group1Id);

        await groupIsolateManager.registerIsolate(
          isolateA1,
          EventKind.kIsolateStart,
        );
        await groupIsolateManager.applyDebugOptions();
        expect(groupAdapter.mockService.requests, isEmpty);

        // Once the isolate becomes runnable, it is configured normally.
        await groupIsolateManager.registerIsolate(
          isolateA1,
          EventKind.kIsolateRunnable,
        );
        expect(
          groupAdapter.mockService.requests,
          containsAll(<String>[
            'getIsolate(isolateA1)',
            'setLibraryDebuggable(isolateA1, libSdk, true)',
            'setLibraryDebuggable(isolateA1, libPkgExternal, false)',
          ]),
        );
      });

      test(
        'awaits in-flight configuration before re-applying debug options',
        () async {
          final isolateA1 = addIsolate('isolateA1', isolateGroupId: group1Id);

          final firstGetIsolateStarted = Completer<void>();
          final unblockFirstGetIsolate = Completer<void>();
          var getIsolateCalls = 0;
          groupAdapter.mockService.beforeGetIsolate = (String isolateId) async {
            if (++getIsolateCalls == 1) {
              firstGetIsolateStarted.complete();
              await unblockFirstGetIsolate.future;
            }
          };

          final initialConfig = groupIsolateManager.registerIsolate(
            isolateA1,
            EventKind.kIsolateRunnable,
          );
          await firstGetIsolateStarted.future;

          // Change options and invoke applyDebugOptions while the initial
          // configuration is still in flight.
          groupIsolateManager.debugSdkLibraries = false;
          final applyFuture = groupIsolateManager.applyDebugOptions();

          // A second getIsolate must not start until the first completes.
          await Future<void>.delayed(Duration.zero);
          expect(getIsolateCalls, 1);

          unblockFirstGetIsolate.complete();
          await Future.wait<void>([initialConfig, applyFuture]);

          // Verify the second configuration pass started only after the first
          // pass finished sending its setLibraryDebuggable request.
          expect(groupAdapter.mockService.requests, [
            'getIsolate(isolateA1)',
            'setLibraryDebuggable(isolateA1, libPkgExternal, false)',
            'getIsolate(isolateA1)',
          ]);
        },
      );

      test('retries on sibling isolate if leader exits '
          'during concurrent configuration', () async {
        final isolateA1 = addIsolate('isolateA1', isolateGroupId: group1Id);
        final isolateA2 = addIsolate('isolateA2', isolateGroupId: group1Id);

        final getIsolateStarted = Completer<void>();
        final unblockGetIsolate = Completer<void>();
        groupAdapter.mockService.beforeGetIsolate = (String isolateId) async {
          if (isolateId == isolateA1.id) {
            getIsolateStarted.complete();
            await unblockGetIsolate.future;
            throw SentinelException.parse('getIsolate', {});
          }
        };

        final future1 = groupIsolateManager.registerIsolate(
          isolateA1,
          EventKind.kIsolateRunnable,
        );
        await getIsolateStarted.future;

        final future2 = groupIsolateManager.registerIsolate(
          isolateA2,
          EventKind.kIsolateRunnable,
        );

        unblockGetIsolate.complete();
        await Future.wait<void>([future1, future2]);

        expect(
          groupAdapter.mockService.requests,
          containsAll(<String>[
            'getIsolate(isolateA1)',
            'getIsolate(isolateA2)',
            'setLibraryDebuggable(isolateA2, libSdk, true)',
            'setLibraryDebuggable(isolateA2, libPkgExternal, false)',
          ]),
        );
      });

      test('applyDebugOptions ignores exiting isolate '
          'when sibling isolate succeeds', () async {
        final isolateA1 = addIsolate('isolateA1', isolateGroupId: group1Id);
        final isolateA2 = addIsolate('isolateA2', isolateGroupId: group1Id);

        await groupIsolateManager.registerIsolate(
          isolateA1,
          EventKind.kIsolateRunnable,
        );
        await groupIsolateManager.registerIsolate(
          isolateA2,
          EventKind.kIsolateRunnable,
        );
        groupAdapter.mockService.requests.clear();

        groupIsolateManager.debugSdkLibraries = false;
        groupAdapter.mockService.beforeGetIsolate = (String isolateId) async {
          if (isolateId == isolateA1.id) {
            throw SentinelException.parse('getIsolate', {});
          }
        };

        await groupIsolateManager.applyDebugOptions();

        expect(groupAdapter.mockService.requests, [
          'getIsolate(isolateA1)',
          'getIsolate(isolateA2)',
          'setLibraryDebuggable(isolateA2, libSdk, false)',
        ]);
      });

      test('awaits in-flight configuration before handling '
          'kPausePostRequest', () async {
        final isolateA1 = addIsolate('isolateA1', isolateGroupId: group1Id);

        await groupIsolateManager.registerIsolate(
          isolateA1,
          EventKind.kIsolateRunnable,
        );
        groupAdapter.mockService.requests.clear();

        final firstGetIsolateStarted = Completer<void>();
        final unblockFirstGetIsolate = Completer<void>();
        var getIsolateCalls = 0;
        groupAdapter.mockService.beforeGetIsolate = (String isolateId) async {
          if (++getIsolateCalls == 1) {
            firstGetIsolateStarted.complete();
            await unblockFirstGetIsolate.future;
          } else {
            groupAdapter.mockService.libraries.add(
              LibraryRef(
                id: 'libPkgExternal2',
                uri: 'package:external/bar.dart',
              ),
            );
          }
        };

        groupIsolateManager.debugSdkLibraries = false;
        final applyFuture = groupIsolateManager.applyDebugOptions();
        await firstGetIsolateStarted.future;

        final pauseFuture = groupIsolateManager.handleEvent(
          Event(isolate: isolateA1, kind: EventKind.kPausePostRequest),
        );

        await Future<void>.delayed(Duration.zero);
        expect(getIsolateCalls, 1);

        unblockFirstGetIsolate.complete();
        await Future.wait<void>([applyFuture, pauseFuture]);

        expect(groupAdapter.mockService.requests, [
          'getIsolate(isolateA1)',
          'setLibraryDebuggable(isolateA1, libSdk, false)',
          'getIsolate(isolateA1)',
          'setLibraryDebuggable(isolateA1, libPkgExternal2, false)',
        ]);
      });
    });
  });
}
