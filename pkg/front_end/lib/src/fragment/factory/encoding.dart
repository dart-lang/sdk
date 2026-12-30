// Copyright (c) 2025, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:front_end/src/codes/diagnostic.dart' as diag;
import 'package:kernel/ast.dart';
import 'package:kernel/class_hierarchy.dart';
import 'package:kernel/type_algebra.dart';
import 'package:kernel/type_environment.dart';

import '../../base/lookup_result.dart';
import '../../base/messages.dart';
import '../../base/problems.dart' show unexpected, unhandled;
import '../../base/uri_offset.dart';
import '../../builder/builder.dart';
import '../../builder/constructor_builder.dart';
import '../../builder/constructor_reference_builder.dart';
import '../../builder/declaration_builders.dart';
import '../../builder/function_builder.dart';
import '../../builder/function_signature.dart';
import '../../builder/member_builder.dart';
import '../../builder/named_type_builder.dart';
import '../../builder/nullability_builder.dart';
import '../../builder/omitted_type_builder.dart';
import '../../builder/synthesized_type_builder.dart';
import '../../builder/type_builder.dart';
import '../../dill/dill_member_builder.dart';
import '../../fragment/fragment.dart';
import '../../kernel/body_builder_context.dart';
import '../../kernel/constructor_tearoff_lowering.dart';
import '../../kernel/external_ast_helper.dart' as extern;
import '../../kernel/kernel_helper.dart';
import '../../source/name_scheme.dart';
import '../../source/redirecting_factory_body.dart';
import '../../source/source_factory_builder.dart';
import '../../source/source_function_builder.dart';
import '../../source/source_library_builder.dart' show SourceLibraryBuilder;
import '../../source/source_loader.dart' show SourceLoader;
import '../../source/source_member_builder.dart';
import '../../source/source_type_parameter_builder.dart';
import '../../source/stack_listener_impl.dart' show AsyncModifier;
import '../../source/type_parameter_factory.dart';
import '../../type_inference/context_allocation_strategy.dart';
import '../../type_inference/type_inferrer.dart';
import '../../type_inference/type_schema.dart';

class FactoryEncoding implements InferredTypeListener {
  late final Procedure _procedure;
  late final Procedure? _tearOff;

  final FactoryFragment _fragment;

  AsyncModifier _asyncModifier;

  final List<SourceNominalParameterBuilder>? typeParameters;

  final TypeBuilder returnType;

  DelayedDefaultValueCloner? _delayedDefaultValueCloner;

  DartTypeList? _redirectionTypeArguments;

  FreshTypeParameters? _tearOffTypeParameters;

  final ConstructorReferenceBuilder? _redirectionTarget;

  new(
    this._fragment, {
    required this.typeParameters,
    required this.returnType,
    required ConstructorReferenceBuilder? redirectionTarget,
  }) : _redirectionTarget = redirectionTarget,
       _asyncModifier = redirectionTarget != null
           ? AsyncModifier.implicitSync
           : _fragment.asyncModifier;

  Procedure get procedure => _procedure;

  @override
  // Coverage-ignore(suite): Not run.
  void onInferredType(DartType type) {
    _procedure.function.returnType = type;
  }

  DartTypeList? get redirectionTypeArguments {
    assert(_redirectionTarget != null);
    return _redirectionTypeArguments;
  }

  void set redirectionTypeArguments(DartTypeList? value) {
    assert(_redirectionTarget != null);
    _redirectionTypeArguments = value;
  }

