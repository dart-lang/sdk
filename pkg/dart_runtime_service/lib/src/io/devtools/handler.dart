// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:devtools_shared/devtools_deeplink_io.dart';
import 'package:devtools_shared/devtools_extensions.dart';
import 'package:devtools_shared/devtools_extensions_io.dart';
import 'package:devtools_shared/devtools_server.dart';
import 'package:devtools_shared/devtools_shared.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as path;
import 'package:shelf/shelf.dart';
import 'package:shelf_static/shelf_static.dart';
import 'package:sse/server/sse_handler.dart';

import 'client.dart';

const sseKeepAlive = Duration(seconds: 30);

/// The `Sec-Fetch-Site` forbidden request header sent by browsers on requests
/// to potentially trustworthy origins (loopback or HTTPS).
const _secFetchSiteHeader = 'Sec-Fetch-Site';

/// Allowed values for the `Sec-Fetch-Site` request header when `Origin` is
/// omitted.
const _allowedSecFetchSites = <String>{'same-origin', 'none'};

/// Returns a [Handler] which handles serving DevTools and the DevTools server
/// API.
///
/// [buildDir] is the path to the pre-compiled DevTools instance to be served.
///
/// [notFoundHandler] is a [Handler] to which requests that could not be handled
/// by the DevTools handler are forwarded (e.g., a proxy to the VM
/// service).
///
/// If [appRoot] is `/` (or null), DevTools is not being served by a DDS instance
/// and is served by a standalone server (see `package:dds/devtools_server.dart`).
///
/// If DTD or its URI is null, the Dart Tooling Daemon is not available for
/// this DevTools server connection.
///
/// If DTD URI is non-null, but secret is null, then DTD was started by a
/// client that is not the DevTools server (e.g. an IDE).
FutureOr<Handler> defaultHandler({
  required ExtensionsManager devtoolsExtensionsManager,
  String? appRoot,
  String? buildDir,
  DevToolsClientManager? clientManager,
  bool disableServiceOriginCheck = false,
  DtdInfo? dtd,
  bool enableLogging = false,
  Handler? notFoundHandler,
  Uri? serverUri,
  Uri? Function()? serviceUriGetter,
}) {
  appRoot ??= '/';
  if (!appRoot.endsWith('/')) {
    appRoot = '$appRoot/';
  }

  /// A wrapper around [devtoolsStaticAssetHandler] that handles serving
  /// index.html up for / and non-file requests like /memory, /inspector, etc.
  /// with the correct base href for the DevTools root.
  FutureOr<Response> devtoolsAssetHandler(Request request) {
    // To avoid hard-coding a set of page names here (or needing access to one
    // from DevTools), assume any single-segment path with no extension is a
    // DevTools page that needs to serve up index.html.
    final pathSegments = request.url.pathSegments;

    // Matches extension requests of the form
    // /devtools_extensions/<extension_identifier>/<asset_path> where
    // <extension_identifier> is the extension name and version
    // (e.g. foo_1.0.0).
    if (pathSegments case [
      extensionRequestPath,
      final extensionIdentifier,
      ...final rest,
    ]) {
      // This identifier should be the extension name appended with its version.
      final extensionAssetsLocation = devtoolsExtensionsManager
          .lookupLocationFor(extensionIdentifier);
      if (extensionAssetsLocation != null) {
        final relativePathToExtensionAsset = path.joinAll(rest);
        final assetPath = path.normalize(
          path.join(extensionAssetsLocation, relativePathToExtensionAsset),
        );
        // Ensure the normalized path is still within the expected
        // [extensionAssetsLocation] to protect against directory traversal.
        if (path.isWithin(extensionAssetsLocation, assetPath)) {
          final contentType = lookupMimeType(assetPath) ?? 'text/html';
          final baseHref =
              '$appRoot$extensionRequestPath/$extensionIdentifier/';
          return _serveStaticFile(
            request,
            File(assetPath),
            contentType,
            baseHref: baseHref,
          );
        }
        return Response.notFound(
          'Asset path is outside of extension assets location: $assetPath',
        );
      }
    }

    if (buildDir == null) {
      return Response.notFound('No build directory was specified.');
    }

    const defaultDocument = 'index.html';
    final indexFile = File(path.join(buildDir, defaultDocument));
    final isValidRootPage =
        pathSegments.isEmpty ||
        (pathSegments.length == 1 && !pathSegments[0].contains('.'));

    if (isValidRootPage) {
      return _serveStaticFile(
        request,
        indexFile,
        'text/html',
        baseHref: appRoot,
      );
    }

    // Serves the static web assets for DevTools.
    final devtoolsStaticAssetHandler = createStaticHandler(
      buildDir,
      defaultDocument: defaultDocument,
    );
    return devtoolsStaticAssetHandler(request);
  }

  // TODO(nshahan): Also accept `DartRuntimeServiceOptions.allowedExternalUris`
  // and `allowedOrigins`. The `api/*` check below only accepts loopback and
  // these URIs, so requests that come through a reverse proxy get a 403.
  List<Uri> allowedUris() => <Uri>[?serviceUriGetter?.call(), ?serverUri];

  // Support DevTools client-server interface via SSE.
  // Note: the handler path needs to match the full *original* path, not the
  // current request URL (we remove '/devtools' in the initial router but we
  // need to include it here).
  final devToolsSseHandlerPath = '${appRoot}api/sse';
  final devToolsApiHandler = SseHandler(
    Uri.parse(devToolsSseHandlerPath),
    keepAlive: sseKeepAlive,
    originCheck: disableServiceOriginCheck
        ? (_) => true
        : (origin) => _isAllowedOrigin(origin, allowedUris: allowedUris()),
  );

  clientManager ??= DevToolsClientManager(
    requestNotificationPermissions: false,
  );

  devToolsApiHandler.connections.rest.listen((sseConnection) {
    clientManager!.acceptClient(sseConnection, enableLogging: enableLogging);
  });

  FutureOr<Response> devtoolsHandler(Request request) {
    // If the request isn't of the form api/<method> assume it's a request for
    // DevTools assets.
    if (request.url.pathSegments case ['api', final method, ...]) {
      final uris = disableServiceOriginCheck ? const <Uri>[] : allowedUris();
      if (!disableServiceOriginCheck) {
        // Host header check for all api/* requests to prevent DNS rebinding.
        final hostHeader = request.headers[HttpHeaders.hostHeader];
        if (hostHeader == null ||
            !_isAllowedHost(hostHeader, allowedUris: uris)) {
          return Response.forbidden('forbidden host');
        }

        // Origin header check for all api/* requests to prevent CSRF.
        // Browsers omit Origin on no-CORS GET requests (e.g. <img>, <script>,
        // fetch(mode: 'no-cors')), so fall back to Sec-Fetch-Site when Origin
        // is absent.
        final origin = request.headers['Origin'];
        if (origin != null) {
          if (!_isAllowedOrigin(origin, allowedUris: uris)) {
            return Response.forbidden('forbidden origin');
          }
        } else if (!_isAllowedSecFetchSite(
          request.headers[_secFetchSiteHeader],
        )) {
          return Response.forbidden('forbidden origin');
        }
      }

      if (method == 'ping') {
        // Note: we have an 'OK' body response, otherwise the response has an
        // incorrect status code (204 instead of 200).
        return Response.ok('OK');
      }
      if (method == 'sse') {
        return devToolsApiHandler.handler(request);
      }
      if (!ServerApi.canHandle(request)) {
        return Response.notFound('$method is not a valid API');
      }
      return ServerApi.handle(
        request,
        extensionsManager: devtoolsExtensionsManager,
        deeplinkManager: DeeplinkManager(),
        dtd: dtd,
        disableOriginCheck: disableServiceOriginCheck,
        allowedOrigins: uris,
      );
    }
    return devtoolsAssetHandler(request);
  }

  return (Request request) {
    if (notFoundHandler != null) {
      if (request.url.pathSegments case ['devtools', ...]) {
        // Forward all requests to /devtools/* to the DevTools handler.
        request = request.change(path: 'devtools');
      } else {
        return notFoundHandler(request);
      }
    }
    return devtoolsHandler(request);
  };
}

