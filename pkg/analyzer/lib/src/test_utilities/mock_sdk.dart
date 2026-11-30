// Copyright (c) 2018, the Dart project authors. Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:convert';

import 'package:analyzer/file_system/file_system.dart';
import 'package:analyzer/src/dart/analysis/experiments.dart';
import 'package:analyzer/src/generated/sdk.dart';
import 'package:meta/meta.dart';
import 'package:pub_semver/pub_semver.dart';

final _asyncLibrary = MockSdkLibrary('async', [
  MockSdkLibraryUnit('async/async.dart', r'''
library dart.async;

import 'dart:_internal' show Since;
import 'dart:math';

part 'stream.dart';

abstract interface class Future<T> {
  factory Future(FutureOr<T> Function() computation) => throw 0;

  factory Future.delayed(
    Duration duration, [
    FutureOr<T> Function()? computation,
  ]) => throw 0;

  factory Future.error(Object error, [StackTrace? stackTrace]) => throw 0;

  factory Future.microtask(FutureOr<T> Function() computation) => throw 0;

  factory Future.value([FutureOr<T>? value]) => throw 0;

  @Since("3.10")
  factory Future.syncValue([FutureOr<T>? value]) => throw 0;

  Future<T> catchError(Function onError, {bool Function(Object error)? test});

  Future<R> then<R>(FutureOr<R> Function(T value) onValue, {Function? onError});

  Future<T> whenComplete(FutureOr<void> Function() action);

  static Future<List<T>> wait<T>(
    Iterable<Future<T>> futures, {
    bool eagerError = false,
    void Function(T successValue)? cleanUp,
  }) => throw 0;
}

abstract class FutureOr<T> {}

abstract interface class Completer<T> {
  factory Completer() => throw 0;

  factory Completer.sync() => throw 0;

  Future<T> get future;

  bool get isCompleted;

  void complete([FutureOr<T>? value]);

  void completeError(Object error, [StackTrace? stackTrace]);
}

abstract interface class Timer {
  factory Timer(Duration duration, void Function() callback) => throw 0;

  static void run(void Function() callback) {}
}

@Since("2.15")
void unawaited(Future<void>? future) {}
'''),

  MockSdkLibraryUnit('async/stream.dart', r'''
part of 'async.dart';

abstract mixin class Stream<T> {
  const Stream();

  factory Stream.fromIterable(Iterable<T> elements) => throw 0;

  factory Stream.value(T value) => throw 0;

  static Stream<T> castFrom<S, T>(Stream<S> source) => throw 0;

  Future<T> get first;

  Stream<R> cast<R>();

  StreamSubscription<T> listen(
    void Function(T event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  });

  Stream<T> handleError(
    Function onError, {
    bool Function(dynamic error)? test,
  });
}

abstract interface class StreamIterator<T> {}

abstract interface class StreamSubscription<T> {
  bool get isPaused;

  Future<E> asFuture<E>([E? futureValue]);

  Future<void> cancel();

  void onData(void Function(T data)? handleData);

  void onError(Function? handleError);

  void onDone(void Function()? handleDone);

  void pause([Future<void>? resumeSignal]);

  void resume();
}

abstract interface class EventSink<T> implements Sink<T> {}

abstract interface class StreamConsumer<S> {}

abstract interface class StreamSink<S>
    implements EventSink<S>, StreamConsumer<S> {}

abstract interface class StreamTransformer<S, T> {}

abstract class StreamTransformerBase<S, T> implements StreamTransformer<S, T> {}
'''),
]);

final _collectionLibrary = MockSdkLibrary('collection', [
  MockSdkLibraryUnit('collection/collection.dart', r'''
library dart.collection;

import 'dart:_internal';

abstract final class HashMap<K, V> implements Map<K, V> {
  external factory HashMap({
    bool Function(K, K)? equals,
    int Function(K)? hashCode,
    bool Function(dynamic)? isValidKey,
  });

  external factory HashMap.identity();

  factory HashMap.from(Map<dynamic, dynamic> other) => throw 0;

  factory HashMap.of(Map<K, V> other) => throw 0;

  factory HashMap.fromIterable(
    Iterable iterable, {
    K Function(dynamic element)? key,
    V Function(dynamic element)? value,
  }) => throw 0;

  factory HashMap.fromIterables(Iterable<K> keys, Iterable<V> values) =>
      throw 0;

  factory HashMap.fromEntries(Iterable<MapEntry<K, V>> entries) => throw 0;
}

abstract mixin class IterableMixin<E> implements Iterable<E> { }

abstract final class LinkedHashMap<K, V> implements Map<K, V> {
  external factory LinkedHashMap({
    bool Function(K, K)? equals,
    int Function(K)? hashCode,
    bool Function(dynamic)? isValidKey,
  });

  external factory LinkedHashMap.identity();

  factory LinkedHashMap.from(Map<dynamic, dynamic> other) => throw 0;

  factory LinkedHashMap.of(Map<K, V> other) => throw 0;

  factory LinkedHashMap.fromIterable(
    Iterable iterable, {
    K Function(dynamic element)? key,
    V Function(dynamic element)? value,
  }) => throw 0;

  factory LinkedHashMap.fromIterables(Iterable<K> keys, Iterable<V> values) =>
      throw 0;

  factory LinkedHashMap.fromEntries(Iterable<MapEntry<K, V>> entries) =>
      throw 0;
}

abstract final class LinkedHashSet<E> implements Set<E> {
  external factory LinkedHashSet({
    bool Function(E, E)? equals,
    int Function(E)? hashCode,
    bool Function(dynamic)? isValidKey,
  });

  external factory LinkedHashSet.identity();

  factory LinkedHashSet.from(Iterable<dynamic> elements) => throw 0;

  factory LinkedHashSet.of(Iterable<E> elements) => throw 0;
}

abstract base mixin class LinkedListEntry<E extends LinkedListEntry<E>> {}

abstract mixin class ListBase<E> implements List<E> {}

class MapView<K, V> implements Map<K, V> {}

abstract mixin class ListMixin<E> implements List<E> { }

abstract mixin class MapMixin<K, V> implements Map<K, V> { }

abstract mixin class SetMixin<E> implements Set<E> { }

abstract interface class Queue<E> implements Iterable<E> {
  factory Queue.from(Iterable elements) => throw 0;

  factory Queue.of(Iterable<E> elements) => throw 0;

  static Queue<T> castFrom<S, T>(Queue<S> source) => throw 0;

  Queue<R> cast<R>();

  bool remove(Object? value);
}

abstract mixin class SetBase<E> implements Set<E> {}

class UnmodifiableListView<E> extends UnmodifiableListBase<E> {}

class UnmodifiableMapView<K, V> extends MapView<K, V> {}

class UnmodifiableSetView<E> extends SetBase<E> {}
'''),
]);

