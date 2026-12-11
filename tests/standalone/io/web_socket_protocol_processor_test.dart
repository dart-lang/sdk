// Copyright (c) 2012, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

library dart._http;

import "dart:async";
import "dart:convert";
// ignore: IMPORT_INTERNAL_LIBRARY
import "dart:_http"
    show
        TestingClass$_WebSocketPerMessageDeflate,
        TestingClass$_WebSocketProtocolTransformer,
        Testing$_WebSocketProtocolTransformer;
import "dart:io";
import "dart:math";
import "dart:typed_data";

import "package:expect/async_helper.dart";
import "package:expect/expect.dart";

typedef _WebSocketProtocolTransformer =
    TestingClass$_WebSocketProtocolTransformer;
typedef _WebSocketPerMessageDeflate = TestingClass$_WebSocketPerMessageDeflate;

class WebSocketFrame {
  WebSocketFrame(int opcode, List<int> data);
}

// Class that when hooked up to the web socket protocol transformer will
// collect the message and expect it to be equal to the
// expectedMessage field when fully received.
class WebSocketMessageCollector {
  List<int>? expectedMessage;

  int messageCount = 0;

  var data;

  void Function()? onClosed;

  WebSocketMessageCollector(
    Stream stream, [
    List<int>? this.expectedMessage = null,
  ]) {
    stream.listen(onMessageData, onDone: onClosed, onError: onError);
  }

  void onMessageData(buffer) {
    if (buffer is String) {
      buffer = utf8.encode(buffer);
    }
    Expect.listEquals(expectedMessage!, buffer);
    messageCount++;
    data = buffer;
  }

  void onError(e, trace) {
    String msg = "Unexpected error $e";
    if (trace != null) msg += "\nStackTrace: $trace";
    Expect.fail(msg);
  }
}

// Web socket constants.
const int FRAME_OPCODE_TEXT = 1;
const int FRAME_OPCODE_BINARY = 2;

// Function for building a web socket frame.
List<int> createFrame(
  bool fin,
  int opcode,
  int? maskingKey,
  List<int> data,
  int offset,
  int count,
) {
  int frameSize = 2;
  if (count > 125) frameSize += 2;
  if (count > 65535) frameSize += 6;
  frameSize += count;
  // No masking.
  assert(maskingKey == null);
  List<int> frame = new Uint8List(frameSize);
  int frameIndex = 0;
  frame[frameIndex++] = (fin ? 0x80 : 0x00) | opcode;
  if (count < 126) {
    frame[frameIndex++] = count;
  } else if (count < 65536) {
    frame[frameIndex++] = 126;
    frame[frameIndex++] = count >> 8;
    frame[frameIndex++] = count & 0xFF;
  } else {
    frame[frameIndex++] = 127;
    for (int i = 0; i < 8; i++) {
      frame[frameIndex++] = count >> ((7 - i) * 8) & 0xFF;
    }
  }
  frame.setRange(frameIndex, frameIndex + count, data, offset);
  return frame;
}

