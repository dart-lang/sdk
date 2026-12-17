// Copyright (c) 2022, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/source/source_range.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_dart.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';
import 'package:collection/collection.dart';

class AddSuperParameter extends ResolvedCorrectionProducer {
  int _missingCount = 0;

  new({required super.context});

  @override
  CorrectionApplicability get applicability =>
      // TODO(applicability): comment on why.
      CorrectionApplicability.singleLocation;

  @override
  List<String> get fixArguments => [_missingCount == 1 ? '' : 's'];

  @override
  FixKind get fixKind => DartFixKind.addSuperParameter;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    if (!isEnabled(Feature.super_parameters)) {
      return;
    }

    AstNode? candidate = node;
    if (candidate is ConstructorDeclaration) {
      var classElement = candidate.declaredFragment!.element.enclosingElement2;
      if (classElement is! ClassElement) return;
      await _addToConstructor(builder, classElement, candidate.parameters);
    } else if (candidate is PrimaryConstructorDeclaration) {
      var classElement = candidate.declaredFragment!.element.enclosingElement2;
      if (classElement is! ClassElement) return;
      await _addToConstructor(
        builder,
        classElement,
        candidate.formalParameters,
      );
    } else {
      candidate = candidate.parent;
      if (candidate is ConstructorDeclaration) {
        var classElement =
            candidate.declaredFragment!.element.enclosingElement2;
        if (classElement is! ClassElement) return;
        await _addToConstructor(builder, classElement, candidate.parameters);
      }
    }
  }

  Future<void> _addToConstructor(
    ChangeBuilder builder,
    ClassElement classElement,
    FormalParameterList parameterList,
  ) async {
    var superType = classElement.supertype;
    var superElement = superType?.element;
    var superUnnamedConstructor = superElement?.unnamedConstructor;
    if (superUnnamedConstructor == null) return;

    var superParameters = superUnnamedConstructor.formalParameters;
    var parameters = parameterList.parameters;
    var missingNamedParameters = <FormalParameterElement>[];
    var superPositionalParameters = <FormalParameterElement>[];
    for (var superParameter in superParameters) {
      if (superParameter.isRequired) {
        var name = superParameter.name;
        if (superParameter.isNamed) {
          if (!parameters.any((parameter) => parameter.name?.lexeme == name)) {
            missingNamedParameters.add(superParameter);
          }
        } else {
          superPositionalParameters.add(superParameter);
        }
      }
    }

    var arePositionalOrdered = true;
    FormalParameter? lastPositionalParameter;
    for (var i = 0; i < parameters.length; i++) {
      var parameter = parameters[i];
      if (parameter.isRequiredPositional) {
        if (parameter is! SuperFormalParameter ||
            i >= superPositionalParameters.length ||
            parameter.name.lexeme != superPositionalParameters[i].name) {
          arePositionalOrdered = false;
        }
        lastPositionalParameter = parameter;
      } else {
        break;
      }
    }

    var missingPositionalParameters = <FormalParameterElement>[];
    if (arePositionalOrdered) {
      var index = lastPositionalParameter == null
          ? 0
          : parameters.indexOf(lastPositionalParameter) + 1;
      missingPositionalParameters = superPositionalParameters.sublist(index);
    }

    _missingCount =
        missingPositionalParameters.length + missingNamedParameters.length;

    if (parameters.isEmpty) {
      var offset = parameterList.leftParenthesis.end;
      await builder.addDartFileEdit(file, (builder) {
        builder.addInsertion(offset, (builder) {
          _writePositional(
            builder,
            missingPositionalParameters,
            needsInitialComma: false,
          );

          _writeNamed(
            builder,
            missingNamedParameters,
            needsInitialComma: missingPositionalParameters.isNotEmpty,
          );
        });
      });
    } else {
      var lastNamedParameter = parameters.lastWhereOrNull(
        (parameter) => parameter.isNamed,
      );
      if (missingPositionalParameters.isNotEmpty) {
        var offset = lastPositionalParameter == null
            ? parameterList.leftParenthesis.end
            : lastPositionalParameter.end;

        await builder.addDartFileEdit(file, (builder) {
          builder.addInsertion(offset, (builder) {
            _writePositional(
              builder,
              missingPositionalParameters,
              needsInitialComma: lastPositionalParameter != null,
            );
            if (lastPositionalParameter == null && lastNamedParameter != null) {
              builder.write(', ');
            }
          });
        });
      }

      if (missingNamedParameters.isNotEmpty) {
        SourceRange replacementRange;
        if (lastNamedParameter != null) {
          replacementRange = SourceRange(lastNamedParameter.end, 0);
        } else if (lastPositionalParameter != null) {
          replacementRange = range.endStart(
            lastPositionalParameter,
            parameterList.rightParenthesis,
          );
        } else {
          replacementRange = SourceRange(parameterList.leftParenthesis.end, 0);
        }

        await builder.addDartFileEdit(file, (builder) {
          builder.addReplacement(replacementRange, (builder) {
            _writeNamed(
              builder,
              missingNamedParameters,
              needsInitialComma: true,
              lastNamedParameter: lastNamedParameter,
            );
          });
        });
      }
    }
  }

  void _writeNamed(
    DartEditBuilder builder,
    List<FormalParameterElement> parameters, {
    FormalParameter? lastNamedParameter,
    required bool needsInitialComma,
  }) {
    if (parameters.isEmpty) return;
    var firstParameter = true;
    void writeComma() {
      if (firstParameter) {
        firstParameter = false;
      } else {
        builder.write(', ');
      }
    }

    if (needsInitialComma) {
      builder.write(', ');
    }
    if (lastNamedParameter == null) {
      builder.write('{');
    }
    for (var parameter in parameters) {
      writeComma();
      _writeParameter(builder, parameter);
    }
    if (lastNamedParameter == null) {
      builder.write('}');
    }
  }

  void _writeParameter(
    DartEditBuilder builder,
    FormalParameterElement parameter,
  ) {
    var parameterName = parameter.displayName;

    if (parameter.isRequiredNamed) {
      builder.write('required ');
    }

    builder.write('super.');
    builder.write(parameterName);
  }

  void _writePositional(
    DartEditBuilder builder,
    List<FormalParameterElement> parameters, {
    required bool needsInitialComma,
  }) {
    if (parameters.isEmpty) return;
    var firstParameter = true;
    void writeComma() {
      if (firstParameter && !needsInitialComma) {
        firstParameter = false;
      } else {
        builder.write(', ');
      }
    }

    for (var parameter in parameters) {
      writeComma();
      _writeParameter(builder, parameter);
    }
  }
}
