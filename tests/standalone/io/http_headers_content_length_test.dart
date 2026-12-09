// Copyright (c) 2020, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import "dart:io";

import "package:expect/expect.dart";

// See also http_headers_test.dart.

Future<void> testContentDoesNotMatchContentLength() async {
  final server = await HttpServer.bind("127.0.0.1", 0);
  final client = HttpClient();
  try {
    final request = await client.get("127.0.0.1", server.port, "/");
    final headers = request.headers;
    headers.contentLength = 100;
    headers.set('Content-Length', 100);
    Expect.equals('100', headers['Content-Length']?[0]);
    try {
      await request.close();
    } catch (e) {
      request.abort();
      // Expected: body length does not match specified content length.
    }

    final req = await client.get("127.0.0.1", server.port, "/");
    req.headers.contentLength = 100;
    req.add(List.filled(100, 0));
    final resFuture = req.close();
    final serverReq = await server.first;
    Expect.equals(
      "100",
      serverReq.headers.value(HttpHeaders.contentLengthHeader),
    );
    Expect.isNull(serverReq.headers.value(HttpHeaders.transferEncodingHeader));
    Expect.equals(100, serverReq.contentLength);
    Expect.isFalse(serverReq.headers.chunkedTransferEncoding);
    await serverReq.drain();
    await serverReq.response.close();
    await (await resFuture).drain();
  } finally {
    client.close();
    await server.close();
  }
}

Future<void> testRequestDefaults() async {
  final client = HttpClient();

  // GET, HEAD, DELETE
  for (final method in ["GET", "HEAD", "DELETE"]) {
    final server = await HttpServer.bind("127.0.0.1", 0);
    final req = await client.openUrl(
      method,
      Uri.parse("http://127.0.0.1:${server.port}/"),
    );
    Expect.equals(0, req.contentLength);
    Expect.isFalse(req.headers.chunkedTransferEncoding);
    Expect.equals("0", req.headers.value("content-length"));
    Expect.isNull(req.headers.value("transfer-encoding"));

    final resFuture = req.close();
    final serverReq = await server.first;
    Expect.isNull(serverReq.headers.value(HttpHeaders.contentLengthHeader));
    Expect.isNull(serverReq.headers.value(HttpHeaders.transferEncodingHeader));
    Expect.equals(-1, serverReq.contentLength);
    Expect.isFalse(serverReq.headers.chunkedTransferEncoding);
    await serverReq.response.close();
    await (await resFuture).drain();
    await server.close();
  }

  // Writing a body to default GET/HEAD/DELETE without changing contentLength or
  // enabling chunkedTransferEncoding fails.
  for (final method in ["GET", "HEAD", "DELETE"]) {
    final server = await HttpServer.bind("127.0.0.1", 0);
    final req = await client.openUrl(
      method,
      Uri.parse("http://127.0.0.1:${server.port}/"),
    );
    req.write("hello");
    try {
      await req.close();
      Expect.fail("Expected HttpException for $method with body by default");
    } on HttpException {
      req.abort();
    }
    await server.close(force: true);
  }

  // POST
  {
    final server = await HttpServer.bind("127.0.0.1", 0);
    final req = await client.openUrl(
      "POST",
      Uri.parse("http://127.0.0.1:${server.port}/"),
    );
    Expect.equals(-1, req.contentLength);
    Expect.isFalse(req.headers.chunkedTransferEncoding);
    Expect.isNull(req.headers.value("content-length"));
    Expect.isNull(req.headers.value("transfer-encoding"));

    req.write("hello");
    final resFuture = req.close();
    final serverReq = await server.first;
    Expect.isNull(serverReq.headers.value(HttpHeaders.contentLengthHeader));
    Expect.equals(
      "chunked",
      serverReq.headers.value(HttpHeaders.transferEncodingHeader),
    );
    Expect.equals(-1, serverReq.contentLength);
    Expect.isTrue(serverReq.headers.chunkedTransferEncoding);
    await serverReq.drain();
    await serverReq.response.close();
    await (await resFuture).drain();
    await server.close();
  }

  client.close();
}

