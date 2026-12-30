// Copyright (c) 2025, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:analyzer/src/binary/binary_reader.dart';
import 'package:analyzer/src/binary/binary_writer.dart';
import 'package:analyzer/src/dart/element/element.dart';
import 'package:analyzer/src/dart/element/member.dart';
import 'package:analyzer/src/dart/element/type.dart';
import 'package:analyzer/src/error/inference_error.dart';
import 'package:analyzer/src/fine/lookup_name.dart';
import 'package:analyzer/src/fine/manifest_ast.dart';
import 'package:analyzer/src/fine/manifest_context.dart';
import 'package:analyzer/src/fine/manifest_id.dart';
import 'package:analyzer/src/fine/manifest_type.dart';
import 'package:analyzer/src/utilities/extensions/collection.dart';
import 'package:collection/collection.dart';
import 'package:meta/meta.dart';
import 'package:pub_semver/pub_semver.dart';

class ClassItem extends InterfaceItem<ClassElementImpl> {
  /// See [ClassElementImpl.allSubtypes] for details.
  ManifestItemIdList? allSubtypes;

  /// See [ClassElementImpl.directSubtypesOfSealed] for details.
  /// If the class is not sealed, then `null`.
  ManifestItemIdList? directSubtypesOfSealed;

  new({
    required super.id,
    required _ClassItemFlags super.flags,
    required super.metadata,
    required super.typeParameters,
    required super.declaredConflicts,
    required super.declaredFields,
    required super.declaredGetters,
    required super.declaredSetters,
    required super.declaredMethods,
    required super.declaredConstructors,
    required super.inheritedConstructors,
    required super.hasNonFinalField,
    required super.supertype,
    required super.mixins,
    required super.interfaces,
    required super.interface,
    required this.allSubtypes,
    required this.directSubtypesOfSealed,
  });

  factory fromElement({
    required ManifestItemId id,
    required EncodeContext context,
    required ClassElementImpl element,
  }) {
    return context.withTypeParameters(element.typeParameters, (typeParameters) {
      return ClassItem(
        id: id,
        flags: _ClassItemFlags.encode(element),
        metadata: ManifestMetadata.encode(context, element.metadata),
        typeParameters: typeParameters,
        declaredConflicts: {},
        declaredFields: {},
        declaredGetters: {},
        declaredSetters: {},
        declaredMethods: {},
        declaredConstructors: {},
        inheritedConstructors: {},
        hasNonFinalField: element.hasNonFinalField,
        supertype: element.supertype?.encode(context),
        mixins: element.mixins.encode(context),
        interfaces: element.interfaces.encode(context),
        interface: ManifestInterface.empty(),
        allSubtypes: null,
        directSubtypesOfSealed: null,
      );
    });
  }

  factory read(BinaryReader reader) {
    return ClassItem(
      id: ManifestItemId.read(reader),
      flags: _ClassItemFlags.read(reader),
      metadata: ManifestMetadata.read(reader),
      typeParameters: ManifestTypeParameter.readList(reader),
      declaredConflicts: reader.readLookupNameToIdMap(),
      declaredFields: FieldItem.readMap(reader),
      declaredGetters: GetterItem.readMap(reader),
      declaredSetters: SetterItem.readMap(reader),
      declaredMethods: MethodItem.readMap(reader),
      declaredConstructors: ConstructorItem.readMap(reader),
      inheritedConstructors: reader.readLookupNameToIdMap(),
      hasNonFinalField: reader.readBool(),
      supertype: ManifestType.readOptional(reader),
      mixins: ManifestType.readList(reader),
      interfaces: ManifestType.readList(reader),
      interface: ManifestInterface.read(reader),
      allSubtypes: ManifestItemIdList.readOptional(reader),
      directSubtypesOfSealed: ManifestItemIdList.readOptional(reader),
    );
  }

  @override
  _ClassItemFlags get flags => super.flags as _ClassItemFlags;

  @override
  bool match(MatchContext context, ClassElementImpl element) {
    return super.match(context, element) &&
        flags.hasConstructorsMadeNonConstByMixins ==
            element.hasConstructorsMadeNonConstByMixins &&
        flags.isAbstract == element.isAbstract &&
        flags.isBase == element.isBase &&
        flags.isFinal == element.isFinal &&
        flags.isInterface == element.isInterface &&
        flags.isMixinApplication == element.isMixinApplication &&
        flags.isMixinClass == element.isMixinClass &&
        flags.isSealed == element.isSealed;
  }

  @override
  void write(BinaryWriter writer) {
    super.write(writer);
    allSubtypes.writeOptional(writer);
    directSubtypesOfSealed.writeOptional(writer);
  }
}

class ConstructorItem extends ExecutableItem<ConstructorElementImpl> {
  final List<ManifestNode> constantInitializers;
  final ManifestRedirectedConstructor? redirectedConstructor;
  final ManifestElement? superConstructor;

  new({
    required super.id,
    required _ConstructorItemFlags super.flags,
    required super.metadata,
    required super.functionType,
    required super.declaredFormalParameters,
    required this.constantInitializers,
    required this.redirectedConstructor,
    required this.superConstructor,
  });

  factory fromElement({
    required ManifestItemId id,
    required EncodeContext context,
    required ConstructorElementImpl element,
  }) {
    return context.withFormalParameters(element.formalParameters, () {
      return ConstructorItem(
        id: id,
        flags: _ConstructorItemFlags.encode(element),
        metadata: ManifestMetadata.encode(context, element.metadata),
        functionType: element.type.encode(context),
        declaredFormalParameters: ManifestDeclaredFormalParameter.encodeList(
          context,
          element,
        ),
        constantInitializers: element.constantInitializers
            .map((initializer) => ManifestNode.encode(context, initializer))
            .toFixedList(),
        redirectedConstructor: ManifestRedirectedConstructor.encodeOptional(
          context,
          element.redirectedConstructor,
        ),
        superConstructor: ManifestElement.encodeOptional(
          context,
          element.superConstructor,
        ),
      );
    });
  }

  factory read(BinaryReader reader) {
    return ConstructorItem(
      id: ManifestItemId.read(reader),
      flags: _ConstructorItemFlags.read(reader),
      metadata: ManifestMetadata.read(reader),
      functionType: ManifestFunctionType.read(reader),
      declaredFormalParameters: ManifestDeclaredFormalParameter.readList(
        reader,
      ),
      constantInitializers: ManifestNode.readList(reader),
      redirectedConstructor: ManifestRedirectedConstructor.readOptional(reader),
      superConstructor: ManifestElement.readOptional(reader),
    );
  }

  @override
  _ConstructorItemFlags get flags => super.flags as _ConstructorItemFlags;

  @override
  bool match(MatchContext context, ConstructorElementImpl element) {
    return context.withFormalParameters(element.formalParameters, () {
      return super.match(context, element) &&
          flags.isConst == element.isConst &&
          flags.isFactory == element.isFactory &&
          flags.isOriginDeclaration == element.isOriginDeclaration &&
          flags.isOriginExtensionTypeRecovery ==
              element.isOriginExtensionTypeRecovery &&
          flags.isOriginImplicitDefault == element.isOriginImplicitDefault &&
          flags.isOriginMixinApplication == element.isOriginMixinApplication &&
          flags.isPrimary == element.isPrimary &&
          flags.isRedirecting == element.isRedirecting &&
          flags.isInRedirectingConstructorCycle ==
              element.isInRedirectingConstructorCycle &&
          constantInitializers.match(context, element.constantInitializers) &&
          redirectedConstructor.match(context, element.redirectedConstructor) &&
          superConstructor.match(context, element.superConstructor);
    });
  }

  @override
  void write(BinaryWriter writer) {
    super.write(writer);
    constantInitializers.writeList(writer);
    redirectedConstructor.writeOptional(writer);
    superConstructor.writeOptional(writer);
  }

  static Map<LookupName, ConstructorItem> readMap(BinaryReader reader) {
    return reader.readMap(
      readKey: () => LookupName.read(reader),
      readValue: () => ConstructorItem.read(reader),
    );
  }
}

class EnumItem extends InterfaceItem<EnumElementImpl> {
  new({
    required super.id,
    required super.flags,
    required super.metadata,
    required super.typeParameters,
    required super.declaredConflicts,
    required super.declaredFields,
    required super.declaredGetters,
    required super.declaredSetters,
    required super.declaredMethods,
    required super.declaredConstructors,
    required super.inheritedConstructors,
    required super.hasNonFinalField,
    required super.interface,
    required super.supertype,
    required super.mixins,
    required super.interfaces,
  });

  factory fromElement({
    required ManifestItemId id,
    required EncodeContext context,
    required EnumElementImpl element,
  }) {
    return context.withTypeParameters(element.typeParameters, (typeParameters) {
      return EnumItem(
        id: id,
        flags: _InterfaceItemFlags.encode(element),
        metadata: ManifestMetadata.encode(context, element.metadata),
        typeParameters: typeParameters,
        declaredConflicts: {},
        declaredFields: {},
        declaredGetters: {},
        declaredSetters: {},
        declaredMethods: {},
        declaredConstructors: {},
        inheritedConstructors: {},
        hasNonFinalField: element.hasNonFinalField,
        interface: ManifestInterface.empty(),
        supertype: element.supertype?.encode(context),
        mixins: element.mixins.encode(context),
        interfaces: element.interfaces.encode(context),
      );
    });
  }

  factory read(BinaryReader reader) {
    return EnumItem(
      id: ManifestItemId.read(reader),
      flags: _InterfaceItemFlags.read(reader),
      metadata: ManifestMetadata.read(reader),
      typeParameters: ManifestTypeParameter.readList(reader),
      declaredConflicts: reader.readLookupNameToIdMap(),
      declaredFields: FieldItem.readMap(reader),
      declaredGetters: GetterItem.readMap(reader),
      declaredSetters: SetterItem.readMap(reader),
      declaredMethods: MethodItem.readMap(reader),
      declaredConstructors: ConstructorItem.readMap(reader),
      inheritedConstructors: reader.readLookupNameToIdMap(),
      hasNonFinalField: reader.readBool(),
      supertype: ManifestType.readOptional(reader),
      mixins: ManifestType.readList(reader),
      interfaces: ManifestType.readList(reader),
      interface: ManifestInterface.read(reader),
    );
  }
}

