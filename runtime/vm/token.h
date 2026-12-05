// Copyright (c) 2012, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#ifndef RUNTIME_VM_TOKEN_H_
#define RUNTIME_VM_TOKEN_H_

#include "platform/assert.h"
#include "vm/allocation.h"

namespace dart {

// Token definitions.
// Some operator tokens appear in blocks, e.g. assignment operators.
// There is code that depends on the values within a block to be
// contiguous, and on the order of values.
#define DART_TOKEN_LIST(TOK)                                                   \
  TOK(kEOS, "")                                                                \
                                                                               \
  TOK(kLPAREN, "(")                                                            \
  TOK(kRPAREN, ")")                                                            \
  TOK(kLBRACK, "[")                                                            \
  TOK(kRBRACK, "]")                                                            \
  TOK(kLBRACE, "{")                                                            \
  TOK(kRBRACE, "}")                                                            \
  TOK(kARROW, "=>")                                                            \
  TOK(kCOLON, ":")                                                             \
  TOK(kSEMICOLON, ";")                                                         \
  TOK(kPERIOD, ".")                                                            \
  TOK(kQM_PERIOD, "?.")                                                        \
  TOK(kINCR, "++")                                                             \
  TOK(kDECR, "--")                                                             \
                                                                               \
  /* Assignment operators.                            */                       \
  /* Please update IsAssignmentOperator() if you make */                       \
  /* any changes to this block.                       */                       \
  TOK(kASSIGN, "=")                                                            \
  TOK(kASSIGN_OR, "|=")                                                        \
  TOK(kASSIGN_XOR, "^=")                                                       \
  TOK(kASSIGN_AND, "&=")                                                       \
  TOK(kASSIGN_SHL, "<<=")                                                      \
  TOK(kASSIGN_SHR, ">>=")                                                      \
  TOK(kASSIGN_USHR, ">>>=")                                                    \
  TOK(kASSIGN_ADD, "+=")                                                       \
  TOK(kASSIGN_SUB, "-=")                                                       \
  TOK(kASSIGN_MUL, "*=")                                                       \
  TOK(kASSIGN_TRUNCDIV, "~/=")                                                 \
  TOK(kASSIGN_DIV, "/=")                                                       \
  TOK(kASSIGN_MOD, "%=")                                                       \
  /* Avoid trigraph ??= below. */                                              \
  TOK(kASSIGN_COND, "?\?=")                                                    \
                                                                               \
  TOK(kCASCADE, "..")                                                          \
                                                                               \
  TOK(kCOMMA, ",")                                                             \
  TOK(kOR, "||")                                                               \
  TOK(kAND, "&&")                                                              \
  TOK(kBIT_OR, "|")                                                            \
  TOK(kBIT_XOR, "^")                                                           \
  TOK(kBIT_AND, "&")                                                           \
  TOK(kBIT_NOT, "~")                                                           \
                                                                               \
  /* Bit-counting. */                                                          \
  TOK(kPOPCNT, "@popcnt")                                                      \
  TOK(kCTZ, "@ctz")                                                            \
                                                                               \
  /* Shift operators. */                                                       \
  TOK(kSHL, "<<")                                                              \
  TOK(kSHR, ">>")                                                              \
  TOK(kUSHR, ">>>")                                                            \
                                                                               \
  /* Additive operators. */                                                    \
  TOK(kADD, "+")                                                               \
  TOK(kSUB, "-")                                                               \
                                                                               \
  /* Multiplicative operators */                                               \
  TOK(kMUL, "*")                                                               \
  TOK(kDIV, "/")                                                               \
  TOK(kTRUNCDIV, "~/")                                                         \
  TOK(kMOD, "%")                                                               \
                                                                               \
  TOK(kNOT, "!")                                                               \
  TOK(kCONDITIONAL, "?")                                                       \
  TOK(kIFnullptr, "??")                                                        \
                                                                               \
  /* Equality operators.                             */                        \
  /* Please update IsEqualityOperator() if you make  */                        \
  /* any changes to this block.                      */                        \
  TOK(kEQ, "==")                                                               \
  TOK(kNE, "!=")                                                               \
  TOK(kEQ_STRICT, "===")                                                       \
  TOK(kNE_STRICT, "!==")                                                       \
                                                                               \
  /* Relational operators.                             */                      \
  /* Please update IsRelationalOperator() if you make  */                      \
  /* any changes to this block.                        */                      \
  TOK(kLT, "<")                                                                \
  TOK(kGT, ">")                                                                \
  TOK(kLTE, "<=")                                                              \
  TOK(kGTE, ">=")                                                              \
                                                                               \
  /* Type test and cast operators. */                                          \
  TOK(kIS, "is")                                                               \
  /* Internal token for !(expr is Type) negative type test operator */         \
  TOK(kISNOT, "")                                                              \
  TOK(kAS, "as")                                                               \
                                                                               \
  TOK(kINDEX, "[]")                                                            \
  TOK(kASSIGN_INDEX, "[]=")                                                    \
  TOK(kNEGATE, "unary-")                                                       \
                                                                               \
  TOK(kGET, "get")                                                             \
  TOK(kSET, "set")                                                             \
                                                                               \
  TOK(kIDENT, "")                                                              \
  TOK(kSTRING, "")                                                             \
  TOK(kINTEGER, "")                                                            \
  TOK(kDOUBLE, "")                                                             \
                                                                               \
  TOK(kINTERPOL_VAR, "$")                                                      \
  TOK(kINTERPOL_START, "${")                                                   \
  TOK(kINTERPOL_END, "}")                                                      \
                                                                               \
  TOK(kAT, "@")                                                                \
  TOK(kHASH, "#")                                                              \
                                                                               \
  TOK(kNEWLINE, "\n")                                                          \
  TOK(kWHITESP, "")                                                            \
  TOK(kERROR, "")                                                              \
  TOK(kILLEGAL, "")                                                            \
                                                                               \
  /* Support for Dart scripts. */                                              \
  TOK(kSCRIPTTAG, "#!")                                                        \
                                                                               \
  /* Support for optimized code */                                             \
  TOK(kREM, "rem")                                                             \
  TOK(kABS, "abs")                                                             \
  TOK(kSQRT, "sqrt")                                                           \
  TOK(kMIN, "min")                                                             \
  TOK(kMAX, "max")                                                             \
  TOK(kRECIPROCAL, "reciprocal")                                               \
  TOK(kRECIPROCAL_SQRT, "reciprocal-sqrt")                                     \
  TOK(kSQUARE, "square")                                                       \
  TOK(kTRUNCATE, "truncate")                                                   \
  TOK(kFLOOR, "floor")                                                         \
  TOK(kCEILING, "ceiling")

class String;

class Token {
 public:
#define T(t, s) t,
  enum Kind { DART_TOKEN_LIST(T) kNumTokens };
#undef T

