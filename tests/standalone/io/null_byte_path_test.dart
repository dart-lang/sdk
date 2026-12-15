// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.
//
// Tests that paths containing null bytes (U+0000) are rejected at operation
// time across dart:io filesystem APIs and Unix domain sockets rather than
// being silently truncated by OS C-string APIs (CWE-158).

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:expect/async_helper.dart';
import 'package:expect/expect.dart';
import 'package:path/path.dart' as p;

bool isNullByteFileSystemException(Object e) =>
    e is FileSystemException &&
    (e.osError?.message.contains('null byte') ?? false);

bool isNullByteSocketException(Object e) =>
    e is SocketException && (e.osError?.message.contains('null byte') ?? false);

bool isNullByteProcessException(Object e) =>
    e is ProcessException && e.message.contains('null byte');

bool expectNullByteFileSystemException(Object exception) {
  Expect.isTrue(
    isNullByteFileSystemException(exception),
    'Expected a null-byte FileSystemException, got: $exception',
  );
  return true; // For use with `Expect.throws`.
}

bool expectNullByteSocketException(Object exception) {
  Expect.isTrue(
    isNullByteSocketException(exception),
    'Expected a null-byte SocketException, got: $exception',
  );
  return true; // For use with `Expect.throws`.
}

bool expectNullByteProcessException(Object exception) {
  Expect.isTrue(
    isNullByteProcessException(exception),
    'Expected a null-byte ProcessException, got: $exception',
  );
  return true; // For use with `Expect.throws`.
}

Future<void> asyncExpectThrowsNullByteProcessException(
  Future<Object?> future,
) async {
  final exception = await asyncExpectThrows<ProcessException>(future);
  expectNullByteProcessException(exception);
}

Future<FileSystemException> asyncExpectThrowsNullByteFileSystemException(
  Future<Object?> future,
) async {
  final exception = await asyncExpectThrows<FileSystemException>(future);
  expectNullByteFileSystemException(exception);
  return exception;
}

Future<void> asyncExpectThrowsNullByteSocketException(
  Future<Object?> future,
) async {
  final exception = await asyncExpectThrows<SocketException>(future);
  expectNullByteSocketException(exception);
}

