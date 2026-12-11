// Copyright (c) 2017, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#ifndef RUNTIME_VM_DWARF_H_
#define RUNTIME_VM_DWARF_H_

#include "vm/allocation.h"
#include "vm/debug_info.h"
#include "vm/hash.h"
#include "vm/hash_map.h"
#include "vm/image_snapshot.h"
#include "vm/object.h"
#include "vm/zone.h"

namespace dart {

#ifdef DART_PRECOMPILER

class InliningNode;
class DwarfLineNumberProgramWriter;
class DebugInfoStream;
using DwarfWriteStream = DebugInfoWriteStream;

struct ScriptIndexPair {
  // Typedefs needed for the DirectChainedHashMap template.
  typedef const Script* Key;
  typedef intptr_t Value;
  typedef ScriptIndexPair Pair;

  static Key KeyOf(Pair kv) { return kv.script_; }

  static Value ValueOf(Pair kv) { return kv.index_; }

  static inline uword Hash(Key key) {
    return String::Handle(key->url()).Hash();
  }

  static inline bool IsKeyEqual(Pair pair, Key key) {
    return pair.script_->ptr() == key->ptr();
  }

  ScriptIndexPair(const Script* s, intptr_t index) : script_(s), index_(index) {
    ASSERT(!s->IsNull());
    DEBUG_ASSERT(s->IsNotTemporaryScopedHandle());
  }

  ScriptIndexPair() : script_(nullptr), index_(-1) {}

  void Print() const;

  const Script* script_;
  intptr_t index_;
};

typedef DirectChainedHashMap<ScriptIndexPair> ScriptIndexMap;

struct FunctionIndexPair {
  // Typedefs needed for the DirectChainedHashMap template.
  typedef const Function* Key;
  typedef intptr_t Value;
  typedef FunctionIndexPair Pair;

  static Key KeyOf(Pair kv) { return kv.function_; }

  static Value ValueOf(Pair kv) { return kv.index_; }

  static inline uword Hash(Key key) { return key->token_pos().Hash(); }

  static inline bool IsKeyEqual(Pair pair, Key key) {
    return pair.function_->ptr() == key->ptr();
  }

  FunctionIndexPair(const Function* f, intptr_t index)
      : function_(f), index_(index) {
    ASSERT(!f->IsNull());
    DEBUG_ASSERT(f->IsNotTemporaryScopedHandle());
  }

  FunctionIndexPair() : function_(nullptr), index_(-1) {}

  void Print() const;

  const Function* function_;
  intptr_t index_;
};

typedef DirectChainedHashMap<FunctionIndexPair> FunctionIndexMap;

// Assumes T has a copy constructor and is CopyAssignable.
template <typename T>
struct DwarfCodeKeyValueTrait {
  // Typedefs needed for the DirectChainedHashMap template.
  typedef const Code* Key;
  typedef T Value;

  struct Pair {
    Pair(const Code* c, const T v) : code(c), value(v) {
      ASSERT(c != nullptr);
      ASSERT(!c->IsNull());
      DEBUG_ASSERT(c->IsNotTemporaryScopedHandle());
    }
    Pair() : code(nullptr), value{} {}

    // Don't implicitly delete copy and copy assignment constructors.
    Pair(const Pair& other) = default;
    Pair& operator=(const Pair& other) = default;

    const Code* code;
    T value;
  };

  static Key KeyOf(Pair kv) { return kv.code; }

  static Value ValueOf(Pair kv) { return kv.value; }

  static inline uword Hash(Key key) {
    // Instructions are always allocated in old space, so they don't move.
    return Utils::WordHash(key->PayloadStart());
  }

  static inline bool IsKeyEqual(Pair pair, Key key) {
    // Code objects are always allocated in old space, so they don't move.
    return pair.code->ptr() == key->ptr();
  }
};

template <typename T>
using DwarfCodeMap = DirectChainedHashMap<DwarfCodeKeyValueTrait<T>>;

class Dwarf : public ZoneObject {
 public:
  // The compilation unit name is used as the DW_AT_name for the
  // Dart program's compilation unit. If nullptr, then the name of
  // the root library is used instead.
  Dwarf(Zone* zone,
        const Trie<const char>* deobfuscation_trie,
        const char* compilation_unit_name = nullptr);

