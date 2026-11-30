// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:collection';
import 'dart:io';
import 'dart:typed_data';

import 'package:dart_runtime_service/dart_runtime_service_io.dart';
import 'package:dds/dds.dart' show DartDevelopmentServiceException;
import 'package:devtools_shared/devtools_extensions_io.dart';
import 'package:devtools_shared/devtools_shared.dart' show DtdInfo;
import 'package:dtd/dtd.dart';
import 'package:json_rpc_2/json_rpc_2.dart' as json_rpc;
import 'package:logging/logging.dart';
import 'package:meta/meta.dart';
import 'package:path/path.dart' as path;
import 'package:shelf/shelf.dart' as shelf;
import 'package:shelf_proxy/shelf_proxy.dart';
import 'package:vm_service/vm_service.dart' as vm;
import 'package:web_socket_channel/web_socket_channel.dart';

import 'dap_handler.dart';
import 'dds_client.dart';
import 'dds_expression_evaluator.dart';
import 'dds_isolate_manager.dart';
import 'dds_rpcs.dart';
import 'dds_stream_manager.dart';
import 'rpc_extensions.dart';

/// A function that converts a package or custom scheme [uri] to a local file
/// path, or returns `null` if the URI cannot be resolved locally.
typedef UriConverter = String? Function(String uri);

final _logger = Logger('DartRuntimeServiceDdsBackend');

