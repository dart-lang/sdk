// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_fe_analyzer_shared/src/scanner/token_impl.dart';
import 'package:analysis_server/src/services/correction/fix.dart';
import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/analysis/features.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/src/dart/ast/ast.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:collection/collection.dart';

/// Adds parameters to a class or enum constructor to initialize uninitialized
/// final fields.
///
/// Applies to generative constructors and primary constructors of classes and
/// enums, preserving the declaration order of the uninitialized final fields.
/// Only applies at a single location (not in bulk fixes).
///
/// Supports two modes:
///
/// * Positional (default): adds required positional initializing formal
///   parameters (such as `this.a`) after any existing required positional
///   parameters and before any optional positional or named parameters.
/// * Named (`requiredNamed`): adds named parameters, creating a `{...}`
///   section if none exists, and does nothing if the constructor already has
///   optional positional parameters. Potentially non-nullable fields receive
///   `required` parameters, while nullable fields receive optional named
///   parameters. When `always_put_required_named_parameters_first` is enabled,
///   required named parameters are ordered before optional ones. For private
///   fields, uses an initializing formal (such as `this._foo`) when private
///   named parameters are enabled and the field has a valid public name;
///   otherwise, adds a typed parameter with a derived public name (prefixed
///   with `p` if stripping leading underscores does not yield a valid
///   identifier) and initializes the field in the constructor's initializer
///   list (such as `required int foo` with `_foo = foo`).
class AddFieldFormalParameters extends ResolvedCorrectionProducer {
  static final _charAfterUnderscore = RegExp('[^_]');

  final _Style _style;

  @override
  final FixKind fixKind;

  new({required super.context})
    : _style = _Style.base,
      fixKind = DartFixKind.addInitializingFormalParameters;

  new requiredNamed({required super.context})
    : _style = _Style.requiredNamed,
      fixKind = DartFixKind.addInitializingFormalNamedParameters;