final _convertLibrary = MockSdkLibrary('convert', [
  MockSdkLibraryUnit('convert/convert.dart', r'''
library dart.convert;

import 'dart:async';

abstract mixin class Converter<S, T> implements StreamTransformerBase<S, T> {}

abstract class Encoding {}

final class JsonDecoder extends Converter<String, Object?> {}

const JsonCodec json = JsonCodec();

final class JsonCodec {
  const JsonCodec({
    Object? Function(Object? key, Object? value)? reviver,
    Object? Function(dynamic object)? toEncodable,
  });

  String encode(
    Object? value, {
    Object? Function(dynamic object)? toEncodable,
  }) => throw 0;
}

abstract mixin class StringConversionSink {}

typedef StringConversionSinkMixin = StringConversionSink;

String jsonEncode(
  Object? object, {
  Object? Function(Object? nonEncodable)? toEncodable,
}) => throw 0;
'''),
]);

final _coreLibrary = MockSdkLibrary('core', [
  MockSdkLibraryUnit('core/core.dart', r'''
library dart.core;

import "dart:collection";
import "dart:_internal" hide Symbol;
import "dart:_internal" as internal show Symbol;

@Since("2.1")
export 'dart:async' show Future, Stream;

const Deprecated deprecated = Deprecated("next release");

const Object override = _Override();

external bool identical(Object? a, Object? b);

void print(Object? object) {}

class ArgumentError extends Error {
  ArgumentError([dynamic message, @Since("2.14") String? name]);

  static T checkNotNull<T>(T? argument, [String? name]) => throw 0;
}

abstract final class BigInt implements Comparable<BigInt> {
  int compareTo(BigInt other);

  external static BigInt parse(String source, {int? radix});
}

final class bool {
  external const factory bool.fromEnvironment(
    String name, {
    bool defaultValue = false,
  });

  external const factory bool.hasEnvironment(String name);

  bool operator &(bool other) => throw 0;

  bool operator |(bool other) => throw 0;

  bool operator ^(bool other) => throw 0;
}

abstract interface class Comparable<T> {
  int compareTo(T other);

  static int compare(Comparable a, Comparable b) => throw 0;
}

typedef Comparator<T> = int Function(T a, T b);

class DateTime implements Comparable<DateTime> {
  DateTime(
    int year, [
    int month = 1,
    int day = 1,
    int hour = 0,
    int minute = 0,
    int second = 0,
    int millisecond = 0,
    int microsecond = 0,
  ]);

  external DateTime._now();

  DateTime.now() : this._now();

  external int compareTo(DateTime other);

  external bool isBefore(DateTime other);

  external int get millisecondsSinceEpoch;
}

class Deprecated {
  final String? message;

  final _DeprecationKind _kind;

  const Deprecated(this.message) : _kind = _DeprecationKind.use;

  const Deprecated.implement([this.message])
    : _kind = _DeprecationKind.implement;

  const Deprecated.extend([this.message]) : _kind = _DeprecationKind.extend;

  const Deprecated.subclass([this.message]) : _kind = _DeprecationKind.subclass;

  const Deprecated.instantiate([this.message])
    : _kind = _DeprecationKind.instantiate;

  const Deprecated.mixin([this.message]) : _kind = _DeprecationKind.mixin;

  const Deprecated.optional([this.message]) : _kind = _DeprecationKind.optional;
}

enum _DeprecationKind {
  use,
  implement,
  extend,
  subclass,
  instantiate,
  mixin,
  optional,
}

final class pragma {
  final String name;

  final Object? options;

  const factory pragma(String name, [Object? options]) = pragma._;

  const pragma._(this.name, [this.options]);
}

abstract final class double extends num {
  static const double nan = 0.0 / 0.0;

  static const double infinity = 1.0 / 0.0;

  static const double negativeInfinity = -infinity;

  static const double minPositive = 5e-324;

  static const double maxFinite = 1.7976931348623157e+308;

  double get sign;

  double operator %(num other);

  double operator *(num other);

  double operator +(num other);

  double operator -(num other);

  double operator -();

  double operator /(num other);

  int operator ~/(num other);

  double abs();

  int ceil();

  double ceilToDouble();

  int floor();

  double floorToDouble();

  double remainder(num other);

  int round();

  double roundToDouble();

  int truncate();

  double truncateToDouble();

  external static double parse(String source);

  external static double? tryParse(String source);
}

class Duration implements Comparable<Duration> {
  static const Duration zero = Duration(seconds: 0);

  const Duration({int days = 0,
      int hours = 0,
      int minutes = 0,
      int seconds = 0,
      int milliseconds = 0,
      int microseconds = 0});

  int compareTo(Duration other) => 0;
}

@Since("2.14")
abstract interface class Enum {
  // These two getters are a departure here, from the real SDK. Here we have
  // concrete getters; the SDK has abstract gettesr. The real implementations
  // of enums require a significant amount of desugaring.
  // (See the spec:
  // https://github.com/dart-lang/language/blob/main/accepted/2.17/enhanced-enums/feature-specification.md#implementation).
  // As an alternative to desugaring, we make these getters concrete.
  int get index => -1; // Enum; this comment is necessary for notification_navigation_test.
  String get _name => '';
}

abstract class _Enum implements Enum {
  final int index;

  final String _name;

  const _Enum(this.index, this._name);
}

class Error {
  Error();

  static String safeToString(Object? object) => throw 0;

  external StackTrace? get stackTrace;
}

abstract interface class Exception {
  factory Exception([message]) => throw 0;
}

class FormatException implements Exception {}

abstract final class Function {}

abstract final class int extends num {
  external const factory int.fromEnvironment(
    String name, {
    int defaultValue = 0,
  });

  bool get isEven;

  bool get isOdd;

  int get sign;

  int operator &(int other);

  int operator -();

  int operator <<(int shiftAmount);

  int operator >>(int shiftAmount);

  int operator >>>(int shiftAmount);

  int operator ^(int other);

  int operator |(int other);

  int operator ~();

  int abs();

  int ceil();

  int gcd(int other);

  String toString();

  int truncate();

  external static int parse(String source, {int? radix});

  external static int? tryParse(String source, {int? radix});
}

abstract class Invocation {}

abstract mixin class Iterable<E> {
  E get first;

  E elementAt(int index);

  bool get isEmpty;

  bool get isNotEmpty;

  Iterator<E> get iterator;

  int get length;

  const Iterable();

  const factory Iterable.empty() = EmptyIterable<E>;

  static Iterable<T> castFrom<S, T>(Iterable<S> source) => throw 0;

  Iterable<R> cast<R>();

  bool contains(Object? element);

  Iterable<T> expand<T>(Iterable<T> Function(E element) toElements);

  E firstWhere(bool Function(E element) test, {E Function()? orElse});

  T fold<T>(T initialValue, T Function(T previousValue, E element) combine);

  void forEach(void Function(E element) action);

  E lastWhere(bool Function(E element) test, {E Function()? orElse});

  Iterable<T> map<T>(T Function(E e) toElement);

  E singleWhere(bool Function(E element) test, {E Function()? orElse});

  List<E> toList({bool growable = true});

  Set<E> toSet();

  Iterable<E> where(bool Function(E element) test);

  Iterable<T> whereType<T>();
}

abstract interface class Iterator<E> {
  E get current;

  bool moveNext();
}

abstract interface class List<E> implements Iterable<E> {
  external factory List.filled(int length, E fill, {bool growable = false});

  external factory List.empty({bool growable = false});

  external factory List.from(Iterable elements, {bool growable = true});

  external factory List.of(Iterable<E> elements, {bool growable = true});

  external factory List.generate(
    int length,
    E Function(int index) generator, {
    bool growable = true,
  });

  external factory List.unmodifiable(Iterable elements);

  static List<T> castFrom<S, T>(List<S> source) => throw 0;

  E get last => throw 0;
  set length(int newLength) {}

  E operator [](int index);

  void operator []=(int index, E value);

  void set first(E value);

  void add(E value);

  void addAll(Iterable<E> iterable);

  Map<int, E> asMap();

  List<R> cast<R>();

  void clear();

  int indexOf(E element, [int start = 0]);

  bool remove(Object? value);

  E removeLast();
}

abstract interface class Map<K, V> {
  external factory Map();

  factory Map.from(Map other) = LinkedHashMap<K, V>.from;

  factory Map.of(Map<K, V> other) = LinkedHashMap<K, V>.of;

  external factory Map.unmodifiable(Map<dynamic, dynamic> other);

  factory Map.identity() = LinkedHashMap<K, V>.identity;

  factory Map.fromIterable(
    Iterable iterable, {
    K Function(dynamic element)? key,
    V Function(dynamic element)? value,
  }) = LinkedHashMap<K, V>.fromIterable;

  factory Map.fromIterables(Iterable<K> keys, Iterable<V> values) =
      LinkedHashMap<K, V>.fromIterables;

  factory Map.fromEntries(Iterable<MapEntry<K, V>> entries) => throw 0;

  static Map<K2, V2> castFrom<K, V, K2, V2>(Map<K, V> source) => throw 0;

  Iterable<K> get keys;

  bool get isEmpty;

  bool get isNotEmpty;

  int get length;

  Iterable<V> get values;

  Iterable<MapEntry<K, V>> get entries;

  V? operator [](Object? key);

  void operator []=(K key, V value);

  void addAll(Map<K, V> other);

  Map<RK, RV> cast<RK, RV>();

  bool containsKey(Object? key);

  bool containsValue(Object? value);

  void forEach(void Function(K key, V value) action);

  V putIfAbsent(K key, V Function() ifAbsent);

  V? remove(Object? key);
}

final class Null {
  factory Null._uninstantiable() => throw 0;
}

final class MapEntry<K, V> {
  final K key;

  final V value;

  const factory MapEntry(K key, V value) = MapEntry<K, V>._;

  const MapEntry._(this.key, this.value);
}

sealed class num implements Comparable<num> {
  num operator %(num other);

  num operator *(num other);

  num operator +(num other);

  num operator -(num other);

  num operator -();

  double operator /(num other);

  bool operator <(num other);

  bool operator <=(num other);

  bool operator ==(Object other);

  bool operator >(num other);

  bool operator >=(num other);

  int operator ~/(num other);

  num abs();

  num clamp(num lowerLimit, num upperLimit);

  int floor();

  bool get isNaN;

  bool get isNegative;

  num remainder(num other);

  int round();

  double toDouble();

  int toInt();
}

abstract interface class Match {
  int get start;
}

class Object {
  const Object();

  external int get hashCode;

  external Type get runtimeType;

  external bool operator ==(Object other);

  external String toString();

  external dynamic noSuchMethod(Invocation invocation);

  @Since("2.14")
  static int hash(
    Object? object1,
    Object? object2, [
    Object? object3 = sentinelValue,
    Object? object4 = sentinelValue,
    Object? object5 = sentinelValue,
    Object? object6 = sentinelValue,
    Object? object7 = sentinelValue,
    Object? object8 = sentinelValue,
    Object? object9 = sentinelValue,
    Object? object10 = sentinelValue,
    Object? object11 = sentinelValue,
    Object? object12 = sentinelValue,
    Object? object13 = sentinelValue,
    Object? object14 = sentinelValue,
    Object? object15 = sentinelValue,
    Object? object16 = sentinelValue,
    Object? object17 = sentinelValue,
    Object? object18 = sentinelValue,
    Object? object19 = sentinelValue,
    Object? object20 = sentinelValue,
  ]) => throw 0;

  @Since("2.14")
  static int hashAll(Iterable<Object?> objects) => throw 0;

  @Since("2.14")
  static int hashAllUnordered(Iterable<Object?> objects) => throw 0;
}

abstract interface class Pattern {
  Iterable<Match> allMatches(String string, [int start = 0]);
}

abstract final class Record {}

@Deprecated.implement(
  "This class will become 'final' in a future release. "
  "'Pattern' may be a more appropriate interface to implement.",
)
abstract interface class RegExp implements Pattern {
  external factory RegExp(
    String source, {
    bool multiLine = false,
    bool caseSensitive = true,
    bool unicode = false,
    bool dotAll = false,
  });
}

abstract interface class Set<E> implements Iterable<E> {
  factory Set() = LinkedHashSet<E>;

  factory Set.identity() = LinkedHashSet<E>.identity;

  factory Set.from(Iterable elements) = LinkedHashSet<E>.from;

  factory Set.of(Iterable<E> elements) = LinkedHashSet<E>.of;

  factory Set.unmodifiable(Iterable<E> elements) => throw 0;

  Set<R> cast<R>();

  bool add(E value);

  void addAll(Iterable<E> elements);

  bool containsAll(Iterable<Object?> other);

  Set<E> difference(Set<Object?> other);

  Set<E> intersection(Set<Object?> other);

  E? lookup(Object? object);

  bool remove(Object? value);

  void removeAll(Iterable<Object?> elements);

  void retainAll(Iterable<Object?> elements);

  static Set<T> castFrom<S, T>(Set<S> source, {Set<R> Function<R>()? newSet}) =>
      throw 0;
}

abstract interface class Sink<T> {
  void close();
}

abstract interface class StackTrace {}

class Stopwatch {}

abstract final class String implements Comparable<String>, Pattern {
  external factory String.fromCharCodes(
    Iterable<int> charCodes, [
    int start = 0,
    int? end,
  ]);

  external factory String.fromCharCode(int charCode);

  external const factory String.fromEnvironment(
    String name, {
    String defaultValue = "",
  });

  List<int> get codeUnits;

  bool get isEmpty;

  bool get isNotEmpty;

  int get length;

  bool operator ==(Object other);

  String operator [](int index);

  String operator +(String other);

  String operator *(int times);

  int codeUnitAt(int index);

  bool contains(Pattern other, [int startIndex = 0]);

  int indexOf(Pattern pattern, [int start = 0]);

  int lastIndexOf(Pattern pattern, [int? start]);

  bool startsWith(Pattern pattern, [int index = 0]);

  List<String> split(Pattern pattern);

  String splitMapJoin(
    Pattern pattern, {
    String Function(Match)? onMatch,
    String Function(String)? onNonMatch,
  });

  String substring(int start, [int? end]);

  String toLowerCase();

  String toUpperCase();
}

class StringBuffer implements StringSink {
  external void write(Object? object);
}

abstract interface class StringSink {}

abstract class Symbol {
  const factory Symbol(String name) = internal.Symbol;
}

abstract interface class Type {}

class TypeError extends Error {}

class UnsupportedError extends Error {
  UnsupportedError(String message);
}

abstract interface class Uri {
  factory Uri({
    String? scheme,
    String? userInfo,
    String? host,
    int? port,
    String? path,
    Iterable<String>? pathSegments,
    String? query,
    Map<String, dynamic /*String?|Iterable<String>*/ >? queryParameters,
    String? fragment,
  }) {
    throw 0;
  }

  static List<int> parseIPv6Address(String host, [int start = 0, int? end]) =>
      throw 0;
}

class _Override {
  const _Override();
}

@Since("2.15")
extension EnumName on Enum {
  String get name => throw 0;
}
'''),
]);

