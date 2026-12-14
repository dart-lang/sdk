// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

// Verifies canonicalization of types, type arguments, and constants (including
// generic supertypes and interfaces, bounded type parameters, field types and
// static initializers, tear-offs, records, and exception handlers).

import 'package:expect/expect.dart';

class LocalClass {
  const LocalClass();
}

class LocalException implements Exception {
  final String message;
  const LocalException(this.message);
}

class GenericException<T> implements Exception {
  final T value;
  const GenericException(this.value);
}

class I<T> {}

class Base<T> {
  final T value;
  const Base(this.value);
}

class ImplInt implements I<int> {}

class ImplInt2 implements I<int> {}

class MyComparable implements Comparable<int> {
  final int v;
  const MyComparable(this.v);
  @override
  int compareTo(int other) => v.compareTo(other);
}

class ImplGeneric<T> implements I<T> {}

class ImplBounded<T extends Comparable<T>> extends Base<List<T>>
    implements I<Map<String, T>> {
  const ImplBounded(super.value);
}

class ImplDefaultBound<T extends I<LocalClass>> implements I<List<T>> {
  const ImplDefaultBound();
}

class SubGeneric<T> extends Base<List<T>> {
  const SubGeneric(super.value);

  List<T> invokeNestedGenericClosure() {
    X local<X extends List<T>>(X x) => x;
    final dynamic fn = hide(local);
    return fn(value) as List<T>;
  }
}

class GenBox<T> {
  final T? value;
  const GenBox([this.value]);
}

T genericIdentity<T>(T x) => x;

class StaticHolder {
  static const Type localType = LocalClass;
  static const Type genericType = I<LocalClass>;
  static const List<LocalClass> constList = <LocalClass>[LocalClass()];
  static const List<LocalClass> emptyConstList = <LocalClass>[];
  static const Map<LocalClass, int> constMap = <LocalClass, int>{
    LocalClass(): 1,
  };
  static const Set<LocalClass> constSet = <LocalClass>{LocalClass()};
  static const GenBox<LocalClass> constBox = GenBox<LocalClass>();
  static const (LocalClass, {Type type}) constRecord = (
    LocalClass(),
    type: I<LocalClass>,
  );
  static const LocalClass Function(LocalClass) constTearOff =
      genericIdentity<LocalClass>;
  static const int Function(int) coreTearOff = genericIdentity<int>;
  static const dynamic Function(dynamic) dynamicTearOff =
      genericIdentity<dynamic>;
  static const T Function<T>(T) uninstantiatedTearOff = genericIdentity;

  static final int largeInt = 0x7fffffffffffffff;
  static final double doubleVal = 1.5;

  static I<LocalClass>? staticField;
  I<int>? instanceField;
}

@pragma('vm:never-inline')
Object hide(Object x) => x;

@pragma('vm:never-inline')
Type typeOf<T>() => T;

@pragma('vm:never-inline')
Type instantiateI<T>() => I<T>;

@pragma('vm:never-inline')
Type instantiateComparable<T>() => Comparable<T>;

@pragma('vm:never-inline')
Type instantiateGenBox<T>() => GenBox<T>;

@pragma('vm:never-inline')
Type instantiateRecordType<T>() => typeOf<(T, {Type type})>();

@pragma('vm:never-inline')
T Function(T) instantiateGenericTearOff<T>() => genericIdentity<T>;

@pragma('vm:never-inline')
String testCatch(int mode) {
  try {
    if (mode == 0) {
      throw const LocalException('local');
    } else if (mode == 1) {
      throw const GenericException<LocalClass>(LocalClass());
    } else {
      throw const FormatException('format');
    }
  } on GenericException<LocalClass> catch (e) {
    return identical(hide(e.value), hide(const LocalClass()))
        ? 'generic-local'
        : 'bad';
  } on LocalException catch (e) {
    return e.message;
  } on FormatException catch (e) {
    return e.message;
  }
}