  const GrowableArray<const Code*>& codes() const { return codes_; }
  const GrowableArray<const Function*>& functions() const { return functions_; }
  const GrowableArray<const Script*>& scripts() const { return scripts_; }
  const Trie<const char>* deobfuscation_trie() const {
    return deobfuscation_trie_;
  }

  // Stores the code object for later creating the line number program.
  void AddCode(const Code& code, intptr_t label);

  intptr_t AddFunction(const Function& function);
  intptr_t AddScript(const Script& script);
  intptr_t LookupFunction(const Function& function);
  intptr_t LookupScript(const Script& script);
  intptr_t LookupCodeLabel(const Code& code) const {
    return code_to_label_.LookupValue(&code);
  }

  // Sections must be written in the order:
  // WriteAbbreviations, WriteLineNumberProgram, WriteDebugInfo,
  // WriteAddressRanges.
  void WriteAbbreviations(DwarfWriteStream* stream);
  void WriteLineNumberProgram(DwarfWriteStream* stream);
  void WriteDebugInfo(DwarfWriteStream* stream);
  void WriteAddressRanges(DwarfWriteStream* stream);

#if !defined(TARGET_ARCH_IA32)
  static constexpr uint8_t DW_EH_PE_udata4 = 0x03;
  static constexpr uint8_t DW_EH_PE_sdata4 = 0x0b;
  static constexpr uint8_t DW_EH_PE_pcrel = 0x10;
  static constexpr uint8_t DW_EH_PE_datarel = 0x30;

  // A frame description entry (used in the call frame information records)
  // needs two pieces of information from the SharedObjectWriter:
  struct FrameDescriptionEntry {
    // * The starting address (here, represented by the label of the symbol
    //   corresponding to the starting address).
    intptr_t label;
    // * The size of the memory space to cover from the starting address.
    intptr_t size;
    // * Populated by WriteCallFrameInformationRecords with the stream offset
    //   of the emitted FDE record.
    intptr_t record_offset = -1;
  };

  // Only used for non-assembly outputs; the AssemblyImageWriter inserts
  // appropriate CFI directives directly into the generated assembly.
  static void WriteCallFrameInformationRecords(
      DebugInfoStream* stream,
      GrowableArray<FrameDescriptionEntry>& fdes);
#endif

 private:
  friend class DwarfLineNumberProgramWriter;

  static constexpr intptr_t DW_TAG_compile_unit = 0x11;
  static constexpr intptr_t DW_TAG_inlined_subroutine = 0x1d;
  static constexpr intptr_t DW_TAG_subprogram = 0x2e;

  static constexpr intptr_t DW_CHILDREN_no = 0x0;
  static constexpr intptr_t DW_CHILDREN_yes = 0x1;

  static constexpr intptr_t DW_AT_sibling = 0x1;
  static constexpr intptr_t DW_AT_name = 0x3;
  static constexpr intptr_t DW_AT_stmt_list = 0x10;
  static constexpr intptr_t DW_AT_low_pc = 0x11;
  static constexpr intptr_t DW_AT_high_pc = 0x12;
  static constexpr intptr_t DW_AT_comp_dir = 0x1b;
  static constexpr intptr_t DW_AT_inline = 0x20;
  static constexpr intptr_t DW_AT_producer = 0x25;
  static constexpr intptr_t DW_AT_abstract_origin = 0x31;
  static constexpr intptr_t DW_AT_artificial = 0x34;
  static constexpr intptr_t DW_AT_decl_column = 0x39;
  static constexpr intptr_t DW_AT_decl_file = 0x3a;
  static constexpr intptr_t DW_AT_decl_line = 0x3b;
  static constexpr intptr_t DW_AT_call_column = 0x57;
  static constexpr intptr_t DW_AT_call_file = 0x58;
  static constexpr intptr_t DW_AT_call_line = 0x59;

  static constexpr intptr_t DW_FORM_addr = 0x01;
  static constexpr intptr_t DW_FORM_string = 0x08;
  static constexpr intptr_t DW_FORM_flag = 0x0c;
  static constexpr intptr_t DW_FORM_udata = 0x0f;
  static constexpr intptr_t DW_FORM_ref_addr = 0x10;
  static constexpr intptr_t DW_FORM_ref4 = 0x13;
  static constexpr intptr_t DW_FORM_ref_udata = 0x15;
  static constexpr intptr_t DW_FORM_sec_offset = 0x17;