final _ffiLibrary = MockSdkLibrary('ffi', [
  MockSdkLibraryUnit('ffi/ffi.dart', r'''
@Since('2.6')
library dart.ffi;

import 'dart:typed_data';

@Since('2.12')
abstract class Allocator {
  Pointer<T> allocate<T extends NativeType>(int byteCount, {int? alignment});

  void free(Pointer pointer);
}

abstract final class NativeType {}

@Since('3.4')
abstract final class SizedNativeType implements NativeType {}

@Since('2.9')
abstract final class Handle implements NativeType {}

abstract base class Opaque implements NativeType {}

abstract final class _NativeInteger implements SizedNativeType {}

abstract final class _NativeDouble implements SizedNativeType {}

abstract final class Void implements NativeType {}

@Since('2.15')
final class Bool implements SizedNativeType {
  const Bool();
}

final class Int8 implements _NativeInteger {
  const Int8();
}

final class Uint8 implements _NativeInteger {
  const Uint8();
}

final class Int16 implements _NativeInteger {
  const Int16();
}

final class Uint16 implements _NativeInteger {
  const Uint16();
}

final class Int32 implements _NativeInteger {
  const Int32();
}

final class Uint32 implements _NativeInteger {
  const Uint32();
}

final class Int64 implements _NativeInteger {
  const Int64();
}

final class Uint64 implements _NativeInteger {
  const Uint64();
}

final class Float implements _NativeDouble {
  const Float();
}

final class Double implements _NativeDouble {
  const Double();
}

@AbiSpecificIntegerMapping({
  Abi.androidArm: Int32(),
  Abi.androidArm64: Int64(),
  Abi.androidIA32: Int32(),
  Abi.androidX64: Int64(),
  Abi.androidRiscv64: Int64(),
  Abi.fuchsiaArm64: Int64(),
  Abi.fuchsiaX64: Int64(),
  Abi.fuchsiaRiscv64: Int64(),
  Abi.iosArm: Int32(),
  Abi.iosArm64: Int64(),
  Abi.iosX64: Int64(),
  Abi.linuxArm: Int32(),
  Abi.linuxArm64: Int64(),
  Abi.linuxIA32: Int32(),
  Abi.linuxX64: Int64(),
  Abi.linuxRiscv32: Int32(),
  Abi.linuxRiscv64: Int64(),
  Abi.macosArm64: Int64(),
  Abi.macosX64: Int64(),
  Abi.windowsArm64: Int64(),
  Abi.windowsIA32: Int32(),
  Abi.windowsX64: Int64(),
})
final class IntPtr extends AbiSpecificInteger {
  const IntPtr();
}

final class Pointer<T extends NativeType> implements SizedNativeType {
  external factory Pointer.fromAddress(int ptr);

  external static Pointer<NativeFunction<T>> fromFunction<T extends Function>(
    @DartRepresentationOf('T') Function f, [
    Object? exceptionalReturn,
  ]);

  external Pointer<U> cast<U extends NativeType>();
}

final Pointer<Never> nullptr = Pointer.fromAddress(0);

@Since('3.1')
abstract final class NativeCallable<T extends Function> {
  factory NativeCallable.isolateLocal(
    @DartRepresentationOf("T") Function callback, {
    Object? exceptionalReturn,
  }) => throw 0;

  factory NativeCallable.listener(
    @DartRepresentationOf("T") Function callback,
  ) => throw 0;

  Pointer<NativeFunction<T>> get nativeFunction;

  void close();
}

extension NativeFunctionPointer<NF extends Function>
    on Pointer<NativeFunction<NF>> {
  external DF asFunction<DF extends Function>({bool isLeaf = false});
}

final class _Compound implements NativeType {}

abstract base class Struct extends _Compound implements SizedNativeType {
  @Since('3.4')
  external static T create<T extends Struct>([TypedData typedData, int offset]);
}

@Since('2.14')
abstract base class Union extends _Compound implements SizedNativeType {
  @Since('3.4')
  external static T create<T extends Union>([TypedData typedData, int offset]);
}

@Since('3.5')
extension IntAddress on int {
  external Pointer<Never> address;
}

@Since('2.13')
final class Packed {
  final int memberAlignment;

  const Packed(this.memberAlignment);
}

final class DynamicLibrary {
  external factory DynamicLibrary.open(String path);

  external Pointer<T> lookup<T extends NativeType>(String symbolName);
}

extension DynamicLibraryExtension on DynamicLibrary {
  external F lookupFunction<T extends Function, F extends Function>(
    String symbolName, {
    bool isLeaf = false,
  });
}

abstract final class NativeFunction<T extends Function> implements NativeType {}

final class DartRepresentationOf {
  const DartRepresentationOf(String nativeType);
}

@Since('2.13')
final class Array<T extends NativeType> extends _Compound {
  const factory Array(
    int dimension1, [
    int dimension2,
    int dimension3,
    int dimension4,
    int dimension5,
  ]) = _ArraySize<T>;

  const factory Array.multi(List<int> dimensions) = _ArraySize<T>.multi;

  @Since('3.6')
  const factory Array.variable([
    int dimension2,
    int dimension3,
    int dimension4,
    int dimension5,
  ]) = _ArraySize<T>.variable;

  @Since('3.7')
  const factory Array.variableWithVariableDimension([
    int dimension1,
    int dimension2,
    int dimension3,
    int dimension4,
    int dimension5,
  ]) = _ArraySize<T>.variableWithVariableDimension;

  @Since('3.6')
  const factory Array.variableMulti(
    List<int> dimensions, {
    @Since('3.7') int variableDimension,
  }) = _ArraySize<T>.variableMulti;
}

final class _ArraySize<T extends NativeType> implements Array<T> {
  final int? dimension1;

  final int? dimension2;

  final int? dimension3;

  final int? dimension4;

  final int? dimension5;

  final List<int>? dimensions;

  final int? variableDimension;

  const _ArraySize(
    this.dimension1, [
    this.dimension2,
    this.dimension3,
    this.dimension4,
    this.dimension5,
  ]) : dimensions = null,
       variableDimension = null;

  const _ArraySize.multi(this.dimensions)
    : dimension1 = null,
      dimension2 = null,
      dimension3 = null,
      dimension4 = null,
      dimension5 = null,
      variableDimension = null;

  const _ArraySize.variable([
    this.dimension2,
    this.dimension3,
    this.dimension4,
    this.dimension5,
  ]) : dimension1 = 0,
       dimensions = null,
       variableDimension = 0;

  const _ArraySize.variableWithVariableDimension([
    this.dimension1,
    this.dimension2,
    this.dimension3,
    this.dimension4,
    this.dimension5,
  ]) : dimensions = null,
       variableDimension = dimension1;

  const _ArraySize.variableMulti(
    List<int> nestedDimensions, {
    int variableDimension = 0,
  }) : dimensions = nestedDimensions,
       dimension1 = null,
       dimension2 = null,
       dimension3 = null,
       dimension4 = null,
       dimension5 = null,
       variableDimension = variableDimension;
}

extension StructPointer<T extends Struct> on Pointer<T> {
  external T get ref;

  external T operator [](int index);

  @Since('3.7')
  external T refWithFinalizer(
    Pointer<NativeFinalizerFunction> finalizer, {
    Pointer<Void>? token,
  });
}

@Since('2.19')
final class Native<T> {
  final String? symbol;

  final String? assetId;

  final bool isLeaf;

  const Native({this.assetId, this.isLeaf = false, this.symbol});

  @Since('3.3')
  external static Pointer<T> addressOf<T extends NativeType>(
    @DartRepresentationOf('T') Object native,
  );
}

@Since('2.19')
final class DefaultAsset {
  final String id;

  const DefaultAsset(this.id);
}

@Since('2.16')
class Abi {
  static const androidArm = _androidArm;

  static const androidArm64 = _androidArm64;

  static const androidIA32 = _androidIA32;

  static const linuxX64 = _linuxX64;

  static const macosX64 = _macosX64;

  static const _androidArm = Abi._(_Architecture.arm, _OS.android);

  static const _androidArm64 = Abi._(_Architecture.arm64, _OS.android);

  static const _androidIA32 = Abi._(_Architecture.ia32, _OS.android);

  static const _linuxX64 = Abi._(_Architecture.x64, _OS.linux);

  static const _macosX64 = Abi._(_Architecture.x64, _OS.macos);

  final _OS _os;

  final _Architecture _architecture;

  const Abi._(this._architecture, this._os);
}

enum _Architecture { arm, arm64, ia32, x64 }

enum _OS { android, fuchsia, ios, linux, macos, windows }

@Since('2.16')
base class AbiSpecificInteger implements SizedNativeType {
  const AbiSpecificInteger();
}

@Since('2.16')
final class AbiSpecificIntegerMapping {
  final Map<Abi, NativeType> mapping;

  const AbiSpecificIntegerMapping(this.mapping);
}

@Since('2.17')
@AbiSpecificIntegerMapping({})
final class Int extends AbiSpecificInteger {
  const Int();
}

@Since('2.17')
abstract interface class Finalizable {
  factory Finalizable._() => throw 0;
}

typedef NativeFinalizerFunction =
    NativeFunction<Void Function(Pointer<Void> token)>;

@Since('3.0')
abstract final class VarArgs<T extends Record> implements NativeType {}

@Since('3.5')
extension Int8ListAddress on Int8List {
  external Pointer<Int8> get address;
}

@Since('3.5')
extension ArrayAddress<T extends NativeType> on Array<T> {
  external Pointer<T> get address;
}

@Since('3.5')
extension Uint8ListAddress on Uint8List {
  external Pointer<Uint8> get address;
}
'''),
]);

