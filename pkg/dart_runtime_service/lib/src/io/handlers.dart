// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';

import 'package:json_rpc_2/json_rpc_2.dart' as json_rpc;
import 'package:logging/logging.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_web_socket/shelf_web_socket.dart';
import 'package:sse/server/sse_handler.dart';
import 'package:stream_channel/stream_channel.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../clients.dart';
import '../dart_runtime_service.dart';
import 'dart_runtime_service_io_backend.dart';

const _kHostHeader = 'host';
const _kLoopbackIPv4Address = '127.0.0.1';
const _kLoopbackIPv6Address = '::1';
const _kJsonMimeType = 'application/json';

/// Return from a handler to indicate that the request can't be handled by the
/// current handler.
Response notHandledByHandler() => Response.notFound('');

/// Creates [Middleware] responsible for logging the result of HTTP requests.
///
/// Note: this only outputs logs when the response is sent. Connections that
/// are upgraded to web socket or SSE connections successfully won't result in
/// logs being output until the connection is closed.
Middleware requestLoggingMiddleware() {
  final logger = Logger('RequestResult');
  return logRequests(
    logger: (message, isError) {
      isError ? logger.warning(message) : logger.info(message);
    },
  );
}

/// Creates [Middleware] responsible for verifying incoming requests have an
/// [authCode] in their path.
///
/// Connections without a matching [authCode] will be rejected.
Middleware authCodeVerificationMiddleware({required String authCode}) =>
    (Handler innerHandler) => (Request request) {
      final forbidden = Response.forbidden(
        'missing or invalid authentication code',
      );
      final logger = Logger('AuthCodeMiddleware');
      final pathSegments = request.url.pathSegments;
      logger.info(
        "Validating authentication code in path: '${request.url.path}'",
      );
      if (pathSegments.isEmpty) {
        logger.info('Empty path. Forbidden.');
        return forbidden;
      }
      final clientProvidedCode = pathSegments[0];
      if (clientProvidedCode != authCode) {
        logger.info(
          "Authentication code '$clientProvidedCode' does not match "
          "'$authCode'. Forbidden.",
        );
        return forbidden;
      }
      logger.info('Authentication code validated.');
      return innerHandler(request.change(path: clientProvidedCode));
    };

/// Creates [Middleware] that rejects requests whose `Origin` (or
/// `Sec-WebSocket-Origin`) is not allowed by [isAllowedOrigin].
///
/// [boundAddress] is the IP address the server is bound to.
/// [allowedOrigins] are extra origins to accept in addition to the ones
/// [_isLoopbackOrServerAddress] accepts. Pass the origin of a web page that is
/// served from another address and connects to the service, for example a
/// DevTools page served through a reverse proxy.
///
/// Each entry must be `scheme://host` or `scheme://host:port` with an `http`
/// or `https` scheme. It does not have to use the server's port.
Middleware originCheckMiddleware({
  required DartRuntimeService frontend,
  required String boundAddress,
  Set<Uri> allowedOrigins = const <Uri>{},
}) {
  return (Handler innerHandler) => (Request request) {
    // First check the web-socket specific origin.
    var origins = request.headers['Sec-WebSocket-Origin'];
    // Fall back to the general Origin field.
    origins ??= request.headers['Origin'];
    if (origins == null) {
      // No origin sent. This is a non-browser client or a same-origin
      // request.
      return innerHandler(request);
    }

    for (final origin in origins.split(',')) {
      if (isAllowedOrigin(
        origin,
        frontend,
        boundAddress,
        allowedOrigins: allowedOrigins,
      )) {
        return innerHandler(request);
      }
    }
    return Response.forbidden('forbidden origin');
  };
}

