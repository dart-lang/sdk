// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:json_rpc_2/json_rpc_2.dart' as json_rpc;
import 'package:logging/logging.dart';
import 'package:meta/meta.dart';
import 'package:vm_service/vm_service.dart';

import 'clients.dart';
import 'dart_runtime_service_backend.dart';
import 'logging_repository.dart';
import 'rpc_exceptions.dart';
import 'utils.dart';

/// A base class for events to be sent on [streamId].
abstract base class StreamEventBase {
  const StreamEventBase({required this.streamId});

  final String streamId;

  /// Sends this event to [client].
  void sendToClient(Client client);

  void send({
    required EventStreamMethods eventStreamMethods,
    Client? excludedClient,
  }) {
    eventStreamMethods.streamNotify(
      streamId: streamId,
      data: this,
      excludedClient: excludedClient,
    );
  }
}

/// A base class for JSON-RPC compliant events to be sent on [streamId] with a
/// given [kind].
abstract base class StreamEvent extends StreamEventBase {
  StreamEvent({required super.streamId, required this.kind});

  static const kStreamId = 'streamId';
  static const kEvent = 'event';

  final String kind;
  final int timestamp = DateTime.now().millisecondsSinceEpoch;

  @mustCallSuper
  Map<String, Object?> toJson();

  @override
  void sendToClient(Client client) {
    client.sendNotification(
      method: EventStreamManager.kStreamNotify,
      parameters: toJson(),
    );
  }
}

/// A class for sending non-JSON-RPC compliant binary events on [streamId].
final class BinaryStreamEvent extends StreamEventBase {
  const BinaryStreamEvent({required this.data, required super.streamId});

  /// Creates a [BinaryStreamEvent] by parsing the stream ID from the binary
  /// event's leading JSON metadata.
  factory BinaryStreamEvent.fromData(Uint8List data) {
    final bytesView = ByteData.view(
      data.buffer,
      data.offsetInBytes,
      data.lengthInBytes,
    );
    const metadataOffset = 4;
    final dataOffset = bytesView.getUint32(0, Endian.little);
    final metadataLength = dataOffset - metadataOffset;
    final metadata = utf8.decode(
      Uint8List.view(
        bytesView.buffer,
        bytesView.offsetInBytes + metadataOffset,
        metadataLength,
      ),
    );
    if (json.decode(metadata) case {
      'params': {'streamId': final String streamId},
    }) {
      return BinaryStreamEvent(data: data, streamId: streamId);
    }
    throw const FormatException('Invalid BinaryStreamEvent metadata format');
  }

  final Uint8List data;

  @override
  void sendToClient(Client client) {
    client.sendBinaryData(data: data);
  }
}

/// Base class for service registration events which are sent on the Service
/// stream.
abstract base class ServiceRegistrationEvent extends StreamEvent {
  ServiceRegistrationEvent({
    required super.kind,
    required this.service,
    required this.namespace,
    required this.alias,
  }) : super(streamId: EventStreams.kService);

  final String namespace;
  final ServiceName service;
  final ServiceAlias alias;

  @override
  Map<String, Object?> toJson() => {
    StreamEvent.kStreamId: streamId,
    StreamEvent.kEvent: Event(
      kind: kind,
      timestamp: DateTime.now().millisecondsSinceEpoch,
      service: service,
      method: '$namespace.$service',
      alias: alias,
    ).toJson(),
  };
}

/// An event sent on the Service stream indicating that a new service is
/// available.
final class ServiceRegisteredEvent extends ServiceRegistrationEvent {
  ServiceRegisteredEvent({
    required super.service,
    required super.namespace,
    required super.alias,
  }) : super(kind: EventKind.kServiceRegistered);
}

/// An event sent on the Service stream indicating that a service is no longer
/// available.
final class ServiceUnregisteredEvent extends ServiceRegistrationEvent {
  ServiceUnregisteredEvent({
    required super.service,
    required super.namespace,
    required super.alias,
  }) : super(kind: EventKind.kServiceUnregistered);
}

abstract interface class EventStreamMethods {
  /// Send `streamNotify` notifications to clients subscribed to `streamId`.
  ///
  /// If `data` is of type `Uint8List`, the notification is assumed to be a
  /// binary event and is forwarded directly over the subscriber's websocket.
  /// Otherwise, the event is sent via the JSON RPC client.
  ///
  /// If `excludedClient` is provided, the notification will be sent to all
  /// clients subscribed to `streamId` except for `excludedClient`.
  void streamNotify({
    required String streamId,
    required Object data,
    Client? excludedClient,
  });

  /// Notifies interested clients that a new [service] is being provided by
  /// [client].
  void sendServiceRegisteredEvent(
    Client client,
    ServiceName service,
    ServiceAlias alias,
  );

