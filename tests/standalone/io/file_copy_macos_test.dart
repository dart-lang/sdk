// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.
//
// Tests that File.copy on macOS clones a plain file where the file system
// supports it, and that every copy, cloned or not, matches what
// copyfile(COPYFILE_ALL) makes. See CanCloneInsteadOfCopy in
// runtime/bin/file_macos.cc.

import 'dart:ffi' as ffi;
import 'dart:io';

import "package:expect/async_helper.dart";
import "package:expect/expect.dart";
import 'package:ffi/ffi.dart';

@ffi.Native<
  ffi.Int Function(ffi.Pointer<ffi.Char>, ffi.Pointer<ffi.Char>, ffi.Uint32)
>()
external int clonefile(
  ffi.Pointer<ffi.Char> src,
  ffi.Pointer<ffi.Char> dst,
  int flags,
);

@ffi.Native<
  ffi.Int Function(
    ffi.Pointer<ffi.Char>,
    ffi.Pointer<ffi.Char>,
    ffi.Pointer<ffi.Void>,
    ffi.Uint32,
  )
>()
external int copyfile(
  ffi.Pointer<ffi.Char> from,
  ffi.Pointer<ffi.Char> to,
  ffi.Pointer<ffi.Void> state,
  int flags,
);

@ffi.Native<
  ffi.Int Function(
    ffi.Pointer<ffi.Char>,
    ffi.Pointer<ffi.Void>,
    ffi.Pointer<ffi.Void>,
    ffi.Size,
    ffi.UnsignedInt,
  )
>()
external int getattrlist(
  ffi.Pointer<ffi.Char> path,
  ffi.Pointer<ffi.Void> attrList,
  ffi.Pointer<ffi.Void> attrBuf,
  int attrBufSize,
  int options,
);

@ffi.Native<ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Char>)>()
external ffi.Pointer<ffi.Void> acl_from_text(ffi.Pointer<ffi.Char> text);

@ffi.Native<
  ffi.Int Function(ffi.Pointer<ffi.Char>, ffi.Int, ffi.Pointer<ffi.Void>)
>()
external int acl_set_file(
  ffi.Pointer<ffi.Char> path,
  int type,
  ffi.Pointer<ffi.Void> acl,
);

@ffi.Native<ffi.Int Function(ffi.Pointer<ffi.Void>)>()
external int acl_free(ffi.Pointer<ffi.Void> obj);

// From <copyfile.h>, <sys/acl.h>, <sys/attr.h> and <sys/stat.h>.
const ACL_TYPE_EXTENDED = 0x00000100;
const COPYFILE_ALL = 0xf;
const ATTR_BIT_MAP_COUNT = 5;
const ATTR_CMN_RETURNED_ATTRS = 0x80000000;
const ATTR_CMNEXT_EXT_FLAGS = 0x00000200;
const FSOPT_NOFOLLOW = 0x00000001;
const FSOPT_ATTR_CMN_EXTENDED = 0x00000020;
const EF_SHARES_ALL_BLOCKS = 0x00000040;

// Clones are recognized by their blocks, so every source has some.
final content = List<int>.generate(1 << 16, (i) => i & 0xff);

/// Whether [path] shares all of its blocks with another file, which is true
/// of a clone and false of a full copy.
bool sharesAllBlocks(String path) => using((arena) {
  // struct attrlist: two 16-bit fields, then five 32-bit attribute groups.
  final attrList = arena<ffi.Uint32>(6);
  attrList[0] = ATTR_BIT_MAP_COUNT;
  attrList[1] = ATTR_CMN_RETURNED_ATTRS;
  attrList[5] = ATTR_CMNEXT_EXT_FLAGS;
  // Returned: a 32-bit length, a five-group attribute_set_t, the 64-bit
  // extended flags.
  const size = 4 + 5 * 4 + 8;
  final buf = arena<ffi.Uint8>(size);
  final rc = getattrlist(
    path.toNativeUtf8(allocator: arena).cast(),
    attrList.cast(),
    buf.cast(),
    size,
    FSOPT_NOFOLLOW | FSOPT_ATTR_CMN_EXTENDED,
  );
  if (rc != 0) throw FileSystemException('getattrlist failed', path);
  // A volume that does not report the flags cannot share blocks either.
  final returnedForkAttrs = (buf + 20).cast<ffi.Uint32>().value;
  if ((returnedForkAttrs & ATTR_CMNEXT_EXT_FLAGS) == 0) return false;
  final extFlags = (buf + 24).cast<ffi.Uint64>().value;
  return (extFlags & EF_SHARES_ALL_BLOCKS) != 0;
});