// Test processing messages which are sent in a single frame.
void testFullMessages() {
  void testMessage(int opcode, List<int> message) {
    int messageCount = 0;
    // Use the same web socket protocol transformer for all frames.
    var transformer = new _WebSocketProtocolTransformer();
    var controller = new StreamController<List<int>>(sync: true);
    WebSocketMessageCollector mc = new WebSocketMessageCollector(
      controller.stream.transform(transformer),
      message,
    );

    List<int> frame = createFrame(
      true,
      opcode,
      null,
      message,
      0,
      message.length,
    );

    // Update the transformer with one big chunk.
    messageCount++;
    controller.add(frame);
    mc.onClosed = () {
      Expect.isNotNull(mc.data);
      Expect.equals(0, transformer.test$_state);

      mc.data = null;

      // Only run this part on small messages.
      if (message.length < 1000) {
        // Update the transformer one byte at the time.
        messageCount++;
        for (int i = 0; i < frame.length; i++) {
          controller.add(<int>[frame[i]]);
        }
        Expect.equals(0, transformer.test$_state);
        Expect.isNotNull(mc.data);
        mc.data = null;

        // Update the transformer two bytes at the time.
        messageCount++;
        for (int i = 0; i < frame.length; i += 2) {
          controller.add(frame.sublist(i, min(i + 2, frame.length)));
        }
        Expect.equals(0, transformer.test$_state);
        Expect.isNotNull(mc.data);
      }
      Expect.equals(messageCount, mc.messageCount);
      print("Messages test, messages $messageCount");
    };
    controller.close();
  }

  void runTest(int from, int to, int step) {
    for (int messageLength = from; messageLength < to; messageLength += step) {
      List<int> message = [for (int i = 0; i < messageLength; i++) i & 0x7F];
      testMessage(FRAME_OPCODE_TEXT, message);
      for (int i = 0; i < messageLength; i++) message[i] = i & 0xFF;
      testMessage(FRAME_OPCODE_BINARY, message);
    }
  }

  // Test different message sizes.
  runTest(0, 10, 1);
  runTest(120, 130, 1);
  runTest(0, 1000, 100);
  runTest(65534, 65537, 1);
}

// Test processing of frames which are split into fragments.
void testFragmentedMessages() {
  // Use the same web socket protocol transformer for all frames.
  var transformer = new _WebSocketProtocolTransformer();
  var controller = new StreamController<List<int>>(sync: true);
  WebSocketMessageCollector mc = new WebSocketMessageCollector(
    controller.stream.transform(transformer),
  );

  int messageCount = 0;
  int frameCount = 0;

  void testFragmentMessage(int opcode, List<int> message, int fragmentSize) {
    messageCount++;
    int messageIndex = 0;
    int remaining = message.length;
    bool firstFrame = true;
    bool lastFrame = false;
    while (!lastFrame) {
      int payloadSize = min(fragmentSize, remaining);
      lastFrame = payloadSize == remaining;
      List<int> frame = createFrame(
        lastFrame,
        firstFrame ? opcode : 0x00,
        null,
        message,
        messageIndex,
        payloadSize,
      );
      frameCount++;
      messageIndex += payloadSize;
      controller.add(frame);
      remaining -= payloadSize;
      firstFrame = false;
    }
  }

  void testMessageFragmentation(int opcode, List<int> message) {
    mc.expectedMessage = message;

    // Test with fragmenting the message in different fragment sizes.
    if (message.length <= 10) {
      for (int i = 1; i < 10; i++) {
        testFragmentMessage(opcode, message, i);
      }
    } else {
      testFragmentMessage(opcode, message, 10);
      testFragmentMessage(opcode, message, 100);
    }
  }

  void runTest(int from, int to, int step) {
    for (int messageLength = from; messageLength < to; messageLength += step) {
      List<int> message = [for (int i = 0; i < messageLength; i++) i & 0x7F];
      testMessageFragmentation(FRAME_OPCODE_TEXT, message);
      for (int i = 0; i < messageLength; i++) message[i] = i & 0xFF;
      testMessageFragmentation(FRAME_OPCODE_BINARY, message);
    }
  }

  // Test different message sizes.
  runTest(0, 10, 1);
  runTest(120, 130, 1);
  runTest(0, 1000, 100);
  runTest(65534, 65537, 1);
  print("Fragment messages test, messages $messageCount, frames $frameCount");
  Expect.equals(messageCount, mc.messageCount);
}

void testUnmaskedMessage() {
  var transformer = new _WebSocketProtocolTransformer(true);
  var controller = new StreamController<List<int>>(sync: true);
  asyncStart();
  controller.stream
      .transform(transformer)
      .listen(
        (_) {},
        onError: (e) {
          asyncEnd();
        },
      );
  var message = new Uint8List(10);
  List<int> frame = createFrame(
    true,
    FRAME_OPCODE_BINARY,
    null,
    message,
    0,
    message.length,
  );
  controller.add(frame);
}