final _htmlDart2jsLibrary = MockSdkLibrary('html', [
  MockSdkLibraryUnit('html/dart2js/html_dart2js.dart', r'''
library dart.dom.html;

import 'dart:async';

class ClipboardEvent extends Event {}

class Event {}

class UIEvent extends Event {}

class MouseEvent extends UIEvent {}

class FocusEvent extends UIEvent {}

class KeyboardEvent extends UIEvent {}

class KeyEvent implements KeyboardEvent {}

abstract class ElementStream<T extends Event> implements Stream<T> {}

class EventTarget {}

class Node extends EventTarget {}

class Element extends Node {
  factory Element.html(
    String? html, {
    NodeValidator? validator,
    NodeTreeSanitizer? treeSanitizer,
  }) => throw 0;

  ElementStream<ClipboardEvent> get onCut => throw 0;

  String get id => throw 0;

  set id(String value) {}

  DocumentFragment createFragment(
    String? html, {
    NodeValidator? validator,
    NodeTreeSanitizer? treeSanitizer,
  }) => throw 0;

  void setInnerHtml(
    String? html, {
    NodeValidator? validator,
    NodeTreeSanitizer? treeSanitizer,
  }) {}

  int? get tabIndex => throw 0;

  ElementStream<Event> get onChange => throw 0;

  ElementStream<MouseEvent> get onClick => throw 0;

  ElementStream<KeyboardEvent> get onKeyUp => throw 0;

  ElementStream<KeyboardEvent> get onKeyDown => throw 0;

  bool get hidden => throw 0;

  set hidden(bool value) {}

  set className(String value) {}

  set tabIndex(int? value) {}

  String? get _innerHtml => throw 0;

  String? get innerHtml => throw 0;

  set innerHtml(String? html) {}
}

class HtmlElement extends Element {}

class AnchorElement extends HtmlElement {
  factory AnchorElement({String? href}) => throw 0;

  String? get href => throw 0;

  set href(String? value) {}
}

class BodyElement extends HtmlElement {
  factory BodyElement() => throw 0;

  ElementStream<Event> get onUnload => throw 0;
}

class ButtonElement extends HtmlElement {
  factory ButtonElement._() => throw 0;

  factory ButtonElement() => throw 0;

  bool get autofocus => throw 0;

  set autofocus(bool value) {}
}

class EmbedElement extends HtmlElement {
  String get src => throw 0;

  set src(String value) {}
}

class HeadingElement extends HtmlElement {
  factory HeadingElement._() => throw 0;

  factory HeadingElement.h1() => throw 0;

  factory HeadingElement.h2() => throw 0;

  factory HeadingElement.h3() => throw 0;
}

class ImageElement extends HtmlElement {
  String? get src => throw 0;

  set src(String? value) {}
}

class InputElement extends HtmlElement {
  factory InputElement._() => throw 0;

  factory InputElement({String? type}) => throw 0;

  String? get value => throw 0;

  set value(String? value) {}

  String get validationMessage => throw 0;
}

class IFrameElement extends HtmlElement {
  factory IFrameElement._() => throw 0;

  factory IFrameElement() => throw 0;

  String? get src => throw 0;

  set src(String? value) {}

  set srcdoc(String? value) {}
}

class OptionElement extends HtmlElement {
  factory OptionElement({
    String data = '',
    String value = '',
    bool selected = false,
  }) => throw 0;

  factory OptionElement._([
    String? data,
    String? value,
    bool? defaultSelected,
    bool? selected,
  ]) => throw 0;
}

class ScriptElement extends HtmlElement {
  String get src => throw 0;

  set src(String value) {}

  String get type => throw 0;

  set type(String value) {}
}

class TableSectionElement extends HtmlElement {
  List<TableRowElement> get rows => throw 0;

  TableRowElement addRow() => throw 0;

  TableRowElement insertRow(int index) => throw 0;

  factory TableSectionElement._() => throw 0;
}

class TemplateElement extends HtmlElement {
  factory TemplateElement._() => throw 0;

  factory TemplateElement() => throw 0;
}

class AudioElement extends MediaElement {
  factory AudioElement._([String? src]) => throw 0;

  static AudioElement _create_1(src) => throw 0;

  static AudioElement _create_2() => throw 0;

  factory AudioElement([String? src]) => throw 0;
}

class MediaElement extends HtmlElement {}

abstract class WindowBase {}

class Window implements WindowBase {
  WindowBase open(String url, String name, [String? options]) => throw 0;
}

abstract class NodeValidator {}

abstract class NodeTreeSanitizer {}

class DocumentFragment {
  factory DocumentFragment.html(
    String? html, {
    NodeValidator? validator,
    NodeTreeSanitizer? treeSanitizer,
  }) => throw 0;
}

dynamic JS(a, b, c, d) {}

class File {}
'''),
]);

