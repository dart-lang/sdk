// Copyright (c) 2019, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:_fe_analyzer_shared/src/util/libraries_specification.dart'
    show Importability;

import "package:kernel/ast.dart" hide Visitor;

import 'package:kernel/core_types.dart' show CoreTypes;

import 'package:kernel/src/bounds_checks.dart' show calculateBounds;

import 'package:kernel/testing/mock_sdk.dart' show mockSdk;

import 'package:kernel/testing/type_parser.dart' as type_parser show parse;

import 'package:kernel/testing/type_parser.dart';
import 'package:kernel/type_algebra.dart';

Component parseComponent(String source, Uri uri) {
  Uri coreUri = Uri.parse("dart:core");
  TypeParserEnvironment coreEnvironment = new TypeParserEnvironment(
    coreUri,
    coreUri,
  );
  Library coreLibrary =
      parseLibrary(coreUri, mockSdk, environment: coreEnvironment)
        ..conditionalImportSupported = true
        ..importability = Importability.always;
  TypeParserEnvironment libraryEnvironment = new TypeParserEnvironment(
    uri,
    uri,
  )._extend(coreEnvironment._declarations);
  Library library = parseLibrary(uri, source, environment: libraryEnvironment);
  library.name = "lib";
  return new Component(libraries: <Library>[coreLibrary, library]);
}

Library parseLibrary(
  Uri uri,
  String text, {
  Uri? fileUri,
  TypeParserEnvironment? environment,
}) {
  fileUri ??= uri;
  environment ??= new TypeParserEnvironment(uri, fileUri);
  Library library = new Library(
    uri,
    fileUri: fileUri,
    name: uri.path.replaceAll("/", "."),
  );
  List<ParsedType> types = type_parser.parse(text);
  for (ParsedType type in types) {
    if (type is ParsedClass) {
      String name = type.name;
      environment._registerDeclaration(
        name,
        new Class(
          fileUri: fileUri,
          name: name,
          typeParameters: new TypeParameterList.generate(
            type.typeVariables.length,
            (int i) => new TypeParameter('T$i'),
          ),
        ),
      );
    } else if (type is ParsedExtension) {
      String name = type.name;
      environment._registerDeclaration(
        name,
        new Extension(
          fileUri: fileUri,
          name: name,
          typeParameters: new TypeParameterList.generate(
            type.typeVariables.length,
            (int i) => new TypeParameter('T$i'),
          ),
        ),
      );
    }
  }
  for (ParsedType type in types) {
    Node node = environment._kernelFromParsedType(type);
    if (node is Class) {
      library.addClass(node);
    } else if (node is Typedef) {
      library.addTypedef(node);
    } else if (node is Extension) {
      library.addExtension(node);
    } else if (node is ExtensionTypeDeclaration) {
      library.addExtensionTypeDeclaration(node);
    } else {
      throw "Unsupported: $node";
    }
  }
  return library;
}

class Env {
  late Component component;

  late CoreTypes coreTypes;

  late TypeParserEnvironment _libraryEnvironment;

  new(String source) {
    Uri libraryUri = Uri.parse('memory:main.dart');
    Uri coreUri = Uri.parse("dart:core");
    TypeParserEnvironment coreEnvironment = new TypeParserEnvironment(
      coreUri,
      coreUri,
    );
    Library coreLibrary =
        parseLibrary(coreUri, mockSdk, environment: coreEnvironment)
          ..conditionalImportSupported = true
          ..importability = Importability.always;
    _libraryEnvironment = new TypeParserEnvironment(
      libraryUri,
      libraryUri,
    )._extend(coreEnvironment._declarations);
    Library library = parseLibrary(
      libraryUri,
      source,
      environment: _libraryEnvironment,
    );
    library.name = "lib";
    component = new Component(libraries: <Library>[coreLibrary, library]);
    coreTypes = new CoreTypes(component);
  }

  DartType parseType(
    String text, {
    Map<String, DartType Function()>? additionalTypes,
  }) {
    return _libraryEnvironment.parseType(
      text,
      additionalTypes: additionalTypes,
    );
  }