  static constexpr intptr_t DW_INL_not_inlined = 0x0;
  static constexpr intptr_t DW_INL_inlined = 0x1;

  static constexpr intptr_t DW_LNS_copy = 0x1;
  static constexpr intptr_t DW_LNS_advance_pc = 0x2;
  static constexpr intptr_t DW_LNS_advance_line = 0x3;
  static constexpr intptr_t DW_LNS_set_file = 0x4;
  static constexpr intptr_t DW_LNS_set_column = 0x5;

  static constexpr intptr_t DW_LNE_end_sequence = 0x01;
  static constexpr intptr_t DW_LNE_set_address = 0x02;

  static constexpr intptr_t DW_CFA_offset = 0x80;
  static constexpr intptr_t DW_CFA_val_offset = 0x14;
  static constexpr intptr_t DW_CFA_def_cfa = 0x0c;

  enum {
    kCompilationUnit = 1,
    kAbstractCompilationUnit,
    kAbstractFunction,
    kConcreteFunction,
    kInlinedFunction,
  };

  struct AddrExpr {
    intptr_t label = 0;
    intptr_t offset = 0;
  };

  struct CompilationUnit : public ZoneObject {
    CompilationUnit(Zone* zone, intptr_t start_code_index, AddrExpr low)
        : start_code_index(start_code_index),
          low(low),
          scripts(zone, 16),
          script_to_local_file(zone) {}

    void AddScript(intptr_t script_index) {
      ASSERT(script_index >= 1);
      if (script_to_local_file.Lookup(script_index) == 0) {
        scripts.Add(script_index - 1);
        script_to_local_file.Insert(script_index, scripts.length());
      }
    }

    intptr_t LocalFileIndex(intptr_t script_index) const {
      const intptr_t local_file = script_to_local_file.Lookup(script_index);
      ASSERT(local_file >= 1);
      return local_file;
    }

    const intptr_t start_code_index;
    intptr_t end_code_index = 0;
    const AddrExpr low;
    AddrExpr high;
    // 0-based indices into Dwarf::scripts_ referenced by this CU.
    GrowableArray<intptr_t> scripts;
    // Maps 1-based script index to 1-based local file index.
    IntMap<intptr_t> script_to_local_file;
    DwarfWriteStream::Label line_program_label;
    DwarfWriteStream::Label debug_info_label;
  };

  // Maximum number of concrete functions per compilation unit. Keeping CUs
  // small bounds linear DIE scans inside tools like perf/libdw.
  static constexpr intptr_t kMaxConcreteFunctionsPerCompilationUnit = 64;

  void BuildCompilationUnits();
  void WriteAbstractFunctions(DwarfWriteStream* stream);
  void WriteConcreteFunctions(DwarfWriteStream* stream,
                              const CompilationUnit& cu);
  InliningNode* ExpandInliningTree(const Code& code);
  void WriteInliningNode(DwarfWriteStream* stream,
                         const CompilationUnit& cu,
                         InliningNode* node,
                         intptr_t root_label,
                         const Script& parent_script);

  bool WriteCodeCommentsFile();
  void WriteSyntheticLineNumberProgram(DebugInfoLineNumberProgramWriter* writer,
                                       const CompilationUnit& cu,
                                       intptr_t comments_file_index,
                                       intptr_t* current_line);

  enum class WriteStage {
    kNone,
    kAbbreviations,
    kLineNumberProgram,
    kDebugInfo,
  };

  Zone* const zone_;
  const char* const compilation_unit_name_;
  const Trie<const char>* const deobfuscation_trie_;
  GrowableArray<const Code*> codes_;
  DwarfCodeMap<intptr_t> code_to_label_;
  GrowableArray<const Function*> functions_;
  FunctionIndexMap function_to_index_;
  GrowableArray<const Script*> scripts_;
  ScriptIndexMap script_to_index_;
  GrowableArray<CompilationUnit*> compilation_units_;
  GrowableArray<DwarfWriteStream::Label> function_labels_;
  DwarfWriteStream::Label debug_abbrev_start_;
  DwarfWriteStream::Label debug_line_start_;
  DwarfWriteStream::Label abstract_line_program_label_;
  DwarfWriteStream::Label debug_info_start_;
  WriteStage write_stage_ = WriteStage::kNone;
};

#endif  // DART_PRECOMPILER

}  // namespace dart

#endif  // RUNTIME_VM_DWARF_H_