final _interceptorsLibrary = MockSdkLibrary('_interceptors', [
  MockSdkLibraryUnit('_internal/js_runtime/lib/interceptors.dart', r'''
library dart._interceptors;
'''),
]);

final _internalLibrary = MockSdkLibrary('_internal', [
  MockSdkLibraryUnit('_internal/internal.dart', r'''
library dart._internal;

import 'dart:core' hide Symbol;
import 'dart:core' as core show Symbol;

abstract class EfficientLengthIterable<T> extends Iterable<T> {}

abstract interface class HideEfficientLengthIterable<T>
    implements Iterable<T> {}

class EmptyIterable<E> extends EfficientLengthIterable<E>
    implements HideEfficientLengthIterable<E> {
  const EmptyIterable();
}

class ExternalName {
  final String name;

  const ExternalName(this.name);
}

class SentinelValue {
  final int id;

  const SentinelValue(this.id);
}

const Object sentinelValue = SentinelValue(0);

class Since {
  final String version;

  const Since(this.version);
}

class Symbol implements core.Symbol {
  external const Symbol(String name);
}

abstract class UnmodifiableListBase<E> = ListBase<E>
    with UnmodifiableListMixin<E>;
'''),
]);

final _ioLibrary = MockSdkLibrary('io', [
  MockSdkLibraryUnit('io/io.dart', r'''
library dart.io;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

Never exit(int code) => throw code;

int get exitCode => 0;

void set exitCode(int code) {}

abstract interface class Directory implements FileSystemEntity {
  factory Directory(String path) => throw 0;
}

class FileMode {
  static const write = FileMode._internal(1);

  final int _mode;

  const FileMode._internal(this._mode);
}

abstract interface class File implements FileSystemEntity {
  factory File(String path) => throw 0;

  Future<DateTime> lastModified();

  DateTime lastModifiedSync();

  IOSink openWrite({FileMode mode = FileMode.write, Encoding encoding = utf8});
}

abstract class FileSystemEntity {
  static Future<bool> isDirectory(String path) => throw 0;

  static bool isDirectorySync(String path) => throw 0;

  static Future<bool> isFile(String path) => throw 0;

  static bool isFileSync(String path) => throw 0;

  static Future<bool> isLink(String path) => throw 0;

  static bool isLinkSync(String path) => throw 0;

  static Future<FileSystemEntityType> type(
    String path, {
    bool followLinks = true,
  }) => throw 0;

  static FileSystemEntityType typeSync(
    String path, {
    bool followLinks = true,
  }) => throw 0;

  Future<bool> exists();

  bool existsSync();

  Future<FileStat> stat();

  FileStat statSync();
}

abstract interface class IOSink implements StreamSink<List<int>>, StringSink {
  Future<dynamic> close();

  void write(Object? object);
}

abstract final class Platform {
  @deprecated
  static final bool isAndroid = (operatingSystem == "android");

  @deprecated
  static final localHostname = 'hostname';
}

final class ProcessStartMode {
  static const normal = const ProcessStartMode._internal(0);

  const ProcessStartMode._internal(int _mode);
}

abstract interface class Process {
  external static Future<Process> start(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
    Map<String, String>? environment,
    bool includeParentEnvironment = true,
    bool runInShell = false,
    ProcessStartMode mode = ProcessStartMode.normal,
  });

  external static Future<ProcessResult> run(
    String executable,
    List<String> arguments, {
    String? workingDirectory,
    Map<String, String>? environment,
    bool includeParentEnvironment = true,
    bool runInShell = false,
    Encoding? stdoutEncoding = systemEncoding,
    Encoding? stderrEncoding = systemEncoding,
  });
}

abstract interface class Socket implements Stream<Uint8List>, IOSink {
  void destroy();

  static Future<Socket> connect(
    host,
    int port, {
    sourceAddress,
    int sourcePort = 0,
    Duration? timeout,
  }) => throw 0;
}
'''),
]);