  void buildOutlineNodes({
    required SourceLibraryBuilder libraryBuilder,
    required SourceFactoryBuilder factoryBuilder,
    required BuildNodesCallback f,
    required String name,
    required NameScheme nameScheme,
    required FactoryReferences? factoryReferences,
    required bool isConst,
  }) {
    _procedure =
        extern.createProcedure(
            dummyName,
            // Factories of extensions and extension types are members of the
            // library, so they are encoded as static methods.
            nameScheme.isExtensionTypeMember || nameScheme.isExtensionMember
                ? ProcedureKind.Method
                : ProcedureKind.Factory,
            extern.createFunctionNode(
              null,
              asyncMarker: _asyncModifier.kind,
              dartAsyncMarker: _asyncModifier.kind,
              fileOffset: _fragment.fullNameOffset,
              fileEndOffset: _fragment.endOffset,
            ),
            fileUri: _fragment.fileUri,
            reference: factoryReferences?.factoryReference,
            fileStartOffset: _fragment.startOffset,
            fileOffset: _fragment.fullNameOffset,
            fileEndOffset: _fragment.endOffset,
            isExtensionTypeMember: nameScheme.isExtensionTypeMember,
          )
          ..fileStartOffset = _fragment.startOffset
          ..fileOffset = _fragment.fullNameOffset
          ..fileEndOffset = _fragment.endOffset
          ..isExtensionMember = nameScheme.isExtensionMember
          ..isExtensionTypeMember = nameScheme.isExtensionTypeMember;
    nameScheme
        .getConstructorMemberName(name, isTearOff: false)
        .attachMember(_procedure);
    _tearOff =
        createFactoryTearOffProcedure(
            nameScheme.getConstructorMemberName(name, isTearOff: true),
            libraryBuilder,
            _fragment.fileUri,
            _fragment.fullNameOffset,
            factoryReferences?.tearOffReference,
            forceCreateLowering:
                nameScheme.isExtensionTypeMember ||
                nameScheme.isExtensionMember,
          )
          ?..isExtensionMember = nameScheme.isExtensionMember
          ..isExtensionTypeMember = nameScheme.isExtensionTypeMember;
    returnType.registerInferredTypeListener(this);

    _procedure.function.asyncMarker = _asyncModifier.kind;
    if (_redirectionTarget == null &&
        !_fragment.modifiers.isAbstract &&
        !_fragment.modifiers.isExternal) {
      _procedure.function.registerFunctionBody(extern.createEmptyStatement());
      // TODO(cstefantsova): Verify that null should be passed for
      //  scopeProviderInfo in the call below.
      _procedure.function.registerScopeProviderInfo(null);
    }
    buildTypeParametersAndFormals(
      libraryBuilder,
      _procedure.function,
      typeParameters,
      _fragment.formals,
      classTypeParameters: null,
      supportsTypeParameters: true,
    );
    if (returnType is! InferableTypeBuilder) {
      _procedure.function.returnType = returnType.build(
        libraryBuilder,
        TypeUse.returnType,
      );
    }
    _procedure.function.fileOffset = _fragment.formalsOffset;
    _procedure.function.fileEndOffset = _procedure.fileEndOffset;
    _procedure.isAbstract = _fragment.modifiers.isAbstract;
    _procedure.isExternal = _fragment.modifiers.isExternal;
    // TODO(johnniwinther): DDC platform currently relies on the ability to
    // patch a const constructor with a non-const patch. Remove this and enforce
    // equal constness on origin and patch.
    _procedure.isConst = isConst;
    _procedure.isStatic = true;

    if (_redirectionTarget != null) {
      if (_redirectionTarget.typeArguments != null) {
        redirectionTypeArguments = DartTypeList.mapped(
          _redirectionTarget.typeArguments!,
          (a) => a.build(libraryBuilder, TypeUse.redirectionTypeArgument),
        );
      }
      if (_tearOff != null) {
        _tearOffTypeParameters =
            buildRedirectingFactoryTearOffProcedureParameters(
              tearOff: _tearOff,
              implementationConstructor: _procedure,
              libraryBuilder: libraryBuilder,
            );
      }
    } else {
      if (_tearOff != null) {
        _delayedDefaultValueCloner = buildConstructorTearOffProcedure(
          tearOff: _tearOff,
          declarationConstructor: _procedure,
          implementationConstructor: _procedure,
          libraryBuilder: libraryBuilder,
        );
      }
    }
    if (!factoryBuilder.isExtensionMember ||
        libraryBuilder.libraryFeatures.staticExtensions.isEnabled) {
      BuiltMemberKind kind;
      if (factoryBuilder.isExtensionTypeMember) {
        kind = _redirectionTarget != null
            ? BuiltMemberKind.ExtensionTypeRedirectingFactory
            : BuiltMemberKind.ExtensionTypeFactory;
      } else if (factoryBuilder.isExtensionMember) {
        kind = BuiltMemberKind.ExtensionFactory;
      } else {
        kind = _redirectionTarget != null
            ? BuiltMemberKind.RedirectingFactory
            : BuiltMemberKind.Factory;
      }
      f(member: _procedure, tearOff: _tearOff, kind: kind);
    }
  }

  void buildOutlineExpressions({
    required List<DelayedDefaultValueCloner> delayedDefaultValueCloners,
  }) {
    if (_delayedDefaultValueCloner != null) {
      delayedDefaultValueCloners.add(_delayedDefaultValueCloner!);
    }
  }

