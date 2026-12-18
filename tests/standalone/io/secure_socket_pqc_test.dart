// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.
//
// OtherResources=certificates/client_authority.pem
// OtherResources=certificates/mldsa65_server_cert.pem
// OtherResources=certificates/mldsa65_server_key.pem
// OtherResources=certificates/server_chain.pem
// OtherResources=certificates/server_key.pem
// OtherResources=certificates/trusted_certs.pem

// Check that dart:io TLS 1.3 connections advertise X25519MLKEM768 key exchange
// and ML-DSA signature algorithms, enable GREASE, drop legacy ECDSA+SHA1
// cipher suites, and authenticate servers with a pinned ML-DSA-65 certificate.
//
// Regression test for https://github.com/dart-lang/sdk/issues/65167.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:expect/async_helper.dart';
import 'package:expect/expect.dart';

String _localFile(String path) => Platform.script.resolve(path).toFilePath();

bool _isGrease(int value) =>
    (value & 0x0f0f) == 0x0a0a && (value >> 8) == (value & 0xff);

int _readUint16(Uint8List data, int offset) =>
    (data[offset] << 8) | data[offset + 1];

int _readUint24(Uint8List data, int offset) =>
    (data[offset] << 16) | (data[offset + 1] << 8) | data[offset + 2];