Future<void> testNegativeOneContentLengthHeaders() async {
  final client = HttpClient();

  for (final method in ["GET", "HEAD"]) {
    // contentLength = -1
    {
      final server = await HttpServer.bind("127.0.0.1", 0);
      final req = await client.openUrl(
        method,
        Uri.parse("http://127.0.0.1:${server.port}/"),
      );
      req.contentLength = -1;
      Expect.equals(-1, req.contentLength);
      Expect.isFalse(req.headers.chunkedTransferEncoding);
      Expect.isNull(req.headers.value("content-length"));
      Expect.isNull(req.headers.value("transfer-encoding"));

      req.contentLength = 10;
      Expect.equals(10, req.contentLength);
      Expect.isFalse(req.headers.chunkedTransferEncoding);
      Expect.equals("10", req.headers.value("content-length"));
      Expect.isNull(req.headers.value("transfer-encoding"));

      req.contentLength = -1;
      Expect.equals(-1, req.contentLength);
      Expect.isFalse(req.headers.chunkedTransferEncoding);
      Expect.isNull(req.headers.value("content-length"));
      Expect.isNull(req.headers.value("transfer-encoding"));

      final resFuture = req.close();
      final serverReq = await server.first;
      Expect.isNull(serverReq.headers.value(HttpHeaders.contentLengthHeader));
      Expect.isNull(
        serverReq.headers.value(HttpHeaders.transferEncodingHeader),
      );
      Expect.equals(-1, serverReq.contentLength);
      Expect.isFalse(serverReq.headers.chunkedTransferEncoding);
      await serverReq.response.close();
      await (await resFuture).drain();
      await server.close();
    }

    // We support non-empty bodies for GET/POST. We probably shouldn't but that
    // is the current behavior.
    // contentLength = 10
    {
      final server = await HttpServer.bind("127.0.0.1", 0);
      final req = await client.openUrl(
        method,
        Uri.parse("http://127.0.0.1:${server.port}/"),
      );
      req.contentLength = 10;
      Expect.equals(10, req.contentLength);
      Expect.isFalse(req.headers.chunkedTransferEncoding);
      Expect.equals("10", req.headers.value("content-length"));
      Expect.isNull(req.headers.value("transfer-encoding"));

      req.add(List.filled(10, 0));
      final resFuture = req.close();
      final serverReq = await server.first;
      Expect.equals(
        "10",
        serverReq.headers.value(HttpHeaders.contentLengthHeader),
      );
      Expect.isNull(
        serverReq.headers.value(HttpHeaders.transferEncodingHeader),
      );
      Expect.equals(10, serverReq.contentLength);
      Expect.isFalse(serverReq.headers.chunkedTransferEncoding);
      await serverReq.drain();
      await serverReq.response.close();
      await (await resFuture).drain();
      await server.close();
    }

    // We support setting chunkedTransferEncoding for GET/HEAD requests.
    {
      final server = await HttpServer.bind("127.0.0.1", 0);
      final req = await client.openUrl(
        method,
        Uri.parse("http://127.0.0.1:${server.port}/"),
      );
      req.headers.chunkedTransferEncoding = true;
      Expect.isTrue(req.headers.chunkedTransferEncoding);
      Expect.equals("chunked", req.headers.value("transfer-encoding"));

      req.write("hello");
      final resFuture = req.close();
      final serverReq = await server.first;
      Expect.isNull(serverReq.headers.value(HttpHeaders.contentLengthHeader));
      Expect.equals(
        "chunked",
        serverReq.headers.value(HttpHeaders.transferEncodingHeader),
      );
      Expect.equals(-1, serverReq.contentLength);
      Expect.isTrue(serverReq.headers.chunkedTransferEncoding);
      await serverReq.drain();
      await serverReq.response.close();
      await (await resFuture).drain();
      await server.close();
    }
  }

  // POST with contentLength = 10
  {
    final server = await HttpServer.bind("127.0.0.1", 0);
    final req = await client.openUrl(
      "POST",
      Uri.parse("http://127.0.0.1:${server.port}/"),
    );
    req.contentLength = 10;
    Expect.isFalse(req.headers.chunkedTransferEncoding);
    Expect.equals("10", req.headers.value("content-length"));
    Expect.isNull(req.headers.value("transfer-encoding"));

    req.add(List.filled(10, 0));
    final resFuture = req.close();
    final serverReq = await server.first;
    Expect.equals(
      "10",
      serverReq.headers.value(HttpHeaders.contentLengthHeader),
    );
    Expect.isNull(serverReq.headers.value(HttpHeaders.transferEncodingHeader));
    Expect.equals(10, serverReq.contentLength);
    Expect.isFalse(serverReq.headers.chunkedTransferEncoding);
    await serverReq.drain();
    await serverReq.response.close();
    await (await resFuture).drain();
    await server.close();
  }

  // POST with contentLength = -1
  {
    final server = await HttpServer.bind("127.0.0.1", 0);
    final req = await client.openUrl(
      "POST",
      Uri.parse("http://127.0.0.1:${server.port}/"),
    );
    req.contentLength = 10;
    Expect.isFalse(req.headers.chunkedTransferEncoding);
    Expect.equals("10", req.headers.value("content-length"));
    req.contentLength = -1;
    Expect.isFalse(req.headers.chunkedTransferEncoding);
    Expect.isNull(req.headers.value("transfer-encoding"));

    req.write("hello");
    final resFuture = req.close();
    final serverReq = await server.first;
    Expect.isNull(serverReq.headers.value(HttpHeaders.contentLengthHeader));
    Expect.equals(
      "chunked",
      serverReq.headers.value(HttpHeaders.transferEncodingHeader),
    );
    Expect.equals(-1, serverReq.contentLength);
    Expect.isTrue(serverReq.headers.chunkedTransferEncoding);
    await serverReq.drain();
    await serverReq.response.close();
    await (await resFuture).drain();
    await server.close();
  }

  // POST with non-chunked Transfer-Encoding closed with no body drops
  // Transfer-Encoding and sends Content-Length: 0.
  {
    final server = await HttpServer.bind("127.0.0.1", 0);
    final req = await client.openUrl(
      "POST",
      Uri.parse("http://127.0.0.1:${server.port}/"),
    );
    req.headers.add(HttpHeaders.transferEncodingHeader, "gzip");
    final resFuture = req.close();
    final serverReq = await server.first;
    Expect.equals(
      "0",
      serverReq.headers.value(HttpHeaders.contentLengthHeader),
    );
    Expect.isNull(serverReq.headers.value(HttpHeaders.transferEncodingHeader));
    Expect.equals(0, serverReq.contentLength);
    await serverReq.drain();
    await serverReq.response.close();
    await (await resFuture).drain();
    await server.close();
  }

  client.close();
}