  void inferRedirectionTarget({
    required SourceLibraryBuilder libraryBuilder,
    required DeclarationBuilder declarationBuilder,
    required BodyBuilderContext bodyBuilderContext,
    required ClassHierarchy classHierarchy,
    required List<DelayedDefaultValueCloner> delayedDefaultValueCloners,
  }) {
    if (_redirectionTarget == null) {
      return;
    }

    RedirectingFactoryTarget? redirectingFactoryTarget =
        _procedure.function.redirectingFactoryTarget;
    if (redirectingFactoryTarget == null) {
      // The error is reported elsewhere.
      return;
    }
    DartTypeList? typeArguments = redirectingFactoryTarget.typeArguments;
    Member? redirectionTarget = redirectingFactoryTarget.target;
    if (typeArguments != null && typeArguments.any((t) => t is UnknownType)) {
      TypeInferrer inferrer = libraryBuilder.loader.typeInferenceEngine
          .createTypeInferrer(
            thisType: declarationBuilder.thisType,
            libraryBuilder: libraryBuilder,
            extensionScope: _fragment.enclosingCompilationUnit.extensionScope,
          );
      MemberLookupResult? result = _redirectionTarget.target;
      MemberBuilder? targetBuilder;
      if (result != null && !result.isInvalidLookup) {
        targetBuilder = result.getable;
      }
      if (targetBuilder is SourceMemberBuilder) {
        // Ensure that target has been built.
        targetBuilder.buildOutlineExpressions(
          classHierarchy,
          delayedDefaultValueCloners,
        );
      }
      if (targetBuilder is FunctionBuilder) {
        redirectionTarget = targetBuilder.invokeTarget!;
      }
      // Coverage-ignore(suite): Not run.
      else if (targetBuilder is DillMemberBuilder) {
        redirectionTarget = targetBuilder.invokeTarget!;
      } else {
        unhandled(
          "${targetBuilder.runtimeType}",
          "buildOutlineExpressions",
          _fragment.fullNameOffset,
          _fragment.fileUri,
        );
      }

      FunctionType targetType = redirectionTarget.function!.computeFunctionType(
        Nullability.nonNullable,
      );
      typeArguments = inferrer.inferRedirectingFactoryTypeArguments(
        typeContext: _procedure.function.returnType,
        redirectingFactoryFunction: _procedure.function,
        fileUri: _fragment.fileUri,
        fileOffset: _fragment.fullNameOffset,
        target: redirectionTarget,
        targetType: targetType,
      );
      if (typeArguments == null) {
        assert(
          libraryBuilder.loader.assertProblemReportedElsewhere(
            "RedirectingFactoryTarget.buildOutlineExpressions",
            expectedPhase: CompilationPhaseForProblemReporting.outline,
          ),
        );
        // Use 'dynamic' for recovery.
        typeArguments = new DartTypeList.filledWithDynamic(
          targetType.typeParameters.length,
        );
      }

      _procedure.function.registerFunctionBody(
        createRedirectingFactoryBody(
          redirectionTarget,
          typeArguments,
          _procedure.function,
        ),
      );
      // TODO(cstefantsova): Verify that null should be passed for
      //  scopeProviderInfo in the call below.
      _procedure.function.registerScopeProviderInfo(null);
      _procedure.function.redirectingFactoryTarget =
          new RedirectingFactoryTarget(redirectionTarget, typeArguments);
    }

    // Infer the rest of the chain. If type arguments of this target are
    // written, nothing above has done it. But type arguments of the effective
    // target, here and in invocations, are computed from all targets.
    MemberLookupResult? immediateTarget = _redirectionTarget.target;
    if (immediateTarget != null && !immediateTarget.isInvalidLookup) {
      if (immediateTarget.getable case SourceFactoryBuilder targetBuilder) {
        targetBuilder.inferRedirectionTarget(
          classHierarchy,
          delayedDefaultValueCloners,
        );
      }
    }

    List<DartType>? tearOffTypeArguments = typeArguments;
    Set<Procedure> seenTargets = {};
    while (redirectionTarget is Procedure &&
        redirectionTarget.isRedirectingFactory) {
      if (!seenTargets.add(redirectionTarget)) {
        // Cyclic dependency.
        redirectionTarget = null;
        break;
      }
      RedirectingFactoryTarget redirectingFactoryTarget =
          redirectionTarget.function.redirectingFactoryTarget!;
      if (tearOffTypeArguments != null) {
        if (tearOffTypeArguments.length !=
            redirectionTarget.function.typeParameters.length) {
          // The error is reported in [checkRedirectingFactory].
          redirectionTarget = null;
          break;
        }
        Substitution substitution = Substitution.fromPairs(
          redirectionTarget.function.typeParameters,
          tearOffTypeArguments,
        );
        tearOffTypeArguments = redirectingFactoryTarget.typeArguments
            ?.map(substitution.substituteType)
            .toList();
      } else {
        // Coverage-ignore-block(suite): Not run.
        tearOffTypeArguments = redirectingFactoryTarget.typeArguments;
      }
      redirectionTarget = redirectingFactoryTarget.target;
    }

    if (redirectionTarget is Constructor ||
        redirectionTarget is Procedure &&
            (redirectionTarget.isFactory ||
                redirectionTarget.isExtensionTypeMember ||
                redirectionTarget.isExtensionMember)) {
      // Coverage-ignore(suite): Not run.
      tearOffTypeArguments ??= [];
      if (_tearOff != null) {
        delayedDefaultValueCloners.add(
          buildRedirectingFactoryTearOffBody(
            _tearOff,
            redirectionTarget!,
            tearOffTypeArguments,
            _tearOffTypeParameters!,
            libraryBuilder,
          ),
        );
      }
      delayedDefaultValueCloners.add(
        new DelayedDefaultValueCloner(
          source: redirectionTarget!,
          target: _procedure,
          parameterMapping: const DirectParameterMapping(),
          libraryBuilder: libraryBuilder,
          isOutlineNode: true,
        ),
      );
    }
  }