/// Whether [dir]'s volume can clone at all, decided without File.copy so that
/// a regression in File.copy fails the clone checks instead of skipping them.
bool volumeClones(Directory dir) {
  final probe = File('${dir.path}/probe')..writeAsBytesSync(content);
  final clone = '${dir.path}/probe-clone';
  final rc = using(
    (arena) => clonefile(
      probe.path.toNativeUtf8(allocator: arena).cast(),
      clone.toNativeUtf8(allocator: arena).cast(),
      0,
    ),
  );
  probe.deleteSync();
  if (rc == 0) File(clone).deleteSync();
  return rc == 0;
}

/// Expects [path] to be a clone exactly when [cloned], on a volume that
/// [clones]; elsewhere nothing is a clone and only the other checks apply.
void expectClone(bool clones, String path, {required bool cloned}) {
  if (!clones) return;
  Expect.equals(cloned, sharesAllBlocks(path), path);
}

/// Copies [from] to [to] the way File.copy does when it does not clone.
void copyfileAll(String from, String to) {
  final rc = using(
    (arena) => copyfile(
      from.toNativeUtf8(allocator: arena).cast(),
      to.toNativeUtf8(allocator: arena).cast(),
      ffi.nullptr,
      COPYFILE_ALL,
    ),
  );
  Expect.equals(0, rc, 'copyfile $from $to');
}

String run(String executable, List<String> args) {
  final result = Process.runSync(executable, args);
  Expect.equals(0, result.exitCode, '$executable $args: ${result.stderr}');
  return result.stdout as String;
}

int groupOf(String path) => int.parse(run('/usr/bin/stat', ['-f', '%g', path]));

int flagsOf(String path) => int.parse(run('/usr/bin/stat', ['-f', '%f', path]));

String aclOf(String path) =>
    run('/bin/ls', ['-led', path]).split('\n').skip(1).join('\n');

int permissionsOf(String path) => File(path).statSync().mode & 0xfff;

File source(Directory dir, String name) =>
    File('${dir.path}/$name')..writeAsBytesSync(content);

void expectSameContent(File expected, File actual) {
  Expect.listEquals(expected.readAsBytesSync(), actual.readAsBytesSync());
}

void testClones(Directory dir, bool clones) {
  final src = source(dir, 'plain');
  final copy = src.copySync('${dir.path}/plain-copy');
  expectSameContent(src, copy);
  expectClone(clones, copy.path, cloned: true);
}

Future<void> testAsyncClones(Directory dir, bool clones) async {
  final src = source(dir, 'async');
  final copy = await src.copy('${dir.path}/async-copy');
  expectSameContent(src, copy);
  expectClone(clones, copy.path, cloned: true);
}

// A symbolic link source is copied as its target, never cloned as a link.
void testLinkSource(Directory dir, bool clones) {
  final target = source(dir, 'target');
  final link = Link('${dir.path}/link')..createSync(target.path);
  final copy = File(link.path).copySync('${dir.path}/link-copy');
  Expect.equals(
    FileSystemEntityType.file,
    FileSystemEntity.typeSync(copy.path, followLinks: false),
  );
  expectSameContent(target, copy);
  expectClone(clones, copy.path, cloned: true);
}

void testPermissionsAndModifiedTime(Directory dir) {
  final src = source(dir, 'mode');
  run('/bin/chmod', ['0640', src.path]);
  src.setLastModifiedSync(DateTime.utc(2001, 2, 3, 4, 5, 6, 7, 8));
  final copy = src.copySync('${dir.path}/mode-copy');
  Expect.equals(0x1a0, permissionsOf(copy.path));
  Expect.equals(src.lastModifiedSync(), copy.lastModifiedSync());
}