sealed class ExecutableItem<E extends ExecutableElementImpl>
    extends ManifestItem<E> {
  final ManifestFunctionType functionType;
  final List<ManifestDeclaredFormalParameter> declaredFormalParameters;

  new({
    required super.id,
    required _ExecutableItemFlags super.flags,
    required super.metadata,
    required this.functionType,
    required this.declaredFormalParameters,
  });

  @override
  _ExecutableItemFlags get flags => super.flags as _ExecutableItemFlags;

  @override
  bool match(MatchContext context, E element) {
    return super.match(context, element) &&
        flags.hasEnclosingTypeParameterReference ==
            element.hasEnclosingTypeParameterReference &&
        flags.hasImplicitReturnType == element.hasImplicitReturnType &&
        flags.invokesSuperSelf == element.invokesSuperSelf &&
        flags.isAbstract == element.isAbstract &&
        flags.isExtensionTypeMember == element.isExtensionTypeMember &&
        flags.isExternal == element.isExternal &&
        flags.isSimplyBounded == element.isSimplyBounded &&
        flags.isStatic == element.isStatic &&
        functionType.match(context, element.type) &&
        _matchDeclaredFormalParameters(context, element);
  }

  @override
  void write(BinaryWriter writer) {
    super.write(writer);
    functionType.writeNoTag(writer);
    writer.writeList(declaredFormalParameters, (e) => e.write(writer));
  }

  bool _matchDeclaredFormalParameters(MatchContext context, E element) {
    var formalParameters = element.formalParametersSortedByName;
    if (declaredFormalParameters.length != formalParameters.length) {
      return false;
    }
    return context.withTypeParameters(element.typeParameters, () {
      for (var i = 0; i < formalParameters.length; i++) {
        if (!declaredFormalParameters[i].match(context, formalParameters[i])) {
          return false;
        }
      }
      return true;
    });
  }
}

/// The item for [ExtensionElementImpl].
class ExtensionItem<E extends ExtensionElementImpl> extends InstanceItem<E> {
  final ManifestType extendedType;

  new({
    required super.id,
    required super.flags,
    required super.metadata,
    required super.typeParameters,
    required super.declaredConflicts,
    required super.declaredFields,
    required super.declaredGetters,
    required super.declaredSetters,
    required super.declaredMethods,
    required super.declaredConstructors,
    required super.inheritedConstructors,
    required this.extendedType,
  });

  factory fromElement({
    required ManifestItemId id,
    required EncodeContext context,
    required ExtensionElementImpl element,
  }) {
    return context.withTypeParameters(element.typeParameters, (typeParameters) {
      return ExtensionItem(
        id: id,
        flags: _InstanceItemFlags.encode(element),
        metadata: ManifestMetadata.encode(context, element.metadata),
        typeParameters: typeParameters,
        declaredConflicts: {},
        declaredFields: {},
        declaredGetters: {},
        declaredSetters: {},
        declaredMethods: {},
        declaredConstructors: {},
        inheritedConstructors: {},
        extendedType: element.extendedType.encode(context),
      );
    });
  }

  factory read(BinaryReader reader) {
    return ExtensionItem(
      id: ManifestItemId.read(reader),
      flags: _InstanceItemFlags.read(reader),
      metadata: ManifestMetadata.read(reader),
      typeParameters: ManifestTypeParameter.readList(reader),
      declaredConflicts: reader.readLookupNameToIdMap(),
      declaredFields: FieldItem.readMap(reader),
      declaredGetters: GetterItem.readMap(reader),
      declaredSetters: SetterItem.readMap(reader),
      declaredMethods: MethodItem.readMap(reader),
      declaredConstructors: ConstructorItem.readMap(reader),
      inheritedConstructors: reader.readLookupNameToIdMap(),
      extendedType: ManifestType.read(reader),
    );
  }

  @override
  bool match(MatchContext context, E element) {
    return super.match(context, element) &&
        extendedType.match(context, element.extendedType);
  }

  @override
  void write(BinaryWriter writer) {
    super.write(writer);
    extendedType.write(writer);
  }
}

class ExtensionTypeItem extends InterfaceItem<ExtensionTypeElementImpl> {
  final ManifestType representationType;
  final ManifestType typeErasure;

  new({
    required super.id,
    required _ExtensionTypeItemFlags super.flags,
    required super.metadata,
    required super.typeParameters,
    required super.declaredConflicts,
    required super.declaredFields,
    required super.declaredGetters,
    required super.declaredSetters,
    required super.declaredMethods,
    required super.declaredConstructors,
    required super.inheritedConstructors,
    required super.hasNonFinalField,
    required super.interface,
    required super.supertype,
    required super.mixins,
    required super.interfaces,
    required this.representationType,
    required this.typeErasure,
  });

  factory fromElement({
    required ManifestItemId id,
    required EncodeContext context,
    required ExtensionTypeElementImpl element,
  }) {
    return context.withTypeParameters(element.typeParameters, (typeParameters) {
      return ExtensionTypeItem(
        id: id,
        flags: _ExtensionTypeItemFlags.encode(element),
        metadata: ManifestMetadata.encode(context, element.metadata),
        typeParameters: typeParameters,
        declaredConflicts: {},
        declaredFields: {},
        declaredGetters: {},
        declaredSetters: {},
        declaredMethods: {},
        declaredConstructors: {},
        inheritedConstructors: {},
        hasNonFinalField: element.hasNonFinalField,
        interface: ManifestInterface.empty(),
        supertype: element.supertype?.encode(context),
        mixins: element.mixins.encode(context),
        interfaces: element.interfaces.encode(context),
        representationType: element.representation.type.encode(context),
        typeErasure: element.typeErasure.encode(context),
      );
    });
  }

  factory read(BinaryReader reader) {
    return ExtensionTypeItem(
      id: ManifestItemId.read(reader),
      flags: _ExtensionTypeItemFlags.read(reader),
      metadata: ManifestMetadata.read(reader),
      typeParameters: ManifestTypeParameter.readList(reader),
      declaredConflicts: reader.readLookupNameToIdMap(),
      declaredFields: FieldItem.readMap(reader),
      declaredGetters: GetterItem.readMap(reader),
      declaredSetters: SetterItem.readMap(reader),
      declaredMethods: MethodItem.readMap(reader),
      declaredConstructors: ConstructorItem.readMap(reader),
      inheritedConstructors: reader.readLookupNameToIdMap(),
      hasNonFinalField: reader.readBool(),
      supertype: ManifestType.readOptional(reader),
      mixins: ManifestType.readList(reader),
      interfaces: ManifestType.readList(reader),
      interface: ManifestInterface.read(reader),
      representationType: ManifestType.read(reader),
      typeErasure: ManifestType.read(reader),
    );
  }

  @override
  _ExtensionTypeItemFlags get flags => super.flags as _ExtensionTypeItemFlags;

  @override
  bool match(MatchContext context, ExtensionTypeElementImpl element) {
    return super.match(context, element) &&
        flags.hasImplementsSelfReference ==
            element.hasImplementsSelfReference &&
        flags.hasRepresentationSelfReference ==
            element.hasRepresentationSelfReference &&
        representationType.match(context, element.representation.type) &&
        typeErasure.match(context, element.typeErasure);
  }

  @override
  void write(BinaryWriter writer) {
    super.write(writer);
    representationType.write(writer);
    typeErasure.write(writer);
  }
}

class FieldItem extends VariableItem<FieldElementImpl> {
  new({
    required super.id,
    required _FieldItemFlags super.flags,
    required super.metadata,
    required super.type,
    required super.constInitializer,
    required super.typeInferenceError,
  });

  factory fromElement({
    required ManifestItemId id,
    required EncodeContext context,
    required FieldElementImpl element,
  }) {
    return context.withPrimaryInitializerScope(element, () {
      return FieldItem(
        id: id,
        flags: _FieldItemFlags.encode(element),
        metadata: ManifestMetadata.encode(context, element.metadata),
        type: element.type.encode(context),
        constInitializer: element.constantInitializer2?.encode(context),
        typeInferenceError: element.typeInferenceError,
      );
    });
  }

  factory read(BinaryReader reader) {
    return FieldItem(
      id: ManifestItemId.read(reader),
      flags: _FieldItemFlags.read(reader),
      metadata: ManifestMetadata.read(reader),
      type: ManifestType.read(reader),
      constInitializer: ManifestNode.readOptional(reader),
      typeInferenceError: TopLevelInferenceError.readOptional(reader),
    );
  }

  @override
  _FieldItemFlags get flags => super.flags as _FieldItemFlags;

  @override
  bool match(MatchContext context, FieldElementImpl element) {
    return context.withPrimaryInitializerScope(element, () {
      return super.match(context, element) &&
          flags.hasEnclosingTypeParameterReference ==
              element.hasEnclosingTypeParameterReference &&
          flags.isAbstract == element.isAbstract &&
          flags.isCovariant == element.isCovariant &&
          flags.isEnumConstant == element.isEnumConstant &&
          flags.isExternal == element.isExternal &&
          flags.isOriginDeclaration == element.isOriginDeclaration &&
          flags.isOriginDeclaringFormalParameter ==
              element.isOriginDeclaringFormalParameter &&
          flags.isOriginEnumValues == element.isOriginEnumValues &&
          flags.isOriginExtensionTypeRecoveryRepresentation ==
              element.isOriginExtensionTypeRecoveryRepresentation &&
          flags.isOriginGetterSetter == element.isOriginGetterSetter &&
          flags.isPromotable == element.isPromotable;
    });
  }

  static Map<LookupName, FieldItem> readMap(BinaryReader reader) {
    return reader.readMap(
      readKey: () => LookupName.read(reader),
      readValue: () => FieldItem.read(reader),
    );
  }
}

class GetterItem extends PropertyAccessorItem<GetterElementImpl> {
  new({
    required super.id,
    required super.flags,
    required super.metadata,
    required super.functionType,
    required super.declaredFormalParameters,
  });

  factory fromElement({
    required ManifestItemId id,
    required EncodeContext context,
    required GetterElementImpl element,
  }) {
    return GetterItem(
      id: id,
      flags: _PropertyAccessorItemFlags.encode(element),
      metadata: ManifestMetadata.encode(
        context,
        element.thisOrVariableMetadata,
      ),
      functionType: element.type.encode(context),
      declaredFormalParameters: ManifestDeclaredFormalParameter.encodeList(
        context,
        element,
      ),
    );
  }

  factory read(BinaryReader reader) {
    return GetterItem(
      id: ManifestItemId.read(reader),
      flags: _PropertyAccessorItemFlags.read(reader),
      metadata: ManifestMetadata.read(reader),
      functionType: ManifestFunctionType.read(reader),
      declaredFormalParameters: ManifestDeclaredFormalParameter.readList(
        reader,
      ),
    );
  }

  static Map<LookupName, GetterItem> readMap(BinaryReader reader) {
    return reader.readMap(
      readKey: () => LookupName.read(reader),
      readValue: () => GetterItem.read(reader),
    );
  }
}