  void resolveRedirectingFactory({
    required SourceLibraryBuilder libraryBuilder,
  }) {
    ConstructorReferenceBuilder? redirectionTarget = _redirectionTarget;
    if (redirectionTarget != null) {
      // Compute the immediate redirection target, not the effective.
      List<TypeBuilder>? typeArguments = redirectionTarget.typeArguments;
      MemberLookupResult? result = redirectionTarget.target;
      MemberBuilder? targetBuilder = result?.getable;
      if (typeArguments != null && targetBuilder is MemberBuilder) {
        TypeName redirectionTargetName = redirectionTarget.typeName;
        if (redirectionTargetName.qualifier == null) {
          // Do nothing. This is the case of an identifier followed by
          // type arguments, such as the following:
          //   B<T>
          //   B<T>.named
        } else {
          if (targetBuilder.name.isEmpty) {
            // Do nothing. This is the case of a qualified
            // non-constructor prefix (for example, with a library
            // qualifier) followed by type arguments, such as the
            // following:
            //   lib.B<T>
          } else if (targetBuilder.name != redirectionTargetName.name) {
            // Do nothing. This is the case of a qualified
            // non-constructor prefix followed by type arguments followed
            // by a constructor name, such as the following:
            //   lib.B<T>.named
          } else {
            // TODO(cstefantsova,johnniwinther): Handle this in case in
            // ConstructorReferenceBuilder.resolveIn and unify with other
            // cases of handling of type arguments after constructor
            // names.
            libraryBuilder.addProblem(
              diag.constructorWithTypeArguments,
              redirectionTargetName.nameOffset,
              redirectionTargetName.nameLength,
              _fragment.fileUri,
            );
          }
        }
      }

      Member? targetNode;
      if (result != null && result.isInvalidLookup) {
        _addProblemForRedirectingFactory(
          libraryBuilder: libraryBuilder,
          message: diag.duplicatedDeclarationUse.withArguments(
            name: redirectionTarget.fullNameForErrors,
          ),
          fileOffset: redirectionTarget.charOffset,
          length: noLength,
          fileUri: redirectionTarget.fileUri,
        );
      } else if (targetBuilder is FunctionBuilder) {
        targetNode = targetBuilder.invokeTarget!;
      } else if (targetBuilder is DillMemberBuilder) {
        // Coverage-ignore-block(suite): Not run.
        targetNode = targetBuilder.invokeTarget!;
      } else {
        _addProblemForRedirectingFactory(
          libraryBuilder: libraryBuilder,
          message: diag.redirectionTargetNotFound.withArguments(
            name: redirectionTarget.fullNameForErrors,
          ),
          fileOffset: redirectionTarget.charOffset,
          length: noLength,
          fileUri: redirectionTarget.fileUri,
        );
      }
      if (targetNode != null &&
          targetNode is Constructor &&
          targetNode.enclosingClass.isAbstract) {
        _addProblemForRedirectingFactory(
          libraryBuilder: libraryBuilder,
          message: diag.abstractRedirectedClassInstantiation.withArguments(
            name: redirectionTarget.fullNameForErrors,
          ),
          fileOffset: redirectionTarget.charOffset,
          length: noLength,
          fileUri: redirectionTarget.fileUri,
        );
        targetNode = null;
      }
      if (targetNode != null &&
          targetNode is Constructor &&
          targetNode.enclosingClass.isEnum) {
        _addProblemForRedirectingFactory(
          libraryBuilder: libraryBuilder,
          message: diag.enumFactoryRedirectsToConstructor,
          fileOffset: redirectionTarget.charOffset,
          length: noLength,
          fileUri: redirectionTarget.fileUri,
        );
        targetNode = null;
      }
      if (targetNode != null) {
        DartTypeList? typeArguments = redirectionTypeArguments;
        if (typeArguments == null) {
          int typeArgumentCount;
          if (targetBuilder!.isExtensionTypeMember) {
            ExtensionTypeDeclarationBuilder extensionTypeDeclarationBuilder =
                targetBuilder.parent as ExtensionTypeDeclarationBuilder;
            typeArgumentCount =
                extensionTypeDeclarationBuilder.typeParametersCount;
          } else if (targetBuilder.isExtensionMember) {
            ExtensionBuilder extensionBuilder =
                targetBuilder.parent as ExtensionBuilder;
            typeArgumentCount = extensionBuilder.typeParametersCount;
          } else {
            typeArgumentCount =
                targetNode.enclosingClass!.typeParameters.length;
          }
          typeArguments = new DartTypeList.filled(
            typeArgumentCount,
            const UnknownType(),
          );
        }
        _setRedirectingFactoryBody(
          libraryBuilder: libraryBuilder,
          target: targetNode,
          typeArguments: typeArguments,
        );
      }
    }
  }

