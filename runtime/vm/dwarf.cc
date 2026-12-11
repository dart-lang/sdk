// Copyright (c) 2017, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#include "vm/dwarf.h"

#include "vm/code_comments.h"
#include "vm/code_descriptors.h"
#include "vm/debug_info_stream.h"
#include "vm/elf.h"
#include "vm/image_snapshot.h"
#include "vm/object_store.h"
#include "vm/version.h"

namespace dart {

#if defined(DART_PRECOMPILER)

DEFINE_FLAG(bool,
            resolve_dwarf_paths,
            false,
            "Resolve script URIs to absolute or relative file paths in DWARF");

DEFINE_FLAG(charp,
            write_code_comments_as_synthetic_source_to,
            nullptr,
            "Print comments associated with instructions into the given file");

class InliningNode : public ZoneObject {
 public:
  InliningNode(const Function& function,
               const DebugInfoPosition& position,
               int32_t start_pc_offset)
      : function(function),
        position(position),
        start_pc_offset(start_pc_offset),
        end_pc_offset(-1),
        children_head(nullptr),
        children_tail(nullptr),
        children_next(nullptr) {
    ASSERT(!function.IsNull());
    DEBUG_ASSERT(function.IsNotTemporaryScopedHandle());
  }

  void AppendChild(InliningNode* child) {
    if (children_tail == nullptr) {
      children_head = children_tail = child;
    } else {
      children_tail->children_next = child;
      children_tail = child;
    }
  }

