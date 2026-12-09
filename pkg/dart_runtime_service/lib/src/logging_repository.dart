// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:json_rpc_2/json_rpc_2.dart' as json_rpc;

import 'clients.dart';
import 'event_streams.dart';
import 'ring_buffer.dart';

/// [LoggingRepository] is used to store historical log messages for a stream.
///
/// Clients which connect to a service and subscribe to a stream with an
/// associated [LoggingRepository] will be sent all messages contained within
/// this repository upon initial subscription.
class LoggingRepository extends RingBuffer<Map<String, Object?>> {
  LoggingRepository([super.logHistoryLength = _kDefaultLogHistoryLength]);

  static const _kDefaultLogHistoryLength = 10_000;
  static const _kMaxLogBufferSize = 100_000;

  // Tracks clients that have received historical logs for this repository
  // without retaining strong references to disconnected clients.
  final _sentHistoricLogsClients = Expando<bool>();

  void sendHistoricalLogs(Client client) {
    // Only send historical log messages when the client first subscribes to
    // the stream.
    if (_sentHistoricLogsClients[client] ?? false) {
      return;
    }
    _sentHistoricLogsClients[client] = true;
    for (final log in this()) {
      client.sendNotification(
        method: EventStreamManager.kStreamNotify,
        parameters: log,
      );
    }
  }

  @override
  void resize(int size) {
    if (size < 0) {
      throw json_rpc.RpcException.invalidParams(
        "'size' must be greater or equal to zero",
      );
    }
    if (size > _kMaxLogBufferSize) {
      throw json_rpc.RpcException.invalidParams(
        "'size' must be less than $_kMaxLogBufferSize",
      );
    }
    super.resize(size);
  }
}