  void _setRedirectingFactoryBody({
    required SourceLibraryBuilder libraryBuilder,
    required Member target,
    required DartTypeList typeArguments,
  }) {
    if (_procedure.function.body != null) {
      unexpected(
        "null",
        "${_procedure.function.body.runtimeType}",
        _fragment.fullNameOffset,
        _fragment.fileUri,
      );
    }

    // Ensure that constant factories only have constant targets/bodies.
    if (_fragment.modifiers.isConst && !target.isConst) {
      libraryBuilder.addProblem2(
        diag.constFactoryRedirectionToNonConst,
        _fragment.uriOffset,
      );
    }

    _procedure.function.registerFunctionBody(
      createRedirectingFactoryBody(target, typeArguments, _procedure.function),
    );
    // TODO(cstefantsova): Verify that null should be passed for
    //  scopeProviderInfo in the call below.
    _procedure.function.registerScopeProviderInfo(null);
    _procedure.function.redirectingFactoryTarget = new RedirectingFactoryTarget(
      target,
      typeArguments,
    );
  }

  void _addProblemForRedirectingFactory({
    required SourceLibraryBuilder libraryBuilder,
    required Message message,
    required int fileOffset,
    required int length,
    required Uri fileUri,
  }) {
    libraryBuilder.addProblem(message, fileOffset, length, fileUri);
    String text = libraryBuilder.loader.target.context
        .format(
          message.withLocation(fileUri, fileOffset, length),
          CfeSeverity.error,
        )
        .plain;
    _setRedirectingFactoryError(message: text);
  }

  void _setRedirectingFactoryError({required String message}) {
    assert(_redirectionTarget != null);

    // TODO(cstefantsova): Verify that null should be passed for
    //  scopeProviderInfo in the call below.
    registerFunctionBody(
      body: createRedirectingFactoryErrorBody(message),
      asyncModifier: AsyncModifier.implicitSync,
      emittedValueType: null,
      scopeProviderInfo: null,
    );
    _procedure.function.redirectingFactoryTarget =
        new RedirectingFactoryTarget.error(message);
    if (_tearOff != null) {
      _tearOff.function.registerFunctionBody(
        createRedirectingFactoryErrorBody(message),
      );
      // TODO(cstefantsova): Verify that null should be passed for
      //  scopeProviderInfo in the call below.
      _tearOff.function.registerScopeProviderInfo(null);
    }
  }