  List<DartType> parseTypes(
    String text, {
    Map<String, DartType Function()>? additionalTypes,
  }) {
    return _libraryEnvironment.parseTypes(
      text,
      additionalTypes: additionalTypes,
    );
  }

  List<TypeParameter> extendWithTypeParameters(String? typeParameters) {
    if (typeParameters == null || typeParameters.isEmpty) {
      return <TypeParameter>[];
    }
    ParameterEnvironment parameterEnvironment = _libraryEnvironment
        .extendToParameterEnvironment(typeParameters);
    _libraryEnvironment = parameterEnvironment.environment;
    return parameterEnvironment.parameters;
  }

  List<StructuralParameter> extendWithStructuralParameters(
    String? typeParameters,
  ) {
    if (typeParameters == null || typeParameters.isEmpty) {
      return <StructuralParameter>[];
    }
    FunctionTypeParameterEnvironment parameterEnvironment = _libraryEnvironment
        .extendToFunctionTypeParameterEnvironment(typeParameters);
    _libraryEnvironment = parameterEnvironment.environment;
    return parameterEnvironment.parameters;
  }

  void withTypeParameters(
    String? typeParameters,
    void Function(List<TypeParameter>) f,
  ) {
    if (typeParameters == null || typeParameters.isEmpty) {
      f(<TypeParameter>[]);
    } else {
      TypeParserEnvironment oldLibraryEnvironment = _libraryEnvironment;
      List<TypeParameter> typeParameterNodes = extendWithTypeParameters(
        typeParameters,
      );
      f(typeParameterNodes);
      _libraryEnvironment = oldLibraryEnvironment;
    }
  }

  void withStructuralParameters(
    String? typeParameters,
    void Function(List<StructuralParameter>) f,
  ) {
    if (typeParameters == null || typeParameters.isEmpty) {
      f(<StructuralParameter>[]);
    } else {
      TypeParserEnvironment oldLibraryEnvironment = _libraryEnvironment;
      List<StructuralParameter> typeParameterNodes =
          extendWithStructuralParameters(typeParameters);
      f(typeParameterNodes);
      _libraryEnvironment = oldLibraryEnvironment;
    }
  }
}

class TypeParserEnvironment {
  final Uri uri;

  final Uri fileUri;

  final Map<String, /* TreeNode | StructuralParameter */ Object> _declarations =
      <String, Object>{};

  final TypeParserEnvironment? _parent;

  /// Collects types to set their nullabilities after type parameters are ready.
  ///
  /// [TypeParameterType]s may receive their nullability at the declaration or
  /// from the bound of the [TypeParameter]s they refer to.  If a
  /// [TypeParameterType] is allocated at the time when the bound of the
  /// [TypeParameter] is not set yet, that is, if it's encountered in that
  /// bound or the bound of other [TypeParameter] from the same scope, and the
  /// nullability of that [TypeParameterType] is not set at declaration, the
  /// [TypeParameterType] is added to [pendingNullabilities], so that it can be
  /// updated when the bound of the [TypeParameter] is ready.
  ///
  /// The same is true for [StructuralParameterType]s, and
  /// [pendingNullabilities] contains both [TypeParameterType]s and
  /// [StructuralParameterType]s.
  final List</* TypeParameterType | StructuralParameterType */ Object>
  pendingNullabilities = <TypeParameterType>[];

  new(this.uri, this.fileUri, [this._parent]);

  @override
  String toString() {
    return "TypeParserEnvironment(${_declarations})";
  }

  Node _kernelFromParsedType(
    ParsedType type, {
    Map<String, DartType Function()>? additionalTypes,
  }) {
    Node node = type.accept(
      new _KernelFromParsedType(additionalTypes: additionalTypes),
      this,
    );
    return node;
  }

  /// Parses a single type.
  DartType parseType(
    String text, {
    Map<String, DartType Function()>? additionalTypes,
  }) {
    return _kernelFromParsedType(
      type_parser.parse(text).single,
      additionalTypes: additionalTypes,
    ) as DartType;
  }