  static bool IsCommutativeOp(Kind op) {
    switch (op) {
      case Token::kMUL:
        FALL_THROUGH;
      case Token::kADD:
        FALL_THROUGH;
      case Token::kBIT_AND:
        FALL_THROUGH;
      case Token::kBIT_OR:
        FALL_THROUGH;
      case Token::kBIT_XOR:
        return true;
      default:
        return false;
    }
  }

  static bool IsAssignmentOperator(Kind tok) {
    return kASSIGN <= tok && tok <= kASSIGN_COND;
  }

  static bool IsRelationalOperator(Kind tok) {
    return kLT <= tok && tok <= kGTE;
  }

  static bool IsEqualityOperator(Kind tok) {
    return kEQ <= tok && tok <= kNE_STRICT;
  }

  static bool IsStrictEqualityOperator(Kind tok) {
    return (tok == kEQ_STRICT) || (tok == kNE_STRICT);
  }

  static bool IsTypeTestOperator(Kind tok) {
    return (tok == kIS) || (tok == kISNOT);
  }

  static bool IsTypeCastOperator(Kind tok) { return tok == kAS; }

  static bool IsIndexOperator(Kind tok) {
    return tok == kINDEX || tok == kASSIGN_INDEX;
  }

  static const char* Name(Kind tok) {
    ASSERT(tok < kNumTokens);
    return name_[tok];
  }