Future<void> testMustBeAbsentRequests() async {
  // contentLength = 0 and negative contentLength values omit Content-Length
  // without error.
  {
    final client = HttpClient();
    try {
      for (final method in ["TRACE", "CONNECT"]) {
        for (final cl in [0, -2]) {
          final server = await HttpServer.bind("127.0.0.1", 0);
          final req = await client.openUrl(
            method,
            Uri.parse("http://127.0.0.1:${server.port}/"),
          );
          req.contentLength = cl;
          final resFuture = req.close();
          final serverReq = await server.first;
          Expect.isNull(
            serverReq.headers.value(HttpHeaders.contentLengthHeader),
          );
          Expect.isNull(
            serverReq.headers.value(HttpHeaders.transferEncodingHeader),
          );
          Expect.equals(-1, serverReq.contentLength);
          Expect.isFalse(serverReq.headers.chunkedTransferEncoding);
          await serverReq.response.close();
          await (await resFuture).drain();
          await server.close();
        }
      }
    } finally {
      // Successful CONNECT keeps the tunnel socket open until force-closed.
      client.close(force: true);
    }
  }

  // Positive contentLength, Transfer-Encoding (chunked or non-chunked), and
  // non-empty body fail asynchronously via close() and done without leaking
  // the connection (no req.abort() or force-close needed).
  {
    final client = HttpClient();
    for (final method in ["TRACE", "CONNECT"]) {
      for (final setup in [
        (HttpClientRequest req) => req.contentLength = 10,
        (HttpClientRequest req) => req.headers.chunkedTransferEncoding = true,
        (HttpClientRequest req) =>
            req.headers.add(HttpHeaders.transferEncodingHeader, "gzip"),
        (HttpClientRequest req) => req.write("hello"),
      ]) {
        final server = await HttpServer.bind("127.0.0.1", 0);
        final uri = Uri.parse("http://127.0.0.1:${server.port}/");
        final req = await client.openUrl(method, uri);
        setup(req);

        // Must return a rejected Future (not throw synchronously).
        Object? closeError;
        await req.close().then<void>(
          (_) => Expect.fail("Expected HttpException for $method"),
          onError: (Object e) => closeError = e,
        );
        Expect.isTrue(closeError is HttpException);
        Expect.equals(uri, (closeError as HttpException).uri);

        Object? doneError;
        await req.done.then<void>(
          (_) => Expect.fail("Expected HttpException on done for $method"),
          onError: (Object e) => doneError = e,
        );
        Expect.isTrue(doneError is HttpException);

        await server.close();
      }
    }
    client.close();
  }
}

Future<void> main() async {
  await testContentDoesNotMatchContentLength();
  await testRequestDefaults();
  await testNegativeOneContentLengthHeaders();
  await testMustBeAbsentRequests();
}