  /// Subscribes [client] to a stream.
  ///
  /// [params] is the unaltered set of parameters included when `streamListen`
  /// is invoked. Backends may use these additional parameters for special
  /// behavior (e.g., changing the verbosity of responses).
  Future<void> streamListen({
    required Client client,
    required String streamId,
    required Map<String, Object?> params,
  });

  /// Unsubscribes `client` from a stream.
  Future<void> streamCancel({required Client client, required String streamId});

  /// Returns true if there are any clients currently subscribed to [streamId].
  bool hasListeners(String streamId);

  /// Retrieves the recorded event history for [stream], or `null` if history
  /// is not tracked for [stream].
  List<Map<String, Object?>>? getStreamHistory(String stream);

  /// Returns the buffer size of the [stream] history repository, or `0` if
  /// history is not tracked for [stream].
  int getStreamHistorySize(String stream);

  /// Sets the buffer size of the [stream] history repository.
  void setStreamHistorySize(String stream, int size);

  /// Clears all recorded events across all stream history repositories.
  void clearStreamHistory();

  /// Cleanup stream subscriptions for `client` when it has disconnected.
  Future<void> onClientDisconnect(Client client);
}

/// Used for keeping track of stream subscription state and sending events to
/// clients subscribed to individual streams.
class EventStreamManager implements EventStreamMethods {
  EventStreamManager({required this._clientsGetter, required this._backend});

  static const kStreamNotify = 'streamNotify';

  final UnmodifiableClientNamedLookup Function() _clientsGetter;
  final DartRuntimeServiceBackend _backend;
  late final clients = _clientsGetter();

  late final _historyRepositories = <String, LoggingRepository>{
    for (final stream in _backend.historyStreams) stream: LoggingRepository(),
  };

  @override
  bool hasListeners(String streamId) {
    return streamListeners[streamId]?.isNotEmpty ?? false;
  }

  @override
  List<Map<String, Object?>>? getStreamHistory(String stream) {
    final repo = _historyRepositories[stream];
    if (repo == null) {
      return null;
    }
    return <Map<String, Object?>>[
      for (final event in repo())
        event[StreamEvent.kEvent]! as Map<String, Object?>,
    ];
  }

  @override
  int getStreamHistorySize(String stream) {
    final repo = _historyRepositories[stream];
    return repo?.bufferSize ?? 0;
  }

  @override
  void setStreamHistorySize(String stream, int size) {
    final repo = _historyRepositories[stream];
    if (repo == null) {
      throw json_rpc.RpcException.invalidParams(
        "'$stream' stream history is not enabled.",
      );
    }
    repo.resize(size);
  }

  @override
  void clearStreamHistory() {
    for (final repo in _historyRepositories.values) {
      repo.clear();
    }
  }

  @visibleForTesting
  final streamListeners = <String, List<Client>>{};

  /// Tracks in-flight [DartRuntimeServiceBackend.onStreamListen] invocations by
  /// stream ID so concurrent first subscribers to the same stream share a
  /// single backend subscription request.
  final _pendingStreamListens = <String, Future<bool>>{};

  final _logger = Logger('$EventStreamManager');
  final _streamSubscriptionMutex = Mutex();

  /// Send `streamNotify` notifications to clients subscribed to `streamId`.
  ///
  /// If `data` is of type `Uint8List`, the notification is assumed to be a
  /// binary event and is forwarded directly over the subscriber's websocket.
  /// Otherwise, the event is sent via the JSON RPC client.
  ///
  /// If `excludedClient` is provided, the notification will be sent to all
  /// clients subscribed to `streamId` except for `excludedClient`.
  @override
  void streamNotify({
    required String streamId,
    required Object data,
    Client? excludedClient,
  }) {
    if (_historyRepositories[streamId] case final loggingRepo?) {
      if (data case final StreamEvent event) {
        loggingRepo.add(event.toJson());
      }
    }

    final streamLogger = Logger('${_logger.name} ($streamId)');
    if (streamListeners.containsKey(streamId)) {
      final listeners = streamListeners[streamId]!;
      // Don't log event string for streams known to send large amounts of
      // data.
      if (!const {
        EventStreams.kStdout,
        EventStreams.kStderr,
        EventStreams.kHeapSnapshot,
        EventStreams.kLogging,
      }.contains(streamId)) {
        final eventString = switch (data) {
          Uint8List _ => '<binary data>',
          final StreamEvent event => event.toJson().toString(),
          _ => '<unknown>',
        };
        streamLogger.info(
          'Sending event to ${listeners.length} clients: $eventString.',
        );
      }

      for (final listener in listeners) {
        if (listener == excludedClient) {
          continue;
        }
        if (data case final StreamEventBase event) {
          event.sendToClient(listener);
        } else {
          throw StateError('Unrecognized data type: ${data.runtimeType}');
        }
      }
    }
  }