/// Describes a failure to read the DevTools asset [file].
///
/// A DevTools build that is absent from the SDK is the common case. The
/// exception on its own does not say so, and for a request to the DevTools
/// root request.url.path is empty, so a 404 that quotes the request path
/// names nothing at all.
String _readFailureMessage(File file, Object error) {
  final directory = file.parent;
  if (!directory.existsSync()) {
    return 'Could not read ${file.path}: ${directory.path} does not exist. '
        'Has DevTools been built into this SDK?';
  }
  return 'Could not read ${file.path}: $error';
}

/// Serves [file] for all requests.
///
/// For files with [contentType] 'text/html' and a provided [baseHref] value,
/// any existing `<base href="">` tag will be rewritten with the provided path.
Future<Response> _serveStaticFile(
  Request request,
  File file,
  String contentType, {
  String? baseHref,
}) async {
  final headers = {HttpHeaders.contentTypeHeader: contentType};

  if (contentType != 'text/html') {
    late final Uint8List fileBytes;
    try {
      fileBytes = file.readAsBytesSync();
    } on PathNotFoundException catch (_) {
      // Wait a short delay, and then retry in case we have hit a race condition
      // between a static file being served and accessed. See
      // https://github.com/flutter/devtools/issues/6365.
      await Future<void>.delayed(const Duration(milliseconds: 500));
      try {
        fileBytes = file.readAsBytesSync();
      } catch (e) {
        return Response.notFound(_readFailureMessage(file, e));
      }
    }
    return Response.ok(fileBytes, headers: headers);
  }

  late String contents;
  try {
    contents = file.readAsStringSync();
  } catch (e) {
    return Response.notFound(_readFailureMessage(file, e));
  }

  if (baseHref != null) {
    assert(baseHref.startsWith('/'));
    assert(baseHref.endsWith('/'));

    // Always use a relative base href to support going through proxies that
    // rewrite paths. For example if the server thinks we are hosting at
    // `http://localhost/devtools/` but a frontend proxy means the client app
    // is at `http://localhost/proxy/1234/devtools/` then we need the base href
    // to effectively be `/proxy/1234/devtools/`, however we have no knowledge
    // of `/proxy/1234` because it was stripped by the proxy on its way to us.
    baseHref = computeRelativeBaseHref(baseHref, request.requestedUri);

    // Replace the base href to match where the app is being served from.
    final baseHrefPattern = RegExp(r'<base href="\/"\s?\/?>');
    contents = contents.replaceFirst(
      baseHrefPattern,
      '<base href="${htmlEscape.convert(baseHref)}">',
    );
  }
  return Response.ok(contents, headers: headers);
}

