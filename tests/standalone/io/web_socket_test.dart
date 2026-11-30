// Copyright (c) 2013, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.
//
// VMOptions=
// VMOptions=--short_socket_read
// VMOptions=--short_socket_write
// VMOptions=--short_socket_read --short_socket_write
//
// OtherResources=certificates/server_chain.pem
// OtherResources=certificates/server_key.pem
// OtherResources=certificates/trusted_certs.pem

import "dart:async";
import "dart:convert";
import "dart:io";
import "dart:typed_data";

import "package:crypto/crypto.dart";
import "package:expect/async_helper.dart";
import "package:expect/expect.dart";

const WEB_SOCKET_GUID = "258EAFA5-E914-47DA-95CA-C5AB0DC85B11";

const String HOST_NAME = 'localhost';

String localFile(path) => Platform.script.resolve(path).toFilePath();

SecurityContext serverContext = new SecurityContext()
  ..useCertificateChain(localFile('certificates/server_chain.pem'))
  ..usePrivateKey(
    localFile('certificates/server_key.pem'),
    password: 'dartdart',
  );

SecurityContext clientContext = new SecurityContext()
  ..setTrustedCertificates(localFile('certificates/trusted_certs.pem'));

/**
 * A SecurityConfiguration lets us run the tests over HTTP or HTTPS.
 */
class SecurityConfiguration {
  final bool secure;

  SecurityConfiguration({required this.secure});

  Future<HttpServer> createServer({int backlog = 0}) => secure
      ? HttpServer.bindSecure(HOST_NAME, 0, serverContext, backlog: backlog)
      : HttpServer.bind(HOST_NAME, 0, backlog: backlog);

  Future<WebSocket> createClient(
    int port, {
    String? user,
    Map<String, Object>? headers,
    String? customUserAgent,
  }) => WebSocket.connect(
    '${secure ? "wss" : "ws"}://${user is Null ? "" : "$user@"}$HOST_NAME:$port/',
    headers: headers,
    customClient: secure
        ? (HttpClient(context: clientContext)..userAgent = customUserAgent)
        : null,
  );

  checkCloseStatus(webSocket, closeStatus, closeReason) {
    Expect.equals(
      closeStatus == null ? WebSocketStatus.noStatusReceived : closeStatus,
      webSocket.closeCode,
    );
    Expect.equals(
      closeReason == null ? "" : closeReason,
      webSocket.closeReason,
    );
  }

  void testRequestResponseClientCloses(
    int totalConnections,
    int? closeStatus,
    String? closeReason,
    int numberOfMessages,
  ) {
    assert(numberOfMessages >= 1);

    asyncStart();
    createServer().then((server) {
      server
          .transform(new WebSocketTransformer())
          .listen(
            (webSocket) {
              asyncStart();
              webSocket.listen(
                webSocket.add,
                onDone: () {
                  checkCloseStatus(webSocket, closeStatus, closeReason);
                  asyncEnd();
                },
              );
            },
            onDone: () {
              asyncEnd();
            },
          );

      int closeCount = 0;
      String messageText = "Hello, world!";
      for (int i = 0; i < totalConnections; i++) {
        asyncStart();
        createClient(server.port).then((webSocket) {
          webSocket.add(messageText);
          webSocket.listen(
            (message) {
              numberOfMessages--;
              Expect.equals(messageText, message);

              if (numberOfMessages > 0) {
                webSocket.add(message);
              } else {
                webSocket.close(closeStatus, closeReason);
              }
            },
            onDone: () {
              checkCloseStatus(webSocket, closeStatus, closeReason);
              closeCount++;
              if (closeCount == totalConnections) {
                server.close();
              }
              asyncEnd();
            },
          );
        });
      }
    });
  }