void testMaxPayloadLengthRejectsOversizedFrame() {
  asyncStart();
  var transformer = new _WebSocketProtocolTransformer(false, null, 100);
  var controller = new StreamController<List<int>>(sync: true);
  controller.stream
      .transform(transformer)
      .listen(
        (_) {
          Expect.fail("No data should be delivered for an oversized frame");
        },
        onError: (e) {
          Expect.isTrue(
            e.toString().contains("exceeds"),
            "expected payload-length error, got: $e",
          );
          asyncEnd();
        },
      );
  var message = new Uint8List(200);
  List<int> frame = createFrame(
    true,
    FRAME_OPCODE_BINARY,
    null,
    message,
    0,
    message.length,
  );
  controller.add(frame);
}

void testMaxPayloadLengthDefaultAcceptsLargeFrame() {
  asyncStart();
  var transformer = new _WebSocketProtocolTransformer(false, null);
  var controller = new StreamController<List<int>>(sync: true);
  var message = new Uint8List(70000)
    ..[0] = 0xAB
    ..[69999] = 0xCD;
  int messageCount = 0;
  controller.stream
      .transform(transformer)
      .listen(
        (buffer) {
          Expect.listEquals(message, buffer);
          messageCount++;
        },
        onDone: () {
          Expect.equals(1, messageCount);
          asyncEnd();
        },
      );
  List<int> frame = createFrame(
    true,
    FRAME_OPCODE_BINARY,
    null,
    message,
    0,
    message.length,
  );
  controller.add(frame);
  controller.close();
}

void testReserved1WithoutNegotiatedExtensionRejected() {
  asyncStart();
  var transformer = new _WebSocketProtocolTransformer();
  var controller = new StreamController<List<int>>(sync: true);
  controller.stream
      .transform(transformer)
      .listen(
        (_) {
          Expect.fail("No data should be delivered for a reserved RSV1 bit");
        },
        onError: (e) {
          asyncEnd();
        },
      );
  controller.add(<int>[0xC2, 0]);
}

void testReserved1OnContinuationFrameRejected() {
  asyncStart();
  var transformer = new _WebSocketProtocolTransformer(
    false,
    new _WebSocketPerMessageDeflate(),
  );
  var controller = new StreamController<List<int>>(sync: true);
  controller.stream
      .transform(transformer)
      .listen(
        (_) {
          Expect.fail("No data should be delivered for a reserved RSV1 bit");
        },
        onError: (e) {
          asyncEnd();
        },
      );
  controller.add(<int>[FRAME_OPCODE_BINARY, 0]);
  controller.add(<int>[0xC0, 0]);
}

void testReserved1OnControlFrameRejected() {
  asyncStart();
  var transformer = new _WebSocketProtocolTransformer(
    false,
    new _WebSocketPerMessageDeflate(),
  );
  var controller = new StreamController<List<int>>(sync: true);
  controller.stream
      .transform(transformer)
      .listen(
        (_) {
          Expect.fail("No data should be delivered for a reserved RSV1 bit");
        },
        onError: (e) {
          asyncEnd();
        },
      );
  controller.add(<int>[0xC9, 0]);
}

void testControlFramePreservesCompressionState() {
  asyncStart();
  var outgoingDeflate = new _WebSocketPerMessageDeflate();
  var transformer = new _WebSocketProtocolTransformer(
    false,
    new _WebSocketPerMessageDeflate(),
  );
  var controller = new StreamController<List<int>>(sync: true);
  var message = <int>[for (int i = 0; i < 100; i++) i];
  var compressed = outgoingDeflate.processOutgoingMessage(message);
  Expect.isTrue(compressed.length > 1);
  var split = compressed.length ~/ 2;
  int messageCount = 0;
  controller.stream
      .transform(transformer)
      .listen(
        (buffer) {
          if (buffer is! List<int>) return;
          Expect.listEquals(message, buffer);
          messageCount++;
        },
        onDone: () {
          Expect.equals(1, messageCount);
          asyncEnd();
        },
      );
  var first = createFrame(
    false,
    FRAME_OPCODE_BINARY,
    null,
    compressed,
    0,
    split,
  );
  first[0] |= 0x40;
  controller.add(first);
  controller.add(<int>[0x89, 0]);
  controller.add(createFrame(true, 9, null, utf8.encode("ping"), 0, 4));
  controller.add(
    createFrame(true, 0, null, compressed, split, compressed.length - split),
  );
  controller.close();
}