// clonefile clears setuid and setgid, which copyfile keeps unless the volume
// is mounted nosuid.
void testSetuidIsKept(Directory dir, bool clones) {
  final src = source(dir, 'setuid');
  run('/bin/chmod', ['4755', src.path]);
  final copy = src.copySync('${dir.path}/setuid-copy');
  copyfileAll(src.path, '${dir.path}/setuid-reference');
  Expect.equals(
    permissionsOf('${dir.path}/setuid-reference'),
    permissionsOf(copy.path),
  );
  expectClone(clones, copy.path, cloned: false);
}

void testAclIsKept(Directory dir) {
  final src = source(dir, 'acl');
  run('/bin/chmod', ['+a', 'everyone allow readextattr', src.path]);
  final copy = src.copySync('${dir.path}/acl-copy');
  Expect.isTrue(aclOf(src.path).contains('readextattr'));
  Expect.equals(aclOf(src.path), aclOf(copy.path));
}

void testExtendedAttributesAreKept(Directory dir) {
  final src = source(dir, 'xattr');
  run('/usr/bin/xattr', ['-w', 'org.dartlang.test', 'value', src.path]);
  final copy = src.copySync('${dir.path}/xattr-copy');
  Expect.equals(
    'value\n',
    run('/usr/bin/xattr', ['-p', 'org.dartlang.test', copy.path]),
  );
}

// Running as a user, a clone keeps the directory's group, where a full copy
// takes the source's. `everyone` is a group every user is a member of, and a
// temporary directory's group is not it.
void testGroupIsKept(Directory dir) {
  final src = source(dir, 'group');
  run('/usr/bin/chgrp', ['everyone', src.path]);
  Expect.notEquals(groupOf(dir.path), groupOf(src.path));
  final copy = src.copySync('${dir.path}/group-copy');
  Expect.equals(groupOf(src.path), groupOf(copy.path));
}

// copyfile drops some file flags, so a file with any is fully copied.
void testFlaggedFileIsCopied(Directory dir, bool clones) {
  final src = source(dir, 'flagged');
  run('/usr/bin/chflags', ['hidden', src.path]);
  final copy = src.copySync('${dir.path}/flagged-copy');
  Expect.equals(flagsOf(src.path), flagsOf(copy.path));
  expectClone(clones, copy.path, cloned: false);
}

// copyfile reapplies the quarantine attribute rather than copying it, so a
// quarantined file is fully copied.
void testQuarantinedFileIsCopied(Directory dir, bool clones) {
  final src = source(dir, 'quarantined');
  run('/usr/bin/xattr', [
    '-w',
    'com.apple.quarantine',
    '0081;00000000;Dart;',
    src.path,
  ]);
  final copy = src.copySync('${dir.path}/quarantined-copy');
  run('/usr/bin/xattr', ['-p', 'com.apple.quarantine', copy.path]);
  expectClone(clones, copy.path, cloned: false);
}

// A file without an ACL takes the entries its directory passes on, cloned or
// not.
void testInheritedAclIsKept(Directory dir, bool clones) {
  final sub = inheritingDir(dir, 'inherit');
  final src = source(dir, 'inherit-src');
  final copy = src.copySync('${sub.path}/copy');
  copyfileAll(src.path, '${sub.path}/reference');
  Expect.isTrue(aclOf(copy.path).contains('inherited'));
  Expect.equals(aclOf('${sub.path}/reference'), aclOf(copy.path));
  expectClone(clones, copy.path, cloned: true);
}

/// A directory that passes an ACL entry on to every file created in it.
Directory inheritingDir(Directory dir, String name) {
  final sub = Directory('${dir.path}/$name')..createSync();
  run('/bin/chmod', [
    '+a',
    'everyone deny execute,file_inherit,only_inherit',
    sub.path,
  ]);
  return sub;
}