  void testRequestResponseServerCloses(
    int totalConnections,
    int? closeStatus,
    String? closeReason,
  ) {
    createServer().then((server) {
      int closeCount = 0;
      server.transform(new WebSocketTransformer()).listen((webSocket) {
        String messageText = "Hello, world!";
        int messageCount = 0;
        webSocket.listen(
          (message) {
            messageCount++;
            if (messageCount < 10) {
              Expect.equals(messageText, message);
              webSocket.add(message);
            } else {
              webSocket.close(closeStatus, closeReason);
            }
          },
          onDone: () {
            checkCloseStatus(webSocket, closeStatus, closeReason);
            closeCount++;
            if (closeCount == totalConnections) {
              server.close();
            }
          },
        );
        webSocket.add(messageText);
      });

      for (int i = 0; i < totalConnections; i++) {
        createClient(server.port).then((webSocket) {
          webSocket.listen(
            webSocket.add,
            onDone: () {
              checkCloseStatus(webSocket, closeStatus, closeReason);
            },
          );
        });
      }
    });
  }

  void testMessageLength(int messageLength) {
    createServer().then((server) {
      Uint8List originalMessage = new Uint8List(messageLength);
      server.transform(new WebSocketTransformer()).listen((webSocket) {
        webSocket.listen((message) {
          Expect.listEquals(originalMessage, message);
          webSocket.add(message);
        });
      });

      createClient(server.port).then((webSocket) {
        webSocket.listen((message) {
          Expect.listEquals(originalMessage, message);
          webSocket.close();
        }, onDone: server.close);
        webSocket.add(originalMessage);
      });
    });
  }

  void testCloseNoListen() {
    createServer().then((server) {
      server.transform(new WebSocketTransformer()).listen((webSocket) {
        server.close();
        webSocket.close();
      });

      createClient(server.port).then((webSocket) {
        webSocket.close();
      });
    });
  }

  void testCancelThenClose() {
    createServer().then((server) {
      server.transform(new WebSocketTransformer()).listen((webSocket) {
        webSocket.listen(null).cancel();
        webSocket.close();
        server.close();
      });

      createClient(server.port).then((webSocket) {
        webSocket.close();
      });
    });
  }

  void testCloseThenCancel() {
    createServer().then((server) {
      server.transform(new WebSocketTransformer()).listen((webSocket) {
        var subscription = webSocket.listen(null);
        webSocket.close();
        subscription.cancel();
        server.close();
      });

      createClient(server.port).then((webSocket) {
        webSocket.close();
      });
    });
  }

  void testListenAfterClose() {
    createServer().then((server) {
      server.transform(new WebSocketTransformer()).listen((webSocket) {
        server.close();
        webSocket.close();
        Expect.throws(() => webSocket.drain());
      });

      createClient(server.port).then((webSocket) {
        webSocket.close();
        Expect.throws(() => webSocket.drain());
      });
    });
  }

  void testAddErrorHandledLocally() {
    asyncStart();

    bool remoteErrorReceived = false;

    runZonedGuarded(
      () async {
        final server = await createServer();

        late StreamSubscription clientSubscription;
        late WebSocket clientSocket;

        server.listen((request) async {
          final serverSocket = await WebSocketTransformer.upgrade(request);

          // Errors added with addError are reported locally through
          // async error handling and are not transmitted to the peer.
          serverSocket.addError("local error");

          await serverSocket.close();
        });

        clientSocket = await createClient(server.port);

        clientSubscription = clientSocket.listen(
          (_) {},
          onError: (_) {
            remoteErrorReceived = true;
          },
        );

        await Future.delayed(Duration(milliseconds: 100));

        await clientSubscription.cancel();
        await clientSocket.close();
        await server.close(force: true);
      },
      (Object error, StackTrace stackTrace) async {
        Expect.equals("local error", error);
        Expect.isFalse(remoteErrorReceived);

        asyncEnd();
      },
    );
  }

  void testDoubleCloseClient() {
    createServer().then((server) {
      server.transform(new WebSocketTransformer()).listen((webSocket) {
        server.close();
        webSocket.listen((_) {}, onDone: webSocket.close);
      });

      createClient(server.port).then((webSocket) {
        webSocket.listen((_) {}, onDone: webSocket.close);
        webSocket.close();
      });
    });
  }