/// Computes a relative "base href" that can be used in place of
/// [absoluteBaseHref] for a request served at [requestUri].
String computeRelativeBaseHref(String absoluteBaseHref, Uri requestUri) {
  // path.relative will always treat `from` as if it's a directory, but for
  // URIs that's not correct. If the request is /foo/bar then `.` is `/foo` and
  // not `/foo/bar`. To handle this, trim the last segment if the request does
  // not end with a slash.
  final requestFolderPath = requestUri.path.endsWith('/')
      ? requestUri.path
      : path.posix.dirname(requestUri.path);
  return path.posix.relative(absoluteBaseHref, from: requestFolderPath);
}

bool _isAllowedOrigin(String origin, {required List<Uri> allowedUris}) {
  Uri uri;
  try {
    uri = Uri.parse(origin);
  } catch (_) {
    return false;
  }

  final host = uri.host;
  if (host == 'localhost' ||
      host == InternetAddress.loopbackIPv4.address ||
      host == InternetAddress.loopbackIPv6.address) {
    return true;
  }

  for (final allowedUri in allowedUris) {
    if (host == allowedUri.host && uri.port == allowedUri.port) {
      return true;
    }
  }

  return false;
}

bool _isAllowedHost(String hostHeader, {required List<Uri> allowedUris}) {
  return _isAllowedOrigin('http://$hostHeader', allowedUris: allowedUris);
}

/// Returns `true` if [secFetchSite] is allowed when the `Origin` header is
/// omitted.
///
/// Browsers omit `Origin` on same-origin `GET` requests and on cross-origin
/// no-CORS `GET` requests (`<img>`, `<script>`, `fetch(mode: 'no-cors')`),
/// but attach `Sec-Fetch-Site` on requests to potentially trustworthy origins
/// (`127.0.0.1`, `[::1]`, `localhost`, and HTTPS). Note that plain-HTTP
/// non-loopback binds (e.g., `--host <LAN IP>`) are not potentially
/// trustworthy origins and do not receive `Sec-Fetch-Site` on no-CORS `GET`
/// requests.
///
/// When `Sec-Fetch-Site` is present, only `'same-origin'` (requests from the
/// served DevTools frontend itself) and `'none'` (direct user navigation) are
/// permitted. When `Sec-Fetch-Site` is absent (`null`), the request is from a
/// non-browser HTTP client (or an untrustworthy non-loopback HTTP origin) and
/// is permitted.
bool _isAllowedSecFetchSite(String? secFetchSite) {
  if (secFetchSite == null) {
    return true;
  }
  return _allowedSecFetchSites.contains(secFetchSite.trim().toLowerCase());
}