  /// Parses a list of types separated by commas.
  List<DartType> parseTypes(
    String text, {
    Map<String, DartType Function()>? additionalTypes,
  }) {
    return (parseType(
      "(${text}) -> void",
      additionalTypes: additionalTypes,
    ) as FunctionType).positionalParameters;
  }

  bool isObject(String name) => name == "Object" && "$uri" == "dart:core";

  Class get objectClass => lookupDeclaration("Object") as Class;

  /* TreeNode | StructuralParameter */
  Object lookupDeclaration(String name) {
    Object? result = _declarations[name];
    if (result == null && _parent != null) {
      return _parent.lookupDeclaration(name);
    }
    if (result == null) throw "Not found: $name";
    return result;
  }

  T _registerDeclaration<T extends TreeNode>(String name, T declaration) {
    Object? existing = _declarations[name];
    if (existing != null) {
      throw "Duplicated declaration: $name";
    }
    return _declarations[name] = declaration;
  }

  TypeParserEnvironment _extend(
    Map<String, /* TreeNode | StructuralParameter */ Object> declarations,
  ) {
    return new TypeParserEnvironment(uri, fileUri, this)
      .._declarations.addAll(declarations);
  }

  TypeParserEnvironment extendWithTypeParameters(String? typeParameters) {
    if (typeParameters?.isEmpty ?? true) return this;
    return extendToParameterEnvironment(typeParameters!).environment;
  }

  TypeParserEnvironment extendWithStructuralParameters(String? typeParameters) {
    if (typeParameters?.isEmpty ?? true) return this;
    return extendToFunctionTypeParameterEnvironment(typeParameters!)
        .environment;
  }

  ParameterEnvironment extendToParameterEnvironment(String typeParameters) {
    assert(typeParameters.isNotEmpty);
    return const _KernelFromParsedType().computeTypeParameterEnvironment(
      parseTypeVariables("<${typeParameters}>"),
      this,
      allowVariance: true,
    );
  }

  FunctionTypeParameterEnvironment extendToFunctionTypeParameterEnvironment(
    String typeParameters,
  ) {
    assert(typeParameters.isNotEmpty);
    return const _KernelFromParsedType().computeStructuralParameterEnvironment(
      parseTypeVariables("<${typeParameters}>"),
      this,
    );
  }

  /// Returns the predefined type by the [name], if any.
  ///
  /// Use this in subclasses to add support for additional predefined types.
  DartType? getPredefinedNamedType(String name) {
    if (_parent != null) {
      return _parent.getPredefinedNamedType(name);
    }
    return null;
  }
}

class _KernelFromParsedType implements Visitor<Node, TypeParserEnvironment> {
  final Map<String, DartType Function()>? additionalTypes; // Can be null.

  const new({this.additionalTypes});

  DartType _parseType(ParsedType type, TypeParserEnvironment environment) {
    return type.accept<Node, TypeParserEnvironment>(this, environment)
        as DartType;
  }

  InterfaceType? _parseOptionalInterfaceType(
    ParsedType? type,
    TypeParserEnvironment environment,
  ) {
    return type?.accept<Node, TypeParserEnvironment>(this, environment)
        as InterfaceType?;
  }

