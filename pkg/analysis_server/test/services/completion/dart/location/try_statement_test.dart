// Copyright (c) 2023, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../../../../client/completion_driver_test.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(TryStatementTest);
  });
}

@reflectiveTest
class TryStatementTest extends AbstractCompletionDriverTest
    with TryStatementTestCases {}

mixin TryStatementTestCases on AbstractCompletionDriverTest {
  Future<void> test_afterCatchClause_beforeEnd_partial() async {
    printerConfiguration.withLocationName = true;
    await computeSuggestions('''
void f() {try {} catch (e) {} c^}
''');
    assertResponse(r'''
location: TryStatement_catch
locationOpType: Block_statement
replacement
  left: 1
suggestions
  catch
    kind: keyword
  const
    kind: keyword
  dynamic
    kind: keyword
  switch
    kind: keyword
''');
  }

  Future<void> test_afterCatchClause_beforeEnd_partial2() async {
    await computeSuggestions('''
void f() {try {} on SomeException {} c^}
''');
    assertResponse(r'''
replacement
  left: 1
suggestions
  catch
    kind: keyword
  const
    kind: keyword
  dynamic
    kind: keyword
  switch
    kind: keyword
''');
  }

  Future<void> test_afterCatchClause_beforeEnd_withOn() async {
    await computeSuggestions('''
void f() {try {} on SomeException {} ^}
''');
    assertResponse(r'''
suggestions
  return
    kind: keyword
  if
    kind: keyword
  finally
    kind: keyword
  final
    kind: keyword
  catch
    kind: keyword
  on
    kind: keyword
  try
    kind: keyword
  for
    kind: keyword
  var
    kind: keyword
  assert
    kind: keyword
  const
    kind: keyword
  do
    kind: keyword
  dynamic
    kind: keyword
  false
    kind: keyword
  late
    kind: keyword
  null
    kind: keyword
  switch
    kind: keyword
  throw
    kind: keyword
  true
    kind: keyword
  void
    kind: keyword
  while
    kind: keyword
''');
  }

  Future<void> test_afterCatchClause_beforeEnd_withoutOn() async {
    printerConfiguration.withLocationName = true;
    await computeSuggestions('''
void f() {try {} catch (e) {} ^}
''');
    assertResponse(r'''
location: TryStatement_catch
locationOpType: Block_statement
suggestions
  return
    kind: keyword
  if
    kind: keyword
  finally
    kind: keyword
  final
    kind: keyword
  catch
    kind: keyword
  on
    kind: keyword
  try
    kind: keyword
  for
    kind: keyword
  var
    kind: keyword
  assert
    kind: keyword
  const
    kind: keyword
  do
    kind: keyword
  dynamic
    kind: keyword
  false
    kind: keyword
  late
    kind: keyword
  null
    kind: keyword
  switch
    kind: keyword
  throw
    kind: keyword
  true
    kind: keyword
  void
    kind: keyword
  while
    kind: keyword
''');
  }

  Future<void> test_afterCatchClause_beforeSemicolon_withOn() async {
    await computeSuggestions('''
void f() {try {} on SomeException {} ^;}
''');
    assertResponse(r'''
suggestions
  return
    kind: keyword
  if
    kind: keyword
  finally
    kind: keyword
  final
    kind: keyword
  catch
    kind: keyword
  on
    kind: keyword
  try
    kind: keyword
  for
    kind: keyword
  var
    kind: keyword
  assert
    kind: keyword
  const
    kind: keyword
  do
    kind: keyword
  dynamic
    kind: keyword
  false
    kind: keyword
  late
    kind: keyword
  null
    kind: keyword
  switch
    kind: keyword
  throw
    kind: keyword
  true
    kind: keyword
  void
    kind: keyword
  while
    kind: keyword
''');
  }

  Future<void> test_afterCatchClause_beforeSemicolon_withoutOn() async {
    await computeSuggestions('''
void f() {try {} catch (e) {} ^;}
''');
    assertResponse(r'''
suggestions
  return
    kind: keyword
  if
    kind: keyword
  finally
    kind: keyword
  final
    kind: keyword
  catch
    kind: keyword
  on
    kind: keyword
  try
    kind: keyword
  for
    kind: keyword
  var
    kind: keyword
  assert
    kind: keyword
  const
    kind: keyword
  do
    kind: keyword
  dynamic
    kind: keyword
  false
    kind: keyword
  late
    kind: keyword
  null
    kind: keyword
  switch
    kind: keyword
  throw
    kind: keyword
  true
    kind: keyword
  void
    kind: keyword
  while
    kind: keyword
''');
  }

  Future<void> test_afterCatchClause_beforeVariableDeclaration_withOn() async {
    await computeSuggestions('''
void f() {try {} on SomeException {} ^ Foo foo;}
''');
    assertResponse(r'''
suggestions
  return
    kind: keyword
  if
    kind: keyword
  finally
    kind: keyword
  final
    kind: keyword
  catch
    kind: keyword
  on
    kind: keyword
  try
    kind: keyword
  for
    kind: keyword
  var
    kind: keyword
  assert
    kind: keyword
  const
    kind: keyword
  do
    kind: keyword
  dynamic
    kind: keyword
  false
    kind: keyword
  late
    kind: keyword
  null
    kind: keyword
  switch
    kind: keyword
  throw
    kind: keyword
  true
    kind: keyword
  void
    kind: keyword
  while
    kind: keyword
''');
  }

  Future<void>
  test_afterCatchClause_beforeVariableDeclaration_withoutOn() async {
    await computeSuggestions('''
void f() {try {} catch (e) {} ^ Foo foo;}
''');
    assertResponse(r'''
suggestions
  return
    kind: keyword
  if
    kind: keyword
  finally
    kind: keyword
  final
    kind: keyword
  catch
    kind: keyword
  on
    kind: keyword
  try
    kind: keyword
  for
    kind: keyword
  var
    kind: keyword
  assert
    kind: keyword
  const
    kind: keyword
  do
    kind: keyword
  dynamic
    kind: keyword
  false
    kind: keyword
  late
    kind: keyword
  null
    kind: keyword
  switch
    kind: keyword
  throw
    kind: keyword
  true
    kind: keyword
  void
    kind: keyword
  while
    kind: keyword
''');
  }

  Future<void> test_afterTryBlock_beforeCatch_partial() async {
    await computeSuggestions('''
void f() {try {} c^ catch (e) {}}
''');
    assertResponse(r'''
replacement
  left: 1
suggestions
  catch
    kind: keyword
''');
  }

  Future<void> test_afterTryBlock_beforeCatchClause_withOn() async {
    await computeSuggestions('''
void f() {try {} ^ on SomeException {}}
''');
    assertResponse(r'''
suggestions
  catch
    kind: keyword
  on
    kind: keyword
''');
  }

  Future<void> test_afterTryBlock_beforeCatchClause_withoutOn() async {
    await computeSuggestions('''
void f() {try {} ^ catch (e) {}}
''');
    assertResponse(r'''
suggestions
  catch
    kind: keyword
  on
    kind: keyword
''');
  }

  Future<void> test_afterTryBlock_beforeEnd() async {
    printerConfiguration.withLocationName = true;
    await computeSuggestions('''
void f() {try {} ^}
''');
    assertResponse(r'''
location: TryStatement_try
locationOpType: Block_statement
suggestions
  catch
    kind: keyword
  on
    kind: keyword
  finally
    kind: keyword
''');
  }

  Future<void> test_afterTryBlock_beforeEnd_partial() async {
    await computeSuggestions('''
void f() {try {} c^}
''');
    assertResponse(r'''
replacement
  left: 1
suggestions
  catch
    kind: keyword
''');
  }

  Future<void> test_afterTryBlock_beforeFinally_partial() async {
    await computeSuggestions('''
void f() {try {} c^ finally {}}
''');
    assertResponse(r'''
replacement
  left: 1
suggestions
  catch
    kind: keyword
''');
  }

  Future<void> test_afterTryBlock_beforeFinallyClause() async {
    printerConfiguration.withLocationName = true;
    await computeSuggestions('''
void f() {try {} ^ finally {}}
''');
    assertResponse(r'''
location: TryStatement_try
suggestions
  catch
    kind: keyword
  on
    kind: keyword
''');
  }

  Future<void> test_afterTryBlock_beforeOn_partial() async {
    // What the user is likely trying to do is add a new clause before the `on`,
    // in which case we shouldn't be suggesting `finally`, but the parser
    // produces a try statement with no clauses, followed by a variable
    // declaration statement (`c on;`), so we can't see that there's already a
    // `catch` clause.
    await computeSuggestions('''
void f() {try {} c^ on SomeException {}}
''');
    assertResponse(r'''
replacement
  left: 1
suggestions
  catch
    kind: keyword
''');
  }

  Future<void> test_afterTryBlock_beforeSemicolon() async {
    await computeSuggestions('''
void f() {try {} ^;}
''');
    assertResponse(r'''
suggestions
  catch
    kind: keyword
  on
    kind: keyword
  finally
    kind: keyword
''');
  }

  Future<void> test_afterTryBlock_beforeVariableDeclaration() async {
    await computeSuggestions('''
void f() {try {} ^ Foo foo;}
''');
    assertResponse(r'''
suggestions
  catch
    kind: keyword
  on
    kind: keyword
  finally
    kind: keyword
''');
  }

  /// Between `catch` and `finally`, only another `catch`/`on` is valid.
  Future<void> test_location_afterCatchClause_beforeFinallyClause() async {
    printerConfiguration.withLocationName = true;
    await computeSuggestions('''
void f() {try {} catch (e) {} ^ finally {}}
''');
    assertResponse(r'''
location: TryStatement_catch
suggestions
  catch
    kind: keyword
  on
    kind: keyword
''');
  }

  Future<void> test_location_afterFinallyClause() async {
    printerConfiguration.withLocationName = true;
    await computeSuggestions('''
void f() {try {} catch (e) {} finally {} ^}
''');
    assertResponse(r'''
location: Block_statement
locationOpType: Block_statement
suggestions
  final
    kind: keyword
  if
    kind: keyword
  return
    kind: keyword
  for
    kind: keyword
  var
    kind: keyword
  try
    kind: keyword
  throw
    kind: keyword
  assert
    kind: keyword
  const
    kind: keyword
  switch
    kind: keyword
  do
    kind: keyword
  dynamic
    kind: keyword
  false
    kind: keyword
  late
    kind: keyword
  null
    kind: keyword
  true
    kind: keyword
  void
    kind: keyword
  while
    kind: keyword
''');
  }
}