  const Function& function;
  DebugInfoPosition position;
  int32_t start_pc_offset;
  int32_t end_pc_offset;
  InliningNode* children_head;
  InliningNode* children_tail;
  InliningNode* children_next;
};

static const char* GetRootLibraryName(Zone* zone) {
  const auto& root_library = Library::Handle(
      zone, IsolateGroup::Current()->object_store()->root_library());
  const auto& root_uri = String::Handle(zone, root_library.url());
  return root_uri.ToCString();
}

Dwarf::Dwarf(Zone* zone,
             const Trie<const char>* deobfuscation_trie,
             const char* compilation_unit_name)
    : zone_(zone),
      compilation_unit_name_(compilation_unit_name != nullptr
                                 ? compilation_unit_name
                                 : GetRootLibraryName(zone)),
      deobfuscation_trie_(deobfuscation_trie),
      codes_(zone, 1024),
      code_to_label_(zone),
      functions_(zone, 1024),
      function_to_index_(zone),
      scripts_(zone, 1024),
      script_to_index_(zone),
      compilation_units_(zone, 16),
      function_labels_(zone, 1024) {}

static void VisitCodeFunctions(Zone* zone,
                               const Code& code,
                               std::function<void(const Function&)> visitor) {
  Function& function = Function::Handle(zone);
  if (code.IsFunctionCode() && !code.IsUnknownDartCode()) {
    function = code.function();
    visitor(function);
  }
  const Array& inline_functions =
      Array::Handle(zone, code.inlined_id_to_function());
  if (!inline_functions.IsNull()) {
    for (intptr_t i = 0; i < inline_functions.Length(); i++) {
      function ^= inline_functions.At(i);
      visitor(function);
    }
  }
}

void Dwarf::AddCode(const Code& orig_code, intptr_t label) {
  ASSERT(!orig_code.IsNull());
  ASSERT(label > 0);

  if (auto const old_pair = code_to_label_.Lookup(&orig_code)) {
    // Dwarf objects can be shared, so we may get the same information for a
    // given code object in different calls. In DEBUG mode, make sure the
    // information is the same before returning.
    ASSERT_EQUAL(label, old_pair->value);
    return;
  }

  // Generate an appropriately zoned ZoneHandle for storing.
  const auto& code = Code::ZoneHandle(zone_, orig_code.ptr());
  codes_.Add(&code);
  // Currently assumes the name has the same lifetime as the Zone of the
  // Dwarf object (which is currently true).  Otherwise, need to copy.
  code_to_label_.Insert({&code, label});

  VisitCodeFunctions(zone_, code,
                     [&](const Function& func) { AddFunction(func); });
}

intptr_t Dwarf::AddFunction(const Function& function) {
  RELEASE_ASSERT(!function.IsNull());
  FunctionIndexPair* pair = function_to_index_.Lookup(&function);
  if (pair != nullptr) {
    return pair->index_;
  }
  intptr_t index = functions_.length();
  const Function& zone_func = Function::ZoneHandle(zone_, function.ptr());
  function_to_index_.Insert(FunctionIndexPair(&zone_func, index));
  functions_.Add(&zone_func);
  const Script& script = Script::Handle(zone_, function.script());
  AddScript(script);
  return index;
}

intptr_t Dwarf::AddScript(const Script& script) {
  RELEASE_ASSERT(!script.IsNull());
  ScriptIndexPair* pair = script_to_index_.Lookup(&script);
  if (pair != nullptr) {
    return pair->index_;
  }
  // DWARF file numbers start from 1.
  intptr_t index = scripts_.length() + 1;
  const Script& zone_script = Script::ZoneHandle(zone_, script.ptr());
  script_to_index_.Insert(ScriptIndexPair(&zone_script, index));
  scripts_.Add(&zone_script);
  return index;
}

intptr_t Dwarf::LookupFunction(const Function& function) {
  RELEASE_ASSERT(!function.IsNull());
  FunctionIndexPair* pair = function_to_index_.Lookup(&function);
  if (pair == nullptr) {
    FATAL("Function detected too late during DWARF generation: %s",
          function.ToCString());
  }
  return pair->index_;
}

intptr_t Dwarf::LookupScript(const Script& script) {
  RELEASE_ASSERT(!script.IsNull());
  ScriptIndexPair* pair = script_to_index_.Lookup(&script);
  if (pair == nullptr) {
    FATAL("Script detected too late during DWARF generation: %s",
          script.ToCString());
  }
  return pair->index_;
}

void Dwarf::WriteAbbreviations(DwarfWriteStream* stream) {
  ASSERT(write_stage_ == WriteStage::kNone);

  // Reset labels bound by any previous writer pass sharing this Dwarf instance.
  debug_abbrev_start_ = {};
  debug_line_start_ = {};
  abstract_line_program_label_ = {};
  debug_info_start_ = {};
  function_labels_.Clear();
  for (intptr_t i = 0; i < compilation_units_.length(); i++) {
    compilation_units_[i]->line_program_label = {};
    compilation_units_[i]->debug_info_label = {};
  }

  debug_abbrev_start_ = stream->BindLabel();

  // Dwarf data mostly takes the form of a tree, whose nodes are called
  // DIEs. Each DIE begins with an abbreviation code, and the abbreviation
  // describes the attributes of that DIE and their representation.

  stream->uleb128(kCompilationUnit);     // Abbrev code.
  stream->uleb128(DW_TAG_compile_unit);  // Type.
  stream->u1(DW_CHILDREN_yes);
  stream->uleb128(DW_AT_name);  // Start of attributes.
  stream->uleb128(DW_FORM_string);
  stream->uleb128(DW_AT_producer);
  stream->uleb128(DW_FORM_string);
  stream->uleb128(DW_AT_comp_dir);
  stream->uleb128(DW_FORM_string);
  stream->uleb128(DW_AT_low_pc);
  stream->uleb128(DW_FORM_addr);
  stream->uleb128(DW_AT_high_pc);
  stream->uleb128(DW_FORM_addr);
  stream->uleb128(DW_AT_stmt_list);
  stream->uleb128(DW_FORM_sec_offset);
  stream->uleb128(0);
  stream->uleb128(0);  // End of attributes.

  stream->uleb128(kAbstractCompilationUnit);  // Abbrev code.
  stream->uleb128(DW_TAG_compile_unit);       // Type.
  stream->u1(DW_CHILDREN_yes);
  stream->uleb128(DW_AT_name);  // Start of attributes.
  stream->uleb128(DW_FORM_string);
  stream->uleb128(DW_AT_producer);
  stream->uleb128(DW_FORM_string);
  stream->uleb128(DW_AT_comp_dir);
  stream->uleb128(DW_FORM_string);
  stream->uleb128(DW_AT_stmt_list);
  stream->uleb128(DW_FORM_sec_offset);
  stream->uleb128(0);
  stream->uleb128(0);  // End of attributes.

  stream->uleb128(kAbstractFunction);  // Abbrev code.
  stream->uleb128(DW_TAG_subprogram);  // Type.
  stream->u1(DW_CHILDREN_no);
  stream->uleb128(DW_AT_name);  // Start of attributes.
  stream->uleb128(DW_FORM_string);
  stream->uleb128(DW_AT_decl_file);
  stream->uleb128(DW_FORM_udata);
  stream->uleb128(DW_AT_decl_line);
  stream->uleb128(DW_FORM_udata);
  stream->uleb128(DW_AT_decl_column);
  stream->uleb128(DW_FORM_udata);
  stream->uleb128(DW_AT_inline);
  stream->uleb128(DW_FORM_udata);
  stream->uleb128(0);
  stream->uleb128(0);  // End of attributes.

  stream->uleb128(kConcreteFunction);  // Abbrev code.
  stream->uleb128(DW_TAG_subprogram);  // Type.
  stream->u1(DW_CHILDREN_yes);
  stream->uleb128(DW_AT_abstract_origin);  // Start of attributes.
  stream->uleb128(DW_FORM_ref_addr);
  stream->uleb128(DW_AT_low_pc);
  stream->uleb128(DW_FORM_addr);
  stream->uleb128(DW_AT_high_pc);
  stream->uleb128(DW_FORM_addr);
  stream->uleb128(DW_AT_artificial);
  stream->uleb128(DW_FORM_flag);
  stream->uleb128(0);
  stream->uleb128(0);  // End of attributes.

  stream->uleb128(kInlinedFunction);           // Abbrev code.
  stream->uleb128(DW_TAG_inlined_subroutine);  // Type.
  stream->u1(DW_CHILDREN_yes);
  stream->uleb128(DW_AT_abstract_origin);  // Start of attributes.
  stream->uleb128(DW_FORM_ref_addr);
  stream->uleb128(DW_AT_low_pc);
  stream->uleb128(DW_FORM_addr);
  stream->uleb128(DW_AT_high_pc);
  stream->uleb128(DW_FORM_addr);
  stream->uleb128(DW_AT_call_file);
  stream->uleb128(DW_FORM_udata);
  stream->uleb128(DW_AT_call_line);
  stream->uleb128(DW_FORM_udata);
  stream->uleb128(DW_AT_call_column);
  stream->uleb128(DW_FORM_udata);
  stream->uleb128(DW_AT_artificial);
  stream->uleb128(DW_FORM_flag);
  stream->uleb128(0);
  stream->uleb128(0);  // End of attributes.

  stream->uleb128(0);  // End of abbreviations.
  write_stage_ = WriteStage::kAbbreviations;
}

void Dwarf::BuildCompilationUnits() {
  if (!compilation_units_.is_empty()) {
    return;
  }

  if (codes_.is_empty()) {
    auto const isolate_instructions_label =
        ImageWriter::SectionLabel(ImageWriter::ProgramSection::Text);
    auto* cu = new (zone_) CompilationUnit(zone_, /*start_code_index=*/0,
                                           {isolate_instructions_label, 0});
    cu->end_code_index = 0;
    cu->high = {isolate_instructions_label, 0};
    compilation_units_.Add(cu);
    return;
  }

  auto finish_unit = [&](CompilationUnit* cu, intptr_t end_index) {
    ASSERT(cu->start_code_index < end_index);
    const Code& last_code = *codes_[end_index - 1];
    cu->end_code_index = end_index;
    const intptr_t high_label = code_to_label_.LookupValue(&last_code);
    ASSERT(high_label > 0);
    cu->high = {high_label, static_cast<intptr_t>(last_code.Size())};
    compilation_units_.Add(cu);
  };

  auto start_unit = [&](intptr_t start_index) {
    const intptr_t low_label = code_to_label_.LookupValue(codes_[start_index]);
    ASSERT(low_label > 0);
    return new (zone_) CompilationUnit(zone_, start_index, {low_label, 0});
  };

  Script& script = Script::Handle(zone_);
  CompilationUnit* cu = start_unit(0);
  intptr_t concrete_count = 0;
  for (intptr_t i = 0; i < codes_.length(); i++) {
    const Code& code = *codes_[i];
    if (code.IsFunctionCode() && !code.IsUnknownDartCode()) {
      if (concrete_count >= kMaxConcreteFunctionsPerCompilationUnit) {
        finish_unit(cu, i);
        cu = start_unit(i);
        concrete_count = 0;
      }
      concrete_count++;
    }
    VisitCodeFunctions(zone_, code, [&](const Function& func) {
      script = func.script();
      cu->AddScript(LookupScript(script));
    });
  }
  finish_unit(cu, codes_.length());
}

void Dwarf::WriteDebugInfo(DwarfWriteStream* stream) {
  ASSERT(write_stage_ == WriteStage::kLineNumberProgram);
  ASSERT(!compilation_units_.is_empty());

  const char* producer = zone_->PrintToString("Dart %s\n", Version::String());
  debug_info_start_ = stream->BindLabel();

  if (!functions_.is_empty()) {
    // Emit all abstract subprogram DIEs once in a dedicated compilation unit
    // without address ranges, referenced across CUs via DW_FORM_ref_addr.
    stream->WritePrefixedLength("cu_abstract", [&]() {
      stream->u2(4);  // DWARF version 4
      // debug_abbrev_offset
      stream->SectionOffset(debug_abbrev_start_, debug_abbrev_start_);
      stream->u1(compiler::target::kWordSize);  // address_size

      stream->uleb128(kAbstractCompilationUnit);
      stream->string(compilation_unit_name_);  // DW_AT_name
      stream->string(producer);                // DW_AT_producer
      stream->string("");                      // DW_AT_comp_dir
      // DW_AT_stmt_list (offset into .debug_line).
      stream->SectionOffset(debug_line_start_, abstract_line_program_label_);

      WriteAbstractFunctions(stream);

      stream->uleb128(0);  // End of children.
    });
  }

  for (intptr_t cu_index = 0; cu_index < compilation_units_.length();
       cu_index++) {
    CompilationUnit* cu = compilation_units_[cu_index];
    cu->debug_info_label = stream->BindLabel();
    const char* prefix = OS::SCreate(zone_, "cu%" Pd, cu_index);

    // 7.5.1.1 Compilation Unit Header
    stream->WritePrefixedLength(prefix, [&]() {
      stream->u2(4);  // DWARF version 4
      // debug_abbrev_offset
      stream->SectionOffset(debug_abbrev_start_, debug_abbrev_start_);
      stream->u1(compiler::target::kWordSize);  // address_size

      // Compilation Unit DIE. Attributes must be written in the same order they
      // were declared in WriteAbbreviations.
      stream->uleb128(kCompilationUnit);
      stream->string(compilation_unit_name_);  // DW_AT_name
      stream->string(producer);                // DW_AT_producer
      stream->string("");                      // DW_AT_comp_dir

      // DW_AT_low_pc and DW_AT_high_pc.
      stream->OffsetFromSymbol(cu->low.label, cu->low.offset);
      stream->OffsetFromSymbol(cu->high.label, cu->high.offset);

      // DW_AT_stmt_list (offset into .debug_line).
      stream->SectionOffset(debug_line_start_, cu->line_program_label);

      WriteConcreteFunctions(stream, *cu);

      stream->uleb128(0);  // End of children.
    });
  }
  write_stage_ = WriteStage::kDebugInfo;
}

void Dwarf::WriteAddressRanges(DwarfWriteStream* stream) {
  ASSERT(write_stage_ == WriteStage::kDebugInfo);
  ASSERT(!compilation_units_.is_empty());

  for (intptr_t cu_index = 0; cu_index < compilation_units_.length();
       cu_index++) {
    const CompilationUnit* cu = compilation_units_[cu_index];
    const char* prefix = OS::SCreate(zone_, "aranges%" Pd, cu_index);
    stream->WritePrefixedLength(prefix, [&]() {
      // Per DWARF v4 section 7.20, .debug_aranges header version is 2.
      stream->u2(2);
      stream->SectionOffset(debug_info_start_, cu->debug_info_label);
      stream->u1(compiler::target::kWordSize);  // address_size
      stream->u1(0);                            // segment_size

      // Pad the 12-byte header so tuples are aligned to 2 * address_size.
      stream->u4(0);

      if (cu->start_code_index < cu->end_code_index) {
        // Address range tuple: (start_address, length).
        stream->OffsetFromSymbol(cu->low.label, cu->low.offset);
        stream->SymbolDistance(cu->low.label, cu->low.offset, cu->high.label,
                               cu->high.offset);
      }

      // Terminating (0, 0) tuple.
      stream->addr(0);
      stream->addr(0);
    });
  }
  write_stage_ = WriteStage::kNone;
}

void Dwarf::WriteAbstractFunctions(DwarfWriteStream* stream) {
  Script& script = Script::Handle(zone_);
  String& name = String::Handle(zone_);
  for (intptr_t i = 0; i < functions_.length(); i++) {
    const Function& function = *(functions_[i]);
    name = function.QualifiedUserVisibleName();
    script = function.script();
    const intptr_t file = LookupScript(script);
    intptr_t line = 0;
    intptr_t column = 0;
    script.GetTokenLocation(function.token_pos(), &line, &column);

    auto const name_cstr =
        ImageWriter::Deobfuscate(zone_, deobfuscation_trie_, name.ToCString());

    function_labels_.Add(stream->BindLabel());
    stream->uleb128(kAbstractFunction);
    stream->string(name_cstr);        // DW_AT_name
    stream->uleb128(file);            // DW_AT_decl_file
    stream->uleb128(line);            // DW_AT_decl_line
    stream->uleb128(column);          // DW_AT_decl_column
    stream->uleb128(DW_INL_inlined);  // DW_AT_inline
  }
}

void Dwarf::WriteConcreteFunctions(DwarfWriteStream* stream,
                                   const CompilationUnit& cu) {
  Function& function = Function::Handle(zone_);
  Script& script = Script::Handle(zone_);
  for (intptr_t i = cu.start_code_index; i < cu.end_code_index; i++) {
    const Code& code = *(codes_[i]);
    RELEASE_ASSERT(!code.IsNull());
    if (!code.IsFunctionCode() || code.IsUnknownDartCode()) {
      continue;
    }

    function = code.function();
    intptr_t function_index = LookupFunction(function);
    script = function.script();
    intptr_t label = code_to_label_.LookupValue(&code);
    ASSERT(label > 0);

    stream->uleb128(kConcreteFunction);
    // DW_AT_abstract_origin
    stream->SectionOffset(debug_info_start_, function_labels_[function_index]);

    // DW_AT_low_pc
    stream->OffsetFromSymbol(label, 0);
    // DW_AT_high_pc
    stream->OffsetFromSymbol(label, code.Size());
    // DW_AT_artificial
    stream->u1(function.is_visible() ? 0 : 1);

    InliningNode* node = ExpandInliningTree(code);
    if (node != nullptr) {
      for (InliningNode* child = node->children_head; child != nullptr;
           child = child->children_next) {
        WriteInliningNode(stream, cu, child, label, script);
      }
    }

    stream->uleb128(0);  // End of children.
  }
}

// Our state machine encodes position metadata such that we don't know the
// end pc for an inlined function until it is popped, but DWARF DIEs encode
// it where the function is pushed. We expand the state transitions into
// an in-memory tree to do the conversion.
InliningNode* Dwarf::ExpandInliningTree(const Code& code) {
  const CodeSourceMap& map =
      CodeSourceMap::Handle(zone_, code.code_source_map());
  if (map.IsNull()) {
    return nullptr;
  }
  const Array& functions = Array::Handle(zone_, code.inlined_id_to_function());
  const Function& root_function = Function::ZoneHandle(zone_, code.function());
  if (root_function.IsNull()) {
    FATAL("Wherefore art thou functionless code, %s?\n", code.ToCString());
  }

  GrowableArray<InliningNode*> node_stack(zone_, 4);
  GrowableArray<DebugInfoPosition> token_positions(zone_, 4);

  NoSafepointScope no_safepoint;
  ReadStream stream(map.Data(), map.Length());

  int32_t current_pc_offset = 0;
  bool function_entry_position_was_emitted = false;
  // When kAdvancePC 0 was emitted at the function entry, nudge PC offset 0 to
  // 1 (matching DebugInfo::WriteLineNumberProgramForCode) without shifting
  // subsequent offsets past code.Size().
  auto adjusted_pc_offset = [&]() {
    return (current_pc_offset == 0 && function_entry_position_was_emitted &&
            code.Size() > 0)
               ? 1
               : current_pc_offset;
  };
  token_positions.Add(kNoDebugInfoPositionInfo);
  InliningNode* root_node =
      new (zone_) InliningNode(root_function, token_positions.Last(), 0);
  root_node->end_pc_offset = code.Size();
  node_stack.Add(root_node);

  while (stream.PendingBytes() > 0) {
    int32_t arg1;
    int32_t arg2 = -1;
    const uint8_t opcode = CodeSourceMapOps::Read(&stream, &arg1, &arg2);
    switch (opcode) {
      case CodeSourceMapOps::kChangePosition: {
        DebugInfoPosition& pos = token_positions[token_positions.length() - 1];
        pos.ChangePosition(arg1, arg2);
        break;
      }
      case CodeSourceMapOps::kAdvancePC: {
        current_pc_offset += arg1;
        if (arg1 == 0) {
          ASSERT(current_pc_offset == 0);
          ASSERT(!function_entry_position_was_emitted);
          function_entry_position_was_emitted = true;
        }
        break;
      }
      case CodeSourceMapOps::kPushFunction: {
        const Function& child_func =
            Function::ZoneHandle(zone_, Function::RawCast(functions.At(arg1)));
        InliningNode* child_node = new (zone_) InliningNode(
            child_func, token_positions.Last(), adjusted_pc_offset());
        node_stack.Last()->AppendChild(child_node);
        node_stack.Add(child_node);
        token_positions.Add(kNoDebugInfoPositionInfo);
        break;
      }
      case CodeSourceMapOps::kPopFunction: {
        // We never pop the root function.
        ASSERT(node_stack.length() > 1);
        ASSERT(token_positions.length() > 1);
        node_stack.Last()->end_pc_offset = adjusted_pc_offset();
        node_stack.RemoveLast();
        token_positions.RemoveLast();
        break;
      }
      case CodeSourceMapOps::kNullCheck: {
        break;
      }
      default:
        UNREACHABLE();
    }
  }

  while (node_stack.length() > 1) {
    node_stack.Last()->end_pc_offset = adjusted_pc_offset();
    node_stack.RemoveLast();
    token_positions.RemoveLast();
  }
  ASSERT(node_stack[0] == root_node);
  return root_node;
}

void Dwarf::WriteInliningNode(DwarfWriteStream* stream,
                              const CompilationUnit& cu,
                              InliningNode* node,
                              intptr_t root_label,
                              const Script& parent_script) {
  ASSERT(root_label > 0);
  const intptr_t file = cu.LocalFileIndex(LookupScript(parent_script));
  intptr_t function_index = LookupFunction(node->function);
  const Script& script = Script::Handle(zone_, node->function.script());

  stream->uleb128(kInlinedFunction);
  // DW_AT_abstract_origin
  stream->SectionOffset(debug_info_start_, function_labels_[function_index]);

  // DW_AT_low_pc
  stream->OffsetFromSymbol(root_label, node->start_pc_offset);
  // DW_AT_high_pc
  stream->OffsetFromSymbol(root_label, node->end_pc_offset);
  // DW_AT_call_file
  stream->uleb128(file);

  // DW_AT_call_line
  stream->uleb128(node->position.line());
  // DW_AT_call_column
  stream->uleb128(node->position.column());
  // DW_AT_artificial
  stream->u1(node->function.is_visible() ? 0 : 1);

  for (InliningNode* child = node->children_head; child != nullptr;
       child = child->children_next) {
    WriteInliningNode(stream, cu, child, root_label, script);
  }

  stream->uleb128(0);  // End of children.
}

// Helper class for tracking state of DWARF registers and emitting
// line number program commands to set these registers to the right
// state.
class DwarfLineNumberProgramWriter : public DebugInfoLineNumberProgramWriter {
 public:
  DwarfLineNumberProgramWriter(Zone* zone,
                               Dwarf* dwarf,
                               DwarfWriteStream* stream,
                               const Dwarf::CompilationUnit& cu)
      : DebugInfoLineNumberProgramWriter(zone),
        dwarf_(ASSERT_NOTNULL(dwarf)),
        stream_(stream),
        cu_(cu) {}

