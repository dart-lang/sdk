// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/assist.dart';
import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/source/source.dart';
import 'package:analyzer/src/dart/ast/extensions.dart';
import 'package:analyzer_plugin/utilities/assist/assist.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';

/// Adds the `late` modifier to a variable or field declaration.
///
/// For example, transforms `final String s;` into `late final String s;`, or
/// `String s;` into `late String s;`. Does not apply if the declaration is
/// already `late` or cannot be `late` (such as `const`, `abstract`, or
/// `external` declarations).
///
/// Supports two modes:
///
/// * By default, operates either directly on a variable or field declaration,
///   or on a reference to a `final` field without a setter (such as an
///   assignment `c.s = ''` or `s = ''`). When invoked on a field reference,
///   only modifies a single-variable `final` field declared in the same file.
/// * In the `this_` mode, operates on an explicit or implicit `this` reference
///   inside an instance field initializer (such as `B b = B(this);` or
///   `bool isEven = v.isEven;`), adding `late` to that field declaration.
///
/// Only applies at a single location and is not available as a bulk fix.
class AddLate extends ResolvedCorrectionProducer {
  final _Type _type;

  new({required super.context}) : _type = _Type.base;

  new this_({required super.context}) : _type = _Type.this_;

  @override
  CorrectionApplicability get applicability =>
      // TODO(applicability): not necessarily the right thing to do.
      CorrectionApplicability.singleLocation;

  @override
  AssistKind? get assistKind => DartAssistKind.addLate;

  @override
  FixKind get fixKind => DartFixKind.addLate;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    AstNode? node = this.node;
    if (_type == _Type.this_) {
      node = node.thisOrAncestorOfType<VariableDeclaration>();
    }
    if (node is VariableDeclaration) {
      var variableList = node.parent;
      if (variableList is VariableDeclarationList) {
        if (!variableList.isLate) {
          if (variableList.type == null) {
            var keyword = variableList.keyword;
            if (keyword == null) {
              await _insertAt(builder, variableList.variables[0].offset);
            } else if (keyword.type != Keyword.CONST) {
              await _insertAt(builder, variableList.offset);
            }
          } else {
            var keyword = variableList.keyword;
            if (keyword != null) {
              await _insertAt(builder, keyword.offset);
            } else {
              var type = variableList.type;
              if (type != null) {
                await _insertAt(builder, type.offset);
              }
            }
          }
        }
      }
    } else if (node is SimpleIdentifier) {
      var getter = node.writeOrReadElement;
      if (getter is GetterElement &&
          getter.isOriginVariable &&
          getter.enclosingElement2 is InterfaceElement) {
        var variableElement = getter.variable;
        if (variableElement.isOriginDeclaration &&
            !variableElement.isLate &&
            variableElement.setter == null &&
            // It is currently too expensive to do a `getFragmentDeclaration`
            // call if we don't already have the resolved library ready.
            // If it becomes desirable to allow such edits we'll likely need
            // to do something else to not regress performance.
            variableElement.firstFragment.libraryFragment.source.fullName ==
                file) {
          var variableFragment = variableElement.firstFragment;
          var declarationResult = await sessionHelper.getFragmentDeclaration(
            variableFragment,
          );
          if (declarationResult == null) {
            return;
          }
          var variableNode = declarationResult.node;
          var variableList = variableNode.parent;
          if (variableNode is VariableDeclaration &&
              variableList is VariableDeclarationList &&
              variableList.parent is FieldDeclaration) {
            var keywordToken = variableList.keyword;
            if (variableList.variables.length == 1 &&
                keywordToken != null &&
                keywordToken.keyword == Keyword.FINAL) {
              await _insertAt(
                builder,
                keywordToken.offset,
                source: variableFragment.libraryFragment.source,
              );
            }
          }
        }
      }
    }
  }

  Future<void> _insertAt(
    ChangeBuilder builder,
    int offset, {
    Source? source,
  }) async {
    await builder.addDartFileEdit(source?.fullName ?? file, (builder) {
      builder.addSimpleInsertion(offset, 'late ');
    });
  }
}

enum _Type { base, this_ }
