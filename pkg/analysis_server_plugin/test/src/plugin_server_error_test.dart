// Copyright (c) 2024, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:async';

import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';
import 'package:analysis_server_plugin/src/plugin_server.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_handler.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:analyzer/src/analysis_rule/rule_context.dart';
import 'package:analyzer_plugin/protocol/protocol_constants.dart' as protocol;
import 'package:analyzer_plugin/protocol/protocol_generated.dart' as protocol;
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:async/async.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'lint_rules.dart';
import 'plugin_server_test_base.dart';

void main() {
  defineReflectiveTests(PluginServerErrorTest);
}

@reflectiveTest
class PluginServerErrorTest extends PluginServerTestBase {
  String get packagePath => convertPath('/package1');

  @override
  Future<void> setUp() async {
    failOnPluginErrors = false;
    await super.setUp();
    newAnalysisOptionsYamlFile(packagePath, '''
plugins:
  no_bools:
    path: some/path
    diagnostics:
      - no_bools
''');
  }

  Future<void> test_handleAnalysisSetContextRoots_print() async {
    pluginServer = PluginServer(
      resourceProvider: resourceProvider,
      plugins: [_PrintingPlugin()],
    );
    await startPlugin();

    var filePath = join(packagePath, 'lib', 'test.dart');
    newFile(filePath, 'bool b = false;');
    var contextRoot = protocol.ContextRoot(packagePath, []);

    await _setRoots([contextRoot]);

    var pluginErrorParamsQueue = StreamQueue(
      channel.notifications
          .where((n) => n.event == protocol.PLUGIN_NOTIFICATION_PRINT)
          .map((n) => protocol.PluginPrintParams.fromNotification(n)),
    );
    var pluginErrorParams = await pluginErrorParamsQueue.next;
    expect(pluginErrorParams.pluginPrint.pluginName, 'no_bools');
    expect(pluginErrorParams.pluginPrint.message, 'A message.');
  }

  Future<void> test_handleAnalysisSetContextRoots_throwingAsyncError() async {
    pluginServer = PluginServer(
      resourceProvider: resourceProvider,
      plugins: [_RuleThrowsAsyncErrorPlugin()],
    );
    await startPlugin();

    var filePath = join(packagePath, 'lib', 'test.dart');
    newFile(filePath, 'bool b = false;');
    var contextRoot = protocol.ContextRoot(packagePath, []);

    // Create a broadcast Stream of notifications, so that we can have multiple
    // StreamQueues listening.
    var notifications = channel.notifications.asBroadcastStream();
    var analysisErrorsParamsQueue = StreamQueue(
      notifications
          .where((n) => n.event == protocol.ANALYSIS_NOTIFICATION_ERRORS)
          .map((n) => protocol.AnalysisErrorsParams.fromNotification(n))
          .where((p) => p.file == filePath),
    );
    var pluginErrorParamsQueue = StreamQueue(
      notifications
          .where((n) => n.event == protocol.PLUGIN_NOTIFICATION_ERROR)
          .map((n) => protocol.PluginErrorParams.fromNotification(n)),
    );

    await _setRoots([contextRoot]);

    var analysisErrorsParams = await analysisErrorsParamsQueue.next;
    expect(analysisErrorsParams.errors, isEmpty);

    var pluginErrorParams = await pluginErrorParamsQueue.next;
    expect(pluginErrorParams.isFatal, false);
    expect(pluginErrorParams.message, 'Bad state: A message.');
    // TODO(srawlins): Does `StackTrace.toString()` not do what I think?
    // Might be https://github.com/dart-lang/sdk/issues/43076.
    // Or we might want to use package:stack_trace:
    // https://pub.dev/documentation/stack_trace/latest/stack_trace/Chain/capture.html
    // as per
    // https://github.com/dart-lang/sdk/issues/51005#issuecomment-1382109840.
    expect(pluginErrorParams.stackTrace, '');
  }

  Future<void>
  test_handleAnalysisSetContextRoots_throwingLibraryEndHandler() async {
    pluginServer = PluginServer(
      resourceProvider: resourceProvider,
      plugins: [_RuleThrowsAtLibraryEndPlugin()],
    );
    await startPlugin();

    var filePath = join(packagePath, 'lib', 'test.dart');
    newFile(filePath, 'bool b = false;');
    var contextRoot = protocol.ContextRoot(packagePath, []);

    await _setRoots([contextRoot]);

    var pluginErrorParamsQueue = StreamQueue(
      channel.notifications
          .where((n) => n.event == protocol.PLUGIN_NOTIFICATION_ERROR)
          .map((n) => protocol.PluginErrorParams.fromNotification(n)),
    );
    var pluginErrorParams = await pluginErrorParamsQueue.next;
    expect(pluginErrorParams.isFatal, false);
    expect(pluginErrorParams.message, 'Bad state: A message.');
    expect(
      pluginErrorParams.stackTrace,
      contains('_LibraryEndThrowsRule.handleLibraryEnd'),
    );
  }