  @override
  DartType visitNamedType(
    ParsedNamedType node,
    TypeParserEnvironment environment,
  ) {
    String name = node.name;
    DartType? predefined = environment.getPredefinedNamedType(name);
    if (predefined != null) {
      return predefined;
    } else if (name == "dynamic") {
      // Don't return a const object to ensure we test implementations that use
      // identical.
      return new DynamicType();
    } else if (name == "void") {
      // Don't return a const object to ensure we test implementations that use
      // identical.
      return new VoidType();
    } else if (name == "Never") {
      // Don't return a const object to ensure we test implementations that use
      // identical.
      return NeverType.fromNullability(
        interpretParsedNullability(node.parsedNullability),
      );
    } else if (name == "Null") {
      // Don't return a const object to ensure we test implementations that use
      // identical.
      return new NullType();
    } else if (name == "invalid") {
      // Don't return a const object to ensure we test implementations that use
      // identical.
      return new InvalidType();
    } else if (name == "FutureOr") {
      // Don't return a const object to ensure we test implementations that use
      // identical.
      DartType typeArgument = _parseType(node.arguments.single, environment);
      return new FutureOrType(
        typeArgument,
        interpretParsedNullability(node.parsedNullability),
      );
    } else if (additionalTypes != null && additionalTypes!.containsKey(name)) {
      return additionalTypes![name]!.call();
    }
    /* TreeNode | StructuralParameter */
    Object declaration = environment.lookupDeclaration(name);
    List<ParsedType> arguments = node.arguments;
    DartTypeList kernelArguments = DartTypeList.mapped(
      arguments,
      (ParsedType argument) => _parseType(argument, environment),
    );
    if (declaration is Class) {
      Nullability nullability = interpretParsedNullability(
        node.parsedNullability,
      );
      if (declaration.name == 'Null' &&
          declaration.enclosingLibrary.importUri.isScheme('dart') &&
          declaration.enclosingLibrary.importUri.path == 'core') {
        if (node.parsedNullability != ParsedNullability.omitted) {
          throw "Null type must be written without explicit nullability";
        }
        nullability = Nullability.nullable;
      }
      List<TypeParameter> typeVariables = declaration.typeParameters;
      if (kernelArguments.isEmpty && typeVariables.isNotEmpty) {
        kernelArguments = DartTypeList.mapped(
          typeVariables,
          (TypeParameter typeVariable) => typeVariable.defaultType,
        );
      } else if (kernelArguments.length != typeVariables.length) {
        throw "Expected ${typeVariables.length} type arguments: $node";
      }
      return new InterfaceType(declaration, nullability, kernelArguments);
    } else if (declaration is TypeParameter) {
      if (arguments.isNotEmpty) {
        throw "Type variable can't have arguments (${node.name})";
      }
      Nullability nullability =
          identical(declaration.bound, TypeParameter.unsetBoundSentinel)
          ? Nullability.nonNullable
          : declaration.computeNullabilityFromBound();
      TypeParameterType type = new TypeParameterType(
        declaration,
        interpretParsedNullability(
          node.parsedNullability,
          ifOmitted: nullability,
        ),
      );
      return type;
    } else if (declaration is StructuralParameter) {
      if (arguments.isNotEmpty) {
        throw "Type variable can't have arguments (${node.name})";
      }
      Nullability nullability =
          identical(declaration.bound, StructuralParameter.unsetBoundSentinel)
          ? Nullability.nonNullable
          : declaration.computeNullabilityFromBound();
      StructuralParameterType type = new StructuralParameterType(
        declaration,
        interpretParsedNullability(
          node.parsedNullability,
          ifOmitted: nullability,
        ),
      );
      return type;
    } else if (declaration is Typedef) {
      return new TypedefType(
        declaration,
        interpretParsedNullability(node.parsedNullability),
        kernelArguments,
      );
    } else if (declaration is ExtensionTypeDeclaration) {
      return new ExtensionType(
        declaration,
        interpretParsedNullability(node.parsedNullability),
        kernelArguments,
      );
    } else {
      throw "Unhandled $declaration (${declaration.runtimeType})";
    }
  }