/// The item for [InstanceElementImpl].
sealed class InstanceItem<E extends InstanceElementImpl>
    extends ManifestItem<E> {
  final List<ManifestTypeParameter> typeParameters;

  /// The names of duplicate or otherwise conflicting members.
  /// Such names will not be added to `declaredXyz` maps.
  Map<LookupName, ManifestItemId> declaredConflicts;

  Map<LookupName, FieldItem> declaredFields;
  Map<LookupName, GetterItem> declaredGetters;
  Map<LookupName, SetterItem> declaredSetters;
  Map<LookupName, MethodItem> declaredMethods;
  Map<LookupName, ConstructorItem> declaredConstructors;
  Map<LookupName, ManifestItemId> inheritedConstructors;

  new({
    required super.id,
    required _InstanceItemFlags super.flags,
    required super.metadata,
    required this.typeParameters,
    required this.declaredConflicts,
    required this.declaredFields,
    required this.declaredGetters,
    required this.declaredSetters,
    required this.declaredMethods,
    required this.declaredConstructors,
    required this.inheritedConstructors,
  });

  @override
  _InstanceItemFlags get flags => super.flags as _InstanceItemFlags;

  void addDeclaredConstructor(LookupName lookupName, ConstructorItem item) {
    if (declaredConflicts.containsKey(lookupName)) {
      return;
    }

    var hasConflict = () {
      // Constructors conflict with constructors.
      if (declaredConstructors.containsKey(lookupName)) {
        return true;
      }
      // Constructors conflict with static properties and methods.
      return declaredGetters[lookupName]?.flags.isStatic ??
          declaredSetters[lookupName]?.flags.isStatic ??
          declaredMethods[lookupName]?.flags.isStatic ??
          false;
    }();
    if (hasConflict) {
      _makeNameConflict(lookupName);
      return;
    }

    declaredConstructors[lookupName] = item;
  }

  void addDeclaredGetter(LookupName lookupName, GetterItem item) {
    if (declaredConflicts.containsKey(lookupName)) {
      return;
    }

    var hasConflict = () {
      // Getters conflict with methods and getters.
      if (declaredGetters.containsKey(lookupName) ||
          declaredMethods.containsKey(lookupName)) {
        return true;
      }
      // Static getters conflict with constructors.
      if (item.flags.isStatic && declaredConstructors.containsKey(lookupName)) {
        return true;
      }
      // Instance / static getters conflict with static / instance setter.
      var lookupNameSetter = '${lookupName.asString}='.asLookupName;
      if (declaredSetters[lookupNameSetter] case var setter?) {
        if (setter.flags.isStatic != item.flags.isStatic) {
          return true;
        }
      }
      return false;
    }();
    if (hasConflict) {
      _makeNameConflict(lookupName);
      return;
    }

    declaredGetters[lookupName] = item;
  }

  void addDeclaredMethod(LookupName lookupName, MethodItem item) {
    if (declaredConflicts.containsKey(lookupName)) {
      return;
    }

    var hasConflict = () {
      // Methods conflict with methods and properties.
      if (declaredGetters.containsKey(lookupName) ||
          declaredSetters.containsKey(lookupName.methodToSetter) ||
          declaredMethods.containsKey(lookupName)) {
        return true;
      }
      // Static methods conflict with constructors.
      if (item.flags.isStatic && declaredConstructors.containsKey(lookupName)) {
        return true;
      }
      return false;
    }();
    if (hasConflict) {
      _makeNameConflict(lookupName);
      return;
    }

    declaredMethods[lookupName] = item;
  }

  void addDeclaredSetter(LookupName lookupName, SetterItem item) {
    if (declaredConflicts.containsKey(lookupName)) {
      return;
    }

    var hasConflict = () {
      var lookupNameGetter = lookupName.setterToGetter;
      // Setters conflict with setters and methods.
      if (declaredSetters.containsKey(lookupName) ||
          declaredMethods.containsKey(lookupNameGetter)) {
        return true;
      }
      // Static setters conflict with constructors.
      if (item.flags.isStatic &&
          declaredConstructors.containsKey(lookupNameGetter)) {
        return true;
      }
      // Instance / static setters conflict with static / instance getter.
      if (declaredGetters[lookupNameGetter] case var getter?) {
        if (getter.flags.isStatic != item.flags.isStatic) {
          return true;
        }
      }
      return false;
    }();
    if (hasConflict) {
      _makeNameConflict(lookupName);
      return;
    }

    declaredSetters[lookupName] = item;
  }

  void addInheritedConstructor(LookupName lookupName, ManifestItemId id) {
    // Inherited constructors exist only for class type aliases.
    // So, not conflicts checking it required.
    inheritedConstructors[lookupName] = id;
  }

  void beforeUpdatingMembers() {
    declaredConflicts = {};
    declaredFields = {};
    declaredGetters = {};
    declaredSetters = {};
    declaredMethods = {};
    declaredConstructors = {};
    inheritedConstructors = {};
  }

  @override
  bool match(MatchContext context, E element) {
    context.addTypeParameters(element.typeParameters);
    return super.match(context, element) &&
        typeParameters.match(context, element.typeParameters) &&
        flags.isSimplyBounded == element.isSimplyBounded;
  }

  @override
  void write(BinaryWriter writer) {
    super.write(writer);
    typeParameters.write(writer);
    declaredConflicts.write(writer);
    declaredFields.write(writer);
    declaredGetters.write(writer);
    declaredSetters.write(writer);
    declaredMethods.write(writer);
    declaredConstructors.write(writer);
    inheritedConstructors.write(writer);
  }

  void _makeNameConflict(LookupName lookupName) {
    var id = ManifestItemId.generate();
    for (var relatedName in lookupName.relatedNames) {
      declaredConflicts[relatedName] = id;
      declaredFields.remove(relatedName);
      declaredGetters.remove(relatedName);
      declaredSetters.remove(relatedName);
      declaredMethods.remove(relatedName);
      declaredConstructors.remove(relatedName);
      inheritedConstructors.remove(relatedName);
    }
  }
}

/// The item for [InterfaceElementImpl].
sealed class InterfaceItem<E extends InterfaceElementImpl>
    extends InstanceItem<E> {
  bool hasNonFinalField;
  final ManifestType? supertype;
  final List<ManifestType> interfaces;
  final List<ManifestType> mixins;
  final ManifestInterface interface;

  new({
    required super.id,
    required _InterfaceItemFlags super.flags,
    required super.metadata,
    required super.typeParameters,
    required super.declaredConflicts,
    required super.declaredFields,
    required super.declaredGetters,
    required super.declaredSetters,
    required super.declaredMethods,
    required super.declaredConstructors,
    required super.inheritedConstructors,
    required this.hasNonFinalField,
    required this.supertype,
    required this.mixins,
    required this.interfaces,
    required this.interface,
  });

  @override
  _InterfaceItemFlags get flags => super.flags as _InterfaceItemFlags;

  /// Intentionally omits [hasNonFinalField], which is tracked as a separate
  /// requirement.
  @override
  bool match(MatchContext context, E element) {
    return super.match(context, element) &&
        supertype.match(context, element.supertype) &&
        interfaces.match(context, element.interfaces) &&
        mixins.match(context, element.mixins);
  }

  @override
  void write(BinaryWriter writer) {
    super.write(writer);
    writer.writeBool(hasNonFinalField);
    supertype.writeOptional(writer);
    mixins.writeList(writer);
    interfaces.writeList(writer);
    interface.write(writer);
  }
}

class LibraryMetadataItem extends ManifestItem<LibraryElementImpl> {
  new({required super.id, required super.flags, required super.metadata});

  factory empty() {
    return LibraryMetadataItem(
      id: ManifestItemId.generate(),
      flags: _ManifestItemFlags.empty(),
      metadata: ManifestMetadata(annotations: []),
    );
  }

  factory encode({
    required ManifestItemId id,
    required EncodeContext context,
    required MetadataImpl metadata,
  }) {
    return LibraryMetadataItem(
      id: id,
      flags: _ManifestItemFlags.empty(),
      metadata: ManifestMetadata.encode(context, metadata),
    );
  }

  factory read(BinaryReader reader) {
    return LibraryMetadataItem(
      id: ManifestItemId.read(reader),
      flags: _ManifestItemFlags.read(reader),
      metadata: ManifestMetadata.read(reader),
    );
  }

  bool get isEmpty => metadata.annotations.isEmpty;
}

class ManifestAnnotation {
  final ManifestNode ast;

  new({required this.ast});

  factory read(BinaryReader reader) {
    return ManifestAnnotation(ast: ManifestNode.read(reader));
  }

  bool match(MatchContext context, ElementAnnotationImpl annotation) {
    return ast.match(context, annotation.annotationAst);
  }

  void write(BinaryWriter writer) {
    ast.write(writer);
  }

  static ManifestAnnotation encode(
    EncodeContext context,
    ElementAnnotationImpl annotation,
  ) {
    var ast = annotation.annotationAst;
    ManifestAnnotation encodeAst() {
      return ManifestAnnotation(ast: ManifestNode.encode(context, ast));
    }

    if (ast.expression is UnqualifiedNameExpression) {
      if (annotation.element case var element?) {
        return context.encodeUnqualifiedNameAnnotation(element, encodeAst);
      }
    }
    return encodeAst();
  }
}

/// The parts of a formal parameter of an executable declaration that are not
/// in its function type: metadata and the default value.
class ManifestDeclaredFormalParameter {
  final ManifestMetadata metadata;
  final ManifestNode? defaultValue;

  new({required this.metadata, required this.defaultValue});

  factory encode(EncodeContext context, FormalParameterElementImpl element) {
    return ManifestDeclaredFormalParameter(
      metadata: ManifestMetadata.encode(context, element.metadata),
      defaultValue: element.constantInitializer2?.encode(context),
    );
  }

  factory read(BinaryReader reader) {
    return ManifestDeclaredFormalParameter(
      metadata: ManifestMetadata.read(reader),
      defaultValue: ManifestNode.readOptional(reader),
    );
  }

  bool match(MatchContext context, FormalParameterElementImpl element) {
    return metadata.match(context, element.metadata) &&
        defaultValue.match(context, element.constantInitializer2);
  }

  void write(BinaryWriter writer) {
    metadata.write(writer);
    defaultValue.writeOptional(writer);
  }

  static List<ManifestDeclaredFormalParameter> encodeList(
    EncodeContext context,
    ExecutableElementImpl element,
  ) {
    return context.withTypeParameterScope(element.typeParameters, () {
      return element.formalParametersSortedByName.map((formalParameter) {
        return ManifestDeclaredFormalParameter.encode(context, formalParameter);
      }).toFixedList();
    });
  }

  static List<ManifestDeclaredFormalParameter> readList(BinaryReader reader) {
    return reader.readTypedList(() {
      return ManifestDeclaredFormalParameter.read(reader);
    });
  }
}

/// Manifest version of `Interface` computed by `InheritanceManager`.
///
/// We store only IDs of the interface members, but not type substitutions,
/// because in order to invoke any of these members, you need an instance
/// of the class for this [InterfaceItem]. And any code that can give such
/// instance will reference the class name, directly as a type annotation, or
/// indirectly by invoking a function that references the class as a return
/// type. So, any such code depends on the header of the class, so includes
/// the type arguments for the class that declares the inherited member.
class ManifestInterface {
  /// The ID of the interface, stays the same if all information in the
  /// interface is the same.
  ManifestItemId id;

  /// The map of names to their IDs in the interface.
  Map<LookupName, ManifestItemId> map;
  Map<LookupName, ManifestItemId> implemented;
  List<Map<LookupName, ManifestItemId>> superImplemented;
  Map<LookupName, ManifestItemId> inherited;

  /// We move [map] into here during building the manifest, so that we can
  /// compare after building, and decide if [id] should be updated.
  Map<LookupName, ManifestItemId> mapPrevious = {};
  Map<LookupName, ManifestItemId> implementedPrevious = {};
  List<Map<LookupName, ManifestItemId>> superImplementedPrevious = [];
  Map<LookupName, ManifestItemId> inheritedPrevious = {};

  /// Key: IDs of method declarations.
  /// Value: ID assigned last time.
  /// When the same signatures merge, the result is the same.
  Map<ManifestItemIdList, ManifestItemId> combinedIds = {};