final _isolateLibrary = MockSdkLibrary('isolate', [
  MockSdkLibraryUnit('isolate/isolate.dart', r'''
library dart.isolate;

abstract interface class SendPort {}

final class Isolate {
  external static Future<Isolate> spawnUri(
    Uri uri,
    List<String> args,
    var message, {
    bool paused = false,
    SendPort? onExit,
    SendPort? onError,
    bool errorsAreFatal = true,
    bool? checked,
    Map<String, String>? environment,
    @Deprecated('The packages/ dir is not supported in Dart 2')
    Uri? packageRoot,
    Uri? packageConfig,
    bool automaticPackageResolution = false,
    String? debugName,
  });
}
'''),
]);

final MockSdkLibrary _jsAnnotationsLibrary = MockSdkLibrary('_js_annotations', [
  MockSdkLibraryUnit('js/_js_annotations.dart', r'''
library _js_annotations;

export 'dart:js_interop' show staticInterop;

class JS {
  final String? name;
  const JS([this.name]);
}
'''),
]);

final _jsInteropLibrary = MockSdkLibrary('js_interop', [
  MockSdkLibraryUnit('js/js_interop.dart', r'''
library;

import 'dart:typed_data';

class JS {
  final String? name;

  const JS([this.name]);
}

class _StaticInterop {
  const _StaticInterop();
}

const _StaticInterop staticInterop = _StaticInterop();

extension type JSAny._(Object _) implements Object {}

extension type JSBoolean._(bool _) implements JSAny {}

extension type JSString._(String _) implements JSAny {}

extension type JSNumber._(num _) implements JSAny {}

@JS('Object')
extension type JSObject._(Object _) implements JSAny {}

@JS('Function')
extension type JSFunction<T extends Function>._(JSObject _)
    implements JSObject {}

@JS('Function')
extension type JSExportedDartFunction<T extends Function>._(JSObject _)
    implements JSFunction<T> {}

@JS('Array')
extension type JSArray<T extends JSAny?>._(List _) implements JSObject {}

extension type JSTypedArray._(TypedData _) implements JSObject {}

@JS('Uint8Array')
extension type JSUint8List._(Uint8List _) implements JSTypedArray {}

extension JSAnyUtilityExtension on JSAny? {
  external bool typeofEquals(String typeString);

  external bool instanceof(JSFunction constructor);

  bool instanceOfString(String constructorName) => throw 0;

  @Since('3.4')
  external bool isA<T extends JSAny?>();

  external Object? dartify();
}

extension NullableObjectUtilExtension on Object? {
  external JSAny? jsify();
}
'''),
]);