  @override
  Class visitClass(ParsedClass node, TypeParserEnvironment environment) {
    String name = node.name;
    Class cls = environment.lookupDeclaration(name) as Class;
    ParameterEnvironment parameterEnvironment = computeTypeParameterEnvironment(
      node.typeVariables,
      environment,
      allowVariance: true,
    );
    TypeParameterList parameters = parameterEnvironment.parameters;
    setParents(parameters, cls);
    cls.typeParameters = parameters;
    {
      TypeParserEnvironment environment = parameterEnvironment.environment;
      InterfaceType? type = _parseOptionalInterfaceType(
        node.supertype,
        environment,
      );
      if (type == null) {
        if (!environment.isObject(name)) {
          cls.supertype = environment.objectClass.asRawSupertype;
        }
      } else {
        cls.supertype = toSupertype(type);
      }
      InterfaceType? mixedInType = _parseOptionalInterfaceType(
        node.mixedInType,
        environment,
      );
      if (mixedInType != null) {
        cls.mixedInType = toSupertype(mixedInType);
      }
      List<ParsedType> interfaces = node.interfaces;
      for (int i = 0; i < interfaces.length; i++) {
        cls.implementedTypes.add(
          toSupertype(_parseOptionalInterfaceType(interfaces[i], environment)!),
        );
      }
      ParsedFunctionType? callableType = node.callableType;
      if (callableType != null) {
        _parseType(callableType, environment);
      }
    }
    return cls;
  }

  @override
  Extension visitExtension(
    ParsedExtension node,
    TypeParserEnvironment environment,
  ) {
    String name = node.name;
    Extension ext = environment.lookupDeclaration(name) as Extension;
    ParameterEnvironment parameterEnvironment = computeTypeParameterEnvironment(
      node.typeVariables,
      environment,
    );
    TypeParameterList parameters = parameterEnvironment.parameters;
    setParents(parameters, ext);
    ext.typeParameters = parameters;
    {
      TypeParserEnvironment environment = parameterEnvironment.environment;
      DartType onType = node.onType.accept<Node, TypeParserEnvironment>(
        this,
        environment,
      ) as DartType;
      ext.onType = onType;
    }
    return ext;
  }

  @override
  Typedef visitTypedef(ParsedTypedef node, TypeParserEnvironment environment) {
    String name = node.name;
    Typedef def = environment._registerDeclaration(
      name,
      new Typedef(name, null, fileUri: environment.fileUri),
    );
    ParameterEnvironment parameterEnvironment = computeTypeParameterEnvironment(
      node.typeVariables,
      environment,
    );
    def.typeParameters = parameterEnvironment.parameters;
    DartType type;
    {
      TypeParserEnvironment environment = parameterEnvironment.environment;
      type = _parseType(node.type, environment);
      if (type is FunctionType) {
        FunctionType f = type;
        type = new FunctionType(
          f.positionalParameters,
          f.returnType,
          Nullability.nonNullable,
          namedParameters: f.namedParameters,
          typeParameters: f.typeParameters,
          requiredParameterCount: f.requiredParameterCount,
        );
      }
    }
    return def..type = type;
  }

  @override
  ExtensionTypeDeclaration visitExtensionTypeDeclaration(
    ParsedExtensionTypeDeclaration node,
    TypeParserEnvironment environment,
  ) {
    String name = node.name;
    ExtensionTypeDeclaration extensionTypeDeclaration = environment
        ._registerDeclaration(
          name,
          new ExtensionTypeDeclaration(
            name: name,
            fileUri: environment.fileUri,
          ),
        );
    ParameterEnvironment parameterEnvironment = computeTypeParameterEnvironment(
      node.typeVariables,
      environment,
      allowVariance: true,
    );
    TypeParameterList parameters = parameterEnvironment.parameters;
    setParents(parameters, extensionTypeDeclaration);
    extensionTypeDeclaration.typeParameters = parameters;
    {
      TypeParserEnvironment environment = parameterEnvironment.environment;
      extensionTypeDeclaration.representationName = 'it';
      extensionTypeDeclaration.declaredRepresentationType = _parseType(
        node.declaredRepresentationType,
        environment,
      );
      List<ParsedType> interfaces = node.interfaces;
      for (int i = 0; i < interfaces.length; i++) {
        extensionTypeDeclaration.implements.add(
          _parseType(interfaces[i], environment) as TypeDeclarationType,
        );
      }
    }
    return extensionTypeDeclaration;
  }