  /// We move [combinedIds] into here during building the manifest, so that
  /// we can fill [combinedIds] with new entries.
  Map<ManifestItemIdList, ManifestItemId> combinedIdsTemp = {};

  new({
    required this.id,
    required this.map,
    required this.implemented,
    required this.superImplemented,
    required this.inherited,
    required this.combinedIds,
  });

  factory empty() {
    return ManifestInterface(
      id: ManifestItemId.generate(),
      map: {},
      implemented: {},
      superImplemented: [],
      inherited: {},
      combinedIds: {},
    );
  }

  factory read(BinaryReader reader) {
    return ManifestInterface(
      id: ManifestItemId.read(reader),
      map: reader.readLookupNameToIdMap(),
      implemented: reader.readLookupNameToIdMap(),
      superImplemented: reader.readTypedList(() {
        return reader.readLookupNameToIdMap();
      }),
      inherited: reader.readLookupNameToIdMap(),
      combinedIds: reader.readMap(
        readKey: () => ManifestItemIdList.read(reader),
        readValue: () => ManifestItemId.read(reader),
      ),
    );
  }

  void afterUpdate() {
    const mapEquality = MapEquality<LookupName, ManifestItemId>();
    const listEquality = ListEquality<Map<LookupName, ManifestItemId>>(
      MapEquality<LookupName, ManifestItemId>(),
    );
    if (!mapEquality.equals(map, mapPrevious) ||
        !mapEquality.equals(implemented, implementedPrevious) ||
        !listEquality.equals(superImplemented, superImplementedPrevious) ||
        !mapEquality.equals(inherited, inheritedPrevious)) {
      id = ManifestItemId.generate();
    }
    mapPrevious = {};
    implementedPrevious = {};
    superImplementedPrevious = [];
    inheritedPrevious = {};
    combinedIdsTemp = {};
  }

  void beforeUpdating() {
    mapPrevious = map;
    map = {};

    implementedPrevious = implemented;
    implemented = {};

    superImplementedPrevious = superImplemented;
    superImplemented = [];

    inheritedPrevious = inherited;
    inherited = {};

    combinedIdsTemp = combinedIds;
    combinedIds = {};
  }

  void write(BinaryWriter writer) {
    id.write(writer);
    map.write(writer);
    implemented.write(writer);
    writer.writeList(superImplemented, (map) => map.write(writer));
    inherited.write(writer);
    writer.writeMap(
      combinedIds,
      writeKey: (key) => key.write(writer),
      writeValue: (id) => id.write(writer),
    );
  }
}

sealed class ManifestItem<E extends ElementImpl> {
  /// The unique identifier of this item.
  final ManifestItemId id;
  final _ManifestItemFlags flags;
  final ManifestMetadata metadata;

  new({required this.id, required this.flags, required this.metadata});

  @mustCallSuper
  bool match(MatchContext context, E element) {
    return flags.isAugmentationWithoutAugmentedDeclaration ==
            element.isAugmentationWithoutAugmentedDeclaration &&
        metadata.match(context, element.effectiveMetadata);
  }

  @mustCallSuper
  void write(BinaryWriter writer) {
    id.write(writer);
    flags.write(writer);
    metadata.write(writer);
  }
}

class ManifestLibraryLanguageVersion {
  final Version packageVersion;
  final Version? overrideVersion;

  new({required this.packageVersion, required this.overrideVersion});

  new empty() : packageVersion = Version.none, overrideVersion = null;

  factory encode(LibraryLanguageVersion languageVersion) {
    return ManifestLibraryLanguageVersion(
      packageVersion: languageVersion.package,
      overrideVersion: languageVersion.override,
    );
  }

  factory read(BinaryReader reader) {
    return ManifestLibraryLanguageVersion(
      packageVersion: _readVersion(reader),
      overrideVersion: reader.readOptionalObject(() => _readVersion(reader)),
    );
  }

  @override
  int get hashCode {
    return Object.hash(packageVersion, overrideVersion);
  }

  @override
  bool operator ==(Object other) {
    return other is ManifestLibraryLanguageVersion &&
        packageVersion == other.packageVersion &&
        overrideVersion == other.overrideVersion;
  }

  @override
  String toString() {
    var result = '(package: $packageVersion';
    if (overrideVersion case var overrideVersion?) {
      result += ', override: $overrideVersion';
    }
    result += ')';
    return result;
  }

  void write(BinaryWriter writer) {
    _writeVersion(writer, packageVersion);
    writer.writeOptionalObject(
      overrideVersion,
      (it) => _writeVersion(writer, it),
    );
  }

  static ManifestLibraryLanguageVersion? readOptional(BinaryReader reader) {
    return reader.readOptionalObject(
      () => ManifestLibraryLanguageVersion.read(reader),
    );
  }

  static Version _readVersion(BinaryReader reader) {
    var major = reader.readUint30();
    var minor = reader.readUint30();
    return Version(major, minor, 0);
  }

  static void _writeVersion(BinaryWriter writer, Version version) {
    writer.writeUint30(version.major);
    writer.writeUint30(version.minor);
  }
}

class ManifestMetadata {
  final List<ManifestAnnotation> annotations;

  new({required this.annotations});

  factory encode(EncodeContext context, MetadataImpl metadata) {
    return ManifestMetadata(
      annotations: metadata.annotations.map((annotation) {
        return ManifestAnnotation.encode(context, annotation);
      }).toFixedList(),
    );
  }

  factory read(BinaryReader reader) {
    return ManifestMetadata(
      annotations: reader.readTypedList(() {
        return ManifestAnnotation.read(reader);
      }),
    );
  }

  bool match(MatchContext context, MetadataImpl metadata) {
    var metadataAnnotations = metadata.annotations;
    if (annotations.length != metadataAnnotations.length) {
      return false;
    }

    for (var i = 0; i < metadataAnnotations.length; i++) {
      if (!annotations[i].match(context, metadataAnnotations[i])) {
        return false;
      }
    }

    return true;
  }

  void write(BinaryWriter writer) {
    writer.writeList(annotations, (x) => x.write(writer));
  }
}

/// The target of a redirecting constructor, with the type arguments of its
/// class or extension, such as `int` in `= B<int>.named`.
class ManifestRedirectedConstructor {
  /// The declaration of the target, without the type arguments.
  ///
  /// It is `null` if the target is declared by an unnamed extension. Members of
  /// such extensions have no IDs, so we don't know whether the target is the
  /// same, and it does not match any constructor.
  final ManifestElement? element;

  /// The type arguments of the class or extension that declares the target.
  ///
  /// The return type of the target is not enough. For `extension E<T> on A` it
  /// is `A` for both `E<int>.named` and `E<String>.named`.
  final List<ManifestType> typeArguments;

  new({required this.element, required this.typeArguments});

  factory encode(EncodeContext context, InternalConstructorElement element) {
    return ManifestRedirectedConstructor(
      element: element.isMemberOfUnnamedExtension
          ? null
          : ManifestElement.encode(context, element),
      typeArguments: _typeArgumentsOf(element).encode(context),
    );
  }

  factory read(BinaryReader reader) {
    return ManifestRedirectedConstructor(
      element: ManifestElement.readOptional(reader),
      typeArguments: ManifestType.readList(reader),
    );
  }

  bool match(MatchContext context, InternalConstructorElement element) {
    var selfElement = this.element;
    return selfElement != null &&
        selfElement.match(context, element) &&
        typeArguments.match(context, _typeArgumentsOf(element));
  }

  void write(BinaryWriter writer) {
    element.writeOptional(writer);
    typeArguments.writeList(writer);
  }

  static ManifestRedirectedConstructor? encodeOptional(
    EncodeContext context,
    InternalConstructorElement? element,
  ) {
    return element != null
        ? ManifestRedirectedConstructor.encode(context, element)
        : null;
  }

  static ManifestRedirectedConstructor? readOptional(BinaryReader reader) {
    return reader.readOptionalObject(() {
      return ManifestRedirectedConstructor.read(reader);
    });
  }

  static List<TypeImpl> _typeArgumentsOf(InternalConstructorElement element) {
    if (element is! SubstitutedConstructorElementImpl) return const [];
    return [
      for (var typeParameter in element.enclosingElement2.typeParameters)
        element.substitution.substituteType(
          typeParameter.instantiate(nullabilitySuffix: NullabilitySuffix.none),
        ),
    ];
  }
}

class MethodItem extends ExecutableItem<MethodElementImpl> {
  final TopLevelInferenceError? typeInferenceError;

  new({
    required super.id,
    required _MethodItemFlags super.flags,
    required super.metadata,
    required super.functionType,
    required super.declaredFormalParameters,
    required this.typeInferenceError,
  });

  factory fromElement({
    required ManifestItemId id,
    required EncodeContext context,
    required MethodElementImpl element,
  }) {
    return MethodItem(
      id: id,
      flags: _MethodItemFlags.encode(element),
      metadata: ManifestMetadata.encode(context, element.metadata),
      functionType: element.type.encode(context),
      declaredFormalParameters: ManifestDeclaredFormalParameter.encodeList(
        context,
        element,
      ),
      typeInferenceError: element.typeInferenceError,
    );
  }

  factory read(BinaryReader reader) {
    return MethodItem(
      id: ManifestItemId.read(reader),
      flags: _MethodItemFlags.read(reader),
      metadata: ManifestMetadata.read(reader),
      functionType: ManifestFunctionType.read(reader),
      declaredFormalParameters: ManifestDeclaredFormalParameter.readList(
        reader,
      ),
      typeInferenceError: TopLevelInferenceError.readOptional(reader),
    );
  }

  @override
  _MethodItemFlags get flags => super.flags as _MethodItemFlags;

  @override
  bool match(MatchContext context, MethodElementImpl element) {
    return super.match(context, element) &&
        flags.isOperatorEqualWithParameterTypeFromObject ==
            element.isOperatorEqualWithParameterTypeFromObject &&
        flags.isOriginDeclaration == element.isOriginDeclaration &&
        flags.isOriginInterface == element.isOriginInterface &&
        typeInferenceError == element.typeInferenceError;
  }

  @override
  void write(BinaryWriter writer) {
    super.write(writer);
    typeInferenceError.writeOptional(writer);
  }

  static Map<LookupName, MethodItem> readMap(BinaryReader reader) {
    return reader.readMap(
      readKey: () => LookupName.read(reader),
      readValue: () => MethodItem.read(reader),
    );
  }
}

class MixinItem extends InterfaceItem<MixinElementImpl> {
  final List<ManifestType> superclassConstraints;
  final List<LookupName> superInvokedNames;

  new({
    required super.id,
    required _MixinItemFlags super.flags,
    required super.metadata,
    required super.typeParameters,
    required super.supertype,
    required super.interfaces,
    required super.mixins,
    required super.declaredConflicts,
    required super.declaredFields,
    required super.declaredMethods,
    required super.declaredGetters,
    required super.declaredSetters,
    required super.declaredConstructors,
    required super.inheritedConstructors,
    required super.hasNonFinalField,
    required super.interface,
    required this.superclassConstraints,
    required this.superInvokedNames,
  }) : assert(supertype == null),
       assert(mixins.isEmpty),
       assert(superclassConstraints.isNotEmpty);