  void testDoubleCloseServer() {
    createServer().then((server) {
      server.transform(new WebSocketTransformer()).listen((webSocket) {
        server.close();
        webSocket.listen((_) {}, onDone: webSocket.close);
        webSocket.close();
      });

      createClient(server.port).then((webSocket) {
        webSocket.listen((_) {}, onDone: webSocket.close);
      });
    });
  }

  void testImmediateCloseServer() {
    createServer().then((server) {
      server.listen((request) {
        WebSocketTransformer.upgrade(request).then((webSocket) {
          webSocket.listen((_) {
            Expect.fail("Unexpected message");
          }, onDone: server.close);
          webSocket.close();
        });
      });

      createClient(server.port).then((webSocket) {
        webSocket.listen((_) {
          Expect.fail("Unexpected message");
        }, onDone: webSocket.close);
      });
    });
  }

  void testImmediateCloseClient() {
    createServer().then((server) {
      server.listen((request) {
        WebSocketTransformer.upgrade(request).then((webSocket) {
          webSocket.listen(
            (_) {
              Expect.fail("Unexpected message");
            },
            onDone: () {
              server.close();
              webSocket.close();
            },
          );
        });
      });

      createClient(server.port).then((webSocket) {
        webSocket.listen((_) {
          Expect.fail("Unexpected message");
        }, onDone: webSocket.close);
        webSocket.close();
      });
    });
  }

  void testNoUpgrade() {
    createServer().then((server) {
      // Create a server which always responds with notFound.
      server.listen((request) {
        request.response.statusCode = HttpStatus.notFound;
        request.response.close();
      });

      Future<WebSocket?>.value(createClient(server.port)).catchError((error) {
        Expect.equals(HttpStatus.notFound, error.httpStatusCode);
        server.close();
      });
    });
  }

  void testUsePOST() {
    asyncStart();
    createServer().then((server) {
      server
          .transform(new WebSocketTransformer())
          .listen(
            (webSocket) {
              Expect.fail("No connection expected");
            },
            onError: (e) {
              asyncEnd();
            },
          );

      final client = HttpClient(context: secure ? clientContext : null);
      client
          .postUrl(
            Uri.parse(
              "${secure ? 'https:' : 'http:'}//$HOST_NAME:${server.port}/",
            ),
          )
          .then((request) => request.close())
          .then((response) {
            Expect.equals(HttpStatus.badRequest, response.statusCode);
            client.close();
            server.close();
          });
    });
  }

  void testConnections(
    int totalConnections,
    int closeStatus,
    String closeReason,
  ) {
    createServer().then((server) {
      int closeCount = 0;
      server.transform(new WebSocketTransformer()).listen((webSocket) {
        String messageText = "Hello, world!";
        int messageCount = 0;
        webSocket.listen(
          (message) {
            messageCount++;
            if (messageCount < 10) {
              Expect.equals(messageText, message);
              webSocket.add(message);
            } else {
              webSocket.close(closeStatus, closeReason);
            }
          },
          onDone: () {
            checkCloseStatus(webSocket, closeStatus, closeReason);
            closeCount++;
            if (closeCount == totalConnections) {
              server.close();
            }
          },
        );
        webSocket.add(messageText);
      });

      void webSocketConnection() {
        bool onopenCalled = false;
        int onmessageCalled = 0;
        bool oncloseCalled = false;

        createClient(server.port).then((webSocket) {
          Expect.isFalse(onopenCalled);
          Expect.equals(0, onmessageCalled);
          Expect.isFalse(oncloseCalled);
          onopenCalled = true;
          Expect.equals(WebSocket.open, webSocket.readyState);
          webSocket.listen(
            (message) {
              onmessageCalled++;
              Expect.isTrue(onopenCalled);
              Expect.isFalse(oncloseCalled);
              Expect.equals(WebSocket.open, webSocket.readyState);
              webSocket.add(message);
            },
            onDone: () {
              Expect.isTrue(onopenCalled);
              Expect.equals(10, onmessageCalled);
              Expect.isFalse(oncloseCalled);
              oncloseCalled = true;
              Expect.equals(3002, webSocket.closeCode);
              Expect.equals("Got tired", webSocket.closeReason);
              Expect.equals(WebSocket.closed, webSocket.readyState);
            },
          );
        });
      }

      for (int i = 0; i < totalConnections; i++) {
        webSocketConnection();
      }
    });
  }