Future<void> testFileOperations(Directory dir) async {
  final secretPath = p.join(dir.path, 'secret.txt');
  final secretFile = File(secretPath)..writeAsStringSync('TOP SECRET');
  final validPath = p.join(dir.path, 'valid.txt');
  final validFile = File(validPath)..writeAsStringSync('valid');

  final badPaths = <String>[
    '$secretPath\x00.png',
    '$secretPath\x00',
    '\x00',
    '$secretPath\x00/sub.png',
  ];

  for (final badPath in badPaths) {
    final f = File(badPath);

    // Existence checks return false (never match secret.txt).
    Expect.isFalse(f.existsSync(), 'existsSync should be false for $badPath');
    Expect.isFalse(await f.exists(), 'exists should be false for $badPath');

    // Open / read / write fail with FileSystemException.
    Expect.throws<FileSystemException>(
      () => f.openSync(),
      expectNullByteFileSystemException,
    );
    Expect.throws<FileSystemException>(
      () => f.openSync(mode: FileMode.write),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(f.open());
    await asyncExpectThrowsNullByteFileSystemException(
      f.open(mode: FileMode.write),
    );

    Expect.throws<FileSystemException>(
      () => f.readAsBytesSync(),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(f.readAsBytes());
    Expect.throws<FileSystemException>(
      () => f.readAsStringSync(),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(f.readAsString());

    Expect.throws<FileSystemException>(
      () => f.writeAsStringSync('OVERWRITTEN'),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(
      f.writeAsString('OVERWRITTEN'),
    );

    // Stream openRead / openWrite.
    final source = f.openRead();
    await asyncExpectThrowsNullByteFileSystemException(source.toList());

    final sink = f.openWrite();
    sink.write('OVERWRITTEN');
    await asyncExpectThrowsNullByteFileSystemException(sink.close());

    final flushSink = f.openWrite();
    flushSink.write('OVERWRITTEN');
    await asyncExpectThrowsNullByteFileSystemException(flushSink.flush());
    await asyncExpectThrowsNullByteFileSystemException(flushSink.close());

    final emptySink = f.openWrite();
    await asyncExpectThrowsNullByteFileSystemException(emptySink.close());

    // Create (non-recursive and recursive).
    Expect.throws<FileSystemException>(
      () => f.createSync(),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(f.create());
    Expect.throws<FileSystemException>(
      () => f.createSync(recursive: true),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(
      f.create(recursive: true),
    );

    // Delete (non-recursive and recursive).
    Expect.throws<FileSystemException>(
      () => f.deleteSync(),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(f.delete());
    Expect.throws<FileSystemException>(
      () => f.deleteSync(recursive: true),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(
      f.delete(recursive: true),
    );

    // Metadata / length / timestamps / realpath.
    Expect.throws<FileSystemException>(
      () => f.lengthSync(),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(f.length());
    Expect.throws<FileSystemException>(
      () => f.lastAccessedSync(),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(f.lastAccessed());
    Expect.throws<FileSystemException>(
      () => f.setLastAccessedSync(DateTime.now()),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(
      f.setLastAccessed(DateTime.now()),
    );
    Expect.throws<FileSystemException>(
      () => f.lastModifiedSync(),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(f.lastModified());
    Expect.throws<FileSystemException>(
      () => f.setLastModifiedSync(DateTime.now()),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(
      f.setLastModified(DateTime.now()),
    );
    Expect.throws<FileSystemException>(
      () => f.resolveSymbolicLinksSync(),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(
      f.resolveSymbolicLinks(),
    );

    // Rename: both source with null byte and target with null byte.
    Expect.throws<FileSystemException>(
      () => f.renameSync(p.join(dir.path, 'renamed.txt')),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(
      f.rename(p.join(dir.path, 'renamed.txt')),
    );
    Expect.throws<FileSystemException>(
      () => validFile.renameSync(badPath),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(
      validFile.rename(badPath),
    );

    // Copy: both source with null byte and target with null byte.
    Expect.throws<FileSystemException>(
      () => f.copySync(p.join(dir.path, 'copied.txt')),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(
      f.copy(p.join(dir.path, 'copied.txt')),
    );
    Expect.throws<FileSystemException>(
      () => validFile.copySync(badPath),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(validFile.copy(badPath));

    // Stat returns notFound.
    Expect.equals(FileSystemEntityType.notFound, f.statSync().type);
    Expect.equals(FileSystemEntityType.notFound, (await f.stat()).type);
  }

  // Recursive create with non-existent parent must not create parent directory.
  final nonExistentParent = Directory(p.join(dir.path, 'no_parent_file'));
  final badNestedFile = File(p.join(nonExistentParent.path, 'a\x00.png'));
  Expect.throws<FileSystemException>(
    () => badNestedFile.createSync(recursive: true),
    expectNullByteFileSystemException,
  );
  Expect.isFalse(nonExistentParent.existsSync());
  await asyncExpectThrowsNullByteFileSystemException(
    badNestedFile.create(recursive: true),
  );
  Expect.isFalse(nonExistentParent.existsSync());

  // Verify original files are completely untouched and no extra files were
  // created in the directory.
  Expect.isTrue(secretFile.existsSync());
  Expect.equals('TOP SECRET', secretFile.readAsStringSync());
  Expect.isTrue(validFile.existsSync());
  Expect.equals('valid', validFile.readAsStringSync());
  Expect.setEquals({
    'secret.txt',
    'valid.txt',
  }, dir.listSync().map((e) => p.basename(e.path)));
}

Future<void> testFromRawPath(Directory dir) async {
  final secretPath = p.join(dir.path, 'raw_secret.txt');
  File(secretPath).writeAsStringSync('RAW SECRET');

  // Interior null byte in rawPath.
  final interiorRaw = utf8.encode('$secretPath\x00.png');
  final interiorFile = File.fromRawPath(interiorRaw);
  Expect.isFalse(interiorFile.existsSync());
  Expect.isFalse(await interiorFile.exists());
  Expect.throws<FileSystemException>(
    () => interiorFile.readAsStringSync(),
    expectNullByteFileSystemException,
  );
  await asyncExpectThrowsNullByteFileSystemException(
    interiorFile.readAsString(),
  );

  // Double trailing null byte in rawPath (so .path has trailing U+0000).
  final doubleNullRaw = utf8.encode('$secretPath\x00\x00');
  final doubleNullFile = File.fromRawPath(doubleNullRaw);
  Expect.isFalse(doubleNullFile.existsSync());
  Expect.throws<FileSystemException>(
    () => doubleNullFile.readAsStringSync(),
    expectNullByteFileSystemException,
  );
  await asyncExpectThrowsNullByteFileSystemException(
    doubleNullFile.readAsString(),
  );

  // Single trailing null byte is valid (stripped by .path, no divergence),
  // and mutating the caller's Uint8List afterwards must not mutate _rawPath.
  final singleNullRaw = utf8.encode('$secretPath\x00');
  final validRawFile = File.fromRawPath(singleNullRaw);
  Expect.equals(secretPath, validRawFile.path);
  // Mutating the original buffer to inject an interior null byte has no effect
  // because the input array was copied.
  singleNullRaw[0] = 0;
  Expect.isTrue(validRawFile.existsSync());
  Expect.equals('RAW SECRET', validRawFile.readAsStringSync());

  // Empty Uint8List must not throw StateError on construction.
  final emptyRawFile = File.fromRawPath(Uint8List(0));
  Expect.equals('', emptyRawFile.path);
  Expect.isFalse(emptyRawFile.existsSync());
  Expect.throws<FileSystemException>(() => emptyRawFile.openSync());
}

Future<void> testDirectoryOperations(Directory dir) async {
  final subPath = p.join(dir.path, 'secret_dir');
  final subDir = Directory(subPath)..createSync();
  File(p.join(subPath, 'inside.txt')).writeAsStringSync('inside');
  final validDirPath = p.join(dir.path, 'valid_dir');
  final validDir = Directory(validDirPath)..createSync();

  final badPaths = <String>['$subPath\x00.png', '$subPath\x00', '\x00'];

  final originalCwd = Directory.current;
  for (final badPath in badPaths) {
    final d = Directory(badPath);

    Expect.isFalse(d.existsSync());
    Expect.isFalse(await d.exists());

    Expect.throws<FileSystemException>(
      () => d.createSync(),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(d.create());
    Expect.throws<FileSystemException>(
      () => d.createSync(recursive: true),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(
      d.create(recursive: true),
    );

    Expect.throws<FileSystemException>(
      () => d.deleteSync(),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(d.delete());
    Expect.throws<FileSystemException>(
      () => d.deleteSync(recursive: true),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(
      d.delete(recursive: true),
    );

    final syncException = Expect.throws<FileSystemException>(
      () => d.listSync(),
      expectNullByteFileSystemException,
    );
    Expect.equals('$badPath${Platform.pathSeparator}', syncException.path);
    final dirListing = d.list();
    final asyncException = await asyncExpectThrows<FileSystemException>(
      dirListing.toList(),
    );
    expectNullByteFileSystemException(asyncException);
    Expect.equals('$badPath${Platform.pathSeparator}', asyncException.path);

    Expect.throws<FileSystemException>(
      () => d.createTempSync('pfx'),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(d.createTemp('pfx'));

    // Directory.rename: both source and target.
    Expect.throws<FileSystemException>(
      () => d.renameSync(p.join(dir.path, 'renamed_dir')),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(
      d.rename(p.join(dir.path, 'renamed_dir')),
    );
    Expect.throws<FileSystemException>(
      () => validDir.renameSync(badPath),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(
      validDir.rename(badPath),
    );

    // Directory.current = ...
    Expect.throws<FileSystemException>(
      () => Directory.current = badPath,
      expectNullByteFileSystemException,
    );
    Expect.throws<FileSystemException>(
      () => Directory.current = d,
      expectNullByteFileSystemException,
    );
    Expect.equals(originalCwd.path, Directory.current.path);
  }

  // createTemp with null byte in prefix (interior and trailing).
  for (final badPrefix in ['pfx\x00.tmp', 'pfx\x00', '\x00']) {
    Expect.throws<FileSystemException>(
      () => dir.createTempSync(badPrefix),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(
      dir.createTemp(badPrefix),
    );
  }

  // Recursive create with non-existent parent must not create parent directory.
  final nonExistentParent = Directory(p.join(dir.path, 'no_parent_dir'));
  final badNestedDir = Directory(p.join(nonExistentParent.path, 'sub\x00.tmp'));
  Expect.throws<FileSystemException>(
    () => badNestedDir.createSync(recursive: true),
    expectNullByteFileSystemException,
  );
  Expect.isFalse(nonExistentParent.existsSync());
  await asyncExpectThrowsNullByteFileSystemException(
    badNestedDir.create(recursive: true),
  );
  Expect.isFalse(nonExistentParent.existsSync());

  // Directory.fromRawPath with interior null byte.
  final rawBadDir = Directory.fromRawPath(utf8.encode('$subPath\x00.png'));
  Expect.isFalse(rawBadDir.existsSync());
  Expect.throws<FileSystemException>(
    () => rawBadDir.listSync(),
    expectNullByteFileSystemException,
  );
  await asyncExpectThrowsNullByteFileSystemException(rawBadDir.list().toList());
  Expect.throws<FileSystemException>(
    () => Directory.current = rawBadDir,
    expectNullByteFileSystemException,
  );

  // Verify original directories untouched.
  Expect.isTrue(subDir.existsSync());
  Expect.isTrue(File(p.join(subPath, 'inside.txt')).existsSync());
  Expect.isTrue(validDir.existsSync());
}

Future<void> testLinkOperations(Directory dir) async {
  final targetFile = File(p.join(dir.path, 'link_target.txt'))
    ..writeAsStringSync('target');
  final validLinkPath = p.join(dir.path, 'valid_link');
  final validLink = Link(validLinkPath);
  try {
    validLink.createSync(targetFile.path);
  } on FileSystemException {
    // On Windows without Developer Mode / elevated privileges, symlink creation
    // may be disallowed; still test null-byte rejection before OS calls.
  }
  final hasValidLink = validLink.existsSync();

  final badPaths = <String>[
    '$validLinkPath\x00.lnk',
    '$validLinkPath\x00',
    '\x00',
  ];

  for (final badPath in badPaths) {
    final l = Link(badPath);

    Expect.isFalse(l.existsSync());
    Expect.isFalse(await l.exists());

    // Link.create: null byte in link path.
    Expect.throws<FileSystemException>(
      () => l.createSync(targetFile.path),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(
      l.create(targetFile.path),
    );

    // Link.create: null byte in target.
    final newLink = Link(p.join(dir.path, 'should_not_create_link'));
    final createSyncException = Expect.throws<FileSystemException>(
      () => newLink.createSync(badPath),
      expectNullByteFileSystemException,
    );
    Expect.isTrue(createSyncException.message.contains(badPath));
    final createAsyncException =
        await asyncExpectThrowsNullByteFileSystemException(
          newLink.create(badPath),
        );
    Expect.isTrue(createAsyncException.message.contains(badPath));
    Expect.isFalse(newLink.existsSync());

    // Link.delete / target / rename.
    Expect.throws<FileSystemException>(
      () => l.deleteSync(),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(l.delete());
    Expect.throws<FileSystemException>(
      () => l.targetSync(),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(l.target());
    Expect.throws<FileSystemException>(
      () => l.renameSync(p.join(dir.path, 'renamed_link')),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(
      l.rename(p.join(dir.path, 'renamed_link')),
    );

    if (hasValidLink) {
      Expect.throws<FileSystemException>(
        () => validLink.renameSync(badPath),
        expectNullByteFileSystemException,
      );
      await asyncExpectThrowsNullByteFileSystemException(
        validLink.rename(badPath),
      );

      // Link.update with invalid target must NOT delete the existing link!
      final updateSyncException = Expect.throws<FileSystemException>(
        () => validLink.updateSync(badPath),
        expectNullByteFileSystemException,
      );
      Expect.isTrue(updateSyncException.message.contains(badPath));
      Expect.isTrue(validLink.existsSync());
      final updateAsyncException =
          await asyncExpectThrowsNullByteFileSystemException(
            validLink.update(badPath),
          );
      Expect.isTrue(updateAsyncException.message.contains(badPath));
      Expect.isTrue(validLink.existsSync());
    }
  }

  // Recursive Link.create with invalid path or target must not create parent.
  final nonExistentParent = Directory(p.join(dir.path, 'no_parent_link'));
  Expect.throws<FileSystemException>(
    () =>
        Link(p.join(nonExistentParent.path, 'l\x00.lnk'))
            .createSync(targetFile.path, recursive: true),
    expectNullByteFileSystemException,
  );
  Expect.isFalse(nonExistentParent.existsSync());
  Expect.throws<FileSystemException>(
    () =>
        Link(p.join(nonExistentParent.path, 'l'))
            .createSync('${targetFile.path}\x00.png', recursive: true),
    expectNullByteFileSystemException,
  );
  Expect.isFalse(nonExistentParent.existsSync());
  await asyncExpectThrowsNullByteFileSystemException(
    Link(p.join(nonExistentParent.path, 'l'))
        .create('${targetFile.path}\x00.png', recursive: true),
  );
  Expect.isFalse(nonExistentParent.existsSync());

  if (hasValidLink) {
    Expect.isTrue(validLink.existsSync());
    Expect.equals(targetFile.path, validLink.targetSync());
  }
}

Future<void> testStaticEntityAndWatch(Directory dir) async {
  final existingPath = p.join(dir.path, 'stat_target.txt');
  File(existingPath).writeAsStringSync('hello');

  for (final badPath in [
    '$existingPath\x00.png',
    '$existingPath\x00',
    '\x00',
  ]) {
    // FileSystemEntity.type / isFile / isDirectory / isLink
    Expect.equals(
      FileSystemEntityType.notFound,
      FileSystemEntity.typeSync(badPath),
    );
    Expect.equals(
      FileSystemEntityType.notFound,
      await FileSystemEntity.type(badPath),
    );
    Expect.isFalse(FileSystemEntity.isFileSync(badPath));
    Expect.isFalse(await FileSystemEntity.isFile(badPath));
    Expect.isFalse(FileSystemEntity.isDirectorySync(badPath));
    Expect.isFalse(await FileSystemEntity.isDirectory(badPath));
    Expect.isFalse(FileSystemEntity.isLinkSync(badPath));
    Expect.isFalse(await FileSystemEntity.isLink(badPath));

    // FileStat.stat / statSync
    Expect.equals(
      FileSystemEntityType.notFound,
      FileStat.statSync(badPath).type,
    );
    Expect.equals(
      FileSystemEntityType.notFound,
      (await FileStat.stat(badPath)).type,
    );

    // FileSystemEntity.identical / identicalSync (both argument positions)
    Expect.throws<FileSystemException>(
      () => FileSystemEntity.identicalSync(badPath, existingPath),
      expectNullByteFileSystemException,
    );
    Expect.throws<FileSystemException>(
      () => FileSystemEntity.identicalSync(existingPath, badPath),
      expectNullByteFileSystemException,
    );
    await asyncExpectThrowsNullByteFileSystemException(
      FileSystemEntity.identical(badPath, existingPath),
    );
    await asyncExpectThrowsNullByteFileSystemException(
      FileSystemEntity.identical(existingPath, badPath),
    );

    // FileSystemEntity.watch
    if (FileSystemEntity.isWatchSupported) {
      await asyncExpectThrowsNullByteFileSystemException(
        Directory(badPath).watch().first,
      );
    }
  }

  if (FileSystemEntity.isWatchSupported) {
    final missingPath = p.join(dir.path, 'no_such_watch_dir');
    // Burst synchronous failed watches (exceeding typical Linux
    // fs.inotify.max_user_instances limits) for both null-byte and
    // non-existent paths must not exhaust watcher resources or crash with an
    // uncaught OSError.
    await [
      for (var i = 0; i < 300; i++) ...[
        asyncExpectThrowsNullByteFileSystemException(
          Directory('$existingPath\x00.$i').watch().first,
        ),
        // macOS allows watching non-existing paths.
        if (!Platform.isMacOS)
          asyncExpectThrows<FileSystemException>(
            Directory(missingPath).watch().first,
          ),
      ],
    ].wait;

    // Verify a valid watch starts cleanly and delivers events after failed
    // watches (watcher re-initialization), and continues delivering events
    // across failed watches while active (non-empty _watchedPaths branch).
    final watchDir = Directory(p.join(dir.path, 'watch_test'))..createSync();
    final firstFile = Completer<void>();
    final secondFile = Completer<void>();
    final sub = watchDir.watch().listen(
      (event) {
        if (event is FileSystemCreateEvent) {
          if (event.path.endsWith('after_failed.txt') &&
              !firstFile.isCompleted) {
            firstFile.complete();
          } else if (event.path.endsWith('during_active.txt') &&
              !secondFile.isCompleted) {
            secondFile.complete();
          }
        }
      },
      onError: (Object e, StackTrace st) {
        if (!firstFile.isCompleted) firstFile.completeError(e, st);
        if (!secondFile.isCompleted) secondFile.completeError(e, st);
      },
    );
    try {
      File(p.join(watchDir.path, 'after_failed.txt')).createSync();
      await firstFile.future;

      await asyncExpectThrowsNullByteFileSystemException(
        Directory('${watchDir.path}\x00.png').watch().first,
      );
      // macOS allows watching non-existing paths.
      if (!Platform.isMacOS) {
        await asyncExpectThrows<FileSystemException>(
          Directory(missingPath).watch().first,
        );
      }

      File(p.join(watchDir.path, 'during_active.txt')).createSync();
      await secondFile.future;
    } finally {
      await sub.cancel();
    }
  }
}

Future<void> testUnixDomainSockets(Directory dir) async {
  if (!Platform.isLinux && !Platform.isMacOS && !Platform.isAndroid) {
    return;
  }

  final sockPath = p.join(dir.path, 'real.sock');
  final validAddr = InternetAddress(sockPath, type: InternetAddressType.unix);
  ServerSocket? server;
  try {
    server = await ServerSocket.bind(validAddr, 0);
  } on SocketException catch (e) {
    // On Android emulators running as non-root `shell`, SELinux denies
    // creating filesystem Unix domain sockets in `/data/local/tmp` (EACCES).
    // Still exercise null-byte rejection and abstract namespace sockets.
    const eacces = 13;
    if (!Platform.isAndroid || e.osError?.errorCode != eacces) {
      rethrow;
    }
  }
  try {
    final badAddrs = <InternetAddress>[
      InternetAddress('$sockPath\x00.fake', type: InternetAddressType.unix),
      InternetAddress('$sockPath\x00', type: InternetAddressType.unix),
      InternetAddress.fromRawAddress(
        utf8.encode('$sockPath\x00.fake'),
        type: InternetAddressType.unix,
      ),
      InternetAddress.fromRawAddress(
        utf8.encode('$sockPath\x00\x00'),
        type: InternetAddressType.unix,
      ),
    ];

    for (final badAddr in badAddrs) {
      await asyncExpectThrowsNullByteSocketException(
        ServerSocket.bind(badAddr, 0),
      );
      await asyncExpectThrowsNullByteSocketException(
        RawServerSocket.bind(badAddr, 0),
      );
      await asyncExpectThrowsNullByteSocketException(
        Socket.connect(badAddr, 0),
      );
      await asyncExpectThrowsNullByteSocketException(
        RawSocket.connect(badAddr, 0),
      );
      await asyncExpectThrowsNullByteSocketException(
        Socket.connect(validAddr, 0, sourceAddress: badAddr),
      );
    }

    // Binding a non-existent path with trailing/interior null byte must fail
    // and must not create the socket file at any NUL-terminated prefix.
    final neverCreatedPath = p.join(dir.path, 'never_created.sock');
    for (final badBindPath in [
      '$neverCreatedPath\x00.fake',
      '$neverCreatedPath\x00',
    ]) {
      await asyncExpectThrowsNullByteSocketException(
        ServerSocket.bind(
          InternetAddress(badBindPath, type: InternetAddressType.unix),
          0,
        ),
      );
      var cursor = -1;
      while ((cursor = badBindPath.indexOf('\x00', cursor + 1)) >= 0) {
        Expect.equals(
          FileSystemEntityType.notFound,
          FileSystemEntity.typeSync(badBindPath.substring(0, cursor)),
        );
      }
    }

    // Verify Linux/Android '@' abstract namespace sockets still work while
    // rejecting embedded null bytes.
    if (Platform.isLinux || Platform.isAndroid) {
      final unique = p.basename(dir.path);
      final abstractAddr = InternetAddress(
        '@dart_null_byte_test_$unique',
        type: InternetAddressType.unix,
      );
      final abstractServer = await ServerSocket.bind(abstractAddr, 0);
      try {
        final badAbstract = InternetAddress(
          '@dart_null_byte_test_$unique\x00.fake',
          type: InternetAddressType.unix,
        );
        await asyncExpectThrowsNullByteSocketException(
          Socket.connect(badAbstract, 0),
        );
        final client = await Socket.connect(abstractAddr, 0);
        client.destroy();
      } finally {
        await abstractServer.close();
      }
    }
  } finally {
    await server?.close();
  }
}

Future<void> testProcessOperations(Directory dir) async {
  if (Platform.isIOS) {
    // iOS does not allow spawning child processes.
    return;
  }

  final exe = Platform.resolvedExecutable;
  final badExecutables = <String>['$exe\x00.safe', '$exe\x00', '\x00'];

  for (final badExe in badExecutables) {
    for (final runInShell in [false, true]) {
      Expect.throws<ProcessException>(
        () => Process.runSync(badExe, ['--version'], runInShell: runInShell),
        expectNullByteProcessException,
      );
      await asyncExpectThrowsNullByteProcessException(
        Process.run(badExe, ['--version'], runInShell: runInShell),
      );
      await asyncExpectThrowsNullByteProcessException(
        Process.start(badExe, ['--version'], runInShell: runInShell),
      );
    }
  }

  // Null byte in workingDirectory.
  for (final badDir in ['${dir.path}\x00/allowed', '${dir.path}\x00', '\x00']) {
    Expect.throws<ProcessException>(
      () => Process.runSync(exe, ['--version'], workingDirectory: badDir),
      expectNullByteProcessException,
    );
    await asyncExpectThrowsNullByteProcessException(
      Process.run(exe, ['--version'], workingDirectory: badDir),
    );
    await asyncExpectThrowsNullByteProcessException(
      Process.start(exe, ['--version'], workingDirectory: badDir),
    );
  }

  // Null byte in arguments.
  for (final badArg in ['--version\x00ignored', '--version\x00', '\x00']) {
    Expect.throws<ProcessException>(
      () => Process.runSync(exe, [badArg]),
      expectNullByteProcessException,
    );
    await asyncExpectThrowsNullByteProcessException(Process.run(exe, [badArg]));
    await asyncExpectThrowsNullByteProcessException(
      Process.start(exe, [badArg]),
    );
  }

  // Null byte in environment key or value.
  for (final badEnv in [
    {'BAD\x00KEY': 'value'},
    {'GOOD_KEY': 'val\x00ignored'},
  ]) {
    Expect.throws<ProcessException>(
      () => Process.runSync(exe, ['--version'], environment: badEnv),
      expectNullByteProcessException,
    );
    await asyncExpectThrowsNullByteProcessException(
      Process.run(exe, ['--version'], environment: badEnv),
    );
    await asyncExpectThrowsNullByteProcessException(
      Process.start(exe, ['--version'], environment: badEnv),
    );
  }
}

Future<void> main() async {
  asyncStart();
  final dir = Directory.systemTemp.createTempSync('dart_null_byte_path_test');
  try {
    await testFileOperations(dir);
    await testFromRawPath(dir);
    await testDirectoryOperations(dir);
    await testLinkOperations(dir);
    await testStaticEntityAndWatch(dir);
    await testUnixDomainSockets(dir);
    await testProcessOperations(dir);
  } finally {
    dir.deleteSync(recursive: true);
  }
  asyncEnd();
}