  factory fromElement({
    required ManifestItemId id,
    required EncodeContext context,
    required MixinElementImpl element,
  }) {
    return context.withTypeParameters(element.typeParameters, (typeParameters) {
      return MixinItem(
        id: id,
        flags: _MixinItemFlags.encode(element),
        metadata: ManifestMetadata.encode(context, element.metadata),
        typeParameters: typeParameters,
        declaredConflicts: {},
        declaredFields: {},
        declaredGetters: {},
        declaredSetters: {},
        declaredMethods: {},
        declaredConstructors: {},
        inheritedConstructors: {},
        hasNonFinalField: element.hasNonFinalField,
        interface: ManifestInterface.empty(),
        supertype: element.supertype?.encode(context),
        mixins: element.mixins.encode(context),
        interfaces: element.interfaces.encode(context),
        superclassConstraints: element.superclassConstraints.encode(context),
        superInvokedNames: element.superInvokedNames
            .map((name) => name.asLookupName)
            .toFixedList(),
      );
    });
  }

  factory read(BinaryReader reader) {
    return MixinItem(
      id: ManifestItemId.read(reader),
      flags: _MixinItemFlags.read(reader),
      metadata: ManifestMetadata.read(reader),
      typeParameters: ManifestTypeParameter.readList(reader),
      declaredConflicts: reader.readLookupNameToIdMap(),
      declaredFields: FieldItem.readMap(reader),
      declaredGetters: GetterItem.readMap(reader),
      declaredSetters: SetterItem.readMap(reader),
      declaredMethods: MethodItem.readMap(reader),
      declaredConstructors: ConstructorItem.readMap(reader),
      inheritedConstructors: reader.readLookupNameToIdMap(),
      hasNonFinalField: reader.readBool(),
      supertype: ManifestType.readOptional(reader),
      mixins: ManifestType.readList(reader),
      interfaces: ManifestType.readList(reader),
      interface: ManifestInterface.read(reader),
      superclassConstraints: ManifestType.readList(reader),
      superInvokedNames: reader.readLookupNameList(),
    );
  }

  @override
  _MixinItemFlags get flags => super.flags as _MixinItemFlags;

  @override
  bool match(MatchContext context, MixinElementImpl element) {
    return super.match(context, element) &&
        flags.isBase == element.isBase &&
        superclassConstraints.match(context, element.superclassConstraints) &&
        const IterableEquality<String>().equals(
          superInvokedNames.map((lookupName) => lookupName.asString),
          element.superInvokedNames,
        );
  }

  @override
  void write(BinaryWriter writer) {
    super.write(writer);
    superclassConstraints.writeList(writer);
    superInvokedNames.write(writer);
  }
}

sealed class PropertyAccessorItem<E extends PropertyAccessorElementImpl>
    extends ExecutableItem<E> {
  new({
    required super.id,
    required _PropertyAccessorItemFlags super.flags,
    required super.metadata,
    required super.functionType,
    required super.declaredFormalParameters,
  });

  @override
  _PropertyAccessorItemFlags get flags =>
      super.flags as _PropertyAccessorItemFlags;

  @override
  bool match(MatchContext context, E element) {
    return super.match(context, element) &&
        flags.isOriginDeclaration == element.isOriginDeclaration &&
        flags.isOriginInterface == element.isOriginInterface &&
        flags.isOriginVariable == element.isOriginVariable;
  }
}

class SetterItem extends PropertyAccessorItem<SetterElementImpl> {
  new({
    required super.id,
    required super.flags,
    required super.metadata,
    required super.functionType,
    required super.declaredFormalParameters,
  });

  factory fromElement({
    required ManifestItemId id,
    required EncodeContext context,
    required SetterElementImpl element,
  }) {
    return SetterItem(
      id: id,
      flags: _PropertyAccessorItemFlags.encode(element),
      metadata: ManifestMetadata.encode(
        context,
        element.thisOrVariableMetadata,
      ),
      functionType: element.type.encode(context),
      declaredFormalParameters: ManifestDeclaredFormalParameter.encodeList(
        context,
        element,
      ),
    );
  }

  factory read(BinaryReader reader) {
    return SetterItem(
      id: ManifestItemId.read(reader),
      flags: _PropertyAccessorItemFlags.read(reader),
      metadata: ManifestMetadata.read(reader),
      functionType: ManifestFunctionType.read(reader),
      declaredFormalParameters: ManifestDeclaredFormalParameter.readList(
        reader,
      ),
    );
  }

  static Map<LookupName, SetterItem> readMap(BinaryReader reader) {
    return reader.readMap(
      readKey: () => LookupName.read(reader),
      readValue: () => SetterItem.read(reader),
    );
  }
}

class TopLevelFunctionItem extends ExecutableItem<TopLevelFunctionElementImpl> {
  new({
    required super.id,
    required _TopLevelFunctionItemFlags super.flags,
    required super.metadata,
    required super.functionType,
    required super.declaredFormalParameters,
  });

  factory fromElement({
    required ManifestItemId id,
    required EncodeContext context,
    required TopLevelFunctionElementImpl element,
  }) {
    return TopLevelFunctionItem(
      id: id,
      flags: _TopLevelFunctionItemFlags.encode(element),
      metadata: ManifestMetadata.encode(context, element.metadata),
      functionType: element.type.encode(context),
      declaredFormalParameters: ManifestDeclaredFormalParameter.encodeList(
        context,
        element,
      ),
    );
  }

  factory read(BinaryReader reader) {
    return TopLevelFunctionItem(
      id: ManifestItemId.read(reader),
      flags: _TopLevelFunctionItemFlags.read(reader),
      metadata: ManifestMetadata.read(reader),
      functionType: ManifestFunctionType.read(reader),
      declaredFormalParameters: ManifestDeclaredFormalParameter.readList(
        reader,
      ),
    );
  }

  @override
  _TopLevelFunctionItemFlags get flags =>
      super.flags as _TopLevelFunctionItemFlags;

  @override
  bool match(MatchContext context, TopLevelFunctionElementImpl element) {
    return super.match(context, element) &&
        flags.isOriginDeclaration == element.isOriginDeclaration &&
        flags.isOriginLoadLibrary == element.isOriginLoadLibrary;
  }
}

class TopLevelVariableItem extends VariableItem<TopLevelVariableElementImpl> {
  new({
    required super.id,
    required _TopLevelVariableItemFlags super.flags,
    required super.metadata,
    required super.type,
    required super.constInitializer,
    required super.typeInferenceError,
  });

  factory fromElement({
    required ManifestItemId id,
    required EncodeContext context,
    required TopLevelVariableElementImpl element,
  }) {
    return TopLevelVariableItem(
      id: id,
      flags: _TopLevelVariableItemFlags.encode(element),
      metadata: ManifestMetadata.encode(context, element.metadata),
      type: element.type.encode(context),
      constInitializer: element.constantInitializer2?.encode(context),
      typeInferenceError: element.typeInferenceError,
    );
  }

  factory read(BinaryReader reader) {
    return TopLevelVariableItem(
      id: ManifestItemId.read(reader),
      flags: _TopLevelVariableItemFlags.read(reader),
      metadata: ManifestMetadata.read(reader),
      type: ManifestType.read(reader),
      constInitializer: ManifestNode.readOptional(reader),
      typeInferenceError: TopLevelInferenceError.readOptional(reader),
    );
  }

  @override
  _TopLevelVariableItemFlags get flags =>
      super.flags as _TopLevelVariableItemFlags;

  @override
  bool match(MatchContext context, TopLevelVariableElementImpl element) {
    return super.match(context, element) &&
        flags.isExternal == element.isExternal &&
        flags.isOriginDeclaration == element.isOriginDeclaration &&
        flags.isOriginGetterSetter == element.isOriginGetterSetter;
  }
}

class TypeAliasItem extends ManifestItem<TypeAliasElementImpl> {
  final List<ManifestTypeParameter> typeParameters;
  final ManifestType aliasedType;

  new({
    required super.id,
    required _TypeAliasItemFlags super.flags,
    required super.metadata,
    required this.typeParameters,
    required this.aliasedType,
  });

  factory fromElement({
    required ManifestItemId id,
    required EncodeContext context,
    required TypeAliasElementImpl element,
  }) {
    return context.withTypeParameters(element.typeParameters, (typeParameters) {
      return TypeAliasItem(
        id: id,
        flags: _TypeAliasItemFlags.encode(element),
        metadata: ManifestMetadata.encode(context, element.metadata),
        typeParameters: typeParameters,
        aliasedType: element.aliasedType.encode(context),
      );
    });
  }

  factory read(BinaryReader reader) {
    return TypeAliasItem(
      id: ManifestItemId.read(reader),
      flags: _TypeAliasItemFlags.read(reader),
      metadata: ManifestMetadata.read(reader),
      typeParameters: ManifestTypeParameter.readList(reader),
      aliasedType: ManifestType.read(reader),
    );
  }

  @override
  _TypeAliasItemFlags get flags => super.flags as _TypeAliasItemFlags;

  @override
  bool match(MatchContext context, TypeAliasElementImpl element) {
    context.addTypeParameters(element.typeParameters);
    return super.match(context, element) &&
        flags.hasSelfReference == element.hasSelfReference &&
        flags.isSimplyBounded == element.isSimplyBounded &&
        flags.isProperRename == element.isProperRename &&
        typeParameters.match(context, element.typeParameters) &&
        aliasedType.match(context, element.aliasedType);
  }

  @override
  void write(BinaryWriter writer) {
    super.write(writer);
    typeParameters.write(writer);
    aliasedType.write(writer);
  }
}

sealed class VariableItem<E extends PropertyInducingElementImpl>
    extends ManifestItem<E> {
  final ManifestType type;
  final ManifestNode? constInitializer;
  final TopLevelInferenceError? typeInferenceError;

  new({
    required super.id,
    required _VariableItemFlags super.flags,
    required super.metadata,
    required this.type,
    required this.constInitializer,
    required this.typeInferenceError,
  });

  @override
  _VariableItemFlags get flags => super.flags as _VariableItemFlags;

  @override
  bool match(MatchContext context, E element) {
    return super.match(context, element) &&
        flags.hasInitializer == element.hasInitializer &&
        flags.hasImplicitType == element.hasImplicitType &&
        flags.isConst == element.isConst &&
        flags.isFinal == element.isFinal &&
        flags.isLate == element.isLate &&
        flags.isStatic == element.isStatic &&
        flags.isTypeInferredFromInitializer ==
            element.isTypeInferredFromInitializer &&
        flags.isTypeInferredFromOverride ==
            element.isTypeInferredFromOverride &&
        type.match(context, element.type) &&
        constInitializer.match(context, element.constantInitializer2) &&
        typeInferenceError == element.typeInferenceError;
  }

  @override
  void write(BinaryWriter writer) {
    super.write(writer);
    type.write(writer);
    constInitializer.writeOptional(writer);
    typeInferenceError.writeOptional(writer);
  }
}

enum _ClassItemFlag {
  hasConstructorsMadeNonConstByMixins,
  isAbstract,
  isBase,
  isFinal,
  isInterface,
  isMixinApplication,
  isMixinClass,
  isSealed,
}

