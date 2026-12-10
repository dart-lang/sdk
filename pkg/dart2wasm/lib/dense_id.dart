// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

/// Interning and typed-data-backed collections for dense `0..N-1` integer IDs.
library;

import 'dart:typed_data';

/// A dense `0..N-1` index identifying one entity of some kind.
extension type const DenseId(int index) implements Object {}

/// Assigns IDs to values in first-seen order.
class IdInterner<V, K extends DenseId> {
  final Map<V, K> _toId = {};
  final List<V> _values = [];
  bool _frozen = false;

  @pragma('vm:prefer-inline')
  int get length => _values.length;

  K intern(V value) {
    final existing = _toId[value];
    if (existing != null) return existing;
    if (_frozen) {
      throw StateError('Cannot create an ID for $value after freeze().');
    }
    final id = _values.length as K;
    _toId[value] = id;
    _values.add(value);
    return id;
  }

  K? lookup(V value) => _toId[value];

  @pragma('vm:prefer-inline')
  V value(K id) => _values[id.index];

  /// From now on [intern] only accepts values that already have an ID.
  void freeze() {
    _frozen = true;
  }
}

/// Fixed-length list of IDs. IDs must fit into 32 bits.
extension type const IdList<K extends DenseId>._(Uint32List _raw) {
  IdList.empty() : _raw = _emptyUint32List;
  IdList.sized(int length) : _raw = Uint32List(length);

  factory IdList.of(Iterable<K> ids) {
    if (ids.isEmpty) return IdList<K>.empty();
    final list = IdList<K>.sized(ids.length);
    int i = 0;
    for (final id in ids) {
      list[i++] = id;
    }
    return list;
  }

  @pragma('vm:prefer-inline')
  int get length => _raw.length;
  @pragma('vm:prefer-inline')
  bool get isEmpty => _raw.isEmpty;

  @pragma('vm:prefer-inline')
  K operator [](int index) => _raw[index] as K;
  @pragma('vm:prefer-inline')
  void operator []=(int index, K id) {
    assert(id.index >= 0);
    _raw[index] = id.index;
  }

  void sort() => _raw.sort();

  /// Binary-searches this list for [target]. The list must be sorted.
  bool containsSorted(K target) {
    final value = target.index;
    int low = 0;
    int high = _raw.length - 1;
    while (low <= high) {
      final mid = low + ((high - low) >> 1);
      final midValue = _raw[mid];
      assert(_raw[low] <= midValue && midValue <= _raw[high]);
      if (midValue < value) {
        low = mid + 1;
      } else if (midValue > value) {
        high = mid - 1;
      } else {
        return true;
      }
    }
    return false;
  }
}

/// Fixed-capacity bit set of IDs.
extension type const IdSet<K extends DenseId>._(Uint64List _raw) {
  IdSet(int capacity)
    : assert(capacity >= 0),
      _raw = Uint64List((capacity + 63) >> 6);

  @pragma('vm:prefer-inline')
  bool contains(K id) {
    final index = id.index;
    return (_raw[index >> 6] & (1 << (index & 63))) != 0;
  }

  @pragma('vm:prefer-inline')
  bool add(K id) {
    final index = id.index;
    final wordIndex = index >> 6;
    final mask = 1 << (index & 63);
    final word = _raw[wordIndex];
    if ((word & mask) != 0) return false;
    _raw[wordIndex] = word | mask;
    return true;
  }

  @pragma('vm:prefer-inline')
  void addAll(IdList<K> ids) {
    final rawIds = ids._raw;
    for (int i = 0; i < rawIds.length; ++i) {
      final id = rawIds[i];
      _raw[id >> 6] |= 1 << (id & 63);
    }
  }

  @pragma('vm:prefer-inline')
  void removeAll(IdList<K> ids) {
    final rawIds = ids._raw;
    for (int i = 0; i < rawIds.length; ++i) {
      final id = rawIds[i];
      _raw[id >> 6] &= ~(1 << (id & 63));
    }
  }
}

/// Fixed-length map from IDs to values.
extension type const IdMap<K extends DenseId, V>._(List<V> _raw) {
  IdMap.of(List<V> values) : _raw = List<V>.of(values, growable: false);
  IdMap.filled(int length, V fill) : _raw = List<V>.filled(length, fill);
  IdMap.generate(int length, V Function(K key) generator)
    : _raw = List<V>.generate(
        length,
        (i) => generator(i as K),
        growable: false,
      );

  @pragma('vm:prefer-inline')
  int get length => _raw.length;
  @pragma('vm:prefer-inline')
  List<V> get values => _raw;
  @pragma('vm:prefer-inline')
  V operator [](K key) => _raw[key.index];
  @pragma('vm:prefer-inline')
  void operator []=(K key, V value) => _raw[key.index] = value;

  @pragma('vm:prefer-inline')
  void forEach(void Function(K key, V value) action) {
    for (int i = 0; i < _raw.length; ++i) {
      action(i as K, _raw[i]);
    }
  }

  @pragma('vm:prefer-inline')
  void updateAll(V Function(K key, V value) update) {
    for (int i = 0; i < _raw.length; ++i) {
      _raw[i] = update(i as K, _raw[i]);
    }
  }
}

/// Growable list of IDs that can be cleared and refilled without reallocating.
class IdBuffer<K extends DenseId> {
  Uint32List _data;
  int _length = 0;

  IdBuffer([int initialCapacity = 16])
    : assert(initialCapacity >= 0),
      _data = Uint32List(initialCapacity);

  @pragma('vm:prefer-inline')
  int get length => _length;
  @pragma('vm:prefer-inline')
  bool get isEmpty => _length == 0;

  @pragma('vm:prefer-inline')
  void clear() {
    _length = 0;
  }

  @pragma('vm:prefer-inline')
  K operator [](int index) {
    assert(index >= 0 && index < _length);
    return _data[index] as K;
  }

  void add(K id) {
    assert(id.index >= 0);
    if (_length == _data.length) _grow(_length + 1);
    _data[_length++] = id.index;
  }

  @pragma('vm:prefer-inline')
  IdList<K> toIdList() =>
      _length == 0 ? IdList<K>.empty() : IdList<K>._(_data.sublist(0, _length));

  void _grow(int minCapacity) {
    int newCapacity = _data.isEmpty ? 16 : _data.length;
    while (newCapacity < minCapacity) {
      newCapacity <<= 1;
    }
    final grown = Uint32List(newCapacity);
    grown.setRange(0, _length, _data);
    _data = grown;
  }
}

final Uint32List _emptyUint32List = Uint32List(0);
