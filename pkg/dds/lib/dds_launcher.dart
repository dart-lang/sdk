// Copyright (c) 2024, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as path;

import 'dds.dart';

/// Spawns a Dart Development Service instance which will communicate with a
/// VM service. Requires the target VM service to have no other connected
/// clients.
///
/// [remoteVmServiceUri] is the address of the VM service that this
/// development service will communicate with.
///
/// If provided, [serviceUri] will determine the address and port of the
/// spawned Dart Development Service.
///
/// [enableAuthCodes] controls whether or not an authentication code must
/// be provided by clients when communicating with this instance of
/// DDS. Authentication codes take the form of a base64
/// encoded string provided as the first element of the DDS path and is meant
/// to make it more difficult for unintended clients to connect to this
/// service. Authentication codes are enabled by default.
///
/// If [serveDevTools] is enabled, DDS will serve a DevTools instance and act
/// as a DevTools Server. If not specified, [devToolsServerAddress] is ignored.
///
/// If provided, DDS will redirect DevTools requests to an existing DevTools
/// server hosted at [devToolsServerAddress]. Ignored if [serveDevTools] is not
/// true.
///
/// If [enableServicePortFallback] is enabled, DDS will attempt to bind to any
/// available port if the specified port is unavailable.
///
/// [cachedUserTags] is deprecated and supplying an argument to it will cause no
/// effect.
///
/// If provided, [dartExecutable] is the path to the 'dart' executable that
/// should be used to spawn the DDS instance. By default, `Platform.executable`
/// is used.
///
/// If provided, [google3WorkspaceRoot] sets the workspace root used for
/// resolving google3 URIs.
///
/// If [disableServiceOriginCheck] is enabled, DDS will accept WebSocket
/// connections from any origin.
///
/// If provided, [appName] is a short user focused description of the
/// application, used to help identify it.
///
/// Use [allowedExternalUris] and [allowedOrigins] when clients reach DDS
/// through a reverse proxy:
///
/// - [allowedExternalUris]: the URIs clients use to reach DDS instead of its
///   own address, for example the proxy's address for DDS.
/// - [allowedOrigins]: the origin of each web page that connects to DDS, such
///   as DevTools.
///
/// Each entry is `http(s)://host` or `http(s)://host:port`. DDS fails to start
/// if an entry has another form.
class DartDevelopmentServiceLauncher {
  static const _vmServiceUriOption = 'vm-service-uri';
  static const _bindAddressOption = 'bind-address';
  static const _bindPortOption = 'bind-port';
  static const _disableServiceAuthCodesFlag = 'disable-service-auth-codes';
  static const _disableServiceOriginCheckFlag = 'disable-service-origin-check';
  static const _allowedExternalUriOption = 'allowed-external-uri';
  static const _allowedOriginOption = 'allowed-origin';
  static const _serveDevToolsFlag = 'serve-devtools';
  static const _devToolsServerAddressOption = 'devtools-server-address';
  static const _enableServicePortFallbackFlag = 'enable-service-port-fallback';
  static const _google3WorkspaceRootOption = 'google3-workspace-root';
  static const _appNameOption = 'app-name';
  static const _sseHandlerPath = r'$debugHandler';