  /// Checks this factory builder if it is for a redirecting factory.
  void checkRedirectingFactory({
    required SourceLibraryBuilder libraryBuilder,
    required SourceFactoryBuilder factoryBuilder,
    required TypeEnvironment typeEnvironment,
  }) {
    assert(_redirectionTarget != null);

    // Check that factory declaration is not cyclic.
    if (_isCyclicRedirectingFactory(factoryBuilder)) {
      _addProblemForRedirectingFactory(
        libraryBuilder: libraryBuilder,
        message: diag.cyclicRedirectingFactoryConstructors.withArguments(
          factoryName:
              "${factoryBuilder.declarationBuilder.name}"
              "${_fragment.name == '' ? '' : '.${_fragment.name}'}",
        ),
        fileOffset: _fragment.fullNameOffset,
        length: noLength,
        fileUri: _fragment.fileUri,
      );
      return;
    }

    // The factory type cannot contain any type parameters other than those of
    // its enclosing class, because constructors cannot specify type parameters
    // of their own.
    FunctionType factoryType = _procedure.function.computeThisFunctionType(
      Nullability.nonNullable,
    );
    FunctionType? redirecteeType = _computeRedirecteeType(
      libraryBuilder: libraryBuilder,
      typeEnvironment: typeEnvironment,
    );
    Map<TypeParameter, DartType> substitutionMap = {};
    for (int i = 0; i < factoryType.typeParameters.length; i++) {
      TypeParameter functionTypeParameter =
          _procedure.function.typeParameters[i];
      substitutionMap[functionTypeParameter] =
          new StructuralParameterType.withDefaultNullability(
            factoryType.typeParameters[i],
          );
    }
    redirecteeType = redirecteeType != null
        ? substitute(redirecteeType, substitutionMap) as FunctionType
        : null;

    // TODO(hillerstrom): It would be preferable to know whether a failure
    // happened during [_computeRedirecteeType].
    if (redirecteeType == null) {
      return;
    }

    MemberLookupResult? redirectionTargetResult = _redirectionTarget!.target;
    MemberBuilder? redirectionTargetBuilder;
    if (redirectionTargetResult != null &&
        !redirectionTargetResult.isInvalidLookup) {
      redirectionTargetBuilder = redirectionTargetResult.getable;
    }

    if (redirectionTargetBuilder is SourceFactoryBuilder &&
        redirectionTargetBuilder.redirectionTarget != null) {
      String? errorMessage = redirectionTargetBuilder.checkRedirectingFactories(
        typeEnvironment,
      );
      if (errorMessage != null) {
        _setRedirectingFactoryError(message: errorMessage);
      }
    }

    DeclarationBuilder? redirectionTargetParent =
        redirectionTargetBuilder?.declarationBuilder;
    bool redirectingTargetParentIsEnum = redirectionTargetParent is ClassBuilder
        ? redirectionTargetParent.isEnum
        : false;
    if (redirectionTargetBuilder is! ConstructorBuilder ||
        !redirectingTargetParentIsEnum) {
      // Check whether [redirecteeType] <: [factoryType].
      FunctionType factoryTypeWithoutTypeParameters =
          factoryType.withoutTypeParameters;
      if (!typeEnvironment.isSubtypeOf(
        redirecteeType,
        factoryTypeWithoutTypeParameters,
      )) {
        _addProblemForRedirectingFactory(
          libraryBuilder: libraryBuilder,
          message: diag.incompatibleRedirecteeFunctionType.withArguments(
            redirecteeType: redirecteeType,
            expectedType: factoryTypeWithoutTypeParameters,
          ),
          fileOffset: _redirectionTarget.charOffset,
          length: noLength,
          fileUri: _redirectionTarget.fileUri,
        );
      }
    } else {
      // Redirection to generative enum constructors is forbidden.
      assert(
        libraryBuilder.loader.assertProblemReportedElsewhere(
          "RedirectingFactoryBuilder._checkRedirectingFactory: "
          "Redirection to generative enum constructor.",
          expectedPhase: CompilationPhaseForProblemReporting.bodyBuilding,
        ),
      );
    }
  }

  /// If this is an erroneous redirecting factory, return the corresponding
  /// error message. Returns `null` otherwise.
  ///
  /// This is computed as part of [checkRedirectingFactory].
  String? get redirectingFactoryTargetErrorMessage =>
      _procedure.function.redirectingFactoryTarget?.errorMessage;

