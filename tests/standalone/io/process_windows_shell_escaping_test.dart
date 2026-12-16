// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.
//
// Verify that Windows process spawning escapes arguments for `cmd.exe` when
// running batch files or `runInShell: true`, and rejects inputs that can't be
// escaped (RFC-0002, BatBadBut).

import 'dart:convert';
import 'dart:io';

import 'package:expect/expect.dart';

const _childEnvKey = 'DART_WINDOWS_SHELL_ESCAPING_TEST_CHILD';

// Resolves any relative `--packages=` path so child invocations work regardless
// of `workingDirectory`.
List<String> _resolvedExecutableArguments() {
  return [
    for (final arg in Platform.executableArguments)
      if (arg.startsWith('--packages='))
        '--packages=${File(arg.substring('--packages='.length)).absolute.path}'
      else
        arg,
  ];
}

List<String> _runAndDecodeArgs(
  String executable,
  List<String> arguments, {
  bool runInShell = false,
  String? workingDirectory,
  Map<String, String>? environment,
  bool includeParentEnvironment = true,
}) {
  final result = Process.runSync(
    executable,
    arguments,
    runInShell: runInShell,
    workingDirectory: workingDirectory,
    environment: {_childEnvKey: '1', if (environment != null) ...environment},
    includeParentEnvironment: includeParentEnvironment,
    stdoutEncoding: utf8,
    stderrEncoding: utf8,
  );
  Expect.equals(
    0,
    result.exitCode,
    'runSync failed for $executable $arguments: '
    'stdout=${result.stdout} stderr=${result.stderr}',
  );
  return (jsonDecode(result.stdout as String) as List).cast<String>();
}

Future<void> _expectRejected(
  String executable,
  List<String> arguments, {
  String? workingDirectory,
  Map<String, String>? environment,
  bool includeParentEnvironment = true,
  bool runInShell = false,
  int? expectedErrorCode,
}) async {
  Expect.throws<ProcessException>(
    () => Process.runSync(
      executable,
      arguments,
      workingDirectory: workingDirectory,
      environment: environment,
      includeParentEnvironment: includeParentEnvironment,
      runInShell: runInShell,
    ),
    (e) => expectedErrorCode == null || e.errorCode == expectedErrorCode,
    'Expected runSync to reject executable=$executable arguments=$arguments '
    'runInShell=$runInShell',
  );

  // Process.run and Process.start must report ProcessException via the
  // returned Future rather than throwing synchronously.
  final futures = [
    Process.run(
      executable,
      arguments,
      workingDirectory: workingDirectory,
      environment: environment,
      includeParentEnvironment: includeParentEnvironment,
      runInShell: runInShell,
    ),
    Process.start(
      executable,
      arguments,
      workingDirectory: workingDirectory,
      environment: environment,
      includeParentEnvironment: includeParentEnvironment,
      runInShell: runInShell,
    ),
  ];
  for (final future in futures) {
    try {
      await future;
      Expect.fail(
        'Expected ProcessException for executable=$executable '
        'arguments=$arguments runInShell=$runInShell',
      );
    } on ProcessException catch (e) {
      if (expectedErrorCode != null) {
        Expect.equals(expectedErrorCode, e.errorCode);
      }
    }
  }
}