enum _ConstructorItemFlag {
  isConst,
  isFactory,
  isOriginDeclaration,
  isOriginExtensionTypeRecovery,
  isOriginImplicitDefault,
  isOriginMixinApplication,
  isPrimary,
  isRedirecting,
  isInRedirectingConstructorCycle,
}

enum _ExecutableItemFlag {
  hasEnclosingTypeParameterReference,
  hasImplicitReturnType,
  invokesSuperSelf,
  isAbstract,
  isExtensionTypeMember,
  isExternal,
  isSimplyBounded,
  isStatic,
}

enum _ExtensionTypeItemFlag {
  hasImplementsSelfReference,
  hasRepresentationSelfReference,
}

enum _FieldItemFlag {
  hasEnclosingTypeParameterReference,
  isAbstract,
  isCovariant,
  isEnumConstant,
  isExternal,
  isOriginDeclaration,
  isOriginDeclaringFormalParameter,
  isOriginEnumValues,
  isOriginExtensionTypeRecoveryRepresentation,
  isOriginGetterSetter,
  isPromotable,
}

enum _InstanceItemFlag { isSimplyBounded }

enum _InterfaceItemFlag { reserved }

enum _ManifestItemFlag { isAugmentationWithoutAugmentedDeclaration }

enum _MethodItemFlag {
  isOperatorEqualWithParameterTypeFromObject,
  isOriginDeclaration,
  isOriginInterface,
}

enum _MixinItemFlag { isBase }

enum _PropertyAccessorItemFlag {
  isOriginDeclaration,
  isOriginInterface,
  isOriginVariable,
}

enum _TopLevelFunctionItemFlag { isOriginDeclaration, isOriginLoadLibrary }

enum _TopLevelVariableItemFlag {
  isExternal,
  isOriginDeclaration,
  isOriginGetterSetter,
}

enum _TypeAliasItemFlag { hasSelfReference, isProperRename, isSimplyBounded }

enum _VariableItemFlag {
  hasInitializer,
  hasImplicitType,
  isConst,
  isFinal,
  isLate,
  isStatic,
  isTypeInferredFromInitializer,
  isTypeInferredFromOverride,
}

extension type _ClassItemFlags._(int _bits) implements _InterfaceItemFlags {
  static final int _base = _InterfaceItemFlags._next;

  factory encode(ClassElementImpl element) {
    var bits = _InterfaceItemFlags.encode(element)._bits;
    if (element.hasConstructorsMadeNonConstByMixins) {
      bits |= _maskFor(_ClassItemFlag.hasConstructorsMadeNonConstByMixins);
    }
    if (element.isAbstract) {
      bits |= _maskFor(_ClassItemFlag.isAbstract);
    }
    if (element.isBase) {
      bits |= _maskFor(_ClassItemFlag.isBase);
    }
    if (element.isFinal) {
      bits |= _maskFor(_ClassItemFlag.isFinal);
    }
    if (element.isInterface) {
      bits |= _maskFor(_ClassItemFlag.isInterface);
    }
    if (element.isMixinApplication) {
      bits |= _maskFor(_ClassItemFlag.isMixinApplication);
    }
    if (element.isMixinClass) {
      bits |= _maskFor(_ClassItemFlag.isMixinClass);
    }
    if (element.isSealed) {
      bits |= _maskFor(_ClassItemFlag.isSealed);
    }
    return _ClassItemFlags._(bits);
  }

  factory read(BinaryReader reader) {
    return _ClassItemFlags._(reader.readUint30());
  }

  bool get hasConstructorsMadeNonConstByMixins {
    return _has(_ClassItemFlag.hasConstructorsMadeNonConstByMixins);
  }

  bool get isAbstract {
    return _has(_ClassItemFlag.isAbstract);
  }

  bool get isBase {
    return _has(_ClassItemFlag.isBase);
  }

  bool get isFinal {
    return _has(_ClassItemFlag.isFinal);
  }

  bool get isInterface {
    return _has(_ClassItemFlag.isInterface);
  }

  bool get isMixinApplication {
    return _has(_ClassItemFlag.isMixinApplication);
  }

  bool get isMixinClass {
    return _has(_ClassItemFlag.isMixinClass);
  }

  bool get isSealed {
    return _has(_ClassItemFlag.isSealed);
  }

  void write(BinaryWriter writer) {
    writer.writeUint30(_bits);
  }

  bool _has(_ClassItemFlag flag) {
    return (_bits & _maskFor(flag)) != 0;
  }

  static int _maskFor(_ClassItemFlag flag) {
    var bit = _base + flag.index;
    assert(bit < 30);
    return 1 << bit;
  }
}

extension type _ConstructorItemFlags._(int _bits)
    implements _ExecutableItemFlags {
  static final int _base = _ExecutableItemFlags._next;

  factory encode(ConstructorElementImpl element) {
    var bits = _ExecutableItemFlags.encode(element)._bits;
    if (element.isConst) {
      bits |= _maskFor(_ConstructorItemFlag.isConst);
    }
    if (element.isFactory) {
      bits |= _maskFor(_ConstructorItemFlag.isFactory);
    }
    if (element.isOriginDeclaration) {
      bits |= _maskFor(_ConstructorItemFlag.isOriginDeclaration);
    }
    if (element.isOriginExtensionTypeRecovery) {
      bits |= _maskFor(_ConstructorItemFlag.isOriginExtensionTypeRecovery);
    }
    if (element.isOriginImplicitDefault) {
      bits |= _maskFor(_ConstructorItemFlag.isOriginImplicitDefault);
    }
    if (element.isOriginMixinApplication) {
      bits |= _maskFor(_ConstructorItemFlag.isOriginMixinApplication);
    }
    if (element.isPrimary) {
      bits |= _maskFor(_ConstructorItemFlag.isPrimary);
    }
    if (element.isRedirecting) {
      bits |= _maskFor(_ConstructorItemFlag.isRedirecting);
    }
    if (element.isInRedirectingConstructorCycle) {
      bits |= _maskFor(_ConstructorItemFlag.isInRedirectingConstructorCycle);
    }
    return _ConstructorItemFlags._(bits);
  }

  factory read(BinaryReader reader) {
    return _ConstructorItemFlags._(reader.readUint30());
  }

  bool get isConst {
    return _has(_ConstructorItemFlag.isConst);
  }

  bool get isFactory {
    return _has(_ConstructorItemFlag.isFactory);
  }

  bool get isInRedirectingConstructorCycle {
    return _has(_ConstructorItemFlag.isInRedirectingConstructorCycle);
  }

  bool get isOriginDeclaration {
    return _has(_ConstructorItemFlag.isOriginDeclaration);
  }

  bool get isOriginExtensionTypeRecovery {
    return _has(_ConstructorItemFlag.isOriginExtensionTypeRecovery);
  }

  bool get isOriginImplicitDefault {
    return _has(_ConstructorItemFlag.isOriginImplicitDefault);
  }

  bool get isOriginMixinApplication {
    return _has(_ConstructorItemFlag.isOriginMixinApplication);
  }

  bool get isPrimary {
    return _has(_ConstructorItemFlag.isPrimary);
  }

  bool get isRedirecting {
    return _has(_ConstructorItemFlag.isRedirecting);
  }

  void write(BinaryWriter writer) {
    writer.writeUint30(_bits);
  }

  bool _has(_ConstructorItemFlag flag) {
    return (_bits & _maskFor(flag)) != 0;
  }

  static int _maskFor(_ConstructorItemFlag flag) {
    var bit = _base + flag.index;
    assert(bit < 30);
    return 1 << bit;
  }
}

extension type _ExecutableItemFlags._(int _bits) implements _ManifestItemFlags {
  static final int _base = _ManifestItemFlags._next;
  static final int _next = _base + _ExecutableItemFlag.values.length;

  factory encode(ExecutableElementImpl element) {
    var bits = _ManifestItemFlags.encode(element)._bits;
    if (element.hasEnclosingTypeParameterReference) {
      bits |= _maskFor(_ExecutableItemFlag.hasEnclosingTypeParameterReference);
    }
    if (element.hasImplicitReturnType) {
      bits |= _maskFor(_ExecutableItemFlag.hasImplicitReturnType);
    }
    if (element.invokesSuperSelf) {
      bits |= _maskFor(_ExecutableItemFlag.invokesSuperSelf);
    }
    if (element.isAbstract) {
      bits |= _maskFor(_ExecutableItemFlag.isAbstract);
    }
    if (element.isExtensionTypeMember) {
      bits |= _maskFor(_ExecutableItemFlag.isExtensionTypeMember);
    }
    if (element.isExternal) {
      bits |= _maskFor(_ExecutableItemFlag.isExternal);
    }
    if (element.isSimplyBounded) {
      bits |= _maskFor(_ExecutableItemFlag.isSimplyBounded);
    }
    if (element.isStatic) {
      bits |= _maskFor(_ExecutableItemFlag.isStatic);
    }
    return _ExecutableItemFlags._(bits);
  }

  bool get hasEnclosingTypeParameterReference {
    return _has(_ExecutableItemFlag.hasEnclosingTypeParameterReference);
  }

  bool get hasImplicitReturnType {
    return _has(_ExecutableItemFlag.hasImplicitReturnType);
  }

  bool get invokesSuperSelf {
    return _has(_ExecutableItemFlag.invokesSuperSelf);
  }

  bool get isAbstract {
    return _has(_ExecutableItemFlag.isAbstract);
  }

  bool get isExtensionTypeMember {
    return _has(_ExecutableItemFlag.isExtensionTypeMember);
  }

  bool get isExternal {
    return _has(_ExecutableItemFlag.isExternal);
  }

  bool get isSimplyBounded {
    return _has(_ExecutableItemFlag.isSimplyBounded);
  }

  bool get isStatic {
    return _has(_ExecutableItemFlag.isStatic);
  }

  void write(BinaryWriter writer) {
    writer.writeUint30(_bits);
  }

  bool _has(_ExecutableItemFlag flag) {
    return (_bits & _maskFor(flag)) != 0;
  }

  static int _maskFor(_ExecutableItemFlag flag) {
    var bit = _base + flag.index;
    assert(bit < 30);
    return 1 << bit;
  }
}

extension type _ExtensionTypeItemFlags._(int _bits)
    implements _InterfaceItemFlags {
  static final int _base = _InterfaceItemFlags._next;

  factory encode(ExtensionTypeElementImpl element) {
    var bits = _InterfaceItemFlags.encode(element)._bits;
    if (element.hasImplementsSelfReference) {
      bits |= _maskFor(_ExtensionTypeItemFlag.hasImplementsSelfReference);
    }
    if (element.hasRepresentationSelfReference) {
      bits |= _maskFor(_ExtensionTypeItemFlag.hasRepresentationSelfReference);
    }
    return _ExtensionTypeItemFlags._(bits);
  }

  factory read(BinaryReader reader) {
    return _ExtensionTypeItemFlags._(reader.readUint30());
  }

  bool get hasImplementsSelfReference {
    return _has(_ExtensionTypeItemFlag.hasImplementsSelfReference);
  }

  bool get hasRepresentationSelfReference {
    return _has(_ExtensionTypeItemFlag.hasRepresentationSelfReference);
  }

  void write(BinaryWriter writer) {
    writer.writeUint30(_bits);
  }

  bool _has(_ExtensionTypeItemFlag flag) {
    return (_bits & _maskFor(flag)) != 0;
  }

  static int _maskFor(_ExtensionTypeItemFlag flag) {
    var bit = _base + flag.index;
    assert(bit < 30);
    return 1 << bit;
  }
}