void main() {
  // Verify interface and superclass checks for classes with instantiated,
  // uninstantiated, nested, and bounded generic supertypes.
  Expect.isTrue(hide(ImplInt()) is I<int>);
  Expect.isFalse(hide(ImplInt()) is I<String>);
  Expect.isTrue(hide(ImplInt2()) is I<int>);
  Expect.isTrue(hide(const MyComparable(3)) is Comparable<int>);
  Expect.isFalse(hide(const MyComparable(3)) is Comparable<String>);
  Expect.isTrue(hide(ImplGeneric<String>()) is I<String>);
  Expect.isFalse(hide(ImplGeneric<String>()) is I<int>);
  Expect.isTrue(hide(const ImplBounded<num>(<num>[1])) is Base<List<num>>);
  Expect.isTrue(hide(const ImplBounded<num>(<num>[1])) is I<Map<String, num>>);
  Expect.isFalse(hide(const ImplBounded<num>(<num>[1])) is I<Map<int, num>>);

  // Verify raw instantiation using default type arguments (both static raw
  // instantiation and dynamic tear-off instantiation).
  final rawBounded = hide(ImplDefaultBound());
  Expect.isTrue(rawBounded is ImplDefaultBound<I<LocalClass>>);
  Expect.isTrue(rawBounded is I<List<I<LocalClass>>>);
  final dynamic rawCtor = hide(ImplDefaultBound.new);
  final dynBounded = hide(rawCtor());
  Expect.isTrue(dynBounded is ImplDefaultBound<I<LocalClass>>);
  Expect.isTrue(dynBounded is I<List<I<LocalClass>>>);

  // Verify nested generic closure inside a generic subclass.
  final subList = <LocalClass>[const LocalClass()];
  Expect.identical(
    subList,
    SubGeneric<LocalClass>(subList).invokeNestedGenericClosure(),
  );

  // Verify constant and type canonicalization against runtime-instantiated
  // types and tear-offs (using hide() to prevent compile-time folding).
  Expect.isTrue(identical(hide(StaticHolder.localType), hide(LocalClass)));
  Expect.isTrue(
    identical(hide(StaticHolder.localType), hide(LocalClass().runtimeType)),
  );
  Expect.isTrue(
    identical(hide(StaticHolder.localType), hide(typeOf<LocalClass>())),
  );
  Expect.isTrue(identical(hide(StaticHolder.genericType), hide(I<LocalClass>)));
  Expect.equals(
    hide(StaticHolder.genericType),
    hide(instantiateI<LocalClass>()),
  );
  Expect.equals(
    hide(StaticHolder.genericType),
    hide(I<LocalClass>().runtimeType),
  );
  Expect.equals(hide(Comparable<int>), hide(instantiateComparable<int>()));
  Expect.equals(
    hide(StaticHolder.constBox.runtimeType),
    hide(instantiateGenBox<LocalClass>()),
  );
  Expect.equals(
    hide(typeOf<(LocalClass, {Type type})>()),
    hide(instantiateRecordType<LocalClass>()),
  );
  Expect.equals(
    hide(StaticHolder.constRecord.runtimeType),
    hide((LocalClass(), type: instantiateI<LocalClass>()).runtimeType),
  );
  Expect.equals(
    hide(StaticHolder.constRecord.type),
    hide(instantiateI<LocalClass>()),
  );
  Expect.isTrue(
    identical(
      hide(StaticHolder.constList),
      hide(const <LocalClass>[LocalClass()]),
    ),
  );
  Expect.isTrue(hide(StaticHolder.constList) is List<LocalClass>);
  Expect.isFalse(hide(StaticHolder.constList) is List<int>);
  Expect.isTrue(
    identical(hide(StaticHolder.emptyConstList), hide(const <LocalClass>[])),
  );
  Expect.isTrue(
    identical(
      hide(StaticHolder.constMap),
      hide(const <LocalClass, int>{LocalClass(): 1}),
    ),
  );
  Expect.isTrue(hide(StaticHolder.constMap) is Map<LocalClass, int>);
  Expect.isTrue(
    identical(
      hide(StaticHolder.constSet),
      hide(const <LocalClass>{LocalClass()}),
    ),
  );
  Expect.isTrue(hide(StaticHolder.constSet) is Set<LocalClass>);
  Expect.isTrue(
    identical(hide(StaticHolder.constBox), hide(const GenBox<LocalClass>())),
  );
  Expect.isTrue(
    identical(
      hide(StaticHolder.constRecord),
      hide(const (LocalClass(), type: I<LocalClass>)),
    ),
  );
  Expect.isTrue(
    identical(
      hide(StaticHolder.constTearOff),
      hide(genericIdentity<LocalClass>),
    ),
  );
  Expect.equals(
    hide(StaticHolder.constTearOff),
    hide(instantiateGenericTearOff<LocalClass>()),
  );
  Expect.equals(
    hide(StaticHolder.coreTearOff),
    hide(instantiateGenericTearOff<int>()),
  );
  Expect.equals(
    hide(StaticHolder.dynamicTearOff),
    hide(instantiateGenericTearOff<dynamic>()),
  );
  Expect.isTrue(
    identical(hide(StaticHolder.uninstantiatedTearOff), hide(genericIdentity)),
  );
  Expect.equals(
    const LocalClass(),
    StaticHolder.constTearOff(const LocalClass()),
  );
  Expect.equals(42, StaticHolder.coreTearOff(42));
  Expect.equals('ok', StaticHolder.dynamicTearOff('ok'));
  Expect.equals(
    const LocalClass(),
    StaticHolder.uninstantiatedTearOff<LocalClass>(const LocalClass()),
  );

  // Verify static field initial values.
  Expect.isTrue(
    identical(hide(StaticHolder.largeInt), hide(0x7fffffffffffffff)),
  );
  Expect.equals(int.parse('9223372036854775807'), hide(StaticHolder.largeInt));
  Expect.isTrue(identical(hide(StaticHolder.doubleVal), hide(1.5)));
  Expect.equals(double.parse('1.5'), hide(StaticHolder.doubleVal));

  // Verify field types (including runtime type checks on dynamic writes).
  StaticHolder.staticField = hide(ImplGeneric<LocalClass>()) as dynamic;
  Expect.isTrue(StaticHolder.staticField is I<LocalClass>);
  Expect.throwsTypeError(() {
    StaticHolder.staticField = hide(ImplGeneric<String>()) as dynamic;
  });
  final holder = StaticHolder();
  final dynamic dynHolder = hide(holder);
  dynHolder.instanceField = ImplInt();
  Expect.isTrue(holder.instanceField is I<int>);
  Expect.throwsTypeError(() {
    dynHolder.instanceField = ImplGeneric<String>();
  });

  // Verify exception handlers with user-defined, generic, and core types.
  Expect.equals('local', testCatch(0));
  Expect.equals('generic-local', testCatch(1));
  Expect.equals('format', testCatch(2));
}