  static Future<DartDevelopmentServiceLauncher> start({
    required Uri remoteVmServiceUri,
    String? appName,
    Uri? serviceUri,
    bool enableAuthCodes = true,
    bool serveDevTools = false,
    Uri? devToolsServerAddress,
    bool enableServicePortFallback = false,
    List<String> cachedUserTags = const <String>[],
    String? dartExecutable,
    String? google3WorkspaceRoot,
    bool disableServiceOriginCheck = false,
    Set<Uri> allowedExternalUris = const <Uri>{},
    Set<Uri> allowedOrigins = const <Uri>{},
  }) async {
    var args = <String>[
      '--$_vmServiceUriOption=$remoteVmServiceUri',
      if (serviceUri != null) ...<String>[
        '--$_bindAddressOption=${serviceUri.host}',
        '--$_bindPortOption=${serviceUri.port}',
      ],
      if (!enableAuthCodes) '--$_disableServiceAuthCodesFlag',
      if (disableServiceOriginCheck) '--$_disableServiceOriginCheckFlag',
      for (final uri in allowedExternalUris)
        '--$_allowedExternalUriOption=$uri',
      for (final origin in allowedOrigins) '--$_allowedOriginOption=$origin',
      if (serveDevTools) '--$_serveDevToolsFlag',
      if (devToolsServerAddress != null)
        '--$_devToolsServerAddressOption=$devToolsServerAddress',
      if (enableServicePortFallback) '--$_enableServicePortFallbackFlag',
      if (google3WorkspaceRoot != null)
        '--$_google3WorkspaceRootOption=$google3WorkspaceRoot',
      if (appName != null) '--$_appNameOption=$appName',
    ];
    late String executable;
    if (dartExecutable == null) {
      // If a dart executable is not specified and we are able to locate
      // the 'dartaotruntime' executable and the AOT snapshot for dds
      // then invoke it directly as it would avoid the additional hop
      // of going through the dart CLI process to invoke dds.
      executable = Platform.executable;
      var sdkPath =
          path.absolute(path.dirname(path.dirname(executable)), 'bin');
      var snapshotsDir = path.join(sdkPath, 'snapshots');
      final type = FileSystemEntity.typeSync(snapshotsDir);
      if (type != FileSystemEntityType.directory &&
          type != FileSystemEntityType.link) {
        // This is the less common case where the user is in
        // the checked out Dart SDK, and is executing `dart` via:
        // ./out/ReleaseX64/dart ... or in google3.
        sdkPath = path.absolute(path.dirname(executable));
        snapshotsDir = sdkPath;
      }
      final dartAotRuntime = path.absolute(sdkPath,
          Platform.isWindows ? 'dartaotruntime.exe' : 'dartaotruntime');
      final ddsAotSnapshot =
          path.absolute(snapshotsDir, 'dds_aot.dart.snapshot');
      if (File(dartAotRuntime).existsSync() &&
          File(ddsAotSnapshot).existsSync()) {
        executable = dartAotRuntime;
        args = [ddsAotSnapshot, ...args];
      } else {
        args = ['development-service', ...args];
      }
    } else {
      executable = dartExecutable;
      args = ['development-service', ...args];
    }
    final process = await Process.start(
      executable,
      args,
      mode: ProcessStartMode.detachedWithStdio,
    );
    final exitCompleter = Completer<void>();
    // We must drain stdout to prevent the process from deadlocking if the
    // OS pipe buffer fills up.
    process.stdout.listen(
      (_) {},
      onDone: () => exitCompleter.complete(),
      onError: (_) => exitCompleter.complete(),
    );
    final completer = Completer<DartDevelopmentServiceLauncher>();
    final stderrBuffer = StringBuffer();
    late StreamSubscription<Object?> stderrSub;
    stderrSub = process.stderr
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen((String line) {
      if (line.isEmpty) return;
      stderrBuffer.writeln(line);
      Object? result;
      try {
        result = json.decode(line);
      } on FormatException {
        // Not a JSON message (e.g. process error or startup log).
        return;
      }
      if (result
          case {
            'state': 'started',
            'ddsUri': final String ddsUriStr,
          }) {
        final ddsUri = Uri.parse(ddsUriStr);
        final devToolsUri = switch (result['devToolsUri']) {
          final String s => Uri.parse(s),
          _ => null,
        };
        final dtdUri = switch (result['dtd']) {
          {'uri': final String s} => Uri.parse(s),
          _ => null,
        };

        final launcher = DartDevelopmentServiceLauncher._(
          appName: appName,
          devToolsUri: devToolsUri,
          dtdUri: dtdUri,
          exitCompleter: exitCompleter,
          process: process,
          uri: ddsUri,
        );
        completer.complete(launcher);
      } else if (result
          case {
            'state': 'error',
            'error': final String error,
          }) {
        final exceptionDetails =
            result['ddsExceptionDetails'] as Map<String, Object?>?;
        completer.completeError(
          exceptionDetails != null
              ? DartDevelopmentServiceException.fromJson(exceptionDetails)
              : StateError(error),
        );
      } else {
        throw StateError('Unexpected result from DDS: $result');
      }
      // Drain stderr to prevent process from blocking.
      stderrSub.onData((_) {});
    }, onError: (Object error, StackTrace stackTrace) {
      if (!completer.isCompleted) {
        final errorDetails = stderrBuffer.toString().trim();
        completer.completeError(
          DartDevelopmentServiceException.failedToStart(
            errorDetails.isNotEmpty ? errorDetails : error.toString(),
          ),
          stackTrace,
        );
      }
      stderrSub.cancel();
    }, onDone: () {
      if (!completer.isCompleted) {
        final errorDetails = stderrBuffer.toString().trim();
        completer.completeError(
          DartDevelopmentServiceException.failedToStart(
            errorDetails.isNotEmpty
                ? 'Process terminated without starting: $errorDetails'
                : null,
          ),
        );
      }
    });
    return completer.future;
  }

  DartDevelopmentServiceLauncher._({
    required Process process,
    required this.uri,
    required this.devToolsUri,
    required this.dtdUri,
    required this.appName,
    required Completer<void> exitCompleter,
  })  : _ddsInstance = process,
        _exitCompleter = exitCompleter;

  final Process _ddsInstance;
  final Completer<void> _exitCompleter;

  /// A short, user focused description of the application that DDS will
  /// connect to.
  final String? appName;

  /// The [Uri] VM service clients can use to communicate with this
  /// DDS instance via HTTP.
  final Uri uri;

  /// The HTTP [Uri] of the hosted DevTools instance.
  ///
  /// Returns `null` if DevTools is not running.
  final Uri? devToolsUri;

  /// The [Uri] of the Dart Tooling Daemon instance that is hosted by DevTools.
  ///
  /// This will be null if DTD was not started by the DevTools server. For
  /// example, it may have been started by an IDE.
  final Uri? dtdUri;

  /// The [Uri] VM service clients can use to communicate with this
  /// DDS instance via server-sent events (SSE).
  Uri get sseUri => _toSse(uri)!;

  /// The [Uri] VM service clients can use to communicate with this
  /// DDS instance via a [WebSocket].
  Uri get wsUri => _toWebSocket(uri)!;

  List<String> _cleanupPathSegments(Uri uri) => <String>[
        for (final s in uri.pathSegments)
          if (s.isNotEmpty) s,
      ];

  Uri? _toWebSocket(Uri? uri) {
    if (uri == null) return null;
    final isSecure = uri.isScheme('https') || uri.isScheme('wss');
    return uri.replace(
      scheme: isSecure ? 'wss' : 'ws',
      pathSegments: <String>[..._cleanupPathSegments(uri), 'ws'],
    );
  }

  Uri? _toSse(Uri? uri) {
    if (uri == null) return null;
    final isSecure = uri.isScheme('https') || uri.isScheme('sses');
    return uri.replace(
      scheme: isSecure ? 'sses' : 'sse',
      pathSegments: <String>[
        ..._cleanupPathSegments(uri),
        _sseHandlerPath,
      ],
    );
  }

  /// Completes when the DDS instance has shutdown.
  Future<void> get done => _exitCompleter.future;

  /// Shutdown the DDS instance.
  Future<void> shutdown() async {
    _ddsInstance.kill();
    await done;
  }
}