  /// Notifies interested clients that a new [service] is being provided by
  /// [client].
  @override
  void sendServiceRegisteredEvent(
    Client client,
    ServiceName service,
    ServiceAlias alias,
  ) {
    final namespace = clients.keyOf(client);
    if (namespace == null) {
      return;
    }
    ServiceRegisteredEvent(
      namespace: namespace,
      service: service,
      alias: alias,
    ).send(eventStreamMethods: this, excludedClient: client);
  }

  /// Notifies interested clients that [client] is no longer providing any
  /// services.
  void _sendServiceUnregisteredEvents(Client client) {
    final namespace = clients.keyOf(client);
    if (namespace == null) {
      return;
    }
    client.logger.info('Sending $ServiceUnregisteredEvent.');
    for (final (:service, :alias) in client.services) {
      ServiceUnregisteredEvent(
        namespace: namespace,
        service: service,
        alias: alias,
      ).send(eventStreamMethods: this, excludedClient: client);
    }
  }

  /// Subscribes `client` to a stream.
  @override
  Future<void> streamListen({
    required Client client,
    required String streamId,
    required Map<String, Object?> params,
  }) async {
    assert(streamId.isNotEmpty);
    // Weakly guard stream subscriptions so concurrent `streamListen` requests
    // can execute in parallel without blocking on backend round-trips, while
    // preventing `streamCancel` (which uses a strong guard) from racing with
    // in-flight subscriptions.
    await _streamSubscriptionMutex.runGuardedWeak(() async {
      var listeners = streamListeners[streamId];
      if (listeners != null && listeners.contains(client)) {
        RpcException.streamAlreadySubscribed.throwException();
      }

      // Tell the backend to start sending events for this stream if this is the
      // first listener.
      if (listeners == null || listeners.isEmpty) {
        final pendingListen = _pendingStreamListens[streamId];
        final bool success;
        if (pendingListen != null) {
          success = await pendingListen;
        } else {
          try {
            final listenFuture = _backend.onStreamListen(
              streamId: streamId,
              params: params,
            );
            _pendingStreamListens[streamId] = listenFuture;
            success = await listenFuture;
          } finally {
            unawaited(_pendingStreamListens.remove(streamId));
          }
        }
        if (!success) {
          client.logger.warning(
            'Attempted to subscribe to an invalid stream ID: $streamId.',
          );
          RpcException.invalidParams.throwExceptionWithDetails(
            details: "streamListen: invalid 'streamId' parameter: $streamId",
          );
        }
        listeners = streamListeners.putIfAbsent(streamId, () => <Client>[]);
      }
      if (listeners.contains(client)) {
        RpcException.streamAlreadySubscribed.throwException();
      }
      listeners.add(client);
      _historyRepositories[streamId]?.sendHistoricalLogs(client);
      if (streamId == EventStreams.kService) {
        // Send all previously registered service extensions when a client
        // subscribes to the Service stream.
        for (final c in clients) {
          if (c == client) {
            continue;
          }
          final namespace = clients.keyOf(c);
          if (namespace == null) {
            continue;
          }
          for (final (:service, :alias) in c.services.toList()) {
            ServiceRegisteredEvent(
              service: service,
              namespace: namespace,
              alias: alias,
            ).sendToClient(client);
          }
        }
      }
      // Invoked last so events sent while the backend awaits are not
      // duplicated by the Service registration replay above.
      await _backend.onClientSubscribe(client, streamId, params: params);
    });
  }

  /// Unsubscribes `client` from a stream.
  @override
  Future<void> streamCancel({
    required Client client,
    required String streamId,
  }) async {
    assert(streamId.isNotEmpty);
    await _streamSubscriptionMutex.runGuarded(() async {
      final listeners = streamListeners[streamId];
      if (listeners == null || !listeners.contains(client)) {
        RpcException.streamNotSubscribed.throwException();
      }

      listeners.remove(client);
      _backend.onClientUnsubscribe(client, streamId);
      // Tell the backend to stop sending events for this stream if there's no
      // more listeners.
      if (listeners.isEmpty) {
        await _backend.onStreamCancel(streamId: streamId);
      }
    });
  }

  /// Cleanup stream subscriptions for `client` when it has disconnected.
  @override
  Future<void> onClientDisconnect(Client client) async {
    final cancelFutures = <Future<void>>[];
    for (final streamId in streamListeners.keys.toList()) {
      cancelFutures.add(() async {
        try {
          await streamCancel(client: client, streamId: streamId);
        } on json_rpc.RpcException {
          // Ignore 'stream not subscribed' errors when service is shutting
          // down.
          // ignore: avoid_catching_errors
        } on StateError {
          // Ignore state errors when service is shutting down.
        }
      }());
    }
    await Future.wait(cancelFutures);

    // Notify other service clients of service extensions that are being
    // unregistered.
    _sendServiceUnregisteredEvents(client);
  }
}