void testInterleavedControlFramesPreserveFragmentedPayload() {
  asyncStart();
  var transformer = new _WebSocketProtocolTransformer();
  var controller = new StreamController<List<int>>(sync: true);
  var events = <dynamic>[];
  controller.stream
      .transform(transformer)
      .listen(
        events.add,
        onError: (e, st) => Expect.fail("Unexpected error: $e\n$st"),
        onDone: () {
          Expect.equals(5, events.length);
          Expect.listEquals(utf8.encode("ping-payload"), events[0].payload);
          Expect.listEquals(utf8.encode("pong-payload"), events[1].payload);
          Expect.listEquals(<int>[
            ...List<int>.filled(200, 0x41),
            0x42,
            0x42,
            0x42,
          ], events[2]);
          Expect.listEquals(const <int>[0xFF, 0xFE], events[3].payload);
          Expect.equals("hello 🌍", events[4]);
          asyncEnd();
        },
      );

  var p1 = List<int>.filled(200, 0x41);
  var p2 = <int>[0x42, 0x42, 0x42];
  var pingPayload = utf8.encode("ping-payload");
  var pongPayload = utf8.encode("pong-payload");
  controller.add(
    createFrame(false, FRAME_OPCODE_BINARY, null, p1, 0, p1.length),
  );
  var pingFrame = createFrame(
    true,
    9,
    null,
    pingPayload,
    0,
    pingPayload.length,
  );
  for (var b in pingFrame) {
    controller.add(<int>[b]);
  }
  controller.add(
    createFrame(true, 10, null, pongPayload, 0, pongPayload.length),
  );
  controller.add(createFrame(true, 0, null, p2, 0, p2.length));

  var textBytes = utf8.encode("hello 🌍");
  var split = textBytes.length - 2;
  controller.add(
    createFrame(false, FRAME_OPCODE_TEXT, null, textBytes, 0, split),
  );
  controller.add(createFrame(true, 9, null, const <int>[0xFF, 0xFE], 0, 2));
  controller.add(
    createFrame(true, 0, null, textBytes, split, textBytes.length - split),
  );
  controller.close();
}

void testInterleavedCloseFrameDoesNotCorruptCloseStatus() {
  asyncStart();
  var transformer = new _WebSocketProtocolTransformer();
  var controller = new StreamController<List<int>>(sync: true);
  controller.stream
      .transform(transformer)
      .listen(
        (data) => Expect.fail("Unexpected data: $data"),
        onError: (e, st) => Expect.fail("Unexpected error: $e\n$st"),
        onDone: () {
          Expect.equals(1000, transformer.closeCode);
          Expect.equals("bye", transformer.closeReason);
          asyncEnd();
        },
      );

  var p1 = List<int>.filled(20, 0x41);
  controller.add(
    createFrame(false, FRAME_OPCODE_BINARY, null, p1, 0, p1.length),
  );
  var closePayload = <int>[0x03, 0xE8, ...utf8.encode("bye")];
  controller.add(
    createFrame(true, 8, null, closePayload, 0, closePayload.length),
  );
  controller.close();
}

const _heFinalBlock = [0xf3, 0x48, 0x05, 0x00];
const _lloFinalBlock = [0xcb, 0xc9, 0xc9, 0x07, 0x00];