  intptr_t LookupCodeLabel(const Code& code) override {
    return dwarf_->LookupCodeLabel(code);
  }

  intptr_t LookupScript(const Script& script) override {
    return cu_.LocalFileIndex(dwarf_->LookupScript(script));
  }

  void EmitRow(intptr_t file,
               intptr_t line,
               intptr_t column,
               intptr_t label,
               intptr_t pc_offset) override {
    if (AddRow(file, line, column, label, pc_offset)) {
      // Address register must be updated from 0 before emitting an LNP row
      // (dartbug.com/41756).
      stream_->u1(Dwarf::DW_LNS_copy);
    }
  }

  // Associates the given file, line, and column information for the instruction
  // at the pc_offset into the instructions payload of the Code object with the
  // symbol asm_name. Returns whether any changes were made to the stream.
  DART_WARN_UNUSED_RESULT bool AddRow(intptr_t file,
                                      intptr_t line,
                                      intptr_t column,
                                      intptr_t label,
                                      intptr_t pc_offset) {
    ASSERT_EQUAL(end_sequence_, false);
    bool source_info_changed = (label_ == 0);
    // Note that files are 1-indexed.
    ASSERT(file >= 1);
    if (file != file_) {
      stream_->u1(Dwarf::DW_LNS_set_file);
      stream_->uleb128(file);
      file_ = file;
      source_info_changed = true;
    }
    ASSERT(line >= DebugInfoPosition::kNoLine);
    if (line != line_) {
      stream_->u1(Dwarf::DW_LNS_advance_line);
      stream_->sleb128(line - line_);
      line_ = line;
      source_info_changed = true;
    }
    ASSERT(column >= DebugInfoPosition::kNoColumn);
    if (column != column_) {
      stream_->u1(Dwarf::DW_LNS_set_column);
      stream_->uleb128(column);
      column_ = column;
      source_info_changed = true;
    }
    // If the file, line, and column information match that for the previous
    // AddRow call, no change is made to the stream. This is because all
    // addresses between two line number program rows inherit the source
    // information from the first.
    if (source_info_changed) {
      SetCurrentPosition(label, pc_offset);
    }
    return source_info_changed;
  }