final _jsLibrary = MockSdkLibrary('js', [
  MockSdkLibraryUnit('js/js.dart', r'''
library dart.js;

class JsObject {}
'''),
]);

final List<MockSdkLibrary> _libraries = [
  _asyncLibrary,
  _collectionLibrary,
  _convertLibrary,
  _coreLibrary,
  _ffiLibrary,
  _htmlDart2jsLibrary,
  _interceptorsLibrary,
  _internalLibrary,
  _ioLibrary,
  _isolateLibrary,
  _jsLibrary,
  _jsAnnotationsLibrary,
  _jsInteropLibrary,
  _mathLibrary,
  _typedDataLibrary,
  _wasmLibrary,
];

final _mathLibrary = MockSdkLibrary('math', [
  MockSdkLibraryUnit('math/math.dart', r'''
library dart.math;

const double e = 2.718281828459045;
const double pi = 3.1415926535897932;
const double ln10 = 2.302585092994046;

external T min<T extends num>(T a, T b);

external T max<T extends num>(T a, T b);

external double cos(num radians);

external double sin(num radians);

external double sqrt(num x);

external double tan(num radians);

abstract interface class Random {
  external factory Random([int? seed]);

  bool nextBool();

  double nextDouble();

  int nextInt(int max);
}

class Point<T extends num> {}
'''),
]);

