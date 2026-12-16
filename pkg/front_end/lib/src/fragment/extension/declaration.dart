// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:kernel/ast.dart';
import 'package:kernel/class_hierarchy.dart';

import '../../base/uri_offset.dart';
import '../../builder/constructor_reference_builder.dart';
import '../../builder/metadata_builder.dart';
import '../../kernel/body_builder_context.dart';
import '../../source/source_library_builder.dart';
import '../fragment.dart';

class ExtensionDeclaration(final ExtensionFragment _fragment) {
  // Coverage-ignore(suite): Not run.
  UriOffsetLength get uriOffset => _fragment.uriOffset;

  int resolveConstructors(SourceLibraryBuilder libraryBuilder) {
    int count = _fragment.constructorReferences.length;
    if (count > 0) {
      for (ConstructorReferenceBuilder ref in _fragment.constructorReferences) {
        ref.resolveIn(_fragment.bodyScope, libraryBuilder);
      }
    }
    return count;
  }

  void buildOutlineExpressions({
    required SourceLibraryBuilder libraryBuilder,
    required Extension extension,
    required ClassHierarchy classHierarchy,
    required BodyBuilderContext bodyBuilderContext,
  }) {
    MetadataBuilder.buildAnnotations(
      annotatable: extension,
      annotatableFileUri: extension.fileUri,
      metadata: _fragment.metadata,
      annotationsFileUri: _fragment.fileUri,
      bodyBuilderContext: bodyBuilderContext,
      libraryBuilder: libraryBuilder,
      extensionScope: _fragment.enclosingCompilationUnit.extensionScope,
      scope: _fragment.enclosingScope,
    );
  }
}