  // Computes the function type of a given redirection target. Returns [null] if
  // the type of the target could not be computed.
  FunctionType? _computeRedirecteeType({
    required SourceLibraryBuilder libraryBuilder,
    required TypeEnvironment typeEnvironment,
  }) {
    assert(_redirectionTarget != null);
    ConstructorReferenceBuilder redirectionTarget = _redirectionTarget!;
    MemberLookupResult? result = redirectionTarget.target;
    FunctionSignature targetSignature;
    if (result != null && result.isInvalidLookup) {
      // Multiple definitions with the same name: An error has already been
      // issued.
      // TODO(http://dartbug.com/35294): Unfortunate error; see also
      // https://dart-review.googlesource.com/c/sdk/+/85390/.
      return null;
    } else {
      MemberBuilder? targetBuilder = result?.getable;
      if (targetBuilder == null) return null;
      if (targetBuilder is FunctionBuilder) {
        targetSignature = targetBuilder.signature;
      } else {
        unhandled(
          "${targetBuilder.runtimeType}",
          "computeRedirecteeType",
          _fragment.fullNameOffset,
          _fragment.fileUri,
        );
      }
    }

    List<DartType>? typeArguments =
        _procedure.function.redirectingFactoryTarget!.typeArguments;
    FunctionType targetFunctionType = targetSignature.functionType;
    if (typeArguments != null &&
        targetFunctionType.typeParameters.length != typeArguments.length) {
      _addProblemForRedirectingFactory(
        libraryBuilder: libraryBuilder,
        message: diag.typeArgumentMismatch.withArguments(
          expectedCount: targetFunctionType.typeParameters.length,
        ),
        fileOffset: redirectionTarget.charOffset,
        length: noLength,
        fileUri: redirectionTarget.fileUri,
      );
      return null;
    }

    // Compute the substitution of the target class type parameters if
    // [redirectionTarget] has any type arguments.
    FunctionTypeInstantiator? instantiator;
    bool hasProblem = false;
    if (typeArguments != null && typeArguments.length > 0) {
      instantiator = new FunctionTypeInstantiator.fromIterables(
        targetFunctionType.typeParameters,
        typeArguments,
      );
      for (int i = 0; i < targetFunctionType.typeParameters.length; i++) {
        StructuralParameter typeParameter =
            targetFunctionType.typeParameters[i];
        DartType typeParameterBound = instantiator.substitute(
          typeParameter.bound,
        );
        DartType typeArgument = typeArguments[i];
        // Check whether the [typeArgument] respects the bounds of
        // [typeParameter].
        if (!typeEnvironment.isSubtypeOf(typeArgument, typeParameterBound)) {
          _addProblemForRedirectingFactory(
            libraryBuilder: libraryBuilder,
            message: diag.redirectingFactoryIncompatibleTypeArgument
                .withArguments(
                  typeArgumentType: typeArgument,
                  expectedType: typeParameterBound,
                ),
            fileOffset: redirectionTarget.charOffset,
            length: noLength,
            fileUri: redirectionTarget.fileUri,
          );
          hasProblem = true;
        } else {
          if (!typeEnvironment.isSubtypeOf(typeArgument, typeParameterBound)) {
            // Coverage-ignore-block(suite): Not run.
            _addProblemForRedirectingFactory(
              libraryBuilder: libraryBuilder,
              message: diag.redirectingFactoryIncompatibleTypeArgument
                  .withArguments(
                    typeArgumentType: typeArgument,
                    expectedType: typeParameterBound,
                  ),
              fileOffset: redirectionTarget.charOffset,
              length: noLength,
              fileUri: redirectionTarget.fileUri,
            );
            hasProblem = true;
          }
        }
      }
    } else if (typeArguments == null &&
        targetFunctionType.typeParameters.length > 0) {
      // TODO(hillerstrom): In this case, we need to perform type inference on
      // the redirectee to obtain actual type arguments which would allow the
      // following program to type check:
      //
      //    class A<T> {
      //       factory A() = B;
      //    }
      //    class B<T> implements A<T> {
      //       B();
      //    }
      //
      return null;
    }

    // Substitute if necessary.
    targetFunctionType = instantiator == null
        ? targetFunctionType
        : (instantiator.substitute(targetFunctionType.withoutTypeParameters)
              as FunctionType);

    return hasProblem ? null : targetFunctionType;
  }

  static bool _isCyclicRedirectingFactory(SourceFactoryBuilder factory) {
    assert(factory.redirectionTarget != null);
    // We use the [tortoise and hare algorithm]
    // (https://en.wikipedia.org/wiki/Cycle_detection#Tortoise_and_hare) to
    // handle cycles.
    Builder? tortoise = factory;
    MemberLookupResult? result = factory.redirectionTarget!.target;
    Builder? hare = result != null && !result.isInvalidLookup
        ? result.getable
        : null;
    if (hare == factory) {
      return true;
    }
    while (tortoise != hare) {
      // Hare moves 2 steps forward.
      if (hare is! SourceFactoryBuilder || hare.redirectionTarget == null) {
        return false;
      }
      result = hare.redirectionTarget!.target;
      hare = result != null && !result.isInvalidLookup ? result.getable : null;
      if (hare == factory) {
        return true;
      }
      if (hare is! SourceFactoryBuilder || hare.redirectionTarget == null) {
        return false;
      }
      result = hare.redirectionTarget!.target;
      hare = result != null && !result.isInvalidLookup ? result.getable : null;
      if (hare == factory) {
        return true;
      }
      // Tortoise moves one step forward. No need to test type of tortoise
      // as it follows hare which already checked types.
      result = (tortoise as SourceFactoryBuilder).redirectionTarget!.target;
      tortoise = result != null && !result.isInvalidLookup
          ? result.getable
          : null;
    }
    // Cycle found, but original factory doesn't belong to a cycle.
    return false;
  }