  @override
  FunctionType visitFunctionType(
    ParsedFunctionType node,
    TypeParserEnvironment environment,
  ) {
    FunctionTypeParameterEnvironment parameterEnvironment =
        computeStructuralParameterEnvironment(node.typeVariables, environment);
    List<DartType> positionalParameters = <DartType>[];
    NamedDartTypeList namedParameters;
    DartType returnType;
    {
      TypeParserEnvironment environment = parameterEnvironment.environment;
      returnType = _parseType(node.returnType, environment);
      for (ParsedType argument in node.arguments.required) {
        positionalParameters.add(_parseType(argument, environment));
      }
      for (ParsedType argument in node.arguments.positional) {
        positionalParameters.add(_parseType(argument, environment));
      }
      namedParameters = NamedDartTypeList.mapped(
        node.arguments.named,
        (ParsedNamedArgument argument) => new NamedType(
          argument.name,
          _parseType(argument.type, environment),
          isRequired: argument.isRequired,
        ),
      );
    }
    namedParameters.sort();
    return new FunctionType(
      DartTypeList.from(positionalParameters),
      returnType,
      interpretParsedNullability(node.parsedNullability),
      namedParameters: namedParameters,
      requiredParameterCount: node.arguments.required.length,
      typeParameters: parameterEnvironment.parameters,
    );
  }

  @override
  RecordType visitRecordType(
    ParsedRecordType node,
    TypeParserEnvironment environment,
  ) {
    DartTypeList positional = DartTypeList.mapped(
      node.positional,
      (ParsedType positionalField) => _parseType(positionalField, environment),
    );
    NamedDartTypeList named = NamedDartTypeList.mapped(
      node.named,
      (ParsedNamedArgument namedField) => new NamedType(
        namedField.name,
        _parseType(namedField.type, environment),
      ),
    )..sort();
    return new RecordType(
      positional,
      named,
      interpretParsedNullability(node.parsedNullability),
    );
  }

  @override
  VoidType visitVoidType(
    ParsedVoidType node,
    TypeParserEnvironment environment,
  ) {
    return const VoidType();
  }

  @override
  TypeParameter visitTypeVariable(
    ParsedTypeVariable node,
    TypeParserEnvironment environment,
  ) {
    throw "not implemented: $node";
  }

  @override
  IntersectionType visitIntersectionType(
    ParsedIntersectionType node,
    TypeParserEnvironment environment,
  ) {
    TypeParameterType type =
        _parseType(node.a, environment) as TypeParameterType;
    DartType bound = _parseType(node.b, environment);
    return new IntersectionType(type, bound);
  }

  Supertype toSupertype(InterfaceType type) {
    return new Supertype.byReference(type.classReference, type.typeArguments);
  }

  Never _throwDisallowedVariance(Variance variance) {
    throw "Variance modifier '${variance.keyword}' is only allowed on "
        "class and extension type parameters.";
  }

  ParameterEnvironment computeTypeParameterEnvironment(
    List<ParsedTypeVariable> typeVariables,
    TypeParserEnvironment environment, {
    bool allowVariance = false,
  }) {
    Map<String, TypeParameter> typeParametersByName = <String, TypeParameter>{};
    TypeParameterList typeParameters = TypeParameterList.mapped(typeVariables, (
      ParsedTypeVariable typeVariable,
    ) {
      Variance? variance = typeVariable.variance;
      if (!allowVariance && variance != null) {
        _throwDisallowedVariance(variance);
      }
      String name = typeVariable.name;
      return typeParametersByName[name] = new TypeParameter(name)
        ..variance = variance;
    });
    TypeParserEnvironment nestedEnvironment = environment._extend(
      typeParametersByName,
    );
    Class objectClass = environment.objectClass;
    for (int i = 0; i < typeVariables.length; i++) {
      ParsedType? bound = typeVariables[i].bound;
      TypeParameter typeParameter = typeParameters[i];
      if (bound == null) {
        typeParameter
          ..bound = new InterfaceType(
            objectClass,
            Nullability.nullable,
            DartTypeList.empty,
          )
          ..defaultType = const DynamicType();
      } else {
        DartType type = _parseType(bound, nestedEnvironment);
        typeParameter
          ..bound = type
          // The default type will be overridden below, but we need to set it
          // so [calculateBounds] can distinguish between explicit and implicit
          // bounds.
          ..defaultType = type;
      }
    }
    List<DartType> defaultTypes = calculateBounds(typeParameters, objectClass);
    for (int i = 0; i < typeParameters.length; i++) {
      typeParameters[i].defaultType = defaultTypes[i];
    }

    for (Object type in nestedEnvironment.pendingNullabilities) {
      assert(type is TypeParameterType || type is StructuralParameterType);
      if (type is TypeParameterType) {
        type.declaredNullability = type.parameter.computeNullabilityFromBound();
      } else {
        type as StructuralParameterType;
        type.declaredNullability = type.parameter.computeNullabilityFromBound();
      }
    }
    nestedEnvironment.pendingNullabilities.clear();
    return new ParameterEnvironment(typeParameters, nestedEnvironment);
  }