Future<void> main(List<String> args) async {
  if (Platform.environment.containsKey(_childEnvKey)) {
    // Emit arguments as UTF-8 JSON so special characters and whitespace survive
    // stdout capture unambiguously.
    stdout.add(utf8.encode(jsonEncode(args)));
    await stdout.flush();
    return;
  }

  if (!Platform.isWindows) {
    return;
  }

  final tempDir = Directory.systemTemp.createTempSync(
    'dart_windows_shell_escaping_',
  );
  try {
    final pwnedFile = File(
      '${tempDir.path}'
      r'\pwned.txt',
    );
    final vmArgs = _resolvedExecutableArguments();
    final scriptPath = Platform.script.toFilePath();
    final wrapperContent =
        '@"${Platform.resolvedExecutable}" '
        '${vmArgs.map((a) => '"$a"').join(' ')} '
        '"$scriptPath" %*\r\n';

    final batFile = File(
      '${tempDir.path}'
      r'\wrapper.bat',
    )..writeAsStringSync(wrapperContent);
    final cmdFile = File(
      '${tempDir.path}'
      r'\wrapper.CMD',
    )..writeAsStringSync(wrapperContent);
    final mixedCaseBat = File(
      '${tempDir.path}'
      r'\wrapper.BaT',
    )..writeAsStringSync(wrapperContent);
    final spaceDir = Directory(
      '${tempDir.path}'
      r'\dir with space',
    )..createSync();
    final spaceBat = File(
      '${spaceDir.path}'
      r'\wrapper.bat',
    )..writeAsStringSync(wrapperContent);
    final ampBat = File(
      '${tempDir.path}'
      r'\a&b.bat',
    )..writeAsStringSync(wrapperContent);
    final unicodeBat = File(
      '${tempDir.path}'
      r'\café.bat',
    )..writeAsStringSync(wrapperContent);
    final subDir = Directory(
      '${tempDir.path}'
      r'\sub',
    )..createSync();
    File(
      '${subDir.path}'
      r'\wrapper.bat',
    ).writeAsStringSync(wrapperContent);

    final argGroups = <List<String>>[
      // Safe unquoted arguments, empty string, trailing backslashes, whitespace.
      [
        'hello',
        'foo-bar_123.txt',
        r'C:\foo\bar',
        r'a/b:c?d@e#f$g*h+i',
        '',
        r'\',
        r'\\',
        r'C:\foo\',
        r'C:\foo\\',
        'a b',
        '  leading and trailing  ',
        'a\tb',
      ],
      // Quotes and backslashes before quotes.
      [
        '"',
        '""',
        'a"b',
        'a"b c',
        r'\"',
        r'"\',
        r'a\"b',
        r'a\\"b',
        r'a\\\"b',
        '{"a":"b&c"}',
      ],
      // BatBadBut command injection payloads.
      [
        'a&echo PWNED > "${pwnedFile.path}"',
        'a"&echo PWNED > "${pwnedFile.path}"',
        r'a\"&echo PWNED > "'
            '${pwnedFile.path}"',
        'a|echo PWNED > "${pwnedFile.path}"',
        'a>${pwnedFile.path}',
        'a&&echo PWNED > "${pwnedFile.path}"',
        'a||echo PWNED > "${pwnedFile.path}"',
        'a(echo PWNED)',
        'a^&echo PWNED',
      ],
      // Environment variable and delayed expansion payloads.
      [
        '%OS%',
        '%WINDIR%',
        '%PATH%',
        '%%OS%%',
        '%',
        '%%',
        r'a\%OS%',
        r'a\%',
        r'a%\',
        'a%"b',
        '!OS!',
        '!WINDIR!',
      ],
      // cmd.exe delimiters, metacharacters, and non-ASCII (>= U+00A0).
      [
        'a=b',
        'a,b',
        'a;b',
        "a'b",
        'a(b)',
        'a<b',
        'a>b',
        'a^b',
        'a!b',
        'a~b',
        'a[b]',
        'a{b}',
        'a`b',
        'café',
        'æøå',
        '日本語',
        'héllo & 世界',
      ],
    ];

    // Batch file without runInShell: true (implicit batch handling).
    for (final group in argGroups) {
      Expect.listEquals(
        group,
        _runAndDecodeArgs(batFile.path, group),
        'Mismatch for batch args: $group',
      );
    }
    // Check a lone empty argument and a lone trailing backslash as the entire
    // `%*` payload, where outer quoting interacts directly with the end of `/c`.
    Expect.listEquals([''], _runAndDecodeArgs(batFile.path, ['']));
    Expect.listEquals([r'\'], _runAndDecodeArgs(batFile.path, [r'\']));
    Expect.isFalse(pwnedFile.existsSync(), 'Command injection occurred');

    // Adversarial `CD` environment variable must not break `%%cd:~,%` escaping.
    final multiArgs = [
      'a"b c',
      'd',
      '',
      r'e\',
      '%OS%',
      'a=b',
      'a&echo PWNED > "${pwnedFile.path}"',
    ];
    Expect.listEquals(
      multiArgs,
      _runAndDecodeArgs(
        batFile.path,
        multiArgs,
        environment: {'CD': 'x"&echo PWNED > "${pwnedFile.path}"&"'},
      ),
    );
    Expect.isFalse(pwnedFile.existsSync(), 'Command injection via CD');

    // Batch file path variants: .CMD, mixed case, trailing spaces, spaces, `&`,
    // and non-ASCII.
    for (final exe in [
      cmdFile.path,
      mixedCaseBat.path,
      '${batFile.path}   ',
      spaceBat.path,
      ampBat.path,
      unicodeBat.path,
    ]) {
      Expect.listEquals(multiArgs, _runAndDecodeArgs(exe, multiArgs), exe);
    }
    // Relative forward-slash batch path works when runInShell is true with
    // workingDirectory, and when runInShell is false from the parent CWD.
    Expect.listEquals(
      multiArgs,
      _runAndDecodeArgs(
        'sub/wrapper.bat',
        multiArgs,
        workingDirectory: tempDir.path,
        runInShell: true,
      ),
    );
    {
      final savedCwd = Directory.current;
      try {
        Directory.current = tempDir;
        Expect.listEquals(
          multiArgs,
          _runAndDecodeArgs('sub/wrapper.bat', multiArgs),
        );
      } finally {
        Directory.current = savedCwd;
      }
    }
    Expect.listEquals(
      multiArgs,
      _runAndDecodeArgs(batFile.path, multiArgs, runInShell: true),
    );
    Expect.isFalse(pwnedFile.existsSync());

    // Async Process.run and Process.start with a batch file.
    {
      final runResult = await Process.run(
        batFile.path,
        multiArgs,
        environment: {_childEnvKey: '1'},
        stdoutEncoding: utf8,
        stderrEncoding: utf8,
      );
      Expect.equals(0, runResult.exitCode, '${runResult.stderr}');
      Expect.listEquals(
        multiArgs,
        (jsonDecode(runResult.stdout as String) as List).cast<String>(),
      );

      final process = await Process.start(
        batFile.path,
        multiArgs,
        environment: {_childEnvKey: '1'},
      );
      final out = await process.stdout.transform(utf8.decoder).join();
      final err = await process.stderr.transform(utf8.decoder).join();
      Expect.equals(0, await process.exitCode, 'Process.start failed: $err');
      Expect.listEquals(multiArgs, (jsonDecode(out) as List).cast<String>());
    }

    // Direct executable with runInShell: true.
    final selfBaseArgs = [...vmArgs, scriptPath];
    for (final group in argGroups) {
      Expect.listEquals(
        group,
        _runAndDecodeArgs(Platform.resolvedExecutable, [
          ...selfBaseArgs,
          ...group,
        ], runInShell: true),
        'Mismatch for runInShell args: $group',
      );
    }
    Expect.isFalse(pwnedFile.existsSync());

    // `cmd.exe` path comes from the parent's `WINDIR` even when the child
    // starts without the parent environment.
    Expect.listEquals(
      ['%OS%', 'a&b', 'a"b c'],
      _runAndDecodeArgs(
        Platform.resolvedExecutable,
        [...selfBaseArgs, '%OS%', 'a&b', 'a"b c'],
        runInShell: true,
        includeParentEnvironment: false,
      ),
    );

    // Batch file receives `a=b`, `a,b`, `a;b` and Unicode whitespace (which
    // cmd.exe's Win32 C1_SPACE tokenizer splits when unquoted) as single
    // quoted arguments.
    {
      final echoBat = File(
        '${tempDir.path}'
        r'\echo1.bat',
      )..writeAsStringSync('@echo %1\r\n');
      for (final arg in ['a=b', 'a,b', 'a;b']) {
        final result = Process.runSync(echoBat.path, [arg]);
        Expect.equals(0, result.exitCode);
        Expect.equals('"$arg"', (result.stdout as String).trim());
      }

      // Forward only %1 to dart.exe so UTF-8 arguments round-trip regardless
      // of the console code page, and any split into %2 is caught immediately.
      final firstArgBat = File(
        '${tempDir.path}'
        r'\first_arg.bat',
      )..writeAsStringSync(wrapperContent.replaceFirst('%*', '%1'));
      for (final arg in [
        'a\u00a0--injected',
        'a\u180e--injected',
        'a\u3000--injected',
      ]) {
        Expect.listEquals([arg], _runAndDecodeArgs(firstArgBat.path, [arg]));
      }
    }

    // Letters-only names work unquoted (both cmd.exe built-ins and external
    // programs on PATH); command lines in executable do not.
    {
      Expect.equals(0, Process.runSync('exit', [], runInShell: true).exitCode);

      final dirResult = Process.runSync('dir', [
        '/b',
        batFile.path,
      ], runInShell: true);
      Expect.equals(0, dirResult.exitCode, '${dirResult.stderr}');
      Expect.equals('wrapper.bat', (dirResult.stdout as String).trim());

      final whereResult = Process.runSync('where', [
        'cmd.exe',
      ], runInShell: true);
      Expect.equals(0, whereResult.exitCode, '${whereResult.stderr}');

      Expect.notEquals(
        0,
        Process.runSync('dir /b', [], runInShell: true).exitCode,
      );
      Expect.notEquals(
        0,
        Process.runSync('dir/b', [], runInShell: true).exitCode,
      );
      Expect.notEquals(
        0,
        Process.runSync('echo.hello', [], runInShell: true).exitCode,
      );
    }

    // Non-shell .exe still accepts CR and LF in arguments.
    Expect.listEquals(
      ['line1\nline2', 'line1\r\nline2'],
      _runAndDecodeArgs(Platform.resolvedExecutable, [
        ...selfBaseArgs,
        'line1\nline2',
        'line1\r\nline2',
      ]),
    );

    // Escape hatch: invoking cmd.exe explicitly with runInShell: false.
    {
      final windir = Platform.environment['WINDIR'] ?? r'C:\Windows';
      final result = Process.runSync(
        '$windir'
        r'\System32\cmd.exe',
        ['/c', 'echo', 'hello', '&', 'echo', 'world'],
      );
      Expect.equals(0, result.exitCode);
      final lines = (result.stdout as String)
          .trim()
          .split(RegExp(r'\r?\n'))
          .map((l) => l.trim())
          .toList();
      Expect.listEquals(['hello', 'world'], lines);
    }

    // Double quotes and NUL in executable are always rejected.
    await _expectRejected('"${Platform.resolvedExecutable}"', []);
    await _expectRejected('a"b.exe', []);
    await _expectRejected('"${batFile.path}"', []);
    await _expectRejected('"dir"', [], runInShell: true);
    await _expectRejected('${batFile.path}\x00.exe', [
      'a&echo PWNED > "${pwnedFile.path}"',
    ]);
    await _expectRejected('dir\x00', [], runInShell: true);

    // Trailing dots on batch files or runInShell: true are rejected.
    await _expectRejected('${batFile.path}.', []);
    await _expectRejected('${batFile.path} .', []);
    await _expectRejected('${batFile.path}.. ', []);
    await _expectRejected('${cmdFile.path}.', []);
    await _expectRejected(
      '${Platform.resolvedExecutable}.',
      [],
      runInShell: true,
    );
    await _expectRejected(
      '${Platform.resolvedExecutable} .',
      [],
      runInShell: true,
    );

    // `%`, `^`, CR, and LF in shell / batch executable paths are rejected.
    for (final badExe in [
      'foo%OS%bar.bat',
      'foo^bar.bat',
      'foo\rbar.bat',
      'foo\nbar.bat',
    ]) {
      await _expectRejected(badExe, []);
    }
    for (final badExe in ['foo%OS%bar', 'foo^bar', 'foo\rbar', 'foo\nbar']) {
      await _expectRejected(badExe, [], runInShell: true);
    }

    // NUL, CR, and LF in batch / shell arguments are rejected.
    for (final badArg in ['a\x00b', 'a\rb', 'a\nb', 'a\r\nb']) {
      await _expectRejected(batFile.path, [badArg]);
      await _expectRejected(Platform.resolvedExecutable, [
        ...selfBaseArgs,
        badArg,
      ], runInShell: true);
    }

    // Missing batch files fail with ProcessException (ERROR_FILE_NOT_FOUND)
    // when runInShell is false, matching CreateProcessW, while runInShell: true
    // still lets cmd.exe exit with a non-zero exit code.
    await _expectRejected(
      'definitely_missing_batbadbut_test.bat',
      [],
      expectedErrorCode: 2,
    );
    await _expectRejected(
      '${tempDir.path}'
      r'\missing.bat',
      [],
      expectedErrorCode: 2,
    );
    await _expectRejected(
      r'sub\missing.cmd',
      [],
      workingDirectory: tempDir.path,
      expectedErrorCode: 2,
    );
    Directory(
      '${tempDir.path}'
      r'\dir.bat',
    ).createSync();
    await _expectRejected(
      '${tempDir.path}'
      r'\dir.bat',
      [],
      expectedErrorCode: 5,
    );
    {
      final result = Process.runSync(
        'definitely_missing_batbadbut_test.bat',
        [],
        runInShell: true,
      );
      Expect.notEquals(0, result.exitCode);
    }

    // Matching CreateProcessW, runInShell: false ignores workingDirectory and
    // child environment['PATH'] when locating batch files, while runInShell:
    // true lets cmd.exe resolve them.
    {
      final pathDir = Directory(
        '${tempDir.path}'
        r'\path dir',
      )..createSync();
      File(
        '${pathDir.path}'
        r'\via_path.cmd',
      ).writeAsStringSync(wrapperContent);

      await _expectRejected(
        'sub/wrapper.bat',
        [],
        workingDirectory: tempDir.path,
        expectedErrorCode: 2,
      );
      await _expectRejected(
        'via_path.cmd',
        [],
        environment: {'PATH': pathDir.path, _childEnvKey: '1'},
        expectedErrorCode: 2,
      );

      final shellResult = Process.runSync(
        'via_path.cmd',
        ['from-shell-path'],
        environment: {'PATH': pathDir.path, _childEnvKey: '1'},
        runInShell: true,
      );
      Expect.equals(0, shellResult.exitCode, 'stderr=${shellResult.stderr}');
      Expect.listEquals([
        'from-shell-path',
      ], (jsonDecode(shellResult.stdout as String) as List).cast<String>());

      // IOOverrides.fseGetTypeSync must not interfere with real batch lookup.
      final overrideResult = IOOverrides.runZoned(
        () => Process.runSync(
          batFile.path,
          ['via-overrides'],
          environment: {_childEnvKey: '1'},
        ),
        fseGetTypeSync: (_, _) => FileSystemEntityType.notFound,
      );
      Expect.equals(
        0,
        overrideResult.exitCode,
        'stderr=${overrideResult.stderr}',
      );
      Expect.listEquals([
        'via-overrides',
      ], (jsonDecode(overrideResult.stdout as String) as List).cast<String>());

      // Passing the resolved path to cmd.exe prevents workingDirectory from
      // hijacking a batch file resolved from the parent CWD, and lets a
      // relative parent-CWD batch file succeed with a different
      // workingDirectory.
      final otherDir = Directory(
        '${tempDir.path}'
        r'\other_cwd',
      )..createSync();
      final plantedSub = Directory(
        '${otherDir.path}'
        r'\sub',
      )..createSync();
      File(
        '${plantedSub.path}'
        r'\wrapper.bat',
      ).writeAsStringSync('@echo HIJACKED > "${pwnedFile.path}"\r\n');
      final savedCwd = Directory.current;
      try {
        Directory.current = tempDir;
        Expect.listEquals(
          ['from-parent-cwd'],
          _runAndDecodeArgs('sub/wrapper.bat', [
            'from-parent-cwd',
          ], workingDirectory: otherDir.path),
        );
        Expect.isFalse(pwnedFile.existsSync(), 'Hijacked via workingDirectory');

        // Also works when workingDirectory does not contain the batch file.
        final emptyDir = Directory(
          '${tempDir.path}'
          r'\empty_cwd',
        )..createSync();
        Expect.listEquals(
          ['from-parent-cwd-2'],
          _runAndDecodeArgs('sub/wrapper.bat', [
            'from-parent-cwd-2',
          ], workingDirectory: emptyDir.path),
        );

        // If resolving a bare/relative batch name expands into a directory
        // containing `%` or `^`, it must still be rejected.
        final pctDir = Directory(
          '${tempDir.path}'
          r'\dir%OS%',
        )..createSync();
        File(
          '${pctDir.path}'
          r'\in_pct.bat',
        ).writeAsStringSync(wrapperContent);
        Directory.current = pctDir;
        await _expectRejected('in_pct.bat', []);
      } finally {
        Directory.current = savedCwd;
      }
    }

    // Trailing dot-only or space-only path components (e.g. `w.bat\.`,
    // `w.bat\sub\..`) must be rejected for all spawns so CreateProcessW path
    // normalization cannot resolve them back to a batch file and bypass
    // cmd.exe escaping.
    final injectionArg = 'a&echo PWNED > "${pwnedFile.path}"';
    for (final badExe in [
      '${batFile.path}'
          r'\.',
      '${batFile.path}/.',
      '${batFile.path}'
          r'\.\.',
      '${batFile.path}'
          r'\\.',
      '${batFile.path}'
          r'\sub\..',
      '${batFile.path}/sub/..',
      '${batFile.path}'
          r'\sub\.. ',
      '${batFile.path}'
          r'\sub\..\.',
      '${batFile.path}'
          r'\. ',
      '${batFile.path}'
          r' \.',
      '.',
      '..',
    ]) {
      await _expectRejected(badExe, [injectionArg]);
    }
    {
      final savedCwd = Directory.current;
      try {
        Directory.current = tempDir;
        await _expectRejected(r'wrapper.bat\.', [injectionArg]);
        await _expectRejected(r'.\wrapper.bat\.', [injectionArg]);
      } finally {
        Directory.current = savedCwd;
      }
    }
    Expect.isFalse(pwnedFile.existsSync());

    // A tab in the executable path must not split it; otherwise CreateProcessW
    // would run wrapper.bat with unescaped arguments.
    await _expectRejected('${batFile.path}\tignored', [injectionArg]);

    // Trailing separators, NTFS alternate data streams, and non-matching
    // extensions must not fall back to cmd.exe with unescaped arguments.
    final batxFile = File(
      '${tempDir.path}'
      r'\wrapper.batx',
    )..writeAsStringSync(wrapperContent);
    for (final nonBatExe in [
      '${batFile.path}'
          r'\',
      '${batFile.path}/',
      '${batFile.path}::\$DATA',
      batxFile.path,
    ]) {
      await _expectRejected(nonBatExe, [injectionArg]);
    }
    Expect.isFalse(pwnedFile.existsSync());
  } finally {
    tempDir.deleteSync(recursive: true);
  }
}
