// Copyright (c) 2021, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix_internal.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analysis_server_plugin/src/correction/fix_generators.dart';
import 'package:analyzer/error/error.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(FixProcessorMapTest);
  });
}

@reflectiveTest
class FixProcessorMapTest {
  static const List<String> lintsAllowedToHaveMultipleBulkFixes = [
    // This is safe because the two fixes are mutually exclusive.
    'avoid_parentheses_in_comment_references',
    'avoid_types_on_closure_parameters',
    'empty_statements',
    'omit_local_variable_types',
    'omit_obvious_local_variable_types',
    'omit_obvious_property_types',
    'prefer_collection_literals',
    'prefer_const_constructors',
    'prefer_inlined_adds',
    // This is safe because the two fixes are mutually exclusive.
    'use_primary_constructors',
  ];

  static const List<String> warningsAllowedToHaveMultipleBulkFixes = [
    'invalid_covariant_modifier_in_primary_constructor',
  ];

  void setUp() {
    registerBuiltInFixGenerators();
  }

  void test_lintProducerMap() {
    _assertMap(
      registeredFixGenerators.lintProducers,
      lintsAllowedToHaveMultipleBulkFixes,
    );
  }

  void test_nonLintProducerMap() {
    _assertMap(
      registeredFixGenerators.warningProducers,
      warningsAllowedToHaveMultipleBulkFixes,
    );
  }

  void test_registerFixForLint() {
    ResolvedCorrectionProducer generator({
      required CorrectionProducerContext context,
    }) => MockCorrectionProducer();

    var lintCode = LintCode(
      'test_rule',
      'Test rule.',
      uniqueName: 'LintCode.test_rule',
    );
    expect(registeredFixGenerators.lintProducers[lintCode], null);
    registeredFixGenerators.registerFixForLint(lintCode, generator);
    expect(
      registeredFixGenerators.lintProducers[lintCode],
      contains(generator),
    );
    // Restore the map to it's original state so as to not impact other tests.
    registeredFixGenerators.lintProducers.remove(lintCode);
  }

  void _assertMap(
    Map<DiagnosticCode, List<ProducerGenerator>> producerMap, [
    List<String> codesAllowedToHaveMultipleBulkFixes = const [],
  ]) {
    var unexpectedBulkCodes = <String>[];
    for (var MapEntry(:key, value: generators) in producerMap.entries) {
      var bulkCount = 0;
      for (var generator in generators) {
        var producer = generator(
          context: StubCorrectionProducerContext.instance,
        );
        _assertValidProducer(producer);
        if (producer.canBeAppliedAcrossFiles) {
          bulkCount++;
        }
      }
      if (bulkCount > 1) {
        var name = key.lowerCaseName;
        if (!codesAllowedToHaveMultipleBulkFixes.contains(name)) {
          unexpectedBulkCodes.add(name);
        }
      }
    }
    if (unexpectedBulkCodes.isNotEmpty) {
      var buffer = StringBuffer();
      buffer.writeln('Unexpected multiple bulk fixes for');
      for (var code in unexpectedBulkCodes) {
        buffer.writeln('- $code');
      }
      fail(buffer.toString());
    }
  }

  void _assertValidProducer(CorrectionProducer producer) {
    var className = producer.runtimeType.toString();
    expect(producer.fixKind, isNotNull, reason: '$className.fixKind');
    if (producer.canBeAppliedAcrossSingleFile) {
      expect(
        producer.multiFixKind,
        isNotNull,
        reason: '$className.multiFixKind should be non-null',
      );
    }
  }
}

class MockCorrectionProducer implements ResolvedCorrectionProducer {
  @override
  dynamic noSuchMethod(Invocation invocation) {
    return super.noSuchMethod(invocation);
  }
}