/// A [DartRuntimeServiceBackend] implementation that provides the Dart
/// Development Service (DDS) for a remote VM Service.
class DartRuntimeServiceDdsBackend
    extends DartRuntimeServiceBackend<DdsIsolateManager>
    with DartRuntimeServiceIoBackend {
  /// Creates a new [DartRuntimeServiceDdsBackend] connecting to the VM
  /// Service at [remoteVmServiceUri].
  DartRuntimeServiceDdsBackend(
    this.remoteVmServiceUri, {
    required super.frontend,
    this.appName,
    this.customDevToolsPath,
    this.devtoolsServerAddress,
    this.serveDevTools = false,
    this.uriConverter,
  });

  /// The [Uri] of the target VM Service.
  final Uri remoteVmServiceUri;

  /// The path segment for SSE connections handled by DDS.
  static const kSseHandlerPath = r'$debugHandler';

  /// The path segment for DevTools requests (e.g., 'devtools').
  static const _devtoolsPath = 'devtools';

  /// The JSON key used to encode a DDS instance URI.
  @internal
  static const ddsUriKey = 'ddsUri';

  static const _uriQueryParameter = 'uri';
  static const _wsPathSegment = 'ws';

  /// Whether DDS provides DevTools, either by serving static assets directly
  /// or, if [devtoolsServerAddress] is set, by redirecting to that server.
  final bool serveDevTools;

  /// The address of an existing DevTools server to redirect to.
  ///
  /// Ignored unless [serveDevTools] is `true`.
  final Uri? devtoolsServerAddress;

  /// A custom path to DevTools assets, overriding the default SDK location.
  final Uri? customDevToolsPath;

  /// The application name to register with DTD.
  final String? appName;

  /// A converter used to resolve package and custom scheme URIs to local file
  /// paths.
  final UriConverter? uriConverter;

  HostedDtdInfo? _hostedDartToolingDaemon;
  DtdInfo? get hostedDartToolingDaemon => _hostedDartToolingDaemon;

  late final shelf.Handler _httpHandler;

  late final DdsIsolateManager _isolateManager;
  DdsStreamManager? _streamManager;
  WebSocketChannel? _webSocketChannel;
  vm.VmService? _vmServiceClient;
  late final DdsRpcHandlers _rpcHandlers;
  late final dapHandler = DapHandler(backend: this);
  bool _shuttingDown = false;

  @override
  DdsIsolateManager get isolateManager => _isolateManager;

  DdsStreamManager get streamManager => _streamManager!;

  @override
  ExpressionEvaluator? get expressionEvaluator => _expressionEvaluator;
  late final DdsExpressionEvaluator _expressionEvaluator;

  @override
  Set<String> get historyStreams => DdsStreamManager.loggingRepositoryStreams;

  vm.VmService get vmServiceClient => _vmServiceClient!;

  @override
  shelf.Handler get httpHandler => _httpHandler;

  @override
  ClientManager<DartRuntimeServiceDdsBackend> clientManagerBuilder() {
    return DdsClientManager(
      backend: this,
      eventStreamMethods: frontend.eventStreams,
    );
  }

  /// The URI of the DevTools instance (hosted by DDS or redirected to
  /// [devtoolsServerAddress]), or `null` if [serveDevTools] is `false`.
  Uri? get devToolsUri {
    if (!serveDevTools) {
      return null;
    }
    final Uri baseUri;
    if (devtoolsServerAddress case final address?) {
      baseUri = address;
    } else {
      final frontendUri = frontend.uri;
      final pathSegments = [
        ...frontendUri.pathSegments.where((e) => e.isNotEmpty),
        _devtoolsPath,
        '',
      ];
      baseUri = frontendUri.replace(
        scheme: frontendUri.isScheme('wss') ? 'https' : 'http',
        pathSegments: pathSegments,
      );
    }
    return _buildDevToolsUri(baseUri);
  }

  Uri _ddsWsUri() => _convertToWebSocketUri(frontend.uri);

  Uri _buildDevToolsUri(
    Uri baseUri, {
    Map<String, String> queryParameters = const <String, String>{},
  }) {
    final ddsWsUri = _ddsWsUri();
    final mergedQueryParameters = <String, String>{
      ...baseUri.queryParameters,
      ...queryParameters,
      _uriQueryParameter: ddsWsUri.toString(),
    };
    if (mergedQueryParameters.length == 1) {
      // Use `query` rather than `queryParameters` when `uri` is the only
      // parameter to avoid percent-encoding `:` and `/` in the WebSocket URI.
      return baseUri.replace(query: '$_uriQueryParameter=$ddsWsUri');
    }
    return baseUri.replace(queryParameters: mergedQueryParameters);
  }

  @override
  Future<void> initialize() async {
    // 1. Setup fallback proxy handler to forward unmatched requests to the
    // target VM service.
    final notFoundHandler = proxyHandler(remoteVmServiceUri);

    final appRoot = frontend.authCode != null
        ? '/${frontend.authCode}/$_devtoolsPath/'
        : '/$_devtoolsPath/';

    // 2. Start the Dart Tooling Daemon (DTD) if DevTools is enabled.
    if (serveDevTools) {
      _hostedDartToolingDaemon = await startDtd(
        machineMode: false,
        printDtdUri: false,
      );
    }

    // 3. Configure DevTools HTTP routing: either serve static assets if hosted,
    // or redirect to an external DevTools server if provided.
    if (serveDevTools && devtoolsServerAddress == null) {
      final buildDir = (customDevToolsPath ?? _getDevToolsAssetPath())
          .toFilePath();
      _httpHandler = await defaultHandler(
        devtoolsExtensionsManager: ExtensionsManager(),
        appRoot: appRoot,
        buildDir: buildDir,
        disableServiceOriginCheck: frontend.config.disableOriginCheck,
        dtd: _hostedDartToolingDaemon,
        enableLogging: frontend.config.enableLogging,
        notFoundHandler: notFoundHandler,
        serviceUriGetter: () => frontend.isServerRunning ? frontend.uri : null,
      );
    } else {
      _httpHandler = (shelf.Request request) {
        final pathSegments = request.url.pathSegments;
        if (pathSegments.isEmpty || pathSegments.first != _devtoolsPath) {
          return notFoundHandler(request);
        }

        final redirectUri = serveDevTools ? devtoolsServerAddress : null;
        if (redirectUri == null) {
          return shelf.Response.notFound(
            'No DevTools instance is registered with the Dart Development '
            'Service (DDS).',
          );
        }

        // Redirect to the external DevTools server.
        return shelf.Response.seeOther(
          _buildDevToolsUri(
            redirectUri,
            queryParameters: request.requestedUri.queryParameters,
          ),
        );
      };
    }

    try {
      // 4. Connect to the target VM Service WebSocket and initialize isolate
      // state.
      final wsUri = _convertToWebSocketUri(remoteVmServiceUri);
      final webSocketChannel = WebSocketChannel.connect(wsUri);
      try {
        await webSocketChannel.ready;
      } on WebSocketChannelException catch (e) {
        throw DartDevelopmentServiceException.connectionIssue('$e');
      }
      _webSocketChannel = webSocketChannel;

      var connectionClosed = false;
      final stringStreamController = StreamController<String>();
      webSocketChannel.stream.listen(
        (Object? data) {
          switch (data) {
            case final String text:
              stringStreamController.add(text);
            case final Uint8List binaryData:
              try {
                final binaryEvent = BinaryStreamEvent.fromData(binaryData);
                frontend.eventStreams.streamNotify(
                  data: binaryEvent,
                  streamId: binaryEvent.streamId,
                );
              } catch (e, st) {
                _logger.warning(
                  'Failed to handle binary event from target VM',
                  e,
                  st,
                );
              }
          }
        },
        onError: stringStreamController.addError,
        onDone: () {
          connectionClosed = true;
          unawaited(stringStreamController.close());
        },
      );

      final vmServiceClient = vm.VmService(
        stringStreamController.stream,
        (String message) => webSocketChannel.sink.add(message),
        disposeHandler: () async {
          await webSocketChannel.sink.close();
        },
      );
      _vmServiceClient = vmServiceClient;

      var initializationComplete = false;
      DartDevelopmentServiceException? startupError;
      unawaited(
        vmServiceClient.onDone.then((_) {
          if (initializationComplete && !_shuttingDown) {
            frontend.shutdown();
          } else if (!initializationComplete) {
            startupError ??= DartDevelopmentServiceException.failedToStart();
          }
        }),
      );

      _isolateManager = DdsIsolateManager(vmServiceClient: vmServiceClient);

      final streamManager = DdsStreamManager(backend: this);
      _streamManager = streamManager;

      _expressionEvaluator = DdsExpressionEvaluator(
        backend: this,
        clients: frontend.clients,
      );

      _rpcHandlers = DdsRpcHandlers(this);

      // 5. Initialize DDS core streams and logging repositories.
      await streamManager.initialize();
      await _isolateManager.initializeIsolates();
      if (connectionClosed) {
        startupError ??= DartDevelopmentServiceException.failedToStart();
      }

      if (startupError != null) {
        throw startupError!;
      }
      initializationComplete = true;
    } catch (_) {
      await shutdown();
      rethrow;
    }
  }

  @override
  Future<void> onServiceReady(DartRuntimeService service) async {}

  @override
  Future<void> shutdown() async {
    _shuttingDown = true;
    await _hostedDartToolingDaemon?.shutdown();
    _hostedDartToolingDaemon = null;
    await _streamManager?.shutdown();
    _streamManager = null;
    await _vmServiceClient?.dispose();
    _vmServiceClient = null;
    await _webSocketChannel?.sink.close();
    _webSocketChannel = null;
  }

  @override
  Future<void> clearState() async {}

  @override
  Future<void> onServerStarted() async {
    try {
      await vmServiceClient.yieldControlToDds(uri: frontend.httpUri);
    } on vm.RPCError catch (e, st) {
      _logger.severe('Failed to yield control to DDS', e, st);
      await shutdown();
      if (e.code != vm.RPCErrorKind.kFeatureDisabled.code) {
        throw DartDevelopmentServiceException.failedToStart('$e');
      }
      var message = e.toString();
      final data = e.data;
      Uri? ddsUri;
      if (data != null) {
        message += ' data: $data';
        if (data[ddsUriKey] case final String uri) {
          ddsUri = Uri.tryParse(uri);
        }
      }
      throw DartDevelopmentServiceException.existingDdsInstance(
        message,
        ddsUri: ddsUri,
      );
    }

    final hostedDtd = _hostedDartToolingDaemon;
    final secret = hostedDtd?.secret;
    if (hostedDtd != null && secret != null) {
      DartToolingDaemon? dtdClient;
      try {
        dtdClient = await DartToolingDaemon.connect(hostedDtd.localUri);
        await dtdClient.registerVmService(
          uri: _ddsWsUri().toString(),
          secret: secret,
          name: appName,
        );
      } catch (e, st) {
        _logger.warning('Failed to register VM Service to DTD: $e', e, st);
      } finally {
        await dtdClient?.close();
      }
    }
  }

  @override
  Future<void> onServerShutdown() async {}

  @override
  Future<void> onClientSubscribe(
    Client client,
    String streamId, {
    Map<String, Object?> params = const <String, Object?>{},
  }) => streamManager.onClientSubscribe(client, streamId, params: params);

  @override
  Future<bool> onStreamListen({
    required Map<String, Object?> params,
    required String streamId,
  }) => streamManager.onStreamListen(params: params, streamId: streamId);

  @override
  Future<void> onStreamCancel({required String streamId}) =>
      streamManager.onStreamCancel(streamId: streamId);

  Uri _convertToWebSocketUri(Uri uri) {
    final scheme = switch (uri.scheme) {
      'http' => 'ws',
      'https' => 'wss',
      final other => other,
    };
    final pathSegments = [
      for (final segment in uri.pathSegments)
        if (segment.isNotEmpty) segment,
    ];
    if (pathSegments.lastOrNull != _wsPathSegment) {
      pathSegments.add(_wsPathSegment);
    }
    return uri.replace(scheme: scheme, pathSegments: pathSegments);
  }

  /// Returns the fallback location of DevTools static assets bundled in the
  /// Dart SDK when [customDevToolsPath] is not specified.
  Uri _getDevToolsAssetPath() {
    final dartDir = File(Platform.resolvedExecutable).parent.path;
    final fullSdk = dartDir.endsWith('bin');
    return Uri.file(
      fullSdk
          ? path.absolute(dartDir, 'resources', _devtoolsPath)
          : path.absolute(dartDir, _devtoolsPath),
    );
  }

  @override
  UnmodifiableListView<ServiceRpcHandler> get rpcs => _rpcHandlers.rpcs;

  @override
  UnmodifiableListView<RpcHandlerWithParameters> get fallbacks =>
      UnmodifiableListView([forwardToRemoteVmService]);

  Future<RpcResponse> forwardToRemoteVmService(json_rpc.Parameters params) {
    return callVmService(
      params.method,
      args: params.value == null ? null : params.asMap.cast<String, Object?>(),
    );
  }

  Future<RpcResponse> callVmService(
    String method, {
    Map<String, Object?>? args,
  }) async {
    try {
      final response = await vmServiceClient.callMethod(method, args: args);
      // Return the untouched raw JSON map (`response.json!`) rather than
      // `response.toJson()`. `package:vm_service` model `toJson()` methods
      // strip VM-private fields (such as `_heaps`, `_profiler`, and `_Zone`),
      // omit nested `@Instance` (`kind: 'Null'`) fields that
      // `createServiceObject` converts to `null`, and overwrite custom `type`
      // values with `'Response'`.
      return response.json!;
    } on vm.SentinelException catch (e) {
      return e.sentinel.json!;
    } on vm.RPCError catch (e) {
      throw json_rpc.RpcException(e.code, e.message, data: e.data);
    }
  }
}
