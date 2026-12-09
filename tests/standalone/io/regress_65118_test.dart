// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Regression test for https://github.com/dart-lang/sdk/issues/65118:
// Duplicating and closing a handle to a process's IOCP-associated socket from
// another process causes Windows to set FO_QUEUE_IRP_TO_THREAD on the socket's
// FILE_OBJECT, turning future overlapped I/O thread-bound. Verifies both that:
// 1. A Dart ThreadPool worker does not exit on idle timeout while it owns such
//    pending I/O.
// 2. Shared ServerSockets keep accepting connections after an IsolateGroup that
//    bound/accepted on the socket shuts down (AcceptEx must be issued on the
//    EventHandler thread rather than a worker thread).

// VMOptions=--worker-timeout-millis=100

import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:expect/async_helper.dart';
import 'package:expect/expect.dart';
import 'package:ffi/ffi.dart';

typedef HANDLE = Pointer<Void>;

const _processDupHandle = 0x0040;
const _processQueryInformation = 0x0400;
const _processHandleInformation = 51;
const _objectTypeInformation = 2;
const _statusSuccess = 0;
const _statusInfoLengthMismatch = 0xC0000004;

final class _ProcessHandleTableEntryInfo extends Struct {
  external HANDLE handleValue;

  @IntPtr()
  external int handleCount;

  @IntPtr()
  external int pointerCount;

  @Uint32()
  external int grantedAccess;

  @Uint32()
  external int objectTypeIndex;

  @Uint32()
  external int handleAttributes;

  @Uint32()
  external int reserved;
}

final class _ProcessHandleSnapshotInformation extends Struct {
  @IntPtr()
  external int numberOfHandles;

  @IntPtr()
  external int reserved;
}

final class _UnicodeString extends Struct {
  @Uint16()
  external int length;

  @Uint16()
  external int maximumLength;

  external Pointer<Utf16> buffer;
}

final class _PublicObjectTypeInformation extends Struct {
  external _UnicodeString typeName;

  @Array(22)
  external Array<Int32> reserved;
}

@Native<HANDLE Function()>(isLeaf: true)
external HANDLE GetCurrentProcess();

@Native<HANDLE Function(Uint32, Int32, Uint32)>(isLeaf: true)
external HANDLE OpenProcess(
  int dwDesiredAccess,
  int bInheritHandle,
  int dwProcessId,
);

@Native<
  Int32 Function(HANDLE, HANDLE, HANDLE, Pointer<HANDLE>, Uint32, Int32, Uint32)
>(isLeaf: true)
external int DuplicateHandle(
  HANDLE hSourceProcessHandle,
  HANDLE hSourceHandle,
  HANDLE hTargetProcessHandle,
  Pointer<HANDLE> lpTargetHandle,
  int dwDesiredAccess,
  int bInheritHandle,
  int dwOptions,
);

@Native<Int32 Function(HANDLE)>(isLeaf: true)
external int CloseHandle(HANDLE hObject);

@Native<
  Uint32 Function(HANDLE, Uint32, Pointer<Uint8>, Uint32, Pointer<Uint32>)
>(isLeaf: true)
external int NtQueryInformationProcess(
  HANDLE processHandle,
  int processInformationClass,
  Pointer<Uint8> processInformation,
  int processInformationLength,
  Pointer<Uint32> returnLength,
);

@Native<
  Uint32 Function(HANDLE, Uint32, Pointer<Uint8>, Uint32, Pointer<Uint32>)
>(isLeaf: true)
external int NtQueryObject(
  HANDLE handle,
  int objectInformationClass,
  Pointer<Uint8> objectInformation,
  int objectInformationLength,
  Pointer<Uint32> returnLength,
);

