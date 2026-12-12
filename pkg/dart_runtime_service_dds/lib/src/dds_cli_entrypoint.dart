// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:dart_runtime_service/dart_runtime_service.dart';
import 'package:dds/dds.dart' show DartDevelopmentServiceException;
import 'package:logging/logging.dart';
import 'package:path/path.dart' as path;

import 'arg_parser.dart';
import 'bazel_uri_converter.dart';
import 'dds_backend.dart';

const _enableLoggingFlag = 'enable-logging';
const _helpFlag = 'help';

const _stateKey = 'state';
const _startedState = 'started';
const _errorState = 'error';
const _errorKey = 'error';
const _stacktraceKey = 'stacktrace';
const _ddsExceptionDetailsKey = 'ddsExceptionDetails';

const _devToolsUriKey = 'devToolsUri';
const _dtdKey = 'dtd';
const _uriKey = 'uri';
const _nameKey = 'name';

/// Starts the Dart Development Service (DDS) from a command-line interface.
///
/// Parses [args], initializes the [DartRuntimeService] with a
/// [DartRuntimeServiceDdsBackend], and emits a JSON status message to [stderr]
/// once the service is listening or fails to start.
///
/// If [uriConverter] is provided, it is used to resolve package or custom
/// scheme URIs to local file paths when `--google3-workspace-root` is not
/// specified.
Future<void> runDartDevelopmentServiceFromCLI(
  List<String> args, {
  UriConverter? uriConverter,
}) async {
  final parser = ArgParser()
    ..addOption(
      DartDevelopmentServiceOptions.vmServiceUriOption,
      abbr: 'u',
      help: 'The VM service URI DDS will connect to.',
      mandatory: true,
    )
    ..addOption(
      DartDevelopmentServiceOptions.bindAddressOption,
      abbr: 'a',
      defaultsTo: 'localhost',
      help: 'The address DDS should bind to.',
    )
    ..addOption(
      DartDevelopmentServiceOptions.bindPortOption,
      abbr: 'p',
      defaultsTo: '0',
      help: 'The port DDS should be served on.',
    )
    ..addFlag(
      DartDevelopmentServiceOptions.disableServiceAuthCodesFlag,
      abbr: 'd',
      help: 'Disables authentication codes.',
      negatable: false,
    )
    ..addFlag(
      DartDevelopmentServiceOptions.disableServiceOriginCheckFlag,
      help: 'Disables the HTTP/WebSocket origin check.',
      negatable: false,
    )
    ..addMultiOption(
      DartDevelopmentServiceOptions.allowedExternalUriOption,
      help:
          'A URI that clients use to reach DDS instead of its bind address, '
          'for example the address of a reverse proxy in front of DDS. DDS '
          'accepts requests sent to this address. Can be specified multiple '
          'times.',
      valueHelp: 'http(s)://host[:port]',
    )
    ..addMultiOption(
      DartDevelopmentServiceOptions.allowedOriginOption,
      help:
          'The origin of a web page that may connect to DDS, for example a '
          'DevTools page served through a reverse proxy. Pages served from '
          'localhost are always allowed. Can be specified multiple times.',
      valueHelp: 'http(s)://host[:port]',
    )
    ..addFlag(
      _enableLoggingFlag,
      abbr: 'l',
      help: 'Enable logging.',
      negatable: false,
    )
    ..addFlag(
      DartDevelopmentServiceOptions.enableServicePortFallbackFlag,
      help: 'Bind to a random port if DDS fails to bind to the provided port.',
      negatable: false,
    )
    ..addFlag(
      DartDevelopmentServiceOptions.serveDevToolsFlag,
      help:
          'If provided, DDS will serve DevTools. If not specified, '
          '"--${DartDevelopmentServiceOptions.devToolsServerAddressOption}" '
          'is ignored.',
      negatable: false,
    )
    ..addOption(
      DartDevelopmentServiceOptions.devToolsServerAddressOption,
      help:
          'Redirect to an existing DevTools server. Ignored if '
          '"--${DartDevelopmentServiceOptions.serveDevToolsFlag}" is not '
          'specified.',
    )
    ..addOption(
      DartDevelopmentServiceOptions.google3WorkspaceRootOption,
      help:
          'Sets the Google3 workspace root used for google3:// URI resolution.',
    )
    ..addOption(
      DartDevelopmentServiceOptions.appNameOption,
      help:
          'A short, user focused description of the application that DDS will '
          'connect to.',
    )
    ..addMultiOption(
      DartDevelopmentServiceOptions.cachedUserTagsOption,
      help: 'This option is deprecated and supplying it will cause no effect.',
      hide: true,
    )
    ..addFlag(
      _helpFlag,
      abbr: 'h',
      help: 'Print usage information.',
      negatable: false,
    );

  ArgResults argResults;
  try {
    argResults = parser.parse(args);
  } on FormatException catch (e) {
    _writeErrorResponse('Invalid arguments: ${e.message}');
    exitCode = 1;
    return;
  }

  if (argResults[_helpFlag] as bool) {
    print('''
Starts the Dart Development Service (DDS) based on dart_runtime_service.

Usage:
${parser.usage}''');
    return;
  }

  final remoteVmServiceUriStr =
      argResults[DartDevelopmentServiceOptions.vmServiceUriOption] as String;
  final remoteVmServiceUri = Uri.tryParse(remoteVmServiceUriStr);
  if (remoteVmServiceUri == null) {
    _writeErrorResponse('Invalid VM Service URI: $remoteVmServiceUriStr');
    exitCode = 1;
    return;
  }

  final bindAddress =
      argResults[DartDevelopmentServiceOptions.bindAddressOption] as String;
  final bindPortStr =
      argResults[DartDevelopmentServiceOptions.bindPortOption] as String;
  final bindPort = int.tryParse(bindPortStr);
  if (bindPort == null) {
    _writeErrorResponse('Invalid bind port: $bindPortStr');
    exitCode = 1;
    return;
  }

  final disableServiceAuthCodes =
      argResults[DartDevelopmentServiceOptions.disableServiceAuthCodesFlag]
          as bool;
  final disableServiceOriginCheck =
      argResults[DartDevelopmentServiceOptions.disableServiceOriginCheckFlag]
          as bool;
  final allowedExternalUris = _parseHttpOrigins(
    argResults[DartDevelopmentServiceOptions.allowedExternalUriOption]
        as List<String>,
    'allowed external URI',
  );
  if (allowedExternalUris == null) {
    exitCode = 1;
    return;
  }
  final allowedOrigins = _parseHttpOrigins(
    argResults[DartDevelopmentServiceOptions.allowedOriginOption]
        as List<String>,
    'allowed origin',
  );
  if (allowedOrigins == null) {
    exitCode = 1;
    return;
  }
  final enableLogging = argResults[_enableLoggingFlag] as bool;
  final enableServicePortFallback =
      argResults[DartDevelopmentServiceOptions.enableServicePortFallbackFlag]
          as bool;
  final serveDevTools =
      argResults[DartDevelopmentServiceOptions.serveDevToolsFlag] as bool;
  final devToolsServerAddressStr =
      argResults[DartDevelopmentServiceOptions.devToolsServerAddressOption]
          as String?;
  final devToolsServerAddress = devToolsServerAddressStr != null
      ? Uri.tryParse(devToolsServerAddressStr)
      : null;
  final appName =
      argResults[DartDevelopmentServiceOptions.appNameOption] as String?;
  final google3WorkspaceRoot =
      argResults[DartDevelopmentServiceOptions.google3WorkspaceRootOption]
          as String?;

  if (enableLogging) {
    Logger.root.level = Level.ALL;
    Logger.root.onRecord.listen((LogRecord record) {
      stderr.writeln(
        '${record.time}: ${record.level.name}: '
        '${record.loggerName}: ${record.message}',
      );
      if (record.error != null) {
        stderr.writeln(record.error);
      }
      if (record.stackTrace != null) {
        stderr.writeln(record.stackTrace);
      }
    });
  }

  DartRuntimeService? ddsService;
  try {
    ddsService = await DartRuntimeService.initialize(
      backendBuilder: (frontend) => DartRuntimeServiceDdsBackend(
        remoteVmServiceUri,
        appName: appName,
        devtoolsServerAddress: devToolsServerAddress,
        frontend: frontend,
        serveDevTools: serveDevTools,
        uriConverter: google3WorkspaceRoot != null
            ? BazelUriConverter(
                path.normalize(path.absolute(google3WorkspaceRoot)),
              ).uriToPath
            : uriConverter,
      ),
      config: DartRuntimeServiceOptions(
        allowedExternalUris: allowedExternalUris,
        allowedOrigins: allowedOrigins,
        disableAuthCodes: disableServiceAuthCodes,
        disableOriginCheck: disableServiceOriginCheck,
        enableLogging: enableLogging,
        enableServicePortFallback: enableServicePortFallback,
        host: bindAddress,
        port: bindPort,
        serveDevTools: serveDevTools,
        sseHandlerPath: DartRuntimeServiceDdsBackend.kSseHandlerPath,
      ),
    );

    final backend = ddsService.backend as DartRuntimeServiceDdsBackend;
    final devToolsUri = backend.devToolsUri;
    final dtd = backend.hostedDartToolingDaemon;

    stderr.writeln(
      json.encode(<String, Object?>{
        DartRuntimeServiceDdsBackend.ddsUriKey: ddsService.httpUri.toString(),
        _stateKey: _startedState,
        if (devToolsUri != null) _devToolsUriKey: devToolsUri.toString(),
        if (dtd != null)
          _dtdKey: <String, Object?>{_uriKey: dtd.localUri.toString()},
        _nameKey: ?appName,
      }),
    );
    // Always close stderr to notify tooling that DDS has finished writing
    // launch details.
    await stderr.close();
  } on DartRuntimeServiceFailedToStartException catch (e, st) {
    _writeErrorResponse(
      DartDevelopmentServiceException.connectionIssue(e.message),
      st,
    );
    await stderr.close();
    await ddsService?.shutdown();
    exit(1);
  } catch (e, st) {
    _writeErrorResponse(
      e is DartDevelopmentServiceException
          ? e
          : DartDevelopmentServiceException.failedToStart('$e'),
      st,
    );
    await stderr.close();
    await ddsService?.shutdown();
    exit(1);
  }
}

void _writeErrorResponse(Object error, [StackTrace? stackTrace]) {
  stderr.writeln(
    json.encode(<String, Object?>{
      _errorKey: '$error',
      _stateKey: _errorState,
      if (stackTrace != null) _stacktraceKey: '$stackTrace',
      if (error is DartDevelopmentServiceException)
        _ddsExceptionDetailsKey: error.toJson(),
    }),
  );
}

/// Parses each of [values] as a URI that satisfies
/// [DartRuntimeServiceOptions.isHttpOrigin].
///
/// If a value has another form, writes an error response that calls the value
/// [description] and returns null.
Set<Uri>? _parseHttpOrigins(List<String> values, String description) {
  final uris = <Uri>{};
  for (final value in values) {
    final uri = Uri.tryParse(value);
    if (uri == null || !DartRuntimeServiceOptions.isHttpOrigin(uri)) {
      _writeErrorResponse(
        'Invalid $description: $value. Expected http(s)://host[:port].',
      );
      return null;
    }
    uris.add(uri);
  }
  return uris;
}
