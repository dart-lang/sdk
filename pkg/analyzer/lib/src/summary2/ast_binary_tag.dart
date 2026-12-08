// Copyright (c) 2020, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

class AliasedElementTag {
  static const int nothing = 0;
  static const int genericFunctionElement = 1;
}

enum AstNodeTag {
  AdjacentStrings,
  Annotation,
  ArgumentList,
  AsExpression,
  AssertInitializer,
  AwaitExpression,
  BinaryOperatorInvocation,
  BooleanLiteral,
  CascadeExpression,
  CascadeIndexAssignmentTarget,
  CascadeIndexExpression,
  CascadePropertyAssignmentTarget,
  CascadePropertyExtraction,
  CascadeSection,
  CompoundAssignment,
  ConditionalExpression,
  ConstructorFieldInitializer,
  TypeQualifiedConstructorInvocation,
  ConstructorReference2,
  ConstructorSelector,
  ConstructorTearOff,
  ConstructorTypeReference,
  DeclaredIdentifier,
  DelimitedFormalParameters,
  DirectAssignment,
  DottedName,
  DoubleLiteral,
  DoubleLiteralWithLexeme,
  ExtensionOverride2,
  FieldFormalParameter,
  ForEachPartsWithDeclaration,
  ForElement,
  ForPartsWithDeclarations,
  ForPartsWithExpression,
  FormalParameterList,
  CallInvocation,
  GenericFunctionType,
  IfElement,
  IfNull,
  IfNullAssignment,
  ImportPrefixReference,
  IncrementOrDecrementExpression,
  ReceiverIndexAssignmentTarget,
  ReceiverIndexExpression,
  IntegerLiteralNegative,
  IntegerLiteralNegative1,
  IntegerLiteralNull,
  IntegerLiteralPositive,
  IntegerLiteralPositive1,
  InterpolationExpression,
  InterpolationString,
  InvalidExpressionAssignmentTarget,
  IsExpression,
  ListLiteral,
  LogicalAnd,
  LogicalNot,
  LogicalOr,
  MapLiteralEntry,
  NamedArgument,
  NamedType,
  NullAssertionExpression,
  NullAwareElement,
  NullLiteral,
  ParenthesizedExpression,
  ReceiverPropertyAssignmentTarget,
  ReceiverPropertyExtraction,
  RecordLiteral,
  RecordLiteralNamedField,
  RecordTypeAnnotation,
  RecordTypeAnnotationNamedField,
  RecordTypeAnnotationNamedFields,
  RecordTypeAnnotationPositionalField,
  RedirectingConstructorInvocation,
  RegularFormalParameter,
  SetOrMapLiteral,
  SimpleStringLiteral,
  SpreadElement,
  StringInterpolation,
  SuperConstructorInvocation,
  SuperReference,
  InvalidExtensionOverrideExpression,
  InvalidExtensionOverrideAssignmentTarget,
  InvalidSuperExpression,
  InvalidSuperAssignmentTarget,
  SuperFormalParameter,
  SymbolLiteral,
  ThisExpression,
  ThrowExpression,
  TypeArgumentList,
  TypeLiteral,
  TypeParameter,
  TypeParameterList,
  UnaryOperatorInvocation,
  UnqualifiedNameAssignmentTarget,
  VariableDeclaration,
  VariableDeclarationList,
  CascadeMethodInvocation,
  UnqualifiedFunctionInvocation,
  ImportPrefixedFunctionInvocation,
  ReceiverMethodInvocation,
  DotShorthandMethodInvocation,
  DotShorthandNameExpression,
  DotShorthandConstructorInvocation2,
  UnqualifiedNameExpression,
  ImportPrefixedNameExpression,
  ImplicitFunctionInstantiation,
  ImplicitCallTearOff,
  FunctionInstantiation,
  ImportPrefixedAssignmentTarget,
  StaticQualifier,
}

enum DirectiveUriKind {
  withLibrary,
  withUnit,
  withSource,
  withRelativeUri,
  withRelativeUriString,
  withNothing,
}

enum DotShorthandContextResolutionTag { missing, invalid, valid }

enum ElementTag {
  null_,
  dynamic_,
  never_,
  multiplyDefined,
  memberWithTypeArguments,
  elementImpl,
  libraryImportPrefix,
  typeParameter,
  formalParameter,

  /// A member synthesized for the interface of a class, written as the class
  /// and the name of the member, and read by looking up the interface.
  interfaceMember,
}

enum FormalParameterKindTag {
  requiredPositional,
  optionalPositional,
  requiredNamed,
  optionalNamed,
}

enum ImportElementPrefixKind { isDeferred, isNotDeferred, isNull }

enum IndexReadResolutionTag { dynamic_, invalid, method }

enum IndexWriteResolutionTag { dynamic_, invalid, method }

enum InvocationResolutionTag {
  dynamic_,
  executable,
  functionCall,
  functionInterface,
  functionType,
  invalid,
}

enum NamedReadResolutionTag {
  getterInvocation,
  invalid,
  variableRead,
  dynamicPropertyRead,
  executableTearOff,
  recordFieldRead,
  functionCallTearOff,
  functionInterfaceCallTearOff,
}

enum NamedWriteResolutionTag {
  invalid,
  setterInvocation,
  variableWrite,
  dynamicPropertyWrite,
}

enum NamespaceCombinatorTag { hide, show }

enum StaticNamespaceTag { empty, extension, interface, invalid }

enum TypeParameterVarianceTag {
  legacy,
  unrelated,
  covariant,
  contravariant,
  invariant,
}

enum TypeTag {
  NullType,
  DynamicType,
  FunctionType,
  InvalidType,
  NeverType,
  InterfaceType,
  InterfaceType_noTypeArguments_none,
  InterfaceType_noTypeArguments_question,
  RecordType,
  TypeParameterType,
  VoidType,
}