void duplicateAndCloseFileHandles(int targetPid) {
  final hProc = OpenProcess(
    _processDupHandle | _processQueryInformation,
    0,
    targetPid,
  );
  Expect.notEquals(0, hProc.address, 'OpenProcess($targetPid) failed');

  try {
    var bufferSize = 64 * 1024;
    final returnLength = Uint32List(1);
    late Uint8List buffer;
    while (true) {
      buffer = Uint8List(bufferSize);
      final status = NtQueryInformationProcess(
        hProc,
        _processHandleInformation,
        buffer.address,
        buffer.length,
        returnLength.address,
      );
      if (status == _statusSuccess) break;
      Expect.equals(_statusInfoLengthMismatch, status);
      bufferSize = returnLength[0] + 4096;
    }

    final header = Struct.create<_ProcessHandleSnapshotInformation>(buffer);
    final headerSize = sizeOf<_ProcessHandleSnapshotInformation>();
    final entrySize = sizeOf<_ProcessHandleTableEntryInfo>();
    final localHandle = calloc<HANDLE>();
    final typeBuffer = Uint8List(1024);
    final typeLen = Uint32List(1);
    var dupedFiles = 0;

    try {
      for (var i = 0; i < header.numberOfHandles; i++) {
        final entry = Struct.create<_ProcessHandleTableEntryInfo>(
          buffer,
          headerSize + i * entrySize,
        );
        if (DuplicateHandle(
              hProc,
              entry.handleValue,
              GetCurrentProcess(),
              localHandle,
              0,
              0,
              0,
            ) ==
            0) {
          continue;
        }
        final local = localHandle.value;
        try {
          if (NtQueryObject(
                local,
                _objectTypeInformation,
                typeBuffer.address,
                typeBuffer.length,
                typeLen.address,
              ) ==
              _statusSuccess) {
            final info = Struct.create<_PublicObjectTypeInformation>(
              typeBuffer,
            );
            final name = info.typeName.buffer.toDartString(
              length: info.typeName.length ~/ sizeOf<Uint16>(),
            );
            // WinSock sockets (\Device\Afd) are kernel File objects, so
            // inspecting 'File' handles covers sockets (and handles must be
            // duplicated first in order to query their type via NtQueryObject).
            if (name == 'File') {
              dupedFiles++;
            }
          }
        } finally {
          CloseHandle(local);
        }
      }
    } finally {
      calloc.free(localHandle);
    }

    Expect.isTrue(dupedFiles > 0, 'Expected to duplicate at least one File');
  } finally {
    CloseHandle(hProc);
  }
}

Future<void> _socketWorker((SendPort, int) args) async {
  final (mainPort, port) = args;
  final socket = await Socket.connect(InternetAddress.loopbackIPv4, port);
  final buffer = StringBuffer();
  var gotPing1 = false;
  var gotPing2 = false;

  final done = Completer<void>();
  socket.listen(
    (data) {
      buffer.write(utf8.decode(data));
      final text = buffer.toString();
      if (!gotPing1 && text.contains('ping1\n')) {
        gotPing1 = true;
        mainPort.send('got_ping1');
      }
      if (!gotPing2 && text.contains('ping2\n')) {
        gotPing2 = true;
        mainPort.send('got_ping2');
        if (!done.isCompleted) done.complete();
      }
    },
    onError: (Object error) {
      mainPort.send('error:$error');
      if (!done.isCompleted) done.complete();
    },
    onDone: () {
      if (!gotPing2) {
        mainPort.send('unexpected_eof');
      }
      if (!done.isCompleted) done.complete();
    },
  );

  mainPort.send('connected');
  await done.future;
  socket.destroy();
}

Future<void> runDuplicateAndCloseHelper() async {
  // Duplicate and close all File/socket handles from a second process to
  // trigger FO_QUEUE_IRP_TO_THREAD on open socket FILE_OBJECTs.
  final dupResult = await Process.run(Platform.executable, [
    ...Platform.executableArguments,
    Platform.script.toFilePath(),
    '--dup',
    '$pid',
  ]);
  Expect.equals(
    0,
    dupResult.exitCode,
    'dup helper failed: ${dupResult.stdout}\n${dupResult.stderr}',
  );
}

Future<void> runSharedServerIsolate(SendPort mainPort) async {
  final server = await ServerSocket.bind(
    InternetAddress.loopbackIPv4,
    0,
    shared: true,
  );
  final cmdPort = ReceivePort();
  StreamSubscription<Socket>? sub;

  mainPort.send([server.port, cmdPort.sendPort]);

  await for (final msg in cmdPort) {
    if (msg == 'listen') {
      sub = server.listen((s) {
        s.destroy();
        mainPort.send('accepted');
      });
    } else if (msg == 'close') {
      break;
    }
  }

  await sub?.cancel();
  await server.close();
  cmdPort.close();
}