Future<void> _testClientHello() async {
  // Capture the raw ClientHello bytes from a default TLS handshake.
  final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final recordCompleter = Completer<Uint8List>();

  server.listen((socket) {
    final buffer = BytesBuilder(copy: false);
    socket.listen(
      (chunk) {
        buffer.add(chunk);
        final bytes = buffer.toBytes();
        if (bytes.length >= 5) {
          final recordLen = 5 + _readUint16(bytes, 3);
          if (bytes.length >= recordLen && !recordCompleter.isCompleted) {
            recordCompleter.complete(bytes.sublist(0, recordLen));
            socket.destroy();
          }
        }
      },
      onError: (_) {
        // Ignore socket errors after capturing the ClientHello.
      },
    );
  });

  try {
    final connectFuture = SecureSocket.connect(
      InternetAddress.loopbackIPv4,
      server.port,
      context: SecurityContext(),
    );
    final record = await recordCompleter.future;
    await connectFuture.then<void>(
      (socket) => socket.close(),
      onError: (_) {
        // Expected HandshakeException when the raw server drops the socket.
      },
    );

    // Record header: content_type (1), legacy_version (2), length (2).
    Expect.equals(0x16, record[0], 'Expected TLS Handshake record');

    // Handshake header: msg_type (1), length (3).
    var pos = 5;
    Expect.equals(0x01, record[pos], 'Expected ClientHello handshake message');
    final helloLen = _readUint24(record, pos + 1);
    pos += 4;
    final helloEnd = pos + helloLen;
    Expect.isTrue(helloEnd <= record.length);

    // legacy_version (2) + random (32).
    pos += 2 + 32;
    // legacy_session_id.
    final sessionIdLen = record[pos++];
    pos += sessionIdLen;

    // cipher_suites.
    final cipherSuitesLen = _readUint16(record, pos);
    pos += 2;
    final cipherSuites = <int>[];
    for (var i = 0; i < cipherSuitesLen; i += 2) {
      cipherSuites.add(_readUint16(record, pos + i));
    }
    pos += cipherSuitesLen;

    Expect.isTrue(
      cipherSuites.any(_isGrease),
      'Expected a GREASE cipher suite in ClientHello',
    );
    Expect.isTrue(
      cipherSuites.contains(0x1301),
      'Expected TLS_AES_128_GCM_SHA256 (0x1301) in ClientHello',
    );
    Expect.isTrue(
      cipherSuites.contains(0xc02b),
      'Expected TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256 (0xc02b) in ClientHello',
    );
    Expect.isTrue(
      cipherSuites.contains(0xc02f),
      'Expected TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256 (0xc02f) in ClientHello',
    );
    Expect.isFalse(
      cipherSuites.contains(0xc009),
      'TLS_ECDHE_ECDSA_WITH_AES_128_CBC_SHA (0xc009) must be excluded',
    );
    Expect.isFalse(
      cipherSuites.contains(0xc00a),
      'TLS_ECDHE_ECDSA_WITH_AES_256_CBC_SHA (0xc00a) must be excluded',
    );

    // legacy_compression_methods.
    final compressionMethodsLen = record[pos++];
    pos += compressionMethodsLen;

    // extensions.
    final extensionsLen = _readUint16(record, pos);
    pos += 2;
    final extensionsEnd = pos + extensionsLen;
    Expect.equals(helloEnd, extensionsEnd);

    final extensions = <int, Uint8List>{};
    var hasGreaseExtension = false;
    while (pos < extensionsEnd) {
      final extType = _readUint16(record, pos);
      final extLen = _readUint16(record, pos + 2);
      pos += 4;
      if (_isGrease(extType)) {
        hasGreaseExtension = true;
      } else {
        extensions[extType] = record.sublist(pos, pos + extLen);
      }
      pos += extLen;
    }
    Expect.isTrue(
      hasGreaseExtension,
      'Expected GREASE extension in ClientHello',
    );

    // supported_groups (0x000a).
    final groupsExt = extensions[0x000a];
    Expect.isNotNull(groupsExt, 'Missing supported_groups extension');
    final groupsLen = _readUint16(groupsExt!, 0);
    final groups = <int>[];
    for (var i = 0; i < groupsLen; i += 2) {
      groups.add(_readUint16(groupsExt, 2 + i));
    }
    Expect.isTrue(groups.any(_isGrease), 'Expected GREASE supported group');
    Expect.isTrue(
      groups.contains(0x11ec),
      'Expected X25519MLKEM768 (0x11ec) in supported_groups',
    );
    Expect.isTrue(
      groups.contains(0x001d),
      'Expected X25519 (0x001d) in supported_groups',
    );

    // key_share (0x0033).
    final keyShareExt = extensions[0x0033];
    Expect.isNotNull(keyShareExt, 'Missing key_share extension');
    final keyShareListLen = _readUint16(keyShareExt!, 0);
    final keyShares = <int, int>{};
    var ksPos = 2;
    while (ksPos < 2 + keyShareListLen) {
      final group = _readUint16(keyShareExt, ksPos);
      final keyLen = _readUint16(keyShareExt, ksPos + 2);
      keyShares[group] = keyLen;
      ksPos += 4 + keyLen;
    }
    Expect.isTrue(
      keyShares.keys.any(_isGrease),
      'Expected GREASE key_share entry',
    );
    Expect.equals(
      1216,
      keyShares[0x11ec],
      'Expected 1216-byte X25519MLKEM768 key_share',
    );
    Expect.equals(32, keyShares[0x001d], 'Expected 32-byte X25519 key_share');

    // signature_algorithms (0x000d).
    final sigAlgsExt = extensions[0x000d];
    Expect.isNotNull(sigAlgsExt, 'Missing signature_algorithms extension');
    final sigAlgsLen = _readUint16(sigAlgsExt!, 0);
    final sigAlgs = <int>[];
    for (var i = 0; i < sigAlgsLen; i += 2) {
      sigAlgs.add(_readUint16(sigAlgsExt, 2 + i));
    }
    Expect.isTrue(
      sigAlgs.contains(0x0904),
      'Expected mldsa44 (0x0904) in signature_algorithms',
    );
    Expect.isTrue(
      sigAlgs.contains(0x0905),
      'Expected mldsa65 (0x0905) in signature_algorithms',
    );
    Expect.isTrue(
      sigAlgs.contains(0x0906),
      'Expected mldsa87 (0x0906) in signature_algorithms',
    );
  } finally {
    await server.close();
  }
}