  testIndividualUpgrade(int connections) {
    asyncStart();
    createServer().then((server) {
      server.listen((request) {
        if (WebSocketTransformer.isUpgradeRequest(request)) {
          WebSocketTransformer.upgrade(request).then((webSocket) {
            webSocket.listen((_) {
              webSocket.close();
            });
            webSocket.add("Hello");
          });
        } else {
          Expect.isFalse(WebSocketTransformer.isUpgradeRequest(request));
          request.response.statusCode = HttpStatus.ok;
          request.response.close();
        }
      });

      var futures = <Future>[];

      var wsProtocol = '${secure ? "wss" : "ws"}';
      var baseWsUrl = '$wsProtocol://$HOST_NAME:${server.port}/';
      var httpProtocol = '${secure ? "https" : "http"}';
      var baseHttpUrl = '$httpProtocol://$HOST_NAME:${server.port}/';
      final client = HttpClient(context: secure ? clientContext : null);

      for (int i = 0; i < connections; i++) {
        var completer = new Completer();
        futures.add(completer.future);
        createClient(server.port).then((websocket) {
          websocket.listen((_) {
            websocket.close();
          }, onDone: completer.complete);
        });

        futures.add(
          client
              .openUrl("GET", Uri.parse('${baseHttpUrl}'))
              .then((request) => request.close())
              .then((response) {
                response.listen((_) {});
                Expect.equals(HttpStatus.ok, response.statusCode);
              }),
        );
      }

      Future.wait(futures).then((_) {
        server.close();
        client.close();
        asyncEnd();
      });
    });
  }

  testFromUpgradedSocket() {
    asyncStart();
    createServer().then((server) {
      server.listen((request) {
        Expect.equals(
          'Upgrade',
          request.headers.value(HttpHeaders.connectionHeader),
        );
        Expect.equals(
          'websocket',
          request.headers.value(HttpHeaders.upgradeHeader),
        );

        var key = request.headers.value('Sec-WebSocket-Key');
        var digest = sha1.convert("$key$WEB_SOCKET_GUID".codeUnits);
        var accept = base64.encode(digest.bytes);
        request.response
          ..statusCode = HttpStatus.switchingProtocols
          ..headers.add(HttpHeaders.connectionHeader, "Upgrade")
          ..headers.add(HttpHeaders.upgradeHeader, "websocket")
          ..headers.add("Sec-WebSocket-Accept", accept);
        request.response
            .detachSocket()
            .then((socket) {
              return new WebSocket.fromUpgradedSocket(socket, serverSide: true);
            })
            .then((websocket) {
              websocket.add("Hello");
              websocket.close();
              asyncEnd();
            });
      });

      createClient(server.port)
          .then((websocket) {
            return websocket.listen((message) {
              Expect.equals("Hello", message);
              websocket.close();
            }).asFuture();
          })
          .then((_) => server.close());
    });
  }

  void testAdditionalHeaders() {
    asyncStart();
    createServer().then((server) {
      server.listen((request) {
        Expect.isTrue(WebSocketTransformer.isUpgradeRequest(request));
        Expect.equals('my-value', request.headers['My-Header']![0]);
        var header = request.headers['My-Header-Multiple']!;
        Expect.equals(1, header.length);
        Expect.equals('my-value-1, my-value-2', header[0]);
        WebSocketTransformer.upgrade(request).then((webSocket) {
          webSocket.listen((_) {
            webSocket.close();
          });
          webSocket.add("Hello");
        });
      });

      var headers = {
        'My-Header': 'my-value',
        'My-Header-Multiple': ['my-value-1', 'my-value-2'],
      };
      createClient(server.port, headers: headers)
          .then((websocket) {
            return websocket.listen((message) {
              Expect.equals("Hello", message);
              websocket.close();
            }).asFuture();
          })
          .then((_) {
            server.close();
            asyncEnd();
          });
    });
  }

