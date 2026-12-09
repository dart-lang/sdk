// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';

import 'package:dart_runtime_service/dart_runtime_service.dart';
import 'package:json_rpc_2/error_code.dart' as error_code;
import 'package:json_rpc_2/json_rpc_2.dart' as json_rpc;
import 'package:test/test.dart';

base class TestRunningIsolate extends RunningIsolate {
  TestRunningIsolate({
    required super.id,
    required super.name,
    super.isSystemIsolate,
  });
}

base class TestIsolateManager extends IsolateManager<TestRunningIsolate> {
  @override
  Future<RpcResponse> sendToIsolate({
    required String method,
    required Map<String, Object?> params,
  }) {
    throw UnimplementedError();
  }
}

void main() {
  group('IsolateManager', () {
    test('ignores system isolates when assigning the root isolate', () async {
      final manager = TestIsolateManager();

      // A system isolate starts first.
      final systemIsolate = TestRunningIsolate(
        id: IsolateManager.isolateIdFromNumber(1),
        name: 'vm-service',
        isSystemIsolate: true,
      );
      manager.isolateStarted(isolate: systemIsolate);

      // The root isolate id should not be set yet.
      expect(
        () => manager.lookupIsolateFromParams(
          method: 'foo',
          params: const <String, Object?>{'isolateId': 'isolates/root'},
        ),
        throwsA(isA<Exception>()),
      );

      // A non-system isolate starts next.
      final normalIsolate = TestRunningIsolate(
        id: IsolateManager.isolateIdFromNumber(2),
        name: 'main',
      );
      manager.isolateStarted(isolate: normalIsolate);

      await Future<void>.delayed(const Duration(milliseconds: 10));

      // Now the root isolate ID should point to the normal isolate.
      final rootIsolate = manager.lookupIsolateFromParams(
        method: 'foo',
        params: const <String, Object?>{'isolateId': 'isolates/root'},
      );
      expect(rootIsolate, isNotNull);
      expect(rootIsolate!.id, equals('isolates/2'));

      // Exiting the root isolate clears rootIsolateId.
      manager.isolateExited(id: 'isolates/2');
      expect(
        () => manager.lookupIsolateFromParams(
          method: 'foo',
          params: const <String, Object?>{'isolateId': 'isolates/root'},
        ),
        throwsA(isA<Exception>()),
      );
    });

    test('exposes state getter on RunningIsolate', () {
      final isolate = TestRunningIsolate(id: 'isolates/42', name: 'main');
      expect(isolate.state, equals(IsolateState.unknown));
    });

    test(
      'lookupIsolateFromParams throws RpcException for malformed isolateId',
      () {
        final manager = TestIsolateManager();
        final throwsInvalidParams = throwsA(
          isA<json_rpc.RpcException>().having(
            (e) => e.code,
            'code',
            error_code.INVALID_PARAMS,
          ),
        );
        expect(
          () => manager.lookupIsolateFromParams(
            method: 'getIsolate',
            params: const <String, Object?>{},
          ),
          throwsInvalidParams,
        );
        expect(
          () => manager.lookupIsolateFromParams(
            method: 'getIsolate',
            params: const <String, Object?>{'isolateId': 123},
          ),
          throwsInvalidParams,
        );
        expect(
          () => manager.lookupIsolateFromParams(
            method: 'getIsolate',
            params: const <String, Object?>{'isolateId': 'isolates/'},
          ),
          throwsInvalidParams,
        );
        expect(
          () => manager.lookupIsolateFromParams(
            method: 'getIsolate',
            params: const <String, Object?>{'isolateId': 'invalid'},
          ),
          throwsInvalidParams,
        );
      },
    );
  });
}
