// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

@TestOn('browser')
library;

import 'dart:convert';

import '../../integration_harness.dart';

/// Minimal valid TrueType font (620 bytes) containing a single glyph for `'A'`
/// (U+0041) with advance width 3000 at 1000 units/em (renders as 60px at
/// fontSize 20, vs ~13px for Roboto fallback).
final _wideFontBytes = base64Decode(
  'AAEAAAAKAIAAAwAgT1MvMlkOYtsAAACsAAAATmNtYXAADAB0AAAA/AAAACxnbHlm'
  'A74E7AAAASgAAAAkaGVhZGESQ6EAAAFMAAAANmhoZWEFFgrzAAABhAAAACRobXR4'
  'DawAAAAAAagAAAAIbG9jYQASAAAAAAGwAAAABm1heHAABAAFAAABuAAAACBuYW1l'
  'BpAW/AAAAdgAAAB0cG9zdAADAAAAAAJMAAAAIAAAC7gBkAAFAAAAAAAAAAAAAAAA'
  'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABURVNUAEAAQQBB'
  'AyD/OAAAAyAAyAAAAAAAAQADAAEAAAAMAAQAIAAAAAQABAABAAAAQf//AAAAQf//'
  '/8AAAQAAAAAAAQAAAAAB9AK8AAMAAAEBAQEAAAAAAfQAAAAAArwAAP1EAAAAAQAA'
  'AAEAAPbtAP1fDzz1AAsD6AAAAAAAAAAAAAAAAAAAAAAAAAAAAfQCvAAAAAgAAgAA'
  'AAAAAAABAAADIP84AAALuAAAAAAB9AABAAAAAAAAAAAAAAAAAAAAAgH0AAALuAAA'
  'AAAAAAASAAAAAQAAAAIABAABAAAAAAABAAAAAAAAAAAAAAAAAAAAAAAAAAQANgAD'
  'AAEECQABABAAAAADAAEECQACAA4AEAADAAEECQAEABAAHgADAAEECQAGABAALgBU'
  'AGUAcwB0AEYAbwBuAHQAUgBlAGcAdQBsAGEAcgBUAGUAcwB0AEYAbwBuAHQAVABl'
  'AHMAdABGAG8AbgB0AAMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
);

void main() => testFlutterIntegration('flutter dynamic fonts', (ctx) async {
  // Path dependency declaring a package font.
  await ctx.ws.writeFileFromText('pkg_font/pubspec.yaml', '''
name: my_font_pkg
environment:
  sdk: ^3.12.0
flutter:
  fonts:
    - family: PkgWideFont
      fonts:
        - asset: assets/PkgWideFont.ttf
''');
  await ctx.ws.writeFileFromBytes(
    'pkg_font/assets/PkgWideFont.ttf',
    _wideFontBytes,
  );
  await ctx.ws.writeFileFromBytes(
    'pkg_font/lib/fonts/SharedWideFont.ttf',
    _wideFontBytes,
  );

  await ctx.ws.writeFileFromText('pubspec.yaml', '''
name: myapp
environment:
  sdk: ^3.12.0
dependencies:
  flutter:
    sdk: flutter
  my_font_pkg:
    path: pkg_font
flutter:
  uses-material-design: true
  fonts:
    - family: TestWideFont
      fonts:
        - asset: fonts/TestWideFont.ttf
    - family: SharedAliasFont
      fonts:
        - asset: packages/my_font_pkg/fonts/SharedWideFont.ttf
    - family: MissingFont
      fonts:
        - asset: fonts/DoesNotExist.ttf
''');
  await ctx.ws.writeFileFromBytes('fonts/TestWideFont.ttf', _wideFontBytes);

  await ctx.ws.pub(command: 'get');

  await ctx.ws.writeFileFromText('main.dart', r'''
import 'package:flutter/material.dart';

int measureA({String? fontFamily, String? package}) {
  final painter = TextPainter(
    text: TextSpan(
      text: 'A',
      style: TextStyle(
        fontFamily: fontFamily,
        package: package,
        fontSize: 20,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  return painter.width.round();
}

void logMeasurements() {
  print('ws=${measureA(fontFamily: 'TestWideFont')}');
  print('pkg=${measureA(fontFamily: 'PkgWideFont', package: 'my_font_pkg')}');
  print('shared=${measureA(fontFamily: 'SharedAliasFont')}');
  print('restart=${measureA(fontFamily: 'RestartFont')}');
  print('fallback=${measureA(fontFamily: 'MissingFont')}');
}

void main() {
  PaintingBinding.instance.systemFonts.addListener(logMeasurements);
  logMeasurements();
  runApp(
    const MaterialApp(home: Scaffold(body: Center(child: Text('Fonts Test')))),
  );
}
''');

  await ctx.sandbox.run('main.dart', mode: 'flutter');

  await ctx.checkConsole(.it()..equals('ws=60'));
  await ctx.checkConsole(.it()..equals('pkg=60'));
  await ctx.checkConsole(.it()..equals('shared=60'));
  await ctx.checkConsole(
    .it()..contains('fonts/DoesNotExist.ttf'),
    level: .warn,
  );
  check(ctx.consoleLog.any((e) => e.message == 'restart=60')).isFalse;
  check(ctx.consoleLog.any((e) => e.message == 'fallback=60')).isFalse;

  // Add a new font and hot-restart to verify fonts reload on restart.
  await ctx.ws.writeFileFromBytes('fonts/RestartFont.ttf', _wideFontBytes);
  await ctx.ws.writeFileFromText('pubspec.yaml', '''
name: myapp
environment:
  sdk: ^3.12.0
dependencies:
  flutter:
    sdk: flutter
  my_font_pkg:
    path: pkg_font
flutter:
  uses-material-design: true
  fonts:
    - family: RestartFont
      fonts:
        - asset: fonts/RestartFont.ttf
''');
  await ctx.sandbox.hotRestart();

  await ctx.checkConsole(.it()..equals('restart=60'));
  check(ctx.consoleLog.where((e) => e.level == ConsoleLevel.error)).isEmpty;
});