  void testBasicAuthentication() {
    var userInfo = 'user:password';

    asyncStart();
    asyncStart();
    createServer().then((server) {
      server.listen((request) {
        Expect.isTrue(WebSocketTransformer.isUpgradeRequest(request));
        String auth = base64.encode(utf8.encode(userInfo));
        Expect.equals('Basic $auth', request.headers['Authorization']![0]);
        Expect.equals(1, request.headers['Authorization']!.length);
        WebSocketTransformer.upgrade(request).then((webSocket) {
          webSocket.listen(
            (_) {
              throw 'Unexpected';
            },
            onDone: () {
              asyncEnd();
            },
          );
          webSocket.add("Hello");
        });
      });

      createClient(server.port, user: userInfo)
          .then((websocket) {
            return websocket.listen((message) {
              Expect.equals("Hello", message);
              websocket.close();
            }).asFuture();
          })
          .then((_) {
            return server.close();
          })
          .whenComplete(() {
            asyncEnd();
          });
    });
  }

  void testShouldSetUserAgent() {
    asyncStart();
    createServer().then((server) {
      server.transform(new WebSocketTransformer()).listen((webSocket) {
        Expect.equals('Custom User Agent', WebSocket.userAgent);
        server.close();
        webSocket.close();
        asyncEnd();
      });

      WebSocket.userAgent = 'Custom User Agent';
      createClient(server.port).then((webSocket) {
        webSocket.close();
      });
    });
  }

  void testStaticClientUserAgentStaysTheSame() {
    asyncStart();
    createServer().then((server) {
      server.transform(new WebSocketTransformer()).listen((webSocket) {
        Expect.equals('Custom User Agent', WebSocket.userAgent);
        server.close();
        webSocket.close();
        asyncEnd();
      });
      // Next line should take no effect on custom user agent value provided
      WebSocket.userAgent = 'Custom User Agent';
      createClient(server.port, customUserAgent: 'New User Agent').then((
        webSocket,
      ) {
        webSocket.close();
      });
    });
  }

