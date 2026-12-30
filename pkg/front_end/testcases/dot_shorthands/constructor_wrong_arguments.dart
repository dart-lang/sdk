// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

class Class<T> {
  const Class.named(T value);
  const factory Class.redirecting(T value) = Class<T>.named;
  const factory Class.redirectingNamed({required T value}) = Subclass<T>;
}

class Subclass<T> extends Class<T> {
  const Subclass({required T value}) : super.named(value);
}

class WithInitializer {
  final int next;

  const WithInitializer.named(int value) : next = value + 1;
}

extension type const ExtensionType<T>(T value) {
  const ExtensionType.named(T value) : this(value);
}

constructors() {
  Class<int> tooFew = .named();
  Class<int> constTooFew = const .named();
  WithInitializer initializerTooFew = const .named();
}

redirectingFactories() {
  Class<int> tooFew = .redirecting();
  Class<int> tooMany = .redirecting(0, 1);
  Class<int> constTooFew = const .redirecting();
  Class<int> missingNamed = .redirectingNamed();
  Class<int> undefinedNamed = .redirectingNamed(value: 0, other: 1);
  Class<int> wrongType = .redirecting('');
}

extensionTypes() {
  ExtensionType<int> tooFew = .named();
  ExtensionType<int> constTooFew = const .named();
}
