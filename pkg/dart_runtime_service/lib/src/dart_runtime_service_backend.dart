// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:collection';

import 'package:logging/logging.dart';
import 'package:meta/meta.dart';

import 'clients.dart';
import 'dart_runtime_service.dart';
import 'dart_runtime_service_options.dart';
import 'dart_runtime_service_rpcs.dart';
import 'event_streams.dart';
import 'expression_evaluator.dart';
import 'isolate_manager.dart';

/// A backend implementation of a service used to inject non-common
/// functionality into a [DartRuntimeService].
abstract class DartRuntimeServiceBackend<IM extends IsolateManager> {
  DartRuntimeServiceBackend({required this.frontend});

  /// The active service frontend hosting this [DartRuntimeServiceBackend].
  final DartRuntimeService frontend;

  /// Manages and tracks the lifecycle of isolates for the backend.
  IM get isolateManager;

  /// Adds support for expression evaluation if non-null.
  ExpressionEvaluator? get expressionEvaluator => null;

  /// Stream IDs for which [EventStreamManager] automatically records and
  /// replays event history.
  Set<String> get historyStreams => const <String>{};

  /// Used by [DartRuntimeService] to create a [ClientManager].
  ///
  /// Backend implementations should override this method and return their own
  /// [ClientManager] implementation if they require tracking additional state
  /// for each [Client].
  ClientManager<DartRuntimeServiceBackend<IM>> clientManagerBuilder() {
    return ClientManager(
      backend: this,
      eventStreamMethods: frontend.eventStreams,
    );
  }

  /// Invoked by the [DartRuntimeService] when the service is initializing,
  /// before the service's HTTP server is started.
  ///
  /// The backend should not expect for this to be invoked more than once.
  @mustCallSuper
  Future<void> initialize();

  /// Invoked by the [DartRuntimeService] once it has completely finished
  /// initializing.
  ///
  /// The backend should not expect for this to be invoked more than once.
  Future<void> onServiceReady(DartRuntimeService service) async {}

  /// Invoked by the [DartRuntimeService] when the service is shutting down,
  /// allowing for the backend to clean up its state.
  ///
  /// The backend should not expect to be reinitialized after shutting down.
  Future<void> shutdown();

  /// Invoked by the [DartRuntimeService] when the service is no longer
  /// available, either due to the HTTP server being disabled or the service
  /// shutting down.
  ///
  /// This is always invoked immediately before [shutdown].
  Future<void> clearState() async {}

  /// Invoked by the [DartRuntimeService] when the service's server has
  /// started.
  ///
  /// When [startServer] returns a non-null [Uri], [DartRuntimeService.uri] and
  /// [DartRuntimeService.httpUri] are populated before this method is invoked.
  Future<void> onServerStarted() async {}

  /// Invoked by the [DartRuntimeService] when the service's server has
  /// shutdown.
  Future<void> onServerShutdown() async {}

  /// Invoked when [EventStreamManager.streamListen] is called and the first
  /// client has subscribed to [streamId].
  ///
  /// Concurrent `streamListen` requests for the same unsubscribed [streamId]
  /// share the in-flight [onStreamListen] invocation rather than calling this
  /// method multiple times.
  ///
  /// [params] contains all of the parameters sent as part of the
  /// `streamListen` request.
  ///
  /// Returns true when the stream was successfully listened to.
  Future<bool> onStreamListen({
    required String streamId,
    required Map<String, Object?> params,
  }) async => true;

  /// Invoked when [EventStreamManager.streamCancel] is called and there are no
  /// more clients listening to [streamId].
  Future<void> onStreamCancel({required String streamId}) async {}

  /// Invoked when a client subscribes to [streamId].
  ///
  /// [params] contains all of the parameters sent as part of the
  /// `streamListen` request.
  ///
  /// [client] is already subscribed to [streamId] when this is invoked, so
  /// events may be delivered to [client] before the returned future
  /// completes. Implementations should not throw.
  Future<void> onClientSubscribe(
    Client client,
    String streamId, {
    Map<String, Object?> params = const <String, Object?>{},
  }) async {}

  /// Invoked when a client unsubscribes from [streamId].
  void onClientUnsubscribe(Client client, String streamId) {}

  /// RPCs to be registered with the [DartRuntimeService].
  UnmodifiableListView<ServiceRpcHandler> get rpcs =>
      UnmodifiableListView(const []);

  /// Fallbacks to be registered with the [DartRuntimeService].
  ///
  /// Backend fallbacks are executed after incoming RPC requests fail to match
  /// any registered RPCs or service extensions provided by other clients.
  UnmodifiableListView<RpcHandlerWithParameters> get fallbacks =>
      UnmodifiableListView(const []);

  /// Writes a [LogRecord] emitted by [DartRuntimeService] when
  /// [DartRuntimeServiceOptions.enableLogging] is enabled.
  void writeLogRecord(LogRecord record) {
    Zone.current.print('$record');
  }

  /// Starts the server for this [DartRuntimeService], returning the base
  /// [Uri] if the backend binds an addressable server, or `null` if the
  /// backend does not expose a server URI (e.g., when clients connect via
  /// [DartRuntimeService.addClient]).
  ///
  /// Backends running on `dart:io` can mix in `DartRuntimeServiceIoBackend`
  /// from `package:dart_runtime_service/dart_runtime_service_io.dart` to bind
  /// a local HTTP server by default.
  Future<Uri?> startServer({
    required DartRuntimeServiceOptions config,
    required Logger logger,
  }) async => null;

  /// Shuts down the server started by [startServer].
  Future<void> shutdownServer() async {}
}