  static const char* Str(Kind tok) {
    ASSERT(tok < kNumTokens);
    return tok_str_[tok];
  }

  static bool FromStr(const char* str, Kind* out) {
    ASSERT(str != nullptr && out != nullptr);
#define TOK_CASE(t, s)                                                         \
  if (strcmp(str, tok_str_[(t)]) == 0) {                                       \
    *out = (t);                                                                \
    return true;                                                               \
  }
    DART_TOKEN_LIST(TOK_CASE)
#undef TOK_CASE
    return false;
  }

  static bool CanBeOverloaded(Kind tok) {
    ASSERT(tok < kNumTokens);
    return IsRelationalOperator(tok) || (tok == kEQ) ||
           (tok >= kADD && tok <= kMOD) ||      // Arithmetic operations.
           (tok >= kBIT_OR && tok <= kUSHR) ||  // Bit operations.
           (tok == kINDEX) || (tok == kASSIGN_INDEX);
  }

  static bool NeedsLiteralToken(Kind tok) {
    ASSERT(tok < kNumTokens);
    return ((tok == Token::kINTEGER) || (tok == Token::kSTRING) ||
            (tok == Token::kINTERPOL_VAR) || (tok == Token::kERROR) ||
            (tok == Token::kDOUBLE));
  }

  static bool IsBinaryOperator(Token::Kind token);
  static bool IsUnaryOperator(Token::Kind token);

  static bool IsBinaryArithmeticOperator(Token::Kind token);
  static bool IsUnaryArithmeticOperator(Token::Kind token);

  static bool IsBinaryBitwiseOperator(Token::Kind token);

  // For a comparison operation return an operation for the negated comparison:
  // !(a (op) b) === a (op') b
  static Token::Kind NegateComparison(Token::Kind op) {
    switch (op) {
      case Token::kEQ:
        return Token::kNE;
      case Token::kNE:
        return Token::kEQ;
      case Token::kLT:
        return Token::kGTE;
      case Token::kGT:
        return Token::kLTE;
      case Token::kLTE:
        return Token::kGT;
      case Token::kGTE:
        return Token::kLT;
      case Token::kEQ_STRICT:
        return Token::kNE_STRICT;
      case Token::kNE_STRICT:
        return Token::kEQ_STRICT;
      case Token::kIS:
        return Token::kISNOT;
      case Token::kISNOT:
        return Token::kIS;
      default:
        UNREACHABLE();
        return Token::kILLEGAL;
    }
  }

  // For a comparison operation return an operation for the equivalent flipped
  // comparison: a (op) b === b (op') a.
  static Token::Kind FlipComparison(Token::Kind op) {
    switch (op) {
      case Token::kEQ:
        return Token::kEQ;
      case Token::kNE:
        return Token::kNE;
      case Token::kLT:
        return Token::kGT;
      case Token::kGT:
        return Token::kLT;
      case Token::kLTE:
        return Token::kGTE;
      case Token::kGTE:
        return Token::kLTE;
      case Token::kEQ_STRICT:
        return Token::kEQ_STRICT;
      case Token::kNE_STRICT:
        return Token::kNE_STRICT;
      default:
        UNREACHABLE();
        return Token::kILLEGAL;
    }
  }

 private:
  static const char* const name_[];
  static const char* const tok_str_[];
};

}  // namespace dart

#endif  // RUNTIME_VM_TOKEN_H_
