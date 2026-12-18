// Copyright (c) 2026, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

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
/// [isAllowedOriginHeader] accepts. Pass the origin of a web page that is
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

    // hostCheckMiddleware validates the Host header before this middleware
    // runs.
    final hostHeader = request.headers[_kHostHeader];
    for (final origin in origins.split(',')) {
      if (isAllowedOrigin(
        origin,
        frontend,
        boundAddress,
        allowedOrigins: allowedOrigins,
        hostHeader: hostHeader,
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
/// [isAllowedHostHeader] accepts. Pass each URI that clients use to reach the
/// service instead of its own address, for example the address of a reverse
/// proxy in front of the service. A request sent to one of them has that URI's
/// host and port as its `Host` header.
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

bool _isWildcardHost(String host) {
  final address = InternetAddress.tryParse(host);
  return address == InternetAddress.anyIPv4 ||
      address == InternetAddress.anyIPv6;
}

bool _matchesAllowedUris(Uri uri, List<Uri> allowedUris) {
  final host = uri.host;
  // Explicitly add localhost and 127.0.0.1 on any port (necessary for
  // adb port forwarding).
  if (host == 'localhost' ||
      host == _kLoopbackIPv6Address ||
      host == _kLoopbackIPv4Address) {
    return true;
  }
  return allowedUris.any(
    (allowedUri) => uri.port == allowedUri.port && host == allowedUri.host,
  );
}

bool _matchesWildcardPort(int port, List<Uri> allowedUris) => allowedUris.any(
  (allowedUri) => port == allowedUri.port && _isWildcardHost(allowedUri.host),
);

/// Validates if [origin] is allowed for the given [allowedUris].
///
/// When bound to a wildcard address (`0.0.0.0` or `::`), an IP-literal origin
/// on the server's port is allowed only when it matches [hostHeader].
bool isAllowedOriginHeader(
  String origin, {
  required List<Uri> allowedUris,
  String? hostHeader,
}) {
  final uri = Uri.tryParse(origin);
  if (uri == null) return false;
  if (_matchesAllowedUris(uri, allowedUris)) return true;
  if (hostHeader == null) return false;
  final hostUri = Uri.tryParse('http://$hostHeader');
  return hostUri != null &&
      uri.host == hostUri.host &&
      uri.port == hostUri.port &&
      isAllowedHostHeader(hostHeader, allowedUris: allowedUris);
}

/// Validates if [hostHeader] is allowed for the given [allowedUris].
///
/// When bound to a wildcard address (`0.0.0.0` or `::`), numeric IP literals on
/// the server's port are allowed.
bool isAllowedHostHeader(String hostHeader, {required List<Uri> allowedUris}) {
  final uri = Uri.tryParse('http://$hostHeader');
  if (uri == null) return false;
  return _matchesAllowedUris(uri, allowedUris) ||
      (InternetAddress.tryParse(uri.host) != null &&
          _matchesWildcardPort(uri.port, allowedUris));
}

List<Uri> _allowedUris(DartRuntimeService frontend, String boundAddress) {
  final serverUri = frontend.uri;
  return <Uri>[serverUri, Uri(host: boundAddress, port: serverUri.port)];
}

/// Validates if [origin] is allowed to connect to the service.
///
/// Returns `true` if [origin] passes [isAllowedOriginHeader] or matches the
/// origin of an entry in [allowedOrigins].
///
/// Each entry of [allowedOrigins] must be `scheme://host` or
/// `scheme://host:port` with an `http` or `https` scheme.
bool isAllowedOrigin(
  String origin,
  DartRuntimeService frontend,
  String boundAddress, {
  Set<Uri> allowedOrigins = const <Uri>{},
  String? hostHeader,
}) {
  if (isAllowedOriginHeader(
    origin,
    allowedUris: _allowedUris(frontend, boundAddress),
    hostHeader: hostHeader,
  )) {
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
/// Returns `true` if [hostHeader] passes [isAllowedHostHeader] or is one of
/// [allowedHostHeaders], the `Host` header values of the additional addresses
/// the service accepts.
bool _isAllowedHost(
  String hostHeader,
  DartRuntimeService frontend,
  String boundAddress,
  Set<String> allowedHostHeaders,
) {
  // This does not call [isAllowedOrigin]: an origin the service accepts is
  // not a `Host` value it accepts.
  return isAllowedHostHeader(
        hostHeader,
        allowedUris: _allowedUris(frontend, boundAddress),
      ) ||
      allowedHostHeaders.contains(hostHeader.trim().toLowerCase());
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
