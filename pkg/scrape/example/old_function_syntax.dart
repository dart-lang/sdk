// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/src/dart/ast/ast.dart';
import 'package:scrape/scrape.dart';

/// Looks for uses of the old function typedef and function-typed parameter
/// syntax that is being removed in Dart 4.0.
///
/// Prints any uses of the old syntax and its location.
void main(List<String> arguments) {
  Scrape()
    ..addVisitor(Visitor.new)
    ..runCommandLine(arguments);
}

class Visitor extends ScrapeVisitor {
  @override
  void visitFunctionTypeAlias(FunctionTypeAlias node) {
    super.visitFunctionTypeAlias(node);
    record('Typedef', 'Old syntax');
    printNode(node);
  }

  @override
  void visitGenericTypeAlias(GenericTypeAlias node) {
    super.visitGenericTypeAlias(node);
    record('Typedef', 'New syntax');
  }

  @override
  void visitFieldFormalParameter(FieldFormalParameter node) {
    super.visitFieldFormalParameter(node);
    _checkParameter(node);
  }

  @override
  void visitRegularFormalParameter(RegularFormalParameter node) {
    super.visitRegularFormalParameter(node);
    _checkParameter(node);
  }

  @override
  void visitSuperFormalParameter(SuperFormalParameter node) {
    super.visitSuperFormalParameter(node);
    _checkParameter(node);
  }

  void _checkParameter(FormalParameter node) {
    if (node.functionTypedSuffix != null) {
      record('Parameter', 'Function-typed');
      printNode(node);
    } else {
      record('Parameter', 'Normal parameter');
    }
  }
}