  @override
  CorrectionApplicability get applicability =>
      // TODO(applicability): comment on why.
      CorrectionApplicability.singleLocation;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    var target = node is ConstructorDeclarationImpl ? node : node.parent;
    if (target case ConstructorDeclarationImpl constructor) {
      var parent = constructor.parent;
      if (parent is! BlockClassBody && parent is! BlockEnumBody) {
        return;
      }
      await _computeFromPieces(
        builder,
        constructor.notInitializedFields,
        constructor.parameters,
        constructor.separator,
        constructor.initializers,
      );
    } else if (target
        case ClassDeclaration(:var namePart) ||
            EnumDeclaration(:var namePart)) {
      if (namePart is! PrimaryConstructorDeclarationImpl) return;
      var body = namePart.body;
      await _computeFromPieces(
        builder,
        namePart.notInitializedFields,
        namePart.formalParameters,
        body?.colon,
        body?.initializers,
      );
    }
  }

  /// Whether [field] can be initialized using an initializing formal.
  ///
  /// If not, it is initialized in the constructor initializer list.
  bool _canUseInitializingFormal(FieldElement field, String? publicName) {
    switch (_style) {
      case _Style.base:
        return true; // Can always use for positional parameters.

      case _Style.requiredNamed:
        // Can always use for public names.
        if (!field.isPrivate) {
          return true;
        }

        // Can use them for private named parameters, if there is a public name.
        return isEnabled(Feature.private_named_parameters) &&
            publicName != null;
    }
  }

  Future<void> _computeFromPieces(
    ChangeBuilder builder,
    List<FieldElement>? notInitializedFields,
    FormalParameterList parameterList,
    Token? separator,
    List<ConstructorInitializer>? existingInitializers,
  ) async {
    if (notInitializedFields == null) {
      return;
    }

    // Compute uninitialized final fields.
    var fields = notInitializedFields
        .where((field) => field.isFinal)
        .map((field) {
          var nameOffset = field.firstFragment.nameOffset;
          return nameOffset != null ? (field, nameOffset) : null;
        })
        .nonNulls
        .sortedBy((pair) => pair.$2)
        .map((pair) => pair.$1)
        .toList();

    if (fields.isEmpty) {
      assert(false, 'How can this trigger with no fields?');
      return;
    }

    // Prepare the last required parameter.
    FormalParameter? lastRequiredPositionalParameter;
    FormalParameter? firstNamedParameter;
    List<FormalParameter> parameters = parameterList.parameters;
    var containsOptionalPositional = false;
    for (var parameter in parameters) {
      if (parameter.isRequiredPositional) {
        lastRequiredPositionalParameter = parameter;
      } else if (parameter.isOptionalPositional) {
        if (_style == _Style.requiredNamed) {
          // If there are optional positional parameters, we can't add required
          // named parameters.
          return;
        } else {
          containsOptionalPositional = true;
        }
      } else if (parameter.isNamed) {
        firstNamedParameter = parameter;
        break;
      }
    }

    await builder.addDartFileEdit(file, (builder) {
      var insertOffset =
          (lastRequiredPositionalParameter ?? parameterList.leftParenthesis)
              .end;

      // Insert the "{" to begin the named parameters if needed.
      var addCurlyBraces =
          firstNamedParameter == null && _style == _Style.requiredNamed;
      var parametersAtCurly = getCodeStyleOptions(unitResult.file)
          .requiredNamedParametersFirst;

      // requiredNamedParametersFirst only orders parameters inside `{}`.
      // The braces are still required when this creates a named section.
      if (addCurlyBraces) {
        var curlyOpen = lastRequiredPositionalParameter == null ? '{' : ', {';
        builder.addSimpleInsertion(insertOffset, curlyOpen);
      }

      if (!addCurlyBraces && _style == _Style.requiredNamed) {
        if (parametersAtCurly) {
          insertOffset = firstNamedParameter!.offset;
        } else {
          insertOffset =
              parameters.lastOrNull?.end ??
              parameterList.rightParenthesis.offset;
        }
      }

      var mappedFields = [
        for (var field in fields) (field, isRequired: _isFieldRequired(field)),
      ];
      if (parametersAtCurly) {
        // Keep source order inside each group. List.sort is not stable.
        mappedFields = [
          ...mappedFields.where((field) => field.isRequired),
          ...mappedFields.where((field) => !field.isRequired),
        ];
      }

      // The fields that have to be explicitly initialized in the constructor
      // initializer list.
      var initializers = <({String publicName, FieldElement field})>[];

      var requiredFirst =
          firstNamedParameter != null &&
          firstNamedParameter.isRequiredNamed &&
          parametersAtCurly;
      builder.addInsertion(insertOffset, (builder) {
        var addComma = switch (_style) {
          _Style.base => lastRequiredPositionalParameter != null,
          _Style.requiredNamed => !parametersAtCurly && !addCurlyBraces,
        };

        for (var (field, :isRequired) in mappedFields) {
          // If we have a required named parameter already, don't add
          // non-required parameters yet.
          if (requiredFirst && !isRequired) {
            continue;
          }

          if (addComma) {
            builder.write(', ');
          }
          addComma = true;

          if (isRequired) {
            builder.write('required ');
          }

          var publicName = correspondingPublicName(field.displayName);
          if (_canUseInitializingFormal(field, publicName)) {
            builder.write('this.${field.name}');
          } else {
            if (publicName == null) {
              var nameIndex = field.displayName.indexOf(_charAfterUnderscore);
              // Like we do for closures suggesting p0, p1, etc.
              publicName = 'p${field.displayName.substring(nameIndex)}';
            }

            builder.writeType(field.type);
            builder.write(' $publicName');
            initializers.add((field: field, publicName: publicName));
          }
        }

        if (_style == _Style.base
            ? containsOptionalPositional || firstNamedParameter != null
            : firstNamedParameter != null && parametersAtCurly) {
          builder.write(', ');
        }
      });
      insertOffset =
          parameters.lastOrNull?.end ?? parameterList.rightParenthesis.offset;
      if (requiredFirst) {
        builder.addInsertion(insertOffset, (builder) {
          for (var (field, :isRequired) in mappedFields) {
            if (isRequired) {
              continue;
            }
            builder.write(', this.${field.name}');
          }
        });
      }
      if (addCurlyBraces) {
        builder.addSimpleInsertion(insertOffset, '}');
      }

      // If we need to add any explicit initializers, add them.
      if (initializers.isNotEmpty) {
        var colonOffset = separator?.end ?? parameterList.rightParenthesis.end;
        builder.addInsertion(colonOffset, (builder) {
          if (separator == null) {
            builder.write(' :');
          }
          var writeComma = false;
          for (var (:field, :publicName) in initializers) {
            if (writeComma) {
              builder.write(',');
            }
            writeComma = true;
            builder.write(' ${field.name} = $publicName');
          }
          if (existingInitializers != null && existingInitializers.isNotEmpty) {
            builder.write(',');
          }
        });
      }
    });
  }

  bool _isFieldRequired(FieldElement field) => switch (_style) {
    _Style.base => false,
    _Style.requiredNamed => typeSystem.isPotentiallyNonNullable(field.type),
  };
}

enum _Style { base, requiredNamed }
