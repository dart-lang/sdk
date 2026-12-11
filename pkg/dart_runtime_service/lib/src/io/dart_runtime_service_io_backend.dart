// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:io';

import 'package:logging/logging.dart';
import 'package:shelf/shelf.dart' as shelf;
import 'package:shelf/shelf_io.dart' as io;

import '../dart_runtime_service.dart';
import '../dart_runtime_service_backend.dart';
import '../dart_runtime_service_options.dart';
import '../exceptions.dart';
import '../isolate_manager.dart';
import 'handlers.dart';

/// Signature for a custom HTTP request handler that may return `null` to
/// fall through to the default handler cascade.
typedef OptionalHandler = FutureOr<shelf.Response?> Function(shelf.Request);

const _xFrameOptionsHeader = 'x-frame-options';
const _sameOriginHeaderValue = 'SAMEORIGIN';

FutureOr<shelf.Response?> _defaultHttpHandler(shelf.Request _) => null;

/// Mixin for [DartRuntimeServiceBackend] implementations running on `dart:io`
/// that bind a local `package:shelf/shelf_io.dart` [HttpServer] and log to
/// [stderr].
mixin DartRuntimeServiceIoBackend<IM extends IsolateManager>
    on DartRuntimeServiceBackend<IM> {
  HttpServer? _server;

  /// A custom handler for handling HTTP requests.
  ///
  /// This handler is invoked before attempting to execute the HTTP request as
  /// an RPC invocation or performing a redirection to a developer tool (e.g.,
  /// DevTools). Returning null from the handler indicates that the request was
  /// not handled by the custom handler.
  OptionalHandler get httpHandler => _defaultHttpHandler;

  @override
  void writeLogRecord(LogRecord record) {
    stderr.writeln(record);
  }

  @override
  Future<Uri?> startServer({
    required DartRuntimeServiceOptions config,
    required Logger logger,
  }) async {
    if (!config.disableOriginCheck) {
      // Checked here, not in [_handlers]. An error thrown inside the
      // [runZonedGuarded] call below never reaches the caller of
      // [startServer].
      _checkHttpOrigins(config.allowedExternalUris, 'allowedExternalUris');
      _checkHttpOrigins(config.allowedOrigins, 'allowedOrigins');
    }
    final hostStr = config.host ?? InternetAddress.loopbackIPv4.host;
    var parsedHost = InternetAddress.tryParse(hostStr);
    final boundByName = parsedHost == null;
    if (parsedHost == null) {
      final addresses = await InternetAddress.lookup(hostStr);
      parsedHost = addresses.firstWhere(
        (a) => a.type == InternetAddressType.IPv4,
        orElse: () => addresses.first,
      );
    }
    final host = parsedHost;
    // When the host was given as a name rather than an IP literal, report that
    // name in the service URI so tools that rewrite URIs based on the hostname
    // (e.g. proxy encoders) can recognize it. Loopback names such as
    // `localhost` are reported as the bound IP instead, like legacy DDS did:
    // clients may resolve `localhost` to a different loopback address than the
    // one bound here (e.g. `::1` instead of `127.0.0.1`) and send the auth code
    // to whatever is listening there.
    final reportedHost = boundByName && !host.isLoopback
        ? hostStr
        : host.address;

    logger.info('Starting the Dart Runtime Service.');
    String? errorMessage;
    var port = config.port;
    Future<HttpServer?> start() async {
      try {
        logger.info('Attempting to bind to ${host.address}:$port');
        final handlers = _handlers(
          config: config,
          logger: logger,
          boundAddress: host.address,
        );
        return await io.serve(handlers, host, port);
      } on SocketException catch (e) {
        if (config.enableServicePortFallback && port != 0) {
          logger.info(
            'Port $port is already in use. Retrying with a random port.',
          );
          port = 0;
          return await start();
        }
        var msg = e.message;
        if (e.osError != null) {
          msg += ' (${e.osError!.message})';
        }
        msg += ': ${e.address?.host}:${e.port}';
        errorMessage = msg;
        return null;
      }
    }

    final server = await runZonedGuarded(start, (e, st) {
      logger.warning('Asynchronous error: $e\n$st');
    });

    if (server == null) {
      final message =
          'Failed to start server: ${errorMessage ?? 'Unknown error'}';
      logger.warning(message);
      throw DartRuntimeServiceFailedToStartException(
        message: errorMessage ?? 'Unknown error',
      );
    }

    _server = server;
    // Allow DevTools (served or redirected by the HTTP server) to be embedded
    // in IDE iframes.
    server.defaultResponseHeaders.remove(
      _xFrameOptionsHeader,
      _sameOriginHeaderValue,
    );
    return Uri(
      scheme: 'ws',
      host: reportedHost,
      port: server.port,
      path: frontend.authCode != null ? '/${frontend.authCode}' : '',
    );
  }

  @override
  Future<void> shutdownServer() async {
    final server = _server;
    _server = null;
    await server?.close(force: true);
  }

  shelf.Handler _handlers({
    required DartRuntimeServiceOptions config,
    required Logger logger,
    required String boundAddress,
  }) {
    logger.info('Building Shelf handlers.');
    final DartRuntimeService(:authCode, :clientManager) = frontend;
    var pipeline = const shelf.Pipeline();
    if (config.enableLogging) {
      pipeline = pipeline.addMiddleware(requestLoggingMiddleware());
    }
    if (!config.disableAuthCodes) {
      logger.info(
        'Authentication codes are enabled. Adding authentication '
        'code verification handler.',
      );
      pipeline = pipeline.addMiddleware(
        authCodeVerificationMiddleware(authCode: authCode!),
      );
    }

    if (!config.disableOriginCheck) {
      logger.info('Origin and Host checks are enabled.');
      pipeline = pipeline.addMiddleware(
        hostCheckMiddleware(
          frontend: frontend,
          boundAddress: boundAddress,
          allowedExternalUris: config.allowedExternalUris,
        ),
      );
      pipeline = pipeline.addMiddleware(
        originCheckMiddleware(
          frontend: frontend,
          boundAddress: boundAddress,
          allowedOrigins: config.allowedOrigins,
        ),
      );
    }

    var handlerCascade = shelf.Cascade();
    if (config.sseHandlerPath != null) {
      logger.info(
        'SSE connections are enabled. Adding SSE handler listening '
        'at ${config.sseHandlerPath}.',
      );
      handlerCascade = handlerCascade.add(
        sseClientHandler(
          authCode: authCode,
          clientManager: clientManager,
          originCheck: config.disableOriginCheck
              ? (_) => true
              : (origin) => isAllowedOrigin(
                  origin,
                  frontend,
                  boundAddress,
                  allowedOrigins: config.allowedOrigins,
                ),
          sseHandlerPath: config.sseHandlerPath!,
        ),
      );
    }

    logger.info(
      'Web socket connections are enabled. Adding web socket handler.',
    );
    handlerCascade = handlerCascade.add(
      webSocketClientHandler(clientManager: clientManager),
    );

    logger.info('HTTP requests are accepted. Adding HTTP request handler.');
    handlerCascade = handlerCascade.add(httpRequestHandler(backend: this));

    logger.info('Shelf handlers generated.');
    return pipeline.addHandler(handlerCascade.handler);
  }
}

/// Throws an [ArgumentError] if an entry of [uris] does not satisfy
/// [DartRuntimeServiceOptions.isHttpOrigin].
///
/// [name] is the name of the option that holds [uris].
void _checkHttpOrigins(Set<Uri> uris, String name) {
  for (final uri in uris) {
    if (!DartRuntimeServiceOptions.isHttpOrigin(uri)) {
      throw ArgumentError.value(uri, name, 'Expected http(s)://host[:port]');
    }
  }
}