  Future<void> test_handleAnalysisSetContextRoots_throwingSyncError() async {
    pluginServer = PluginServer(
      resourceProvider: resourceProvider,
      plugins: [_RuleThrowsSyncErrorPlugin()],
    );
    await startPlugin();

    var filePath = join(packagePath, 'lib', 'test.dart');
    newFile(filePath, 'bool b = false;');
    var contextRoot = protocol.ContextRoot(packagePath, []);

    await _setRoots([contextRoot]);

    var pluginErrorParamsQueue = StreamQueue(
      channel.notifications
          .where((n) => n.event == protocol.PLUGIN_NOTIFICATION_ERROR)
          .map((n) => protocol.PluginErrorParams.fromNotification(n)),
    );
    var pluginErrorParams = await pluginErrorParamsQueue.next;
    expect(pluginErrorParams.isFatal, false);
    expect(pluginErrorParams.message, 'Bad state: A message.');
    expect(
      pluginErrorParams.stackTrace,
      contains('_ThrowsSyncErrorVisitor.visitBooleanLiteral'),
    );
  }

  Future<void>
  test_handleAnalysisSetContextRoots_argumentsMismatch_tooMany() async {
    pluginServer = PluginServer(
      resourceProvider: resourceProvider,
      plugins: [_RuleMismatchedArgumentsTooManyPlugin()],
    );
    await startPlugin();

    var filePath = join(packagePath, 'lib', 'test.dart');
    newFile(filePath, 'bool b = false;');
    var contextRoot = protocol.ContextRoot(packagePath, []);

    await _setRoots([contextRoot]);

    var pluginErrorParamsQueue = StreamQueue(
      channel.notifications
          .where((n) => n.event == protocol.PLUGIN_NOTIFICATION_ERROR)
          .map((n) => protocol.PluginErrorParams.fromNotification(n)),
    );
    var pluginErrorParams = await pluginErrorParamsQueue.next;
    expect(pluginErrorParams.isFatal, false);
    expect(
      pluginErrorParams.message,
      contains('requires 0 arguments, but 1 argument was provided'),
    );
  }

  Future<void>
  test_handleAnalysisSetContextRoots_argumentsMismatch_tooFew() async {
    pluginServer = PluginServer(
      resourceProvider: resourceProvider,
      plugins: [_RuleMismatchedArgumentsTooFewPlugin()],
    );
    await startPlugin();

    var filePath = join(packagePath, 'lib', 'test.dart');
    newFile(filePath, 'bool b = false;');
    var contextRoot = protocol.ContextRoot(packagePath, []);

    await _setRoots([contextRoot]);

    var pluginErrorParamsQueue = StreamQueue(
      channel.notifications
          .where((n) => n.event == protocol.PLUGIN_NOTIFICATION_ERROR)
          .map((n) => protocol.PluginErrorParams.fromNotification(n)),
    );
    var pluginErrorParams = await pluginErrorParamsQueue.next;
    expect(pluginErrorParams.isFatal, false);
    expect(
      pluginErrorParams.message,
      contains('requires 1 argument, but 0 arguments were provided'),
    );
  }

  Future<void> test_handleAnalysisSetContextRoots_argumentsWrongType() async {
    pluginServer = PluginServer(
      resourceProvider: resourceProvider,
      plugins: [_RuleWrongArgumentTypePlugin()],
    );
    await startPlugin();

    var filePath = join(packagePath, 'lib', 'test.dart');
    newFile(filePath, 'bool b = false;');
    var contextRoot = protocol.ContextRoot(packagePath, []);

    await _setRoots([contextRoot]);

    var pluginErrorParamsQueue = StreamQueue(
      channel.notifications
          .where((n) => n.event == protocol.PLUGIN_NOTIFICATION_ERROR)
          .map((n) => protocol.PluginErrorParams.fromNotification(n)),
    );
    var pluginErrorParams = await pluginErrorParamsQueue.next;
    expect(pluginErrorParams.isFatal, false);
    expect(
      pluginErrorParams.message,
      contains('Tried to format a diagnostic using Object'),
    );
  }