Future<void> testFinalDeflateBlocksThroughProtocolTransformer() async {
  // RFC 7692 permits DEFLATE blocks after BFINAL=1 and byte-boundary padding.
  // https://dartbug.com/64736
  const payload = [..._heFinalBlock, ..._lloFinalBlock, 0x00];
  for (final firstFrameLength in [payload.length, _heFinalBlock.length]) {
    final fragmented = firstFrameLength < payload.length;
    final first = createFrame(
      !fragmented,
      FRAME_OPCODE_TEXT,
      null,
      payload,
      0,
      firstFrameLength,
    );
    first[0] |= 0x40; // RSV1 is set only on the first frame.
    final frames = [
      first,
      if (fragmented)
        createFrame(
          true,
          0,
          null,
          payload,
          firstFrameLength,
          payload.length - firstFrameLength,
        ),
    ];
    final transformer = _WebSocketProtocolTransformer(
      false,
      _WebSocketPerMessageDeflate(),
    );
    final messages = await Stream<List<int>>.fromIterable(frames)
        .transform(transformer)
        .toList();
    Expect.listEquals(['Hello'], messages, 'fragmented=$fragmented');
  }
}

void testCompressedMessagesWithFinalBlocks() {
  const hello = [0xf3, 0x48, 0xcd, 0xc9, 0xc9, 0x07, 0x00];
  const empty = [0x03, 0x00];
  // RFC 7692 section 7.2.3.2: "Hello" referencing the preceding window.
  const helloWithContext = [0xf2, 0x00, 0x11, 0x00, 0x00];

  for (final serverSide in [false, true]) {
    // Use different settings for the two peers to exercise the receive direction.
    for (final (clientNoContextTakeover, serverNoContextTakeover) in [
      (false, true),
      (true, false),
    ]) {
      final noContextTakeover = serverSide
          ? clientNoContextTakeover
          : serverNoContextTakeover;
      final deflate = _WebSocketPerMessageDeflate(
        serverSide: serverSide,
        clientNoContextTakeover: clientNoContextTakeover,
        serverNoContextTakeover: serverNoContextTakeover,
      );
      final messages = <(List<int>, String)>[
        (
          [...empty, ..._heFinalBlock, ...empty, ..._lloFinalBlock, 0x00],
          'Hello',
        ),
        // Keep history within a message even when context takeover is off.
        ([...hello, ...helloWithContext], 'HelloHello'),
        // Also keep history between messages when context takeover is on.
        (noContextTakeover ? [...hello, 0x00] : helloWithContext, 'Hello'),
      ];
      for (final (payload, expected) in messages) {
        Expect.equals(
          expected,
          utf8.decode(deflate.processIncomingMessage(payload)),
        );
        Expect.equals(
          noContextTakeover,
          deflate.decoder == null,
          'serverSide=$serverSide, clientNoContextTakeover=$clientNoContextTakeover, '
          'serverNoContextTakeover=$serverNoContextTakeover',
        );
      }
    }
  }
}

void testLargeCompressedMessagesWithFinalBlocks() {
  // Cover output ending exactly at, and spanning several native 64 KiB buffers.
  final encoder = ZLibEncoder(raw: true);
  final last = utf8.encode('Hello');
  for (final length in [64 * 1024, 2 * 64 * 1024 + 17]) {
    final first = List<int>.generate(length, (i) => 65 + i % 26);
    final payload = [
      ...encoder.convert(first),
      ...encoder.convert([]),
      ...encoder.convert(last),
      0x00, // Empty stored block; the decoder appends 00 00 ff ff.
    ];
    final deflate = _WebSocketPerMessageDeflate();
    Expect.listEquals([
      ...first,
      ...last,
    ], deflate.processIncomingMessage(payload));
  }
}

void main() {
  asyncStart();
  testFullMessages();
  testFragmentedMessages();
  testUnmaskedMessage();
  testMaxPayloadLengthRejectsOversizedFrame();
  testMaxPayloadLengthDefaultAcceptsLargeFrame();
  testReserved1WithoutNegotiatedExtensionRejected();
  testReserved1OnContinuationFrameRejected();
  testReserved1OnControlFrameRejected();
  testControlFramePreservesCompressionState();
  testInterleavedControlFramesPreserveFragmentedPayload();
  testInterleavedCloseFrameDoesNotCorruptCloseStatus();
  asyncTest(testFinalDeflateBlocksThroughProtocolTransformer);
  testCompressedMessagesWithFinalBlocks();
  testLargeCompressedMessagesWithFinalBlocks();
  asyncEnd();
}