  Future<void> testUpgradeResponseHeaders({
    required bool useTransformerStream,
  }) async {
    asyncStart();
    final server = await createServer();
    server.autoCompress = true;
    final serverDone = Completer<void>();
    if (useTransformerStream) {
      server.transform(WebSocketTransformer()).listen((webSocket) {
        webSocket.listen(null, onDone: serverDone.complete);
      });
    } else {
      server.listen((request) async {
        final webSocket = await WebSocketTransformer.upgrade(request);
        webSocket.listen(null, onDone: serverDone.complete);
      });
    }

    final rawSocket = secure
        ? await SecureSocket.connect(
            HOST_NAME,
            server.port,
            context: clientContext,
          )
        : await Socket.connect(HOST_NAME, server.port);
    final nonce = base64.encode(List<int>.filled(16, 0x42));
    final expectedAccept = base64.encode(
      sha1.convert('$nonce$WEB_SOCKET_GUID'.codeUnits).bytes,
    );

    final headersReceived = Completer<String>();
    final clientDone = Completer<void>();
    final buffer = StringBuffer();
    rawSocket.listen(
      (chunk) {
        if (!headersReceived.isCompleted) {
          buffer.write(latin1.decode(chunk));
          final current = buffer.toString();
          final endIndex = current.indexOf('\r\n\r\n');
          if (endIndex != -1) {
            headersReceived.complete(current.substring(0, endIndex));
          }
        }
      },
      onError: (Object e, StackTrace st) {
        if (!headersReceived.isCompleted) {
          headersReceived.completeError(e, st);
        }
        if (!clientDone.isCompleted) {
          clientDone.completeError(e, st);
        }
      },
      onDone: () {
        if (!headersReceived.isCompleted) {
          headersReceived.completeError(
            StateError('Connection closed before end of headers: $buffer'),
          );
        }
        if (!clientDone.isCompleted) {
          clientDone.complete();
        }
      },
    );

    rawSocket.write(
      'GET / HTTP/1.1\r\n'
      'Host: $HOST_NAME:${server.port}\r\n'
      'Upgrade: websocket\r\n'
      'Connection: Upgrade\r\n'
      'Sec-WebSocket-Key: $nonce\r\n'
      'Sec-WebSocket-Version: 13\r\n'
      'Accept-Encoding: gzip\r\n'
      '\r\n',
    );
    await rawSocket.flush();

    try {
      final headerBlock = await headersReceived.future;
      final lines = headerBlock.split('\r\n');
      Expect.equals('HTTP/1.1 101 Switching Protocols', lines.first);

      final headers = <String, List<String>>{};
      for (final line in lines.skip(1)) {
        final colon = line.indexOf(':');
        Expect.isTrue(colon > 0, 'Malformed header line: $line');
        final name = line.substring(0, colon).trim().toLowerCase();
        final value = line.substring(colon + 1).trim();
        (headers[name] ??= <String>[]).add(value);
      }

      Expect.equals('websocket', headers[HttpHeaders.upgradeHeader]?.single);
      Expect.equals(
        'upgrade',
        headers[HttpHeaders.connectionHeader]?.single.toLowerCase(),
      );
      Expect.equals(expectedAccept, headers['sec-websocket-accept']?.single);
      Expect.isFalse(
        headers.containsKey(HttpHeaders.contentLengthHeader),
        'Unexpected content-length in 101 response:\n$headerBlock',
      );
      Expect.isFalse(
        headers.containsKey(HttpHeaders.transferEncodingHeader),
        'Unexpected transfer-encoding in 101 response:\n$headerBlock',
      );
      Expect.isFalse(
        headers.containsKey(HttpHeaders.contentEncodingHeader),
        'Unexpected content-encoding in 101 response:\n$headerBlock',
      );
    } finally {
      // Send a masked empty Close frame to complete WebSocket + server teardown.
      rawSocket.add(const <int>[0x88, 0x80, 0, 0, 0, 0]);
      await rawSocket.flush();
      await rawSocket.close();
      await Future.wait(<Future<void>>[serverDone.future, clientDone.future]);
      await server.close();
    }
    asyncEnd();
  }

