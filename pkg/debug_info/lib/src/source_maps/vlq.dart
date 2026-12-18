// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

import 'dart:typed_data' show Int8List;

import 'code_point.dart';

/// Writes the signed Base64 VLQ of [value] into [output].
void encodeSignedVlq(StringSink output, int value) {
  int signBit = 0;
  if (value < 0) {
    signBit = 1;
    value = -value;
  }
  encodeUnsignedVlq(output, (value << 1) | signBit);
}

/// Writes the unsigned Base64 VLQ of non-negative [value] into [output].
void encodeUnsignedVlq(StringSink output, int value) {
  assert(value >= 0);
  do {
    int digit = value & _vlqBaseMask;
    value >>= _vlqBaseShift;
    if (value > 0) {
      digit |= _vlqContinuationBit;
    }
    output.write(_base64Digits[digit]);
  } while (value > 0);
}

const int _vlqBaseShift = 5;
const int _vlqBaseMask = (1 << 5) - 1;
const int _vlqContinuationBit = 1 << 5;
const String _base64Digits =
    'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmn'
    'opqrstuvwxyz0123456789+/';

/// A scanner for Base64 VLQ, Variable-Length Quantity, encoded strings,
/// commonly used in source map `mappings`, `scopes`, and `ranges` fields.
class VlqScanner {
  final String string;
  int _index = 0;

  /// The current token at the scanner's position. The token is always valid.
  Token current = .other;

  VlqScanner(this.string) {
    current = _next();
  }

  /// Accepts the current token and advances to the next token.
  void accept() {
    current = _next();
  }

  Token _next() {
    if (_index >= string.length) {
      return Token.end;
    }
    final ch = string.codeUnitAt(_index++);
    final index = ch & 127;
    if (index != ch) {
      return Token.other;
    }
    final table = _table;
    int mapped = table[index];
    if (mapped < 0) {
      return Token._(mapped);
    }

    int result = mapped & _vlqBaseMask;
    int shift = 0;
    while (mapped & _vlqContinuationBit != 0) {
      if (_index >= string.length) {
        return Token.error;
      }
      final ch = string.codeUnitAt(_index);
      final index = ch & 127;
      mapped = table[index];
      if (index != ch || mapped < 0) {
        return .error;
      }
      shift += _vlqBaseShift;
      // Values reaching 2^32 or continuing past 7 digits overflow 32 bits.
      // `mapped` still holds the continuation bit 0x20, so any 7th digit that
      // continues to an 8th digit has `mapped >= 32 > 3`.
      if (shift == 30 && mapped > 3) {
        return .error;
      }
      _index++;
      result += (mapped & _vlqBaseMask) << shift;
    }
    return Token.vlq(result);
  }

  /// Asserts that [current] is a VLQ token, advances the scanner, and returns
  /// it.
  Token expectVlq() {
    final token = current;
    if (token.isVlq) {
      accept();
      return token;
    }
    unexpected();
  }

  /// Consumes and returns the signed integer value of the current VLQ token.
  int expectVlqs() => expectVlq().signedValue;

  /// Consumes and returns the unsigned integer value of the current VLQ token.
  int expectVlqu() => expectVlq().unsignedValue;

  /// Verifies that the current item ends with either a comma followed by
  /// another item or end of input, consuming the comma if present.
  void endItem() {
    if (current == .comma) {
      accept();
      if (!current.isVlq) unexpected();
    } else if (current == .end) {
      // No need to accept when at end of input.
    } else {
      unexpected();
    }
  }

  /// Skips consecutive VLQ tokens in the current item.
  void skipTrailingVlqList() {
    while (current.isVlq) {
      accept();
    }
  }

  /// Throws a [FormatException] describing an unexpected token.
  Never unexpected([String? what]) {
    final int offset;
    final String description;
    switch (current) {
      case .end:
        offset = _index;
        description = 'end of input';
      case .error:
        offset = _index;
        description = 'malformed VLQ';
      case .comma:
        offset = _index - 1;
        description = 'comma ","';
      case .semicolon:
        offset = _index - 1;
        description = 'semicolon ";"';
      case .other:
        offset = _index - 1;
        description = 'character "${string[offset]}"';
      case Token(isVlq: true):
        var start = _index - 1;
        while (start > 0) {
          final ch = string.codeUnitAt(start - 1);
          if (ch >= 128 || _table[ch] < _vlqContinuationBit) break;
          start--;
        }
        offset = start;
        description = 'vlq';
      default:
        offset = _index;
        description = 'token';
    }
    throw FormatException('Unexpected ${what ?? description} at $offset');
  }

  static final Int8List _table = () {
    final table = Int8List(128);
    table.fillRange(0, table.length, Token.other._value);
    for (int i = 0; i < _base64Digits.length; i++) {
      table[_base64Digits.codeUnitAt(i)] = i;
    }
    table[CodePoint.semicolon] = Token.semicolon._value;
    table[CodePoint.comma] = Token.comma._value;
    return table;
  }();
}

/// A token produced by [VlqScanner], representing either a decoded VLQ value
/// or a separator/status symbol.
extension type const Token._(int _value) {
  const Token.vlq(this._value) : assert(_value >= 0);

  static const end = Token._(-1);
  static const comma = Token._(-2);
  static const semicolon = Token._(-3);
  static const other = Token._(-4);
  static const error = Token._(-5); // Malformed VLQ

  /// Whether this token holds a decoded VLQ integer value.
  bool get isVlq => _value >= 0;

  /// The value represented by a VLQ when interpreted as an unsigned integer.
  int get unsignedValue {
    assert(isVlq);
    return _value;
  }

  /// The value represented by a VLQ when interpreted as a signed integer.
  int get signedValue {
    assert(isVlq);
    final magnitude = _value >>> 1;
    if (_value & 1 == 0) return magnitude;
    if (magnitude == 0) return -0x80000000;
    return -magnitude;
  }
}