/// Creates [Middleware] that rejects requests whose `Host` header is not
/// allowed by [_isAllowedHost].
///
/// [boundAddress] is the IP address the server is bound to.
/// [allowedExternalUris] are extra addresses to accept in addition to the ones
/// [_isLoopbackOrServerAddress] accepts. Pass each URI that clients use to
/// reach the service instead of its own address, for example the address of a
/// reverse proxy in front of the service. A request sent to one of them has
/// that URI's host and port as its `Host` header.
///
/// Each entry must be `scheme://host` or `scheme://host:port` with an `http`
/// or `https` scheme. It does not have to use the server's port.
Middleware hostCheckMiddleware({
  required DartRuntimeService frontend,
  required String boundAddress,
  Set<Uri> allowedExternalUris = const <Uri>{},
}) {
  // The `Host` header of a request sent to each of [allowedExternalUris]. Like
  // the header, [Uri.authority] has no port if it is the default port of the
  // scheme.
  final allowedHostHeaders = {
    for (final uri in allowedExternalUris) uri.authority,
  };
  return (Handler innerHandler) => (Request request) {
    final hostHeader = request.headers[_kHostHeader];
    if (hostHeader == null) {
      return Response.forbidden('missing Host header');
    }

    if (!_isAllowedHost(
      hostHeader,
      frontend,
      boundAddress,
      allowedHostHeaders,
    )) {
      return Response.forbidden('forbidden host');
    }

    return innerHandler(request);
  };
}

/// Validates if [origin] is allowed to connect to the service.
///
/// Returns `true` if [origin] passes [_isLoopbackOrServerAddress] or matches
/// the origin of an entry in [allowedOrigins].
///
/// Each entry of [allowedOrigins] must be `scheme://host` or
/// `scheme://host:port` with an `http` or `https` scheme.
bool isAllowedOrigin(
  String origin,
  DartRuntimeService frontend,
  String boundAddress, {
  Set<Uri> allowedOrigins = const <Uri>{},
}) {
  if (_isLoopbackOrServerAddress(origin, frontend, boundAddress)) {
    return true;
  }
  if (allowedOrigins.isEmpty) return false;
  final normalizedOrigin = origin.trim().toLowerCase();
  return allowedOrigins.any((uri) => uri.origin == normalizedOrigin);
}

/// Validates if the [hostHeader] value is allowed.
///
/// The [hostHeader] should be the raw value of the HTTP `Host` header,
/// which may optionally include a port (e.g., `localhost` or `localhost:8080`).
///
/// Returns `true` if [hostHeader] passes [_isLoopbackOrServerAddress] or is
/// one of [allowedHostHeaders], the `Host` header values of the additional
/// addresses the service accepts.
bool _isAllowedHost(
  String hostHeader,
  DartRuntimeService frontend,
  String boundAddress,
  Set<String> allowedHostHeaders,
) {
  // The header has no scheme. Prepend one to parse it as a [Uri].
  //
  // This does not call [isAllowedOrigin]: an origin the service accepts is
  // not a `Host` value it accepts.
  final address = 'http://$hostHeader';
  return _isLoopbackOrServerAddress(address, frontend, boundAddress) ||
      allowedHostHeaders.contains(hostHeader.trim().toLowerCase());
}

/// Validates if [address] is a loopback address or the address of the service.
///
/// [address] is an `Origin` header value, or a `Host` header value with
/// `http://` prepended.
///
/// Returns `true` if the host is localhost or loopback on any port, or if it
/// is on the server's port and its host is either the host in the service URI
/// (which may be a hostname) or [boundAddress], the IP address the server is
/// bound to.
bool _isLoopbackOrServerAddress(
  String address,
  DartRuntimeService frontend,
  String boundAddress,
) {
  Uri uri;
  try {
    uri = Uri.parse(address);
  } catch (_) {
    return false;
  }

  // Explicitly add localhost and 127.0.0.1 on any port (necessary for
  // adb port forwarding).
  if ((uri.host == 'localhost') ||
      (uri.host == _kLoopbackIPv6Address) ||
      (uri.host == _kLoopbackIPv4Address)) {
    return true;
  }

  final serverUri = frontend.uri;
  if (uri.port == serverUri.port &&
      (uri.host == serverUri.host || uri.host == boundAddress)) {
    return true;
  }

  return false;
}