  FunctionTypeParameterEnvironment computeStructuralParameterEnvironment(
    List<ParsedTypeVariable> typeVariables,
    TypeParserEnvironment environment,
  ) {
    Map<String, StructuralParameter> typeParametersByName =
        <String, StructuralParameter>{};
    StructuralParameterList typeParameters = StructuralParameterList.mapped(
      typeVariables,
      (ParsedTypeVariable typeVariable) {
        Variance? variance = typeVariable.variance;
        if (variance != null) {
          _throwDisallowedVariance(variance);
        }
        String name = typeVariable.name;
        return typeParametersByName[name] = new StructuralParameter(name);
      },
    );
    TypeParserEnvironment nestedEnvironment = environment._extend(
      typeParametersByName,
    );
    Class objectClass = environment.objectClass;
    for (int i = 0; i < typeVariables.length; i++) {
      ParsedType? bound = typeVariables[i].bound;
      StructuralParameter typeParameter = typeParameters[i];
      if (bound == null) {
        typeParameter
          ..bound = new InterfaceType(
            objectClass,
            Nullability.nullable,
            DartTypeList.empty,
          )
          ..defaultType = const DynamicType();
      } else {
        DartType type = _parseType(bound, nestedEnvironment);
        typeParameter
          ..bound = type
          // The default type will be overridden below, but we need to set it
          // so [calculateBounds] can distinguish between explicit and implicit
          // bounds.
          ..defaultType = type;
      }
    }
    FreshTypeParametersFromStructuralParameters
    freshTypeParametersFromStructuralParameters =
        getFreshTypeParametersFromStructuralParameters(typeParameters);
    Substitution substitution = Substitution.fromPairs(
      freshTypeParametersFromStructuralParameters.freshTypeParameters,
      [
        for (StructuralParameter parameter in typeParameters)
          new StructuralParameterType.withDefaultNullability(parameter),
      ],
    );
    List<DartType> defaultTypes = calculateBounds(
      freshTypeParametersFromStructuralParameters.freshTypeParameters,
      objectClass,
    );
    for (int i = 0; i < typeParameters.length; i++) {
      typeParameters[i].defaultType = substitution.substituteType(
        defaultTypes[i],
      );
    }

    for (Object type in nestedEnvironment.pendingNullabilities) {
      assert(type is TypeParameterType || type is StructuralParameterType);
      if (type is TypeParameterType) {
        type.declaredNullability = type.parameter.computeNullabilityFromBound();
      } else {
        type as StructuralParameterType;
        type.declaredNullability = type.parameter.computeNullabilityFromBound();
      }
    }
    nestedEnvironment.pendingNullabilities.clear();
    return new FunctionTypeParameterEnvironment(
      typeParameters,
      nestedEnvironment,
    );
  }
}

class ParameterEnvironment {
  final TypeParameterList parameters;
  final TypeParserEnvironment environment;

  const new(this.parameters, this.environment);
}

class FunctionTypeParameterEnvironment {
  final StructuralParameterList parameters;
  final TypeParserEnvironment environment;

  const new(this.parameters, this.environment);
}