final _typedDataLibrary = MockSdkLibrary('typed_data', [
  MockSdkLibraryUnit('typed_data/typed_data.dart', r'''
library dart.typed_data;

abstract final class Uint8List {
  external factory Uint8List(int length);
}

abstract final class Int8List {
  external factory Int8List(int length);
}

abstract final class Float32List {
  external factory Float32List(int length);
}

abstract final class Float64List {
  external factory Float64List(int length);
}
'''),
]);

final _wasmLibrary = MockSdkLibrary('_wasm', [
  MockSdkLibraryUnit('_wasm/wasm.dart', r'''
'''),
]);

/// Creates a reduced approximation of Dart SDK in the [root].
///
/// It has enough libraries to run analyzer and analysis server tests,
/// but some libraries, classes, and methods are missing.
void createMockSdk({
  required ResourceProvider resourceProvider,
  required Folder root,
  @internal List<MockSdkLibrary> additionalLibraries = const [],
  @internal Version? languageVersion,
}) {
  var lib = root.getFolder('lib');
  var libInternal = lib.getFolder('_internal');

  languageVersion ??= ExperimentStatus.currentVersion;
  root
      .getFile('version')
      .writeAsStringSync('${languageVersion.major}.${languageVersion.minor}.0');

  var librariesBuffer = StringBuffer();
  librariesBuffer.writeln('const Map<String, LibraryInfo> libraries = const {');

  for (var library in [..._libraries, ...additionalLibraries]) {
    for (var unit in library.units) {
      var file = lib.getFile(unit.path);
      file.writeAsStringSync(unit.content);
    }
    librariesBuffer.writeln(
      '  "${library.name}": const LibraryInfo("${library.path}", '
      'categories: "Shared"),',
    );
  }

  librariesBuffer.writeln('};');
  libInternal
      .getFile('sdk_library_metadata/lib/libraries.dart')
      .writeAsStringSync('$librariesBuffer');

  libInternal
      .getFile('allowed_experiments.json')
      .writeAsStringSync(
        json.encode({
          'version': 1,
          'experimentSets': {
            'sdkExperiments': <String>['class-modifiers', 'sealed-class'],
          },
          'sdk': {
            'default': {'experimentSet': 'sdkExperiments'},
          },
          'packages': <String, Object>{},
        }),
      );
}

class MockSdkLibrary implements SdkLibrary {
  final String name;
  final List<MockSdkLibraryUnit> units;

  new(this.name, this.units);

  @override
  bool get isDocumented => throw UnimplementedError();

  @override
  bool get isImplementation => throw UnimplementedError();

  @override
  bool get isInternal => shortName.startsWith('dart:_');

  @override
  String get path => units[0].path;

  @override
  String get shortName => 'dart:$name';
}

class MockSdkLibraryUnit {
  final String path;
  final String content;

  new(this.path, this.content);
}