extension type _FieldItemFlags._(int _bits) implements _VariableItemFlags {
  static final int _base = _VariableItemFlags._next;

  factory encode(FieldElementImpl element) {
    var bits = _VariableItemFlags.encode(element)._bits;
    if (element.hasEnclosingTypeParameterReference) {
      bits |= _maskFor(_FieldItemFlag.hasEnclosingTypeParameterReference);
    }
    if (element.isAbstract) {
      bits |= _maskFor(_FieldItemFlag.isAbstract);
    }
    if (element.isCovariant) {
      bits |= _maskFor(_FieldItemFlag.isCovariant);
    }
    if (element.isEnumConstant) {
      bits |= _maskFor(_FieldItemFlag.isEnumConstant);
    }
    if (element.isExternal) {
      bits |= _maskFor(_FieldItemFlag.isExternal);
    }
    if (element.isOriginDeclaration) {
      bits |= _maskFor(_FieldItemFlag.isOriginDeclaration);
    }
    if (element.isOriginDeclaringFormalParameter) {
      bits |= _maskFor(_FieldItemFlag.isOriginDeclaringFormalParameter);
    }
    if (element.isOriginEnumValues) {
      bits |= _maskFor(_FieldItemFlag.isOriginEnumValues);
    }
    if (element.isOriginExtensionTypeRecoveryRepresentation) {
      bits |= _maskFor(
        _FieldItemFlag.isOriginExtensionTypeRecoveryRepresentation,
      );
    }
    if (element.isOriginGetterSetter) {
      bits |= _maskFor(_FieldItemFlag.isOriginGetterSetter);
    }
    if (element.isPromotable) {
      bits |= _maskFor(_FieldItemFlag.isPromotable);
    }
    return _FieldItemFlags._(bits);
  }

  factory read(BinaryReader reader) {
    return _FieldItemFlags._(reader.readUint30());
  }

  bool get hasEnclosingTypeParameterReference {
    return _has(_FieldItemFlag.hasEnclosingTypeParameterReference);
  }

  bool get isAbstract {
    return _has(_FieldItemFlag.isAbstract);
  }

  bool get isCovariant {
    return _has(_FieldItemFlag.isCovariant);
  }

  bool get isEnumConstant {
    return _has(_FieldItemFlag.isEnumConstant);
  }

  bool get isExternal {
    return _has(_FieldItemFlag.isExternal);
  }

  bool get isOriginDeclaration {
    return _has(_FieldItemFlag.isOriginDeclaration);
  }

  bool get isOriginDeclaringFormalParameter {
    return _has(_FieldItemFlag.isOriginDeclaringFormalParameter);
  }

  bool get isOriginEnumValues {
    return _has(_FieldItemFlag.isOriginEnumValues);
  }

  bool get isOriginExtensionTypeRecoveryRepresentation {
    return _has(_FieldItemFlag.isOriginExtensionTypeRecoveryRepresentation);
  }

  bool get isOriginGetterSetter {
    return _has(_FieldItemFlag.isOriginGetterSetter);
  }

  bool get isPromotable {
    return _has(_FieldItemFlag.isPromotable);
  }

  void write(BinaryWriter writer) {
    writer.writeUint30(_bits);
  }

  bool _has(_FieldItemFlag flag) {
    return (_bits & _maskFor(flag)) != 0;
  }

  static int _maskFor(_FieldItemFlag flag) {
    var bit = _base + flag.index;
    assert(bit < 30);
    return 1 << bit;
  }
}

extension type _InstanceItemFlags._(int _bits) implements _ManifestItemFlags {
  static final int _base = _ManifestItemFlags._next;
  static final int _next = _base + _InstanceItemFlag.values.length;

  factory encode(InstanceElementImpl element) {
    var bits = _ManifestItemFlags.encode(element)._bits;
    if (element.isSimplyBounded) {
      bits |= _maskFor(_InstanceItemFlag.isSimplyBounded);
    }
    return _InstanceItemFlags._(bits);
  }

  factory read(BinaryReader reader) {
    return _InstanceItemFlags._(reader.readUint30());
  }

  bool get isSimplyBounded {
    return _has(_InstanceItemFlag.isSimplyBounded);
  }

  void write(BinaryWriter writer) {
    writer.writeUint30(_bits);
  }

  bool _has(_InstanceItemFlag flag) {
    return (_bits & _maskFor(flag)) != 0;
  }

  static int _maskFor(_InstanceItemFlag flag) {
    var bit = _base + flag.index;
    assert(bit < 30);
    return 1 << bit;
  }
}

extension type _InterfaceItemFlags._(int _bits) implements _InstanceItemFlags {
  static final int _base = _InstanceItemFlags._next;
  static final int _next = _base + _InterfaceItemFlag.values.length;

  factory encode(InterfaceElementImpl element) {
    var bits = _InstanceItemFlags.encode(element)._bits;
    return _InterfaceItemFlags._(bits);
  }

  factory read(BinaryReader reader) {
    return _InterfaceItemFlags._(reader.readUint30());
  }

  void write(BinaryWriter writer) {
    writer.writeUint30(_bits);
  }
}

extension type _ManifestItemFlags._(int _bits) {
  static final int _base = 0;
  static final int _next = _base + _ManifestItemFlag.values.length;

  factory empty() {
    return _ManifestItemFlags._(0);
  }

  factory encode(ElementImpl element) {
    var bits = 0;
    if (element.isAugmentationWithoutAugmentedDeclaration) {
      bits |= _maskFor(
        _ManifestItemFlag.isAugmentationWithoutAugmentedDeclaration,
      );
    }
    return _ManifestItemFlags._(bits);
  }

  factory read(BinaryReader reader) {
    return _ManifestItemFlags._(reader.readUint30());
  }

  bool get isAugmentationWithoutAugmentedDeclaration {
    return _has(_ManifestItemFlag.isAugmentationWithoutAugmentedDeclaration);
  }

  void write(BinaryWriter writer) {
    writer.writeUint30(_bits);
  }

  bool _has(_ManifestItemFlag flag) {
    return (_bits & _maskFor(flag)) != 0;
  }

  static int _maskFor(_ManifestItemFlag flag) {
    var bit = _base + flag.index;
    assert(bit < 30);
    return 1 << bit;
  }
}

extension type _MethodItemFlags._(int _bits) implements _ExecutableItemFlags {
  static final int _base = _ExecutableItemFlags._next;

  factory encode(MethodElementImpl element) {
    var bits = _ExecutableItemFlags.encode(element)._bits;
    if (element.isOperatorEqualWithParameterTypeFromObject) {
      bits |= _maskFor(
        _MethodItemFlag.isOperatorEqualWithParameterTypeFromObject,
      );
    }
    if (element.isOriginDeclaration) {
      bits |= _maskFor(_MethodItemFlag.isOriginDeclaration);
    }
    if (element.isOriginInterface) {
      bits |= _maskFor(_MethodItemFlag.isOriginInterface);
    }
    return _MethodItemFlags._(bits);
  }

  factory read(BinaryReader reader) {
    return _MethodItemFlags._(reader.readUint30());
  }

  bool get isOperatorEqualWithParameterTypeFromObject {
    return _has(_MethodItemFlag.isOperatorEqualWithParameterTypeFromObject);
  }

  bool get isOriginDeclaration {
    return _has(_MethodItemFlag.isOriginDeclaration);
  }

  bool get isOriginInterface {
    return _has(_MethodItemFlag.isOriginInterface);
  }

  void write(BinaryWriter writer) {
    writer.writeUint30(_bits);
  }

  bool _has(_MethodItemFlag flag) {
    return (_bits & _maskFor(flag)) != 0;
  }

  static int _maskFor(_MethodItemFlag flag) {
    var bit = _base + flag.index;
    assert(bit < 30);
    return 1 << bit;
  }
}

extension type _MixinItemFlags._(int _bits) implements _InterfaceItemFlags {
  static final int _base = _InterfaceItemFlags._next;

  factory encode(MixinElementImpl element) {
    var bits = _InterfaceItemFlags.encode(element)._bits;
    if (element.isBase) {
      bits |= _maskFor(_MixinItemFlag.isBase);
    }
    return _MixinItemFlags._(bits);
  }

  factory read(BinaryReader reader) {
    return _MixinItemFlags._(reader.readUint30());
  }

  bool get isBase {
    return _has(_MixinItemFlag.isBase);
  }

  void write(BinaryWriter writer) {
    writer.writeUint30(_bits);
  }

  bool _has(_MixinItemFlag flag) {
    return (_bits & _maskFor(flag)) != 0;
  }

  static int _maskFor(_MixinItemFlag flag) {
    var bit = _base + flag.index;
    assert(bit < 30);
    return 1 << bit;
  }
}

extension type _PropertyAccessorItemFlags._(int _bits)
    implements _ExecutableItemFlags {
  static final int _base = _ExecutableItemFlags._next;

  factory encode(PropertyAccessorElementImpl element) {
    var bits = _ExecutableItemFlags.encode(element)._bits;
    if (element.isOriginDeclaration) {
      bits |= _maskFor(_PropertyAccessorItemFlag.isOriginDeclaration);
    }
    if (element.isOriginInterface) {
      bits |= _maskFor(_PropertyAccessorItemFlag.isOriginInterface);
    }
    if (element.isOriginVariable) {
      bits |= _maskFor(_PropertyAccessorItemFlag.isOriginVariable);
    }
    return _PropertyAccessorItemFlags._(bits);
  }

  factory read(BinaryReader reader) {
    return _PropertyAccessorItemFlags._(reader.readUint30());
  }

  bool get isOriginDeclaration {
    return _has(_PropertyAccessorItemFlag.isOriginDeclaration);
  }

  bool get isOriginInterface {
    return _has(_PropertyAccessorItemFlag.isOriginInterface);
  }

  bool get isOriginVariable {
    return _has(_PropertyAccessorItemFlag.isOriginVariable);
  }

  void write(BinaryWriter writer) {
    writer.writeUint30(_bits);
  }

  bool _has(_PropertyAccessorItemFlag flag) {
    return (_bits & _maskFor(flag)) != 0;
  }

  static int _maskFor(_PropertyAccessorItemFlag flag) {
    var bit = _base + flag.index;
    assert(bit < 30);
    return 1 << bit;
  }
}