  Future<void> testInterleavedControlFrameDuringFragmentation() async {
    asyncStart();

    Uint8List maskedFrame(int firstByte, List<int> payload) {
      final out = BytesBuilder();
      out.addByte(firstByte);
      if (payload.length < 126) {
        out.addByte(0x80 | payload.length);
      } else {
        out.addByte(0x80 | 126);
        out.addByte((payload.length >> 8) & 0xFF);
        out.addByte(payload.length & 0xFF);
      }
      out.add(const <int>[0, 0, 0, 0]);
      out.add(payload);
      return out.takeBytes();
    }

    final server = await createServer();
    final receivedMessage = Completer<List<int>>();
    final serverClosed = Completer<(int?, String?)>();

    server.listen((HttpRequest request) async {
      final ws = await WebSocketTransformer.upgrade(request);
      ws.listen(
        (data) {
          if (!receivedMessage.isCompleted) {
            receivedMessage.complete(data as List<int>);
          }
        },
        onError: (Object e, StackTrace st) {
          if (!receivedMessage.isCompleted) {
            receivedMessage.completeError(e, st);
          }
          if (!serverClosed.isCompleted) {
            serverClosed.completeError(e, st);
          }
        },
        onDone: () {
          if (!serverClosed.isCompleted) {
            serverClosed.complete((ws.closeCode, ws.closeReason));
          }
        },
      );
    });

    final rawSocket = secure
        ? await SecureSocket.connect(
            HOST_NAME,
            server.port,
            context: clientContext,
          )
        : await Socket.connect(HOST_NAME, server.port);

    final handshakeDone = Completer<void>();
    final pongFrame = Completer<List<int>>();
    final rx = <int>[];
    var sawUpgrade = false;

    rawSocket.listen((chunk) {
      rx.addAll(chunk);
      if (!sawUpgrade) {
        final s = latin1.decode(rx);
        final idx = s.indexOf('\r\n\r\n');
        if (idx != -1) {
          sawUpgrade = true;
          final remaining = rx.sublist(idx + 4);
          rx
            ..clear()
            ..addAll(remaining);
          handshakeDone.complete();
        }
      }
      if (sawUpgrade && !pongFrame.isCompleted && rx.length >= 2) {
        final b1 = rx[1];
        final lenField = b1 & 0x7F;
        if (lenField < 126 && rx.length >= 2 + lenField) {
          pongFrame.complete(rx.sublist(0, 2 + lenField));
        } else if (lenField == 126 && rx.length >= 4) {
          final extLen = (rx[2] << 8) | rx[3];
          if (rx.length >= 4 + extLen) {
            pongFrame.complete(rx.sublist(0, 4 + extLen));
          }
        }
      }
    });

    rawSocket.write(
      'GET / HTTP/1.1\r\n'
      'Host: $HOST_NAME:${server.port}\r\n'
      'Upgrade: websocket\r\n'
      'Connection: Upgrade\r\n'
      'Sec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==\r\n'
      'Sec-WebSocket-Version: 13\r\n'
      '\r\n',
    );
    await rawSocket.flush();
    await handshakeDone.future;

    try {
      final p1 = List<int>.filled(200, 0x41);
      final pingPayload = utf8.encode('ping');
      final p2 = List<int>.filled(3, 0x42);

      rawSocket.add(maskedFrame(0x02, p1));
      rawSocket.add(maskedFrame(0x89, pingPayload));
      rawSocket.add(maskedFrame(0x80, p2));
      await rawSocket.flush();

      final message = await receivedMessage.future;
      Expect.listEquals(<int>[...p1, ...p2], message);

      final pong = await pongFrame.future;
      Expect.equals(0x8A, pong[0]);
      Expect.equals(pingPayload.length, pong[1]);
      Expect.listEquals(pingPayload, pong.sublist(2));

      // Interleave a Close frame inside a second fragmented message.
      rawSocket.add(maskedFrame(0x02, p1));
      rawSocket.add(
        maskedFrame(0x88, <int>[0x03, 0xE8, ...utf8.encode('bye')]),
      );
      await rawSocket.flush();

      final (closeCode, closeReason) = await serverClosed.future;
      Expect.equals(WebSocketStatus.normalClosure, closeCode);
      Expect.equals('bye', closeReason);
    } finally {
      await rawSocket.close();
      await server.close();
    }
    asyncEnd();
  }

  void runTests() {
    testRequestResponseClientCloses(2, null, null, 1);
    testRequestResponseClientCloses(2, 3001, null, 2);
    testRequestResponseClientCloses(2, 3002, "Got tired", 3);
    testRequestResponseServerCloses(2, null, null);
    testRequestResponseServerCloses(2, 3001, null);
    testRequestResponseServerCloses(2, 3002, "Got tired");
    testMessageLength(125);
    testMessageLength(126);
    testMessageLength(127);
    testMessageLength(65535);
    testMessageLength(65536);
    testCloseNoListen();
    testCancelThenClose();
    testCloseThenCancel();
    testListenAfterClose();
    testAddErrorHandledLocally();
    testDoubleCloseClient();
    testDoubleCloseServer();
    testImmediateCloseServer();
    testImmediateCloseClient();
    testNoUpgrade();
    testUsePOST();
    testConnections(10, 3002, "Got tired");
    testIndividualUpgrade(5);
    testFromUpgradedSocket();
    testAdditionalHeaders();
    testBasicAuthentication();
    testShouldSetUserAgent();
    testStaticClientUserAgentStaysTheSame();
    testUpgradeResponseHeaders(useTransformerStream: false);
    testUpgradeResponseHeaders(useTransformerStream: true);
    testInterleavedControlFrameDuringFragmentation();
  }
}

main() {
  new SecurityConfiguration(secure: false).runTests();
  new SecurityConfiguration(secure: true).runTests();
}