  void registerFunctionBody({
    required Statement? body,
    required AsyncModifier asyncModifier,
    required DartType? emittedValueType,
    required ScopeProviderInfo? scopeProviderInfo,
  }) {
    assert(
      asyncModifier.kind == AsyncMarker.Sync,
      "Unexpected async marker $asyncModifier for factory.",
    );
    assert(
      emittedValueType == null,
      "Unexpected emitted value type for factory.",
    );
    if (body != null) {
      _procedure.function.registerFunctionBody(
        body,
        asyncModifier: asyncModifier,
        emittedValueType: emittedValueType,
      );
    }
    _procedure.function.registerScopeProviderInfo(scopeProviderInfo);
  }

  void becomeNative(SourceLoader loader) {
    _procedure.isExternal = true;
  }

  // Coverage-ignore(suite): Not run.
  bool get isNative => _fragment.nativeMethodName != null;

  FunctionSignature get signature =>
      new FunctionNodeSignature(_procedure.function);

  DartType get returnTypeContext => _procedure.function.returnType;
}

abstract class FactoryEncodingStrategy {
  factory(DeclarationBuilder declarationBuilder) {
    switch (declarationBuilder) {
      case ClassBuilder():
      case ExtensionTypeDeclarationBuilder():
        return const RegularFactoryEncodingStrategy();
      case ExtensionBuilder():
        return const ExtensionFactoryEncodingStrategy();
    }
  }

  (List<SourceNominalParameterBuilder>?, TypeBuilder)
  createTypeParametersAndReturnType({
    required DeclarationBuilder declarationBuilder,
    required List<TypeParameterFragment>? declarationTypeParameterFragments,
    required TypeParameterFactory typeParameterFactory,
    required String fullName,
    required UriOffsetLength uriOffset,
  });
}

class RegularFactoryEncodingStrategy implements FactoryEncodingStrategy {
  const new();

  @override
  (List<SourceNominalParameterBuilder>?, TypeBuilder)
  createTypeParametersAndReturnType({
    required DeclarationBuilder declarationBuilder,
    required List<TypeParameterFragment>? declarationTypeParameterFragments,
    required TypeParameterFactory typeParameterFactory,
    required String fullName,
    required UriOffsetLength uriOffset,
  }) {
    NominalParameterCopy? nominalParameterCopy = typeParameterFactory
        .copyTypeParameters(
          oldParameterBuilders: declarationBuilder.typeParameters,
          oldParameterFragments: declarationTypeParameterFragments,
          kind: TypeParameterKind.function,
          instanceTypeParameterAccess: InstanceTypeParameterAccessState.Allowed,
        );
    List<SourceNominalParameterBuilder>? typeParameters =
        nominalParameterCopy?.newParameterBuilders;
    TypeBuilder returnType =
        new NamedTypeBuilderImpl.fromTypeDeclarationBuilder(
          declarationBuilder,
          const NullabilityBuilder.omitted(),
          arguments: nominalParameterCopy?.newTypeArguments,
          uriOffset: uriOffset,
          instanceTypeParameterAccess: InstanceTypeParameterAccessState.Allowed,
        );
    return (typeParameters, returnType);
  }
}

class ExtensionFactoryEncodingStrategy implements FactoryEncodingStrategy {
  const new();

  @override
  (List<SourceNominalParameterBuilder>?, TypeBuilder)
  createTypeParametersAndReturnType({
    required DeclarationBuilder declarationBuilder,
    required List<TypeParameterFragment>? declarationTypeParameterFragments,
    required TypeParameterFactory typeParameterFactory,
    required UriOffsetLength uriOffset,
    required String fullName,
  }) {
    assert(declarationBuilder is ExtensionBuilder);
    NominalParameterCopy? nominalParameterCopy = typeParameterFactory
        .copyTypeParameters(
          oldParameterBuilders: declarationBuilder.typeParameters,
          oldParameterFragments: declarationTypeParameterFragments,
          kind: TypeParameterKind.function,
          instanceTypeParameterAccess: InstanceTypeParameterAccessState.Allowed,
        );
    List<SourceNominalParameterBuilder>? typeParameters =
        nominalParameterCopy?.newParameterBuilders;
    TypeBuilder returnType;
    if (nominalParameterCopy == null) {
      returnType = (declarationBuilder as ExtensionBuilder).onType;
    } else {
      returnType = new SynthesizedTypeBuilder(
        (declarationBuilder as ExtensionBuilder).onType,
        nominalParameterCopy.newToOldParameterMap,
        nominalParameterCopy.substitutionMap,
      );
    }
    return (typeParameters, returnType);
  }
}