/// Creates a [Handler] responsible for processing HTTP requests.
///
/// If [backend] overrides [DartRuntimeServiceIoBackend.httpHandler], the
/// backend's handler will be invoked first. Otherwise, the HTTP request is
/// treated as a JSON-RPC invocation.
Handler httpRequestHandler({required DartRuntimeServiceIoBackend backend}) =>
    (Request request) async {
      final logger = Logger('HttpRequestHandler');
      final method = request.url.pathSegments.firstOrNull ?? '';
      final params = request.url.queryParameters;
      logger.info('(${request.method}) ${request.url}');

      try {
        final backendResult = await backend.httpHandler(request);
        if (backendResult != null) {
          logger.info(
            'Returning backend provided result: ${backendResult.statusCode}',
          );
          return backendResult;
        }

        final httpClient = StreamChannelController<String>(sync: true);
        try {
          backend.frontend.addArtificialClient(
            connection: httpClient.foreign,
            name: 'HTTP request',
          );

          final jsonRpcClient = json_rpc.Client(httpClient.local);
          unawaited(jsonRpcClient.listen());
          final result = await jsonRpcClient.sendRequest(method, params);
          logger.info('HTTP result: $result');
          return Response.ok(
            json.encode({'result': result}),
            headers: {
              // We closed the connection for bad origins earlier.
              'Access-Control-Allow-Origin': '*',
              'content-type': _kJsonMimeType,
            },
          );
        } finally {
          await Future.wait([
            httpClient.foreign.sink.close(),
            httpClient.local.sink.close(),
          ]);
        }
      } on json_rpc.RpcException catch (e) {
        return Response.ok(json.encode(e.serialize(method)));
      } catch (e) {
        return Response.badRequest(body: e.toString());
      }
    };

/// Creates a [Handler] for incoming web socket connections.
Handler webSocketClientHandler({required ClientManager clientManager}) {
  final logger = Logger('WebSocketHandler');
  // Note: the WebSocketChannel type below is needed for compatibility with
  // package:shelf_web_socket v2.
  final handler = webSocketHandler((WebSocketChannel ws, _) {
    logger.info('New web socket connection. Creating $Client.');
    clientManager.addClient(connection: ws.cast<Object?>());
  });

  return (request) {
    if (!request.isWebSocketUpgradeRequest) {
      return notHandledByHandler();
    }
    if (!clientManager.acceptNewConnections) {
      logger.info(
        'New connections not accepted. Rejecting web socket connection.',
      );
      final redirectUri = clientManager.redirectUri;
      if (redirectUri != null) {
        return Response.seeOther(clientManager.redirectUri.toString());
      }
      return Response.forbidden(
        'New connections not accepted. Rejecting web socket connection.',
      );
    }
    return handler(request);
  };
}

/// Creates a [Handler] for incoming SSE connections.
Handler sseClientHandler({
  required String? authCode,
  required ClientManager clientManager,
  required bool Function(String origin) originCheck,
  required String sseHandlerPath,
}) {
  // Give connections time to reestablish before considering them closed.
  // Required to reestablish connections killed by UberProxy.
  const sseKeepAlive = Duration(seconds: 30);

  final handler = SseHandler(
    Uri.parse(['', ?authCode, sseHandlerPath].join('/')),
    keepAlive: sseKeepAlive,
    originCheck: originCheck,
  );

  final logger = Logger('SSEClientHandler');

  handler.connections.rest.listen((sseConnection) {
    logger.info('New SSE connection. Creating $Client.');
    clientManager.addClient(connection: sseConnection);
  });

  return (request) {
    if (!clientManager.acceptNewConnections && request.isSSEConnectionRequest) {
      logger.info('New connections not accepted. Rejecting SSE connection.');
      final redirectUri = clientManager.redirectUri;
      if (redirectUri != null) {
        return Response.seeOther(clientManager.redirectUri.toString());
      }
      return Response.forbidden(
        'New connections not accepted. Rejecting SSE connection.',
      );
    }

    return handler.handler(request);
  };
}

/// Adds checks for specific headers to determine if a [Request] is attempting
/// to establish a web socket or SSE connection.
extension on Request {
  bool get isWebSocketUpgradeRequest =>
      headers.containsKey('Sec-WebSocket-Key');

  bool get isSSEConnectionRequest =>
      headers['accept'] == 'text/event-stream' && method == 'GET';
}