extension type _TopLevelFunctionItemFlags._(int _bits)
    implements _ExecutableItemFlags {
  static final int _base = _ExecutableItemFlags._next;

  factory encode(TopLevelFunctionElementImpl element) {
    var bits = _ExecutableItemFlags.encode(element)._bits;
    if (element.isOriginDeclaration) {
      bits |= _maskFor(_TopLevelFunctionItemFlag.isOriginDeclaration);
    }
    if (element.isOriginLoadLibrary) {
      bits |= _maskFor(_TopLevelFunctionItemFlag.isOriginLoadLibrary);
    }
    return _TopLevelFunctionItemFlags._(bits);
  }

  factory read(BinaryReader reader) {
    return _TopLevelFunctionItemFlags._(reader.readUint30());
  }

  bool get isOriginDeclaration {
    return _has(_TopLevelFunctionItemFlag.isOriginDeclaration);
  }

  bool get isOriginLoadLibrary {
    return _has(_TopLevelFunctionItemFlag.isOriginLoadLibrary);
  }

  void write(BinaryWriter writer) {
    writer.writeUint30(_bits);
  }

  bool _has(_TopLevelFunctionItemFlag flag) {
    return (_bits & _maskFor(flag)) != 0;
  }

  static int _maskFor(_TopLevelFunctionItemFlag flag) {
    var bit = _base + flag.index;
    assert(bit < 30);
    return 1 << bit;
  }
}

extension type _TopLevelVariableItemFlags._(int _bits)
    implements _VariableItemFlags {
  static final int _base = _VariableItemFlags._next;

  factory encode(TopLevelVariableElementImpl element) {
    var bits = _VariableItemFlags.encode(element)._bits;
    if (element.isExternal) {
      bits |= _maskFor(_TopLevelVariableItemFlag.isExternal);
    }
    if (element.isOriginDeclaration) {
      bits |= _maskFor(_TopLevelVariableItemFlag.isOriginDeclaration);
    }
    if (element.isOriginGetterSetter) {
      bits |= _maskFor(_TopLevelVariableItemFlag.isOriginGetterSetter);
    }
    return _TopLevelVariableItemFlags._(bits);
  }

  factory read(BinaryReader reader) {
    return _TopLevelVariableItemFlags._(reader.readUint30());
  }

  bool get isExternal {
    return _has(_TopLevelVariableItemFlag.isExternal);
  }

  bool get isOriginDeclaration {
    return _has(_TopLevelVariableItemFlag.isOriginDeclaration);
  }

  bool get isOriginGetterSetter {
    return _has(_TopLevelVariableItemFlag.isOriginGetterSetter);
  }

  void write(BinaryWriter writer) {
    writer.writeUint30(_bits);
  }

  bool _has(_TopLevelVariableItemFlag flag) {
    return (_bits & _maskFor(flag)) != 0;
  }

  static int _maskFor(_TopLevelVariableItemFlag flag) {
    var bit = _base + flag.index;
    assert(bit < 30);
    return 1 << bit;
  }
}

extension type _TypeAliasItemFlags._(int _bits) implements _ManifestItemFlags {
  static final int _base = _ManifestItemFlags._next;

  factory encode(TypeAliasElementImpl element) {
    var bits = _ManifestItemFlags.encode(element)._bits;
    if (element.hasSelfReference) {
      bits |= _maskFor(_TypeAliasItemFlag.hasSelfReference);
    }
    if (element.isProperRename) {
      bits |= _maskFor(_TypeAliasItemFlag.isProperRename);
    }
    if (element.isSimplyBounded) {
      bits |= _maskFor(_TypeAliasItemFlag.isSimplyBounded);
    }
    return _TypeAliasItemFlags._(bits);
  }

  factory read(BinaryReader reader) {
    return _TypeAliasItemFlags._(reader.readUint30());
  }

  bool get hasSelfReference {
    return _has(_TypeAliasItemFlag.hasSelfReference);
  }

  bool get isProperRename {
    return _has(_TypeAliasItemFlag.isProperRename);
  }

  bool get isSimplyBounded {
    return _has(_TypeAliasItemFlag.isSimplyBounded);
  }

  void write(BinaryWriter writer) {
    writer.writeUint30(_bits);
  }

  bool _has(_TypeAliasItemFlag flag) {
    return (_bits & _maskFor(flag)) != 0;
  }

  static int _maskFor(_TypeAliasItemFlag flag) {
    var bit = _base + flag.index;
    assert(bit < 30);
    return 1 << bit;
  }
}

extension type _VariableItemFlags._(int _bits) implements _ManifestItemFlags {
  static final int _base = _ManifestItemFlags._next;
  static final int _next = _base + _VariableItemFlag.values.length;

  factory encode(PropertyInducingElementImpl element) {
    var bits = _ManifestItemFlags.encode(element)._bits;
    if (element.hasInitializer) {
      bits |= _maskFor(_VariableItemFlag.hasInitializer);
    }
    if (element.hasImplicitType) {
      bits |= _maskFor(_VariableItemFlag.hasImplicitType);
    }
    if (element.isConst) {
      bits |= _maskFor(_VariableItemFlag.isConst);
    }
    if (element.isFinal) {
      bits |= _maskFor(_VariableItemFlag.isFinal);
    }
    if (element.isLate) {
      bits |= _maskFor(_VariableItemFlag.isLate);
    }
    if (element.isStatic) {
      bits |= _maskFor(_VariableItemFlag.isStatic);
    }
    if (element.isTypeInferredFromInitializer) {
      bits |= _maskFor(_VariableItemFlag.isTypeInferredFromInitializer);
    }
    if (element.isTypeInferredFromOverride) {
      bits |= _maskFor(_VariableItemFlag.isTypeInferredFromOverride);
    }
    return _VariableItemFlags._(bits);
  }

  bool get hasImplicitType {
    return _has(_VariableItemFlag.hasImplicitType);
  }

  bool get hasInitializer {
    return _has(_VariableItemFlag.hasInitializer);
  }

  bool get isConst {
    return _has(_VariableItemFlag.isConst);
  }

  bool get isFinal {
    return _has(_VariableItemFlag.isFinal);
  }

  bool get isLate {
    return _has(_VariableItemFlag.isLate);
  }

  bool get isStatic {
    return _has(_VariableItemFlag.isStatic);
  }

  bool get isTypeInferredFromInitializer {
    return _has(_VariableItemFlag.isTypeInferredFromInitializer);
  }

  bool get isTypeInferredFromOverride {
    return _has(_VariableItemFlag.isTypeInferredFromOverride);
  }

  void write(BinaryWriter writer) {
    writer.writeUint30(_bits);
  }

  bool _has(_VariableItemFlag flag) {
    return (_bits & _maskFor(flag)) != 0;
  }

  static int _maskFor(_VariableItemFlag flag) {
    var bit = _base + flag.index;
    assert(bit < 30);
    return 1 << bit;
  }
}

extension on ClassElementImpl {
  /// Whether this is a mixin application with a constructor that is not
  /// `const`, although its super constructor is, because a mixin declares an
  /// instance variable.
  ///
  /// A mixin application references its mixins only as types, so without
  /// this, adding an instance variable to a mixin would not change the ID of
  /// the mixin application.
  bool get hasConstructorsMadeNonConstByMixins {
    if (!isMixinApplication) {
      return false;
    }
    return constructors.any((constructor) {
      return !constructor.isConst && constructor.superConstructor!.isConst;
    });
  }
}

extension BinaryReaderExtension on BinaryReader {
  Map<LookupName, V> readLookupNameMap<V>({required V Function() readValue}) {
    return readMap(
      readKey: () => LookupName.read(this),
      readValue: () => readValue(),
    );
  }

  Map<LookupName, ManifestItemId> readLookupNameToIdMap() {
    return readLookupNameMap(readValue: () => ManifestItemId.read(this));
  }
}

extension LookupNameToIdMapExtension on Map<LookupName, ManifestItemId> {
  void write(BinaryWriter writer) {
    writer.writeMap(
      this,
      writeKey: (name) => name.write(writer),
      writeValue: (items) => items.write(writer),
    );
  }
}

extension LookupNameToItemMapExtension on Map<LookupName, ManifestItem> {
  void write(BinaryWriter writer) {
    writer.writeMap(
      this,
      writeKey: (name) => name.write(writer),
      writeValue: (items) => items.write(writer),
    );
  }
}

extension _AnnotatableElementExtension on ElementImpl {
  MetadataImpl get effectiveMetadata {
    if (this case PropertyAccessorElementImpl accessor) {
      return accessor.thisOrVariableMetadata;
    }
    return metadata;
  }
}

extension _AstNodeExtension on AstNode {
  ManifestNode encode(EncodeContext context) {
    return ManifestNode.encode(context, this);
  }
}

extension _ExecutableElementExtension on ExecutableElementImpl {
  /// The formal parameters, with the named ones sorted by name.
  ///
  /// Named formal parameters are identified by their names, so the order of
  /// the declaration must not affect which one a manifest entry describes.
  List<FormalParameterElementImpl> get formalParametersSortedByName {
    var formalParameters = this.formalParameters;
    String? previousName;
    for (var i = 0; i < formalParameters.length; i++) {
      var formalParameter = formalParameters[i];
      if (formalParameter.isNamed) {
        var name = formalParameter.name ?? '';
        if (previousName != null && previousName.compareTo(name) > 0) {
          return _sortNamed(formalParameters);
        }
        previousName = name;
      }
    }
    return formalParameters;
  }

  static List<FormalParameterElementImpl> _sortNamed(
    List<FormalParameterElementImpl> formalParameters,
  ) {
    var named = formalParameters.where((e) => e.isNamed).toList();
    named.sort((a, b) => (a.name ?? '').compareTo(b.name ?? ''));
    return [...formalParameters.where((e) => !e.isNamed), ...named];
  }
}

extension _LookupNameToConstructorItemMapExtension
    on Map<LookupName, ConstructorItem> {
  void write(BinaryWriter writer) {
    writer.writeMap(
      this,
      writeKey: (name) => name.write(writer),
      writeValue: (items) => items.write(writer),
    );
  }
}

extension _LookupNameToFieldItemMapExtension on Map<LookupName, FieldItem> {
  void write(BinaryWriter writer) {
    writer.writeMap(
      this,
      writeKey: (name) => name.write(writer),
      writeValue: (items) => items.write(writer),
    );
  }
}

extension _LookupNameToGetterItemMapExtension on Map<LookupName, GetterItem> {
  void write(BinaryWriter writer) {
    writer.writeMap(
      this,
      writeKey: (name) => name.write(writer),
      writeValue: (items) => items.write(writer),
    );
  }
}

extension _LookupNameToMethodItemMapExtension on Map<LookupName, MethodItem> {
  void write(BinaryWriter writer) {
    writer.writeMap(
      this,
      writeKey: (name) => name.write(writer),
      writeValue: (items) => items.write(writer),
    );
  }
}

extension _LookupNameToSetterItemMapExtension on Map<LookupName, SetterItem> {
  void write(BinaryWriter writer) {
    writer.writeMap(
      this,
      writeKey: (name) => name.write(writer),
      writeValue: (items) => items.write(writer),
    );
  }
}

extension _ManifestRedirectedConstructorOrNullExtension
    on ManifestRedirectedConstructor? {
  bool match(MatchContext context, InternalConstructorElement? element) {
    if (this case var self?) {
      return element != null && self.match(context, element);
    }
    return element == null;
  }

  void writeOptional(BinaryWriter writer) {
    writer.writeOptionalObject(this, (it) {
      it.write(writer);
    });
  }
}

extension _PropertyAccessExtension on PropertyAccessorElementImpl {
  MetadataImpl get thisOrVariableMetadata {
    if (isOriginVariable) {
      return variable.metadata;
    } else {
      return metadata;
    }
  }
}