Future<void> testWorkerTimeoutWithPendingIO() async {
  final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
  final serverConnFuture = server.first;

  final receivePort = ReceivePort();
  final events = StreamIterator<dynamic>(receivePort);

  try {
    await Isolate.spawn(_socketWorker, (receivePort.sendPort, server.port));

    Expect.isTrue(await events.moveNext());
    Expect.equals('connected', events.current);
    final serverConn = await serverConnFuture;

    try {
      await runDuplicateAndCloseHelper();

      // Complete the initial WSARecv so the worker re-issues a fresh WSARecv
      // after FO_QUEUE_IRP_TO_THREAD is set.
      serverConn.write('ping1\n');
      await serverConn.flush();

      Expect.isTrue(await events.moveNext());
      Expect.equals('got_ping1', events.current);

      // Wait well past --worker-timeout-millis=100 while the worker isolate
      // sits idle with a pending thread-bound WSARecv.
      await Future<void>.delayed(const Duration(milliseconds: 500));

      serverConn.write('ping2\n');
      await serverConn.flush();

      Expect.isTrue(await events.moveNext());
      Expect.equals('got_ping2', events.current);
    } finally {
      serverConn.destroy();
    }
  } finally {
    await events.cancel();
    receivePort.close();
    await server.close();
  }
}

Future<void> testSharedServerSocketAcrossIsolateGroupShutdown() async {
  final eventsPort = ReceivePort();
  final exitPort = ReceivePort();
  final events = StreamIterator<dynamic>(eventsPort);

  try {
    // Spawn a separate IsolateGroup with its own MutatorThreadPool.
    await Isolate.spawnUri(
      Platform.script,
      const ['--shared-server'],
      eventsPort.sendPort,
      onExit: exitPort.sendPort,
    );

    Expect.isTrue(await events.moveNext());
    final initMsg = events.current as List<dynamic>;
    final port = initMsg[0] as int;
    final cmdPort = initMsg[1] as SendPort;

    await runDuplicateAndCloseHelper();

    // Mirrors ListenSocket::kMaxPendingOrQueuedAccepts in eventhandler_win.h.
    // Connect concurrently before the spawned isolate listens and accept them
    // all so every pending AcceptEx is issued after FO_QUEUE_IRP_TO_THREAD is
    // set (even if an implementation pre-posts accepts on bind()).
    const maxPendingOrQueuedAccepts = 5;
    final drainClients = await Future.wait(
      List.generate(
        maxPendingOrQueuedAccepts,
        (_) => Socket.connect(InternetAddress.loopbackIPv4, port),
      ),
    );
    cmdPort.send('listen');
    for (var i = 0; i < maxPendingOrQueuedAccepts; i++) {
      Expect.isTrue(await events.moveNext());
      Expect.equals('accepted', events.current);
    }
    for (final c in drainClients) {
      c.destroy();
    }

    // Bind a second ServerSocket in the main IsolateGroup sharing the same OS
    // listening socket.
    final mainServer = await ServerSocket.bind(
      InternetAddress.loopbackIPv4,
      port,
      shared: true,
    );
    final accepted = Completer<Socket>();
    final mainSub = mainServer.listen((s) {
      if (!accepted.isCompleted) {
        accepted.complete(s);
      } else {
        s.destroy();
      }
    });

    try {
      // Shut down the spawned IsolateGroup; its MutatorThreadPool exits.
      cmdPort.send('close');
      await exitPort.first;
      await Future<void>.delayed(const Duration(milliseconds: 500));

      // The shared ServerSocket in main must still accept new connections.
      final client = await Socket.connect(InternetAddress.loopbackIPv4, port);
      try {
        final serverSocket = await accepted.future.timeout(
          const Duration(seconds: 3),
        );
        serverSocket.destroy();
      } finally {
        client.destroy();
      }
    } finally {
      await mainSub.cancel();
      await mainServer.close();
    }
  } finally {
    await events.cancel();
    eventsPort.close();
    exitPort.close();
  }
}

Future<void> main(List<String> args, [SendPort? replyPort]) async {
  if (!Platform.isWindows) return;

  DynamicLibrary.open('kernel32.dll');
  DynamicLibrary.open('ntdll.dll');

  if (args.length == 2 && args[0] == '--dup') {
    duplicateAndCloseFileHandles(int.parse(args[1]));
    return;
  }

  if (args.length == 1 && args[0] == '--shared-server') {
    await runSharedServerIsolate(replyPort!);
    return;
  }

  asyncStart();
  await testWorkerTimeoutWithPendingIO();
  await testSharedServerSocketAcrossIsolateGroupShutdown();
  asyncEnd();
}