  void MarkEnd() {
    ASSERT_EQUAL(end_sequence_, false);
    // End of contiguous machine code.
    stream_->u1(0);  // This is an extended opcode
    stream_->u1(1);  // that is 1 byte long
    stream_->u1(Dwarf::DW_LNE_end_sequence);
    end_sequence_ = true;
  }

  void MarkEnd(intptr_t label, intptr_t pc_offset) {
    ASSERT_EQUAL(end_sequence_, false);
    SetCurrentPosition(label, pc_offset);
    MarkEnd();
  }

 private:
  void SetCurrentPosition(intptr_t label, intptr_t pc_offset) {
    // Each LNP row is either in a different function from the previous row
    // or is at an increasing PC offset into the same function.
    ASSERT(label > 0);
    ASSERT(pc_offset >= 0);
    ASSERT(label_ != label || pc_offset > pc_offset_);
    if (label_ != label) {
      // Set the address register to the given offset into the new code payload.
      auto const instr_size = 1 + compiler::target::kWordSize;
      stream_->u1(0);           // This is an extended opcode
      stream_->u1(instr_size);  // that is 5 or 9 bytes long
      stream_->u1(Dwarf::DW_LNE_set_address);
      stream_->OffsetFromSymbol(label, pc_offset);
    } else {
      // Change the address register by the difference in the two offsets.
      stream_->u1(Dwarf::DW_LNS_advance_pc);
      stream_->uleb128(pc_offset - pc_offset_);
    }
    label_ = label;
    pc_offset_ = pc_offset;
  }

