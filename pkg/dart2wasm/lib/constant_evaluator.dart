// Copyright (c) 2024, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:front_end/src/api_prototype/constant_evaluator.dart' as kernel;
import 'package:kernel/ast.dart';
import 'package:kernel/class_hierarchy.dart';
import 'package:kernel/core_types.dart';
import 'package:kernel/library_index.dart';
import 'package:kernel/type_environment.dart';
import 'package:vm/transformations/vm_constant_evaluator.dart';

import 'compiler_options.dart';
import 'target.dart';

class ConstantEvaluator extends kernel.ConstantEvaluator
    implements VMConstantEvaluator {
  final bool _checkBounds;
  final bool _minify;
  final bool _omitErrorDetails;
  final bool _deferredLoadingEnabled;
  final bool _deferredLoadingViaEmbedderLoadId;
  final bool _useInModuleCopyMemory;

  final Procedure? _dartInternalCheckBoundsGetter;
  final Procedure? _dartInternalMinifyGetter;
  final Procedure? _dartInternalOmitErrorDetailsGetter;
  final Procedure? _dartInternalDeferredLoadingEnabled;
  final Procedure? _dartInternalDeferredLoadingViaEmbedderLoadId;
  final Procedure? _dartInternalUseInModuleCopyMemory;

  ConstantEvaluator(
    WasmCompilerOptions options,
    WasmTarget target,
    Component component,
    CoreTypes coreTypes,
    ClassHierarchy classHierarchy,
    LibraryIndex libraryIndex,
  ) : _checkBounds = !options.translatorOptions.omitBoundsChecks,
      _minify = options.translatorOptions.minify,
      _omitErrorDetails = options.translatorOptions.omitErrorDetails,
      _deferredLoadingEnabled =
          options.translatorOptions.enableDeferredLoading ||
          options.translatorOptions.enableMultiModuleStressTestMode,
      _deferredLoadingViaEmbedderLoadId = options.useLoadIds,
      _useInModuleCopyMemory =
          !options.translatorOptions.importSharedMemory &&
          !options.translatorOptions.enableExperimentalFfi &&
          !options.translatorOptions.enableExperimentalWasmInterop,
      _dartInternalCheckBoundsGetter = libraryIndex.tryGetProcedure(
        "dart:_internal",
        LibraryIndex.topLevel,
        "get:checkBounds",
      ),
      _dartInternalMinifyGetter = libraryIndex.tryGetProcedure(
        "dart:_internal",
        LibraryIndex.topLevel,
        "get:minify",
      ),
      _dartInternalOmitErrorDetailsGetter = libraryIndex.tryGetProcedure(
        "dart:_internal",
        LibraryIndex.topLevel,
        "get:omitErrorDetails",
      ),
      _dartInternalDeferredLoadingEnabled = libraryIndex.tryGetProcedure(
        "dart:_internal",
        LibraryIndex.topLevel,
        "get:deferredLoadingEnabled",
      ),
      _dartInternalDeferredLoadingViaEmbedderLoadId = libraryIndex
          .tryGetProcedure(
            "dart:_internal",
            LibraryIndex.topLevel,
            "get:deferredLoadingViaEmbedderLoadId",
          ),
      _dartInternalUseInModuleCopyMemory = libraryIndex.tryGetProcedure(
        "dart:_internal",
        LibraryIndex.topLevel,
        "get:useInModuleCopyMemory",
      ),
      super(
        target.dartLibrarySupport,
        target.constantsBackend,
        component,
        options.environment,
        TypeEnvironment(coreTypes, classHierarchy),
        const kernel.SimpleErrorReporter(),
        enableTripleShift: true,
        enableAsserts: options.translatorOptions.enableAsserts,
        errorOnUnevaluatedConstant: true,
      );

  @override
  Constant visitStaticGet(StaticGet node) {
    final target = node.target;
    if (target == _dartInternalCheckBoundsGetter) {
      return canonicalize(BoolConstant(_checkBounds));
    }
    if (target == _dartInternalMinifyGetter) {
      return canonicalize(BoolConstant(_minify));
    }
    if (target == _dartInternalOmitErrorDetailsGetter) {
      return canonicalize(BoolConstant(_omitErrorDetails));
    }
    if (target == _dartInternalDeferredLoadingEnabled) {
      return canonicalize(BoolConstant(_deferredLoadingEnabled));
    }
    if (target == _dartInternalDeferredLoadingViaEmbedderLoadId) {
      return canonicalize(BoolConstant(_deferredLoadingViaEmbedderLoadId));
    }
    if (target == _dartInternalUseInModuleCopyMemory) {
      return canonicalize(BoolConstant(_useInModuleCopyMemory));
    }
    return super.visitStaticGet(node);
  }

  // TODO: We may want consider (similar to the VM) supporting a
  // `wasm:const-evaluate` pragma that we recognize here, and then make sure
  // functions with the pragma are evaluated before TFA (raise a compile-time
  // error if they are not).
  @override
  bool shouldEvaluateMember(Member node) =>
      node == _dartInternalCheckBoundsGetter ||
      node == _dartInternalMinifyGetter ||
      node == _dartInternalOmitErrorDetailsGetter ||
      node == _dartInternalDeferredLoadingEnabled ||
      node == _dartInternalDeferredLoadingViaEmbedderLoadId ||
      node == _dartInternalUseInModuleCopyMemory;
}