  Future<void> test_handleEditGetFixes_throwingAsyncError() async {
    pluginServer = PluginServer(
      resourceProvider: resourceProvider,
      plugins: [_FixThrowsAsyncErrorPlugin()],
    );
    await startPlugin();

    var filePath = join(packagePath, 'lib', 'test.dart');
    newFile(filePath, 'bool b = false;');
    var contextRoot = protocol.ContextRoot(packagePath, []);

    // Create a broadcast Stream of notifications, so that we can have multiple
    // StreamQueues listening.
    var notifications = channel.notifications.asBroadcastStream();
    var analysisErrorsParamsQueue = StreamQueue(
      notifications
          .where((n) => n.event == protocol.ANALYSIS_NOTIFICATION_ERRORS)
          .map((n) => protocol.AnalysisErrorsParams.fromNotification(n))
          .where((p) => p.file == filePath),
    );
    var pluginErrorParamsQueue = StreamQueue(
      notifications
          .where((n) => n.event == protocol.PLUGIN_NOTIFICATION_ERROR)
          .map((n) => protocol.PluginErrorParams.fromNotification(n)),
    );

    await _setRoots([contextRoot]);

    // Wait for initial analysis to complete and populate `_recentState`.
    var analysisErrorsParams = await analysisErrorsParamsQueue.next;
    expect(analysisErrorsParams.errors.single, isNotNull);

    await channel.sendRequest(
      protocol.EditGetFixesParams(filePath, 'bool b = '.length),
    );

    var pluginErrorParams = await pluginErrorParamsQueue.next;
    expect(pluginErrorParams.isFatal, false);
    expect(pluginErrorParams.message, 'Bad state: A message.');
    // TODO(srawlins): Does `StackTrace.toString()` not do what I think?
    // Might be https://github.com/dart-lang/sdk/issues/43076.
    // Or we might want to use package:stack_trace:
    // https://pub.dev/documentation/stack_trace/latest/stack_trace/Chain/capture.html
    // as per
    // https://github.com/dart-lang/sdk/issues/51005#issuecomment-1382109840.
    expect(pluginErrorParams.stackTrace, '');
  }

  Future<void> test_handleEditGetFixes_throwingSyncError() async {
    pluginServer = PluginServer(
      resourceProvider: resourceProvider,
      plugins: [_FixThrowsSyncErrorPlugin()],
    );
    await startPlugin();

    var filePath = join(packagePath, 'lib', 'test.dart');
    newFile(filePath, 'bool b = false;');
    var contextRoot = protocol.ContextRoot(packagePath, []);

    var analysisErrorsParamsQueue = StreamQueue(
      channel.notifications
          .where((n) => n.event == protocol.ANALYSIS_NOTIFICATION_ERRORS)
          .map((n) => protocol.AnalysisErrorsParams.fromNotification(n))
          .where((p) => p.file == filePath),
    );

    await _setRoots([contextRoot]);

    // Wait for initial analysis to complete and populate `_recentState`.
    await analysisErrorsParamsQueue.next;

    var response = await channel.sendRequest(
      protocol.EditGetFixesParams(filePath, 'bool b = '.length),
    );
    expect(
      response.error,
      isA<protocol.RequestError>()
          .having((e) => e.message, 'message', 'Bad state: A message.')
          .having((e) => e.stackTrace, 'stackTrace', isNotNull),
    );
  }

  Future<void> test_multiplePlugins_oneThrows() async {
    newAnalysisOptionsYamlFile(packagePath, '''
plugins:
  throwing_plugin:
    path: some/path
  printing_plugin:
    path: some/other/path
''');
    pluginServer = PluginServer.new2(
      resourceProvider: resourceProvider,
      plugins: {
        'throwing_plugin': _RuleThrowsSyncErrorPlugin(),
        'printing_plugin': _PrintingPlugin(),
      },
    );
    await startPlugin();

    var filePath = join(packagePath, 'lib', 'test.dart');
    newFile(filePath, 'bool b = false;');
    var contextRoot = protocol.ContextRoot(packagePath, []);

    var notifications = channel.notifications.asBroadcastStream();
    var pluginPrintParamsQueue = StreamQueue(
      notifications
          .where((n) => n.event == protocol.PLUGIN_NOTIFICATION_PRINT)
          .map((n) => protocol.PluginPrintParams.fromNotification(n)),
    );
    var pluginErrorParamsQueue = StreamQueue(
      notifications
          .where((n) => n.event == protocol.PLUGIN_NOTIFICATION_ERROR)
          .map((n) => protocol.PluginErrorParams.fromNotification(n)),
    );

    await _setRoots([contextRoot]);

    var pluginErrorParams = await pluginErrorParamsQueue.next;
    expect(pluginErrorParams.isFatal, false);
    expect(pluginErrorParams.message, 'Bad state: A message.');

    var pluginPrintParams = await pluginPrintParamsQueue.next;
    expect(pluginPrintParams.pluginPrint.pluginName, 'printing_plugin');
    expect(pluginPrintParams.pluginPrint.message, 'A message.');
  }