Future<void> _testMlDsa65Handshake() async {
  final certBytes = File(_localFile('certificates/mldsa65_server_cert.pem'))
      .readAsBytesSync();
  final keyBytes = File(_localFile('certificates/mldsa65_server_key.pem'))
      .readAsBytesSync();

  final serverContext = SecurityContext()
    ..useCertificateChainBytes(certBytes)
    ..usePrivateKeyBytes(keyBytes);

  final server = await SecureServerSocket.bind(
    InternetAddress.loopbackIPv4,
    0,
    serverContext,
  );
  server.listen(
    (client) async {
      try {
        final message = await client.fold<List<int>>(
          <int>[],
          (acc, data) => acc..addAll(data),
        );
        client.add(message);
        await client.close();
      } catch (_) {
        // Ignore errors from rejected handshakes.
      }
    },
    onError: (e) {
      if (e is! HandshakeException) throw e;
    },
  );

  try {
    // Pinned ML-DSA-65 certificate must succeed both in an empty context and in
    // a context with built-in system roots enabled.
    for (final withTrustedRoots in [false, true]) {
      final pinnedContext = SecurityContext(withTrustedRoots: withTrustedRoots)
        ..setTrustedCertificatesBytes(certBytes);
      final socket = await SecureSocket.connect(
        InternetAddress.loopbackIPv4,
        server.port,
        context: pinnedContext,
      );
      Expect.isNotNull(socket.peerCertificate);
      socket.write('hello mldsa65');
      socket.close().ignore();
      final echoed = await utf8.decoder.bind(socket).join();
      Expect.equals('hello mldsa65', echoed);
    }

    // Untrusted ML-DSA-65 certificate without callback must fail.
    await asyncExpectThrows<HandshakeException>(
      SecureSocket.connect(
        InternetAddress.loopbackIPv4,
        server.port,
        context: SecurityContext(),
      ),
    );

    // Untrusted ML-DSA-65 certificate with onBadCertificate returning true must
    // invoke the callback once and complete the handshake across empty,
    // default, and built-in-plus-custom-cert contexts (the latter two exercise
    // OS trust fallback on macOS, iOS, and Windows).
    final unrelatedCertBytes = File(
      _localFile('certificates/trusted_certs.pem'),
    ).readAsBytesSync();
    for (final context in [
      SecurityContext(),
      SecurityContext.defaultContext,
      SecurityContext(withTrustedRoots: true)
        ..setTrustedCertificatesBytes(unrelatedCertBytes),
    ]) {
      var callbackCount = 0;
      final socket = await SecureSocket.connect(
        InternetAddress.loopbackIPv4,
        server.port,
        context: context,
        onBadCertificate: (cert) {
          callbackCount++;
          Expect.contains('localhost', cert.subject);
          return true;
        },
      );
      Expect.equals(1, callbackCount);
      socket.write('accepted');
      socket.close().ignore();
      final reply = await utf8.decoder.bind(socket).join();
      Expect.equals('accepted', reply);
    }
  } finally {
    await server.close();
  }
}

// Also test OS trust fallback with a non-empty custom store against a classical
// RSA chain: on macOS versions where SecCertificateCreateWithData rejects
// ML-DSA leaf certs before appending custom certs to cert_chain, only a
// parseable leaf reaches the custom-store append path.
Future<void> _testPlatformFallbackWithCustomStore() async {
  final serverContext = SecurityContext()
    ..useCertificateChain(_localFile('certificates/server_chain.pem'))
    ..usePrivateKey(
      _localFile('certificates/server_key.pem'),
      password: 'dartdart',
    );

  final server = await SecureServerSocket.bind(
    InternetAddress.loopbackIPv4,
    0,
    serverContext,
  );
  server.listen(
    (client) async {
      try {
        final message = await client.fold<List<int>>(
          <int>[],
          (acc, data) => acc..addAll(data),
        );
        client.add(message);
        await client.close();
      } catch (_) {
        // Ignore errors from rejected handshakes.
      }
    },
    onError: (e) {
      if (e is! HandshakeException) throw e;
    },
  );

  try {
    final unrelatedCertBytes = File(
      _localFile('certificates/client_authority.pem'),
    ).readAsBytesSync();
    final context = SecurityContext(withTrustedRoots: true)
      ..setTrustedCertificatesBytes(unrelatedCertBytes);
    var callbackCount = 0;
    final socket = await SecureSocket.connect(
      InternetAddress.loopbackIPv4,
      server.port,
      context: context,
      onBadCertificate: (cert) {
        callbackCount++;
        Expect.contains('localhost', cert.subject);
        return true;
      },
    );
    Expect.equals(1, callbackCount);
    socket.write('fallback');
    socket.close().ignore();
    final reply = await utf8.decoder.bind(socket).join();
    Expect.equals('fallback', reply);
  } finally {
    await server.close();
  }
}

void main() async {
  await _testClientHello();
  await _testMlDsa65Handshake();
  await _testPlatformFallbackWithCustomStore();
}