  Dwarf* const dwarf_;
  DwarfWriteStream* const stream_;
  const Dwarf::CompilationUnit& cu_;
  // The initial values for the line number program state machine registers
  // according to the DWARF standard.
  intptr_t pc_offset_ = 0;
  intptr_t file_ = 1;
  intptr_t line_ = 1;
  intptr_t column_ = 0;
  bool end_sequence_ = false;

  // Other info not stored in the state machine registers.
  intptr_t label_ = 0;
};

bool Dwarf::WriteCodeCommentsFile() {
  auto file_open = Dart::file_open_callback();
  auto file_write = Dart::file_write_callback();
  auto file_close = Dart::file_close_callback();
  if ((file_open == nullptr) || (file_write == nullptr) ||
      (file_close == nullptr)) {
    OS::PrintErr("warning: Could not access file callbacks.");
    return false;
  }
  const char* filename = FLAG_write_code_comments_as_synthetic_source_to;
  void* comments_file = file_open(filename, /*write=*/true);
  if (comments_file == nullptr) {
    OS::PrintErr("warning: Failed to write code comments source: %s\n",
                 filename);
    return false;
  }
  TextBuffer buffer(128 * KB);
  for (intptr_t i = 0; i < codes_.length(); i++) {
    auto& comments = codes_[i]->comments();
    for (intptr_t j = 0, len = comments.Length(); j < len; j++) {
      buffer.AddString(comments.CommentAt(j));
      buffer.AddChar('\n');
    }
  }
  file_write(buffer.buffer(), buffer.length(), comments_file);
  file_close(comments_file);
  return true;
}

void Dwarf::WriteSyntheticLineNumberProgram(
    DebugInfoLineNumberProgramWriter* writer,
    const CompilationUnit& cu,
    intptr_t comments_file_index,
    intptr_t* current_line) {
  for (intptr_t i = cu.start_code_index; i < cu.end_code_index; i++) {
    const Code& code = *(codes_[i]);
    auto const label = code_to_label_.LookupValue(&code);
    ASSERT(label > 0);

    auto& comments = code.comments();
    for (intptr_t j = 0, len = comments.Length(); j < len;) {
      const intptr_t current_pc_offset = comments.PCOffsetAt(j);
      while (j < len && current_pc_offset == comments.PCOffsetAt(j)) {
        (*current_line)++;
        j++;
      }
      writer->EmitRow(comments_file_index, *current_line - 1,
                      DebugInfoPosition::kNoColumn, label, current_pc_offset);
    }
  }
}

void Dwarf::WriteLineNumberProgram(DwarfWriteStream* stream) {
  ASSERT(write_stage_ == WriteStage::kAbbreviations);
  // 6.2.4 The Line Number Program Header (DWARF v4)
  BuildCompilationUnits();

  // Resolve script URIs once since scripts can be referenced by multiple CUs.
  GrowableArray<const char*> resolved_script_uris(zone_, scripts_.length());
  for (intptr_t i = 0; i < scripts_.length(); i++) {
    resolved_script_uris.Add(
        DebugInfo::ResolveScriptUri(zone_, *scripts_[i], deobfuscation_trie_));
  }

  // Lines in DWARF are 1-indexed.
  intptr_t current_comment_line = 1;
  const bool emit_code_comments =
      FLAG_write_code_comments_as_synthetic_source_to != nullptr &&
      WriteCodeCommentsFile();

  debug_line_start_ = stream->BindLabel();

  auto write_file_entry = [&](const char* uri) {
    stream->string(uri);  // NOLINT
    stream->uleb128(0);   // Include directory index.
    stream->uleb128(0);   // File modification time.
    stream->uleb128(0);   // File length.
  };

  auto write_header = [&](const char* header_prefix,
                          std::function<void()> write_files) {
    stream->u2(4);  // 2. DWARF version 4

    // 3. header_length
    stream->WritePrefixedLength(header_prefix, [&]() {
      stream->u1(1);   // 4. minimum_instruction_length
      stream->u1(1);   // 5. maximum_operations_per_instruction
      stream->u1(1);   // 6. default_is_stmt (true for dsymutil compatibility)
      stream->u1(0);   // 7. line_base
      stream->u1(1);   // 8. line_range
      stream->u1(13);  // 9. opcode_base (12 standard opcodes in DWARF v4)

      // 10. standard_opcode_lengths
      stream->u1(0);  // DW_LNS_copy, 0 operands
      stream->u1(1);  // DW_LNS_advance_pc, 1 operands
      stream->u1(1);  // DW_LNS_advance_line, 1 operands
      stream->u1(1);  // DW_LNS_set_file, 1 operands
      stream->u1(1);  // DW_LNS_set_column, 1 operands
      stream->u1(0);  // DW_LNS_negate_stmt, 0 operands
      stream->u1(0);  // DW_LNS_set_basic_block, 0 operands
      stream->u1(0);  // DW_LNS_const_add_pc, 0 operands
      stream->u1(1);  // DW_LNS_fixed_advance_pc, 1 operands
      stream->u1(0);  // DW_LNS_set_prolog_end, 0 operands
      stream->u1(0);  // DW_LNS_set_epilogue_begin, 0 operands
      stream->u1(1);  // DW_LNS_set_isa, 1 operands

      // 11. include_directories (sequence of path names)
      // We don't emit any because we use full paths below.
      stream->u1(0);

      // 12. file_names (sequence of file entries)
      write_files();
      stream->u1(0);  // End of file names.
    });
  };

  if (!functions_.is_empty()) {
    // File table for the abstract-only CU so DW_AT_decl_file indices on
    // abstract subprogram DIEs resolve to valid file entries.
    abstract_line_program_label_ = stream->BindLabel();
    stream->WritePrefixedLength("line_abstract", [&]() {
      write_header("lineheader_abstract", [&]() {
        for (intptr_t i = 0; i < resolved_script_uris.length(); i++) {
          write_file_entry(resolved_script_uris[i]);
        }
      });
    });
  }

  for (intptr_t cu_index = 0; cu_index < compilation_units_.length();
       cu_index++) {
    CompilationUnit* cu = compilation_units_[cu_index];
    cu->line_program_label = stream->BindLabel();
    const char* line_prefix = OS::SCreate(zone_, "line%" Pd, cu_index);
    const char* header_prefix = OS::SCreate(zone_, "lineheader%" Pd, cu_index);

    // 1. unit_length. This encoding implies 32-bit DWARF.
    stream->WritePrefixedLength(line_prefix, [&]() {
      write_header(header_prefix, [&]() {
        for (intptr_t i = 0; i < cu->scripts.length(); i++) {
          write_file_entry(resolved_script_uris[cu->scripts[i]]);
        }
        if (emit_code_comments) {
          write_file_entry(FLAG_write_code_comments_as_synthetic_source_to);
        }
      });

      // 6.2.5 The Line Number Program
      DwarfLineNumberProgramWriter lnp_writer(zone_, this, stream, *cu);
      if (emit_code_comments) {
        WriteSyntheticLineNumberProgram(
            &lnp_writer, *cu, cu->scripts.length() + 1, &current_comment_line);
      } else {
        for (intptr_t i = cu->start_code_index; i < cu->end_code_index; i++) {
          DebugInfo::WriteLineNumberProgramForCode(zone_, *codes_[i],
                                                   &lnp_writer);
        }
      }

      // Advance pc to end of the compilation unit if not already there.
      if (cu->start_code_index < cu->end_code_index) {
        lnp_writer.MarkEnd(cu->high.label, cu->high.offset);
      } else {
        lnp_writer.MarkEnd();
      }
    });
  }
  write_stage_ = WriteStage::kLineNumberProgram;
}

#if !defined(TARGET_ARCH_IA32)
void Dwarf::WriteCallFrameInformationRecords(
    DebugInfoStream* stream,
    GrowableArray<FrameDescriptionEntry>& fdes) {
  ASSERT(!fdes.is_empty());

#if defined(TARGET_ARCH_X64)
  // The x86_64 psABI defines the DWARF register numbers, which differ from
  // the registers' usual encoding within instructions.
  const intptr_t DWARF_RA = 16;  // No corresponding register.
  const intptr_t DWARF_FP = 6;   // RBP
#else
  const intptr_t DWARF_RA = ConcreteRegister(LINK_REGISTER);
  const intptr_t DWARF_FP = FP;
#endif

  // Multiplier which will be used to scale operands of DW_CFA_offset and
  // DW_CFA_val_offset.
  const intptr_t kDataAlignment = -compiler::target::kWordSize;

  // Used to calculate offset to CIE in FDEs.
  const intptr_t cie_start = stream->Position();
  stream->WritePrefixedLength([&] {
    stream->u4(0);  // CIE
    stream->u1(1);  // Version (must be 1 or 3)
    // Augmentation String
    stream->string("zR");             // NOLINT
    stream->uleb128(1);               // Code alignment (must be 1).
    stream->sleb128(kDataAlignment);  // Data alignment
    stream->u1(DWARF_RA);             // Return address register
    stream->uleb128(1);               // Augmentation size
    stream->u1(DW_EH_PE_pcrel | DW_EH_PE_sdata4);  // FDE encoding.
    // CFA is caller's SP (FP+kCallerSpSlotFromFp*kWordSize)
    stream->u1(Dwarf::DW_CFA_def_cfa);
    stream->uleb128(DWARF_FP);
    stream->uleb128(kCallerSpSlotFromFp * compiler::target::kWordSize);
    // Record size must be a multiple of pointer size (DW_CFA_nop padding).
    stream->Align(compiler::target::kWordSize);
  });

  // Emit rule defining that |reg| value is stored at CFA+offset.
  const auto cfa_offset = [&](intptr_t reg, intptr_t offset) {
    const intptr_t scaled_offset = offset / kDataAlignment;
    RELEASE_ASSERT(scaled_offset >= 0);
    stream->u1(Dwarf::DW_CFA_offset | reg);
    stream->uleb128(scaled_offset);
  };

  // Emit an FDE covering each .text section.
  for (auto& fde : fdes) {
#if defined(DART_TARGET_OS_WINDOWS) && defined(TARGET_ARCH_IS_64_BIT)
    if (fde.label == 0) {
      // Unwinding instructions sections doesn't have label, doesn't dwarf
      continue;
    }
#endif
    ASSERT(fde.label != 0);  // Needed for relocations.
    fde.record_offset = stream->Position();
    stream->WritePrefixedLength([&]() {
      // Offset to CIE. Note that unlike pcrel this offset is encoded
      // backwards: it will be subtracted from the current position.
      stream->u4(stream->Position() - cie_start);
      // Start address as a PC relative reference.
      stream->RelativeSymbolOffset(fde.label, kInt32Size);
      stream->u4(fde.size);  // Size.
      stream->u1(0);         // Augmentation Data length.

      // Caller FP at FP+kSavedCallerPcSlotFromFp*kWordSize,
      // where FP is CFA - kCallerSpSlotFromFp*kWordSize.
      COMPILE_ASSERT((kSavedCallerFpSlotFromFp - kCallerSpSlotFromFp) <= 0);
      cfa_offset(DWARF_FP, (kSavedCallerFpSlotFromFp - kCallerSpSlotFromFp) *
                               compiler::target::kWordSize);

      // Caller LR at FP+kSavedCallerPcSlotFromFp*kWordSize,
      // where FP is CFA - kCallerSpSlotFromFp*kWordSize
      COMPILE_ASSERT((kSavedCallerPcSlotFromFp - kCallerSpSlotFromFp) <= 0);
      cfa_offset(DWARF_RA, (kSavedCallerPcSlotFromFp - kCallerSpSlotFromFp) *
                               compiler::target::kWordSize);
      // Record size must be a multiple of pointer size (DW_CFA_nop padding).
      stream->Align(compiler::target::kWordSize);
    });
  }

  stream->u4(0);  // end of section (FDE with zero length)
}
#endif

#endif  // DART_PRECOMPILER

}  // namespace dart