  Future<void> test_registerAssistWithoutAssistKind() async {
    expect(
      () => pluginServer = PluginServer(
        resourceProvider: resourceProvider,
        plugins: [_PluginWithAssistWithNoAssistKind()],
      ),
      throwsArgumentError,
    );
  }

  Future<void> test_registerFixWithoutFixKind() async {
    expect(
      () => pluginServer = PluginServer(
        resourceProvider: resourceProvider,
        plugins: [_PluginWithFixWithNoFixKind()],
      ),
      throwsArgumentError,
    );
  }

  Future<void> _setRoots(List<protocol.ContextRoot> contextRoots) async {
    var future1 = channel.sendRequest(
      protocol.AnalysisSetContextRootsParams(contextRoots),
    );
    var future2 = channel.sendRequest(
      protocol.AnalysisSetAnalysisRootsParams([
        for (var contextRoot in contextRoots) contextRoot.root,
      ], []),
    );
    await Future.wait([future1, future2]);
  }
}

class _FixThrowsAsyncErrorPlugin extends Plugin {
  @override
  String get name => 'Fix Throws Async Error Plugin';

  @override
  void register(PluginRegistry registry) {
    registry.registerWarningRule(NoBoolsRule());
    registry.registerFixForRule(NoBoolsRule.code, _ThrowsAsyncErrorFix.new);
  }
}

class _FixThrowsSyncErrorPlugin extends Plugin {
  @override
  String get name => 'Fix Throws Sync Error Plugin';

  @override
  void register(PluginRegistry registry) {
    registry.registerWarningRule(NoBoolsRule());
    registry.registerFixForRule(NoBoolsRule.code, _ThrowsSyncErrorFix.new);
  }
}

/// A correction producer with a `null` `fixKind`.
class _MissingFixKindFix extends ResolvedCorrectionProducer {
  new({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.acrossFiles;

  @override
  Future<void> compute(ChangeBuilder builder) async {}
}

class _PluginWithAssistWithNoAssistKind extends Plugin {
  @override
  String get name => 'Plugin with Assist with no Assist Kind';

  @override
  void register(PluginRegistry registry) {
    registry.registerAssist(_ThrowsSyncErrorFix.new);
  }
}

class _PluginWithFixWithNoFixKind extends Plugin {
  @override
  String get name => 'Plugin with Fix with no Fix Kind';

  @override
  void register(PluginRegistry registry) {
    registry.registerWarningRule(NoBoolsRule());
    registry.registerFixForRule(NoBoolsRule.code, _MissingFixKindFix.new);
  }
}

class _PrintingPlugin extends Plugin {
  @override
  String get name => 'Printing Plugin';

  @override
  void register(PluginRegistry registry) {
    registry.registerWarningRule(_PrintingRule());
  }
}

/// An [AnalysisRule] which calls `print`.
class _PrintingRule extends AnalysisRule {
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
    var visitor = _PrintingVisitor(this);
    registry.addBooleanLiteral(this, visitor);
  }
}

/// An [AnalysisRule] visitor which calls `print`.
class _PrintingVisitor extends SimpleAstVisitor<void> {
  final AnalysisRule rule;

  new(this.rule);

  @override
  void visitBooleanLiteral(BooleanLiteral node) {
    print('A message.');
  }
}

class _RuleThrowsAsyncErrorPlugin extends Plugin {
  @override
  String get name => 'Rule Throws Async Error Plugin';

  @override
  void register(PluginRegistry registry) {
    registry.registerWarningRule(_ThrowsAsyncErrorRule());
  }
}

class _RuleThrowsAtLibraryEndPlugin extends Plugin {
  @override
  String get name => 'Rule Throws At Library End Plugin';

  @override
  void register(PluginRegistry registry) {
    registry.registerWarningRule(_LibraryEndThrowsRule());
  }
}

class _RuleThrowsSyncErrorPlugin extends Plugin {
  @override
  String get name => 'Rule Throws Sync Error Plugin';

