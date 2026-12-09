// Copyright (c) 2024, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_handler.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/diagnostic/diagnostic.dart';
import 'package:analyzer/error/error.dart';

// ignore: experimental_member_use
class LibraryEndRule extends AnalysisRule implements LibraryEndHandler {
  static const LintCode code = LintCode(
    'library_end',
    'Library end message',
    uniqueName: 'LintCode.library_end',
  );

  new() : super(name: 'library_end', description: 'Library end desc');

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  // ignore: experimental_member_use
  RuleHandler? createHandler(RuleContext context) => this;

  @override
  void handleLibraryEnd() {
    reportAtOffset(0, 0);
  }
}

class NeedsPackageRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'needs_package',
    'Needs Package at {0}',
    uniqueName: 'LintCode.needs_package',
  );

  new()
    : super(name: 'needs_package', description: 'This rule needs package info');

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    if (context.isInLibDir) {
      var visitor = _NeedsPackageVisitor(this, context);
      registry.addIntegerLiteral(this, visitor);
    }
  }
}

class NoBoolsRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'no_bools',
    'No bools message',
    uniqueName: 'LintCode.no_bools',
  );

  new() : super(name: 'no_bools', description: 'No bools desc');

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    var visitor = _NoBoolsVisitor(this);
    registry.addBooleanLiteral(this, visitor);
  }
}

class TestDiagnosticCode extends DiagnosticCode {
  const new(
    String name,
    String message, {
    this.type = DiagnosticType.STATIC_WARNING,
  }) : super(
         problemMessage: message,
         name: name,
         uniqueName: 'TestErrorCode.$name',
       );

  @override
  final DiagnosticType type;

  @override
  DiagnosticSeverity get severity => type.severity;
}

class NoInteger10Rule extends AnalysisRule {
  static const code = TestDiagnosticCode(
    'no_integer_10',
    'No integer 10 message',
  );

  new() : super(name: 'no_integer_10', description: 'No integer 10 desc');

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    var visitor = _NoIntegersVisitor(this);
    registry.addIntegerLiteral(this, visitor);
  }
}

class _NoIntegersVisitor extends SimpleAstVisitor<void> {
  final AnalysisRule rule;

  new(this.rule);

  @override
  void visitIntegerLiteral(IntegerLiteral node) {
    if (node.value == 10) {
      rule.reportAtNode(node);
    }
  }
}

class NoDoublesCustomSeverityRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'no_doubles_custom_severity',
    'No doubles message',
    severity: DiagnosticSeverity.WARNING,
    uniqueName: 'LintCode.no_doubles_custom_severity',
  );

  new()
    : super(
        name: 'no_doubles_custom_severity',
        description: 'No doubles message',
      );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    var visitor = _NoDoublesVisitor(this);
    registry.addDoubleLiteral(this, visitor);
  }
}

class NoDoublesRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'no_doubles',
    'No doubles message',
    uniqueName: 'LintCode.no_doubles',
  );

  new() : super(name: 'no_doubles', description: 'No doubles message');

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    var visitor = _NoDoublesVisitor(this);
    registry.addDoubleLiteral(this, visitor);
  }
}

// ignore: experimental_member_use
class NoNullsRule extends AnalysisRule implements NullLiteralHandler {
  static const LintCode code = LintCode(
    'no_nulls',
    'No nulls message',
    uniqueName: 'LintCode.no_nulls',
  );

  new() : super(name: 'no_nulls', description: 'No nulls desc');

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  // ignore: experimental_member_use
  RuleHandler? createHandler(RuleContext context) => this;

  @override
  void handleNullLiteral(NullLiteral node) {
    reportAtNode(node);
  }
}

class NoReferencesToStringsRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'no_references_to_strings',
    'No references to Strings',
    uniqueName: 'LintCode.no_references_to_strings',
  );

  new()
    : super(
        name: 'no_references_to_strings',
        description: 'No references to Strings',
      );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    var visitor = _NoReferencesToStringsVisitor(this, context);
    registry.addSimpleIdentifier(this, visitor);
  }
}

class NoTypeAnnotationsRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'no_type_annotations',
    'No type annotations',
    uniqueName: 'LintCode.no_type_annotations',
  );

  new()
    : super(name: 'no_type_annotations', description: 'No type annotations');

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    var visitor = _NoTypeAnnotationsVisitor(this);
    registry.addNamedType(this, visitor);
  }
}

// TODO(FMorschel): Remove this once there is a public way of instantiating
//  DiagnosticMessage.
// See https://github.com/dart-lang/sdk/issues/61949
class _DiagnosticMessageImpl extends DiagnosticMessage {
  @override
  final String filePath;
  @override
  final int length;
  final String _message;
  @override
  final int offset;
  @override
  final String? url;

  new({
    required this.filePath,
    required this.length,
    required this._message,
    required this.offset,
    required this.url,
  });

  @override
  String messageText({required bool includeUrl}) {
    if (includeUrl && url != null) {
      StringBuffer result = StringBuffer(_message);
      if (!_message.endsWith('.')) {
        result.write('.');
      }
      result.write('  See $url');
      return result.toString();
    }
    return _message;
  }
}

class _NeedsPackageVisitor extends SimpleAstVisitor<void> {
  final AnalysisRule rule;

  final RuleContext context;

  new(this.rule, this.context);

  @override
  void visitIntegerLiteral(IntegerLiteral node) {
    rule.reportAtNode(node, arguments: ['"${context.package!.root.path}"']);
  }
}

class _NoBoolsVisitor extends SimpleAstVisitor<void> {
  final AnalysisRule rule;

  new(this.rule);

  @override
  void visitBooleanLiteral(BooleanLiteral node) {
    rule.reportAtNode(node);
  }
}

class _NoDoublesVisitor extends SimpleAstVisitor<void> {
  final AnalysisRule rule;

  new(this.rule);

  @override
  void visitDoubleLiteral(DoubleLiteral node) {
    rule.reportAtNode(node);
  }
}

class _NoReferencesToStringsVisitor extends SimpleAstVisitor<void> {
  final AnalysisRule rule;

  final RuleContext context;

  new(this.rule, this.context);

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (node.staticType?.isDartCoreString ?? false) {
      rule.reportAtNode(node);
    }
  }
}

class _NoTypeAnnotationsVisitor extends SimpleAstVisitor<void> {
  final AnalysisRule rule;

  new(this.rule);

  @override
  void visitNamedType(NamedType node) {
    var element = node.element;
    if (element is! InstanceElement) return;
    var fragment = element.firstFragment;
    rule.reportAtNode(
      node,
      contextMessages: [
        _DiagnosticMessageImpl(
          filePath: fragment.libraryFragment.source.fullName,
          length: fragment.name?.length ?? 1,
          offset: fragment.nameOffset ?? fragment.offset,
          message: 'Declared here',
          url: null,
        ),
      ],
    );
  }
}

class ParsedOnlyRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'parsed_only',
    'Parsed only rule message',
    uniqueName: 'LintCode.parsed_only',
  );

  new() : super(name: 'parsed_only', description: 'Parsed only rule');

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  bool get canUseParsedResult => true;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    var visitor = _NoBoolsVisitor(this);
    registry.addBooleanLiteral(this, visitor);
  }
}