// copyfile merges a file's ACL with the entries its new directory passes on,
// even when the file's ACL has the no_inherit flag. A clone of such a file
// would keep only the file's entries.
void testNoInheritAclIsMerged(Directory dir) {
  final sub = inheritingDir(dir, 'no-inherit');
  final src = source(dir, 'no-inherit-src');
  using((arena) {
    final acl = acl_from_text(
      ('!#acl 1 no_inherit\n'
              'group:ABCDEFAB-CDEF-ABCD-EFAB-CDEF0000000C:everyone:12:allow:'
              'readextattr\n')
          .toNativeUtf8(allocator: arena)
          .cast(),
    );
    Expect.notEquals(ffi.nullptr, acl);
    final rc = acl_set_file(
      src.path.toNativeUtf8(allocator: arena).cast(),
      ACL_TYPE_EXTENDED,
      acl,
    );
    acl_free(acl);
    Expect.equals(0, rc);
  });
  final copy = src.copySync('${sub.path}/copy');
  copyfileAll(src.path, '${sub.path}/reference');
  Expect.isTrue(aclOf(copy.path).contains('inherited'));
  Expect.equals(aclOf('${sub.path}/reference'), aclOf(copy.path));
}

// A dangling symbolic link at the destination fails the copy, as it does for
// copyfile, and its target is not created.
void testDanglingLinkDestination(Directory dir) {
  final src = source(dir, 'dangling-src');
  final link = Link('${dir.path}/dangling')..createSync('${dir.path}/absent');
  Expect.throws<FileSystemException>(() => src.copySync(link.path));
  Expect.isFalse(File('${dir.path}/absent').existsSync());
}

// A destination with a trailing slash names a directory, so the copy fails
// and no file is created under the name before the slash.
void testTrailingSlashDestination(Directory dir) {
  final src = source(dir, 'slash-src');
  Expect.throws<FileSystemException>(() => src.copySync('${dir.path}/slash/'));
  Expect.isFalse(File('${dir.path}/slash').existsSync());
}

// A destination path too long for the system fails the copy, whether it is
// that long as given or once a symbolic link in it is expanded, and no file
// is left where the returned File could not reach it.
void testLongDestination(Directory dir) {
  final src = source(dir, 'long-src');
  var deep = dir.path;
  while (deep.length < 900) {
    deep = '$deep/${'d' * 100}';
  }
  Directory(deep).createSync(recursive: true);
  final link = Link('${dir.path}/long-link')..createSync(deep);
  final name = 'f' * 200;
  Expect.throws<FileSystemException>(() => src.copySync('$deep/$name'));
  Expect.throws<FileSystemException>(() => src.copySync('${link.path}/$name'));
  Expect.isFalse(Directory(deep).listSync().any((e) => e.path.endsWith(name)));
}

// An existing destination is overwritten, as it is without cloning.
void testOverwrite(Directory dir) {
  final src = source(dir, 'overwrite');
  final dst = File('${dir.path}/overwrite-copy')..writeAsStringSync('old');
  src.copySync(dst.path);
  expectSameContent(src, dst);
}

void main() {
  if (!Platform.isMacOS) return;
  asyncTest(() async {
    final dir = Directory.systemTemp.createTempSync('dart-file-copy-macos');
    try {
      // Entries inherited from the temporary directory would give every source
      // an ACL, and a file with one is not cloned.
      run('/bin/chmod', ['-N', dir.path]);
      final clones = volumeClones(dir);
      if (!clones) print('${dir.path} cannot clone; checking full copies only');
      testClones(dir, clones);
      await testAsyncClones(dir, clones);
      testLinkSource(dir, clones);
      testPermissionsAndModifiedTime(dir);
      testSetuidIsKept(dir, clones);
      testAclIsKept(dir);
      testExtendedAttributesAreKept(dir);
      testGroupIsKept(dir);
      testFlaggedFileIsCopied(dir, clones);
      testQuarantinedFileIsCopied(dir, clones);
      testInheritedAclIsKept(dir, clones);
      testNoInheritAclIsMerged(dir);
      testDanglingLinkDestination(dir);
      testTrailingSlashDestination(dir);
      testLongDestination(dir);
      testOverwrite(dir);
    } finally {
      // rm, because a failure in testLongDestination leaves a file whose path
      // is too long to delete by name.
      run('/bin/rm', ['-rf', dir.path]);
    }
  });
}