  @override
  void register(PluginRegistry registry) {
    registry.registerWarningRule(_ThrowsSyncErrorRule());
  }
}

/// A correction producer that throws an async error while computing a
/// correction.
class _ThrowsAsyncErrorFix extends ResolvedCorrectionProducer {
  new({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.acrossFiles;

  @override
  FixKind get fixKind => FixKind('unused', 50, 'Unused');

  @override
  Future<void> compute(ChangeBuilder builder) async {
    // Raise an async error that can only be caught by an error zone's `onError`
    // handler.
    // ignore: unawaited_futures
    Future<void>.error(StateError('A message.'));
  }
}

class _ThrowsAsyncErrorRule extends AnalysisRule {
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
    var visitor = _ThrowsAsyncErrorVisitor(this);
    registry.addBooleanLiteral(this, visitor);
  }
}

class _ThrowsAsyncErrorVisitor extends SimpleAstVisitor<void> {
  final AnalysisRule rule;

  new(this.rule);

  @override
  void visitBooleanLiteral(BooleanLiteral node) {
    // Raise an async error that can only be caught by an error zone's `onError`
    // handler.
    Future<void>.error(StateError('A message.'));
  }
}

/// A correction producer that throws a sync error while computing a correction.
class _ThrowsSyncErrorFix extends ResolvedCorrectionProducer {
  new({required super.context});

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.acrossFiles;

  @override
  FixKind get fixKind => FixKind('unused', 50, 'Unused');

  @override
  Future<void> compute(ChangeBuilder builder) {
    throw StateError('A message.');
  }
}

// ignore: experimental_member_use
class _LibraryEndThrowsRule extends AnalysisRule implements LibraryEndHandler {
  static const LintCode code = LintCode(
    'no_bools',
    'No bools message',
    uniqueName: 'LintCode.no_bools',
  );

  new() : super(name: 'no_bools', description: 'No bools desc');

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  // ignore: experimental_member_use
  RuleHandler? createHandler(RuleContext context) => this;

  @override
  void handleLibraryEnd() {
    throw StateError('A message.');
  }
}

class _ThrowsSyncErrorRule extends AnalysisRule {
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
    var visitor = _ThrowsSyncErrorVisitor(this);
    registry.addBooleanLiteral(this, visitor);
  }
}

class _ThrowsSyncErrorVisitor extends SimpleAstVisitor<void> {
  final AnalysisRule rule;

  new(this.rule);

  @override
  void visitBooleanLiteral(BooleanLiteral node) {
    throw StateError('A message.');
  }
}

class _RuleMismatchedArgumentsTooManyPlugin extends Plugin {
  @override
  String get name => 'Rule Mismatched Arguments Too Many Plugin';

  @override
  void register(PluginRegistry registry) {
    registry.registerWarningRule(_MismatchedArgumentsTooManyRule());
  }
}

class _MismatchedArgumentsTooManyRule extends AnalysisRule {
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
    var visitor = _MismatchedArgumentsTooManyVisitor(this);
    registry.addBooleanLiteral(this, visitor);
  }
}

class _MismatchedArgumentsTooManyVisitor extends SimpleAstVisitor<void> {
  final AnalysisRule rule;

  new(this.rule);

  @override
  void visitBooleanLiteral(BooleanLiteral node) {
    rule.reportAtNode(node, arguments: ['extra']);
  }
}

class _RuleMismatchedArgumentsTooFewPlugin extends Plugin {
  @override
  String get name => 'Rule Mismatched Arguments Too Few Plugin';

  @override
  void register(PluginRegistry registry) {
    registry.registerWarningRule(_MismatchedArgumentsTooFewRule());
  }
}

class _MismatchedArgumentsTooFewRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'no_bools',
    'No bools message {0}',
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
    var visitor = _MismatchedArgumentsTooFewVisitor(this);
    registry.addBooleanLiteral(this, visitor);
  }
}

class _MismatchedArgumentsTooFewVisitor extends SimpleAstVisitor<void> {
  final AnalysisRule rule;

  new(this.rule);

  @override
  void visitBooleanLiteral(BooleanLiteral node) {
    rule.reportAtNode(node);
  }
}

class _RuleWrongArgumentTypePlugin extends Plugin {
  @override
  String get name => 'Rule Wrong Argument Type Plugin';

  @override
  void register(PluginRegistry registry) {
    registry.registerWarningRule(_WrongArgumentTypeRule());
  }
}

class _WrongArgumentTypeRule extends AnalysisRule {
  static const LintCode code = LintCode(
    'no_bools',
    'No bools message {0}',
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
    var visitor = _WrongArgumentTypeVisitor(this);
    registry.addBooleanLiteral(this, visitor);
  }
}

class _WrongArgumentTypeVisitor extends SimpleAstVisitor<void> {
  final AnalysisRule rule;

  new(this.rule);

  @override
  void visitBooleanLiteral(BooleanLiteral node) {
    rule.reportAtNode(node, arguments: [Object()]);
  }
}
