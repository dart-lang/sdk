// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

abstract class Base {
  void method(covariant Object? value);
  void named({covariant Object? value});
  set setter(covariant Object? value);
  void operator []=(covariant Object? index, covariant Object? value);
  covariant Object? field;
  set lateField(covariant Object? value);
  set lateFinalField(covariant Object? value);
  set abstractField(covariant Object? value);
  covariant Object? getterErrorField;
  void partial(covariant Object? first, Object? second);
}

abstract class OutSub<out T> implements Base {
  void method(T value) {}
  void named({T? value}) {}
  set setter(T value) {}
  void operator []=(T index, T value) {}
  T? field;
  late T lateField;
  late final T lateFinalField;
  abstract T abstractField;

  void notCovariant(T value) {}
  T? notCovariantField;
  void Function(T)? getterErrorField;
  void partial(T first, T second) {}
}

abstract class InSub<in T> implements Base {
  void method(void Function(T) callback) {}
  void named({void Function(T)? value}) {}
  set setter(void Function(T) callback) {}
  void operator []=(void Function(T) index, void Function(T) value) {}
  void Function(T)? field;
  late void Function(T) lateField;
  late final void Function(T) lateFinalField;
  abstract void Function(T) abstractField;

  void notCovariant(void Function(T) callback) {}
  void Function(T)? notCovariantField;
  T? getterErrorField;
  void partial(void Function(T) first, void Function(T) second) {}
}

abstract class PrimaryBase {
  set value(covariant Object? v);
}

class OutPrimary<out T>(var T value) implements PrimaryBase {}

class InPrimary<in T>(var void Function(T) value) implements PrimaryBase {}

abstract class Middle extends Base {
  void method(Object? value) {}
  Object? field;
}

abstract class OutExtends<out T> extends Middle {
  void method(T value) {}
  T? field;
}

class Invariant<inout T> {}

abstract class MethodBase {
  void method(covariant Object? value);
}

abstract class OutInvariantSub<out T> implements Base {
  void method(Invariant<T> value) {}
  void named({void Function<X extends T>()? value}) {}
  set setter(Invariant<T> value) {}
}

abstract class InInvariantSub<in T> implements Base {
  void method(Invariant<T> value) {}
  void named({void Function<X extends T>()? value}) {}
  set setter(Invariant<T> value) {}
}

abstract class SimpleBase {
  void method(covariant Object? value);
  covariant Object? field;
}

mixin OutMixinOn<out T> on SimpleBase {
  void method(T value) {}
  T? field;
}

mixin OutMixinImplements<out T> implements SimpleBase {
  void method(T value) {}
  T? field;
}

enum OutEnum<out T> implements MethodBase {
  first<int>();

  void method(T value) {}
}
