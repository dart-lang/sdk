// Copyright (c) 2012, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#include "vm/class_table.h"

#include <memory>

#include "platform/atomic.h"
#include "vm/flags.h"
#include "vm/growable_array.h"
#include "vm/heap/heap.h"
#include "vm/object.h"
#include "vm/object_graph.h"
#include "vm/raw_object.h"
#include "vm/visitor.h"

namespace dart {

DEFINE_FLAG(bool, print_class_table, false, "Print initial class table.");

ClassTable::ClassTable(ClassTableAllocator* allocator)
    : allocator_(allocator),
      classes_(allocator),
      top_level_classes_(allocator) {
  classes_.SetNumCidsAndCapacity(kNumPredefinedCids, kInitialCapacity);
  UpdateCachedAllocationTracingStateTablePointer();
}

ClassTable::~ClassTable() {
#if !defined(PRODUCT) || defined(FORCE_INCLUDE_SAMPLING_HEAP_PROFILER) ||      \
    !defined(DART_PRECOMPILED_RUNTIME)

#if !defined(DART_PRECOMPILED_RUNTIME)
  classid_t** bases_table = bases();
  classid_t** interfaces_table = interfaces();
#endif  // !defined(DART_PRECOMPILED_RUNTIME)
  for (intptr_t i = 1; i < classes_.num_cids(); i++) {
#if !defined(DART_PRECOMPILED_RUNTIME)
    free(bases_table[i]);
    free(interfaces_table[i]);
#endif  // !defined(DART_PRECOMPILED_RUNTIME)
#if !defined(PRODUCT) || defined(FORCE_INCLUDE_SAMPLING_HEAP_PROFILER)
    const char* name = UserVisibleNameFor(i);
    if (name != nullptr) {
      free(const_cast<char*>(name));
    }
#endif  // !defined(PRODUCT) || defined(FORCE_INCLUDE_SAMPLING_HEAP_PROFILER)
  }

#endif  // !defined(PRODUCT) || defined(FORCE_INCLUDE_SAMPLING_HEAP_PROFILER) ||
        // !defined(DART_PRECOMPILED_RUNTIME)
}

void ClassTable::Register(const Class& cls) {
  auto thread = Thread::Current();
  ASSERT(thread->IsDartMutatorThread());
  ASSERT(cls.id() == kIllegalCid || cls.id() < kNumPredefinedCids);
  bool did_grow = false;
  const classid_t cid =
      cls.id() != kIllegalCid ? cls.id() : classes_.AddRow(&did_grow);
  ASSERT(!IsTopLevelCid(cid));

  const intptr_t instance_size =
      cls.is_abstract() ? 0 : Class::host_instance_size(cls.ptr());

  cls.set_id(cid);
  classes_.At<kClassIndex>(cid) = cls.ptr();
  classes_.At<kSizeIndex>(cid) = static_cast<int32_t>(instance_size);
#if !defined(PRODUCT) || defined(FORCE_INCLUDE_SAMPLING_HEAP_PROFILER)
  classes_.At<kClassNameIndex>(cid) = nullptr;
#endif  // !defined(PRODUCT) || defined(FORCE_INCLUDE_SAMPLING_HEAP_PROFILER)
  if (did_grow) {
    auto isolate_group = thread->isolate_group();
    isolate_group->set_cached_class_table_table(
        classes_.GetColumn<kClassIndex>());
#if !defined(DART_PRECOMPILED_RUNTIME)
    isolate_group->set_cached_class_table_bases(
        classes_.GetColumn<kBasesIndex>());
    isolate_group->set_cached_class_table_bases_ta(
        classes_.GetColumn<kBasesTAIndex>());
    isolate_group->set_cached_class_table_interfaces(
        classes_.GetColumn<kInterfacesIndex>());
    isolate_group->set_cached_class_table_interfaces_ta(
        classes_.GetColumn<kInterfacesTAIndex>());
#endif
    UpdateCachedAllocationTracingStateTablePointer();
  } else {
    // GCC warns that TSAN doesn't understand thread fences.
#if defined(__GNUC__) && !defined(__clang__)
#pragma GCC diagnostic ignored "-Wtsan"
#endif
    std::atomic_thread_fence(std::memory_order_release);
  }
}

void ClassTable::RegisterTopLevel(const Class& cls) {
  ASSERT(Thread::Current()->IsDartMutatorThread());
  ASSERT(cls.id() == kIllegalCid);

  bool did_grow = false;
  const intptr_t index = top_level_classes_.AddRow(&did_grow);
  cls.set_id(ClassTable::CidFromTopLevelIndex(index));
  top_level_classes_.At<kClassIndex>(index) = cls.ptr();
}

void ClassTable::AllocateIndex(intptr_t index) {
  bool did_grow = false;
  if (IsTopLevelCid(index)) {
    top_level_classes_.AllocateIndex(IndexFromTopLevelCid(index), &did_grow);
    return;
  }

  classes_.AllocateIndex(index, &did_grow);
  if (did_grow) {
    auto isolate_group = IsolateGroup::Current();
    isolate_group->set_cached_class_table_table(table());
#if !defined(DART_PRECOMPILED_RUNTIME)
    isolate_group->set_cached_class_table_bases(bases());
    isolate_group->set_cached_class_table_bases_ta(bases_ta());
    isolate_group->set_cached_class_table_interfaces(interfaces());
    isolate_group->set_cached_class_table_interfaces_ta(interfaces_ta());
#endif
    UpdateCachedAllocationTracingStateTablePointer();
  }
}

void ClassTable::UnregisterTopLevel(intptr_t cid) {
  ASSERT(IsTopLevelCid(cid));
  const intptr_t tlc_index = IndexFromTopLevelCid(cid);
  top_level_classes_.At<kClassIndex>(tlc_index) = nullptr;
}

void ClassTable::Remap(intptr_t* old_to_new_cid) {
  ASSERT(Thread::Current()->OwnsSafepoint());
  classes_.Remap(old_to_new_cid);
#if !defined(DART_PRECOMPILED_RUNTIME)
  for (intptr_t i = 1; i < classes_.num_cids(); i++) {
    classid_t* bases = classes_.At<kBasesIndex>(i);
    if (bases != nullptr) {
      const intptr_t length = bases[kBasesLengthIndex];
      for (intptr_t j = kBasesFirstElementIndex;
           j < kBasesFirstElementIndex + length; j++) {
        bases[j] = static_cast<classid_t>(old_to_new_cid[bases[j]]);
      }
    }
    classid_t* interfaces = classes_.At<kInterfacesIndex>(i);
    if (interfaces != nullptr) {
      const intptr_t length = interfaces[kInterfacesLengthIndex];
      for (intptr_t j = kInterfacesFirstElementIndex;
           j < kInterfacesFirstElementIndex + length; j++) {
        interfaces[j] = static_cast<classid_t>(old_to_new_cid[interfaces[j]]);
      }
    }
  }
#endif  // !defined(DART_PRECOMPILED_RUNTIME)
}

void ClassTable::VisitObjectPointers(ObjectPointerVisitor* visitor) {
  ASSERT(visitor != nullptr);
  visitor->set_gc_root_type("class table");

  const auto visit = [&](ObjectPtr* table, intptr_t num_cids) {
    if (num_cids == 0) {
      return;
    }
    ObjectPtr* from = &table[0];
    ObjectPtr* to = &table[num_cids - 1];
    visitor->VisitPointers(from, to);
  };

  visit(classes_.GetColumn<kClassIndex>(), classes_.num_cids());
#if !defined(DART_PRECOMPILED_RUNTIME)
  visit(classes_.GetColumn<kBasesTAIndex>(), classes_.num_cids());
  visit(classes_.GetColumn<kInterfacesTAIndex>(), classes_.num_cids());
#endif
  visit(top_level_classes_.GetColumn<kClassIndex>(),
        top_level_classes_.num_cids());
  visitor->clear_gc_root_type();
}

void ClassTable::CopySizesFromClassObjects() {
  ASSERT(kIllegalCid == 0);
  for (intptr_t i = 1; i < classes_.num_cids(); i++) {
    UpdateClassSize(i, classes_.At<kClassIndex>(i));
  }
}

void ClassTable::SetAt(intptr_t cid, ClassPtr raw_cls) {
  if (IsTopLevelCid(cid)) {
    top_level_classes_.At<kClassIndex>(IndexFromTopLevelCid(cid)) = raw_cls;
    return;
  }

  // This is called by snapshot reader and class finalizer.
  UpdateClassSize(cid, raw_cls);
  classes_.At<kClassIndex>(cid) = raw_cls;
}

void ClassTable::UpdateClassSize(intptr_t cid, ClassPtr raw_cls) {
  ASSERT(IsolateGroup::Current()->program_lock()->IsCurrentThreadWriter());
  ASSERT(!IsTopLevelCid(cid));  // "top-level" classes don't get instantiated
  const intptr_t size =
      raw_cls == nullptr ? 0 : Class::host_instance_size(raw_cls);
  classes_.At<kSizeIndex>(cid) = static_cast<int32_t>(size);
}

#if !defined(DART_PRECOMPILED_RUNTIME)
classid_t* ClassTable::GetBases(intptr_t cid) const {
  ASSERT(IsValidIndex(cid));
  ASSERT(cid != kIllegalCid);
  if (IsTopLevelCid(cid)) {
    UNREACHABLE();
  }
  return classes_.LoadAt<kBasesIndex>(cid);
}

void ClassTable::SetBases(intptr_t cid, classid_t* bases) {
  ASSERT(IsValidIndex(cid));
  ASSERT(cid != kIllegalCid);
  if (IsTopLevelCid(cid)) {
    UNREACHABLE();
  }
  classid_t* old_bases =
      classes_.LoadAt<kBasesIndex>(cid, std::memory_order_relaxed);
  if (old_bases != bases) {
    classes_.StoreAt<kBasesIndex>(cid, bases);
    allocator_->Free(old_bases);
  }
}

ArrayPtr ClassTable::GetBasesTA(intptr_t cid) const {
  ASSERT(IsValidIndex(cid));
  ASSERT(cid != kIllegalCid);
  if (IsTopLevelCid(cid)) {
    UNREACHABLE();
  }
  ArrayPtr bases_ta = classes_.LoadAt<kBasesTAIndex>(cid);
  return bases_ta == nullptr ? Array::null() : bases_ta;
}

void ClassTable::SetBasesTA(intptr_t cid, const Array& bases_ta) {
  ASSERT(IsValidIndex(cid));
  ASSERT(cid != kIllegalCid);
  if (IsTopLevelCid(cid)) {
    UNREACHABLE();
  }
  classes_.StoreAt<kBasesTAIndex>(cid, bases_ta.ptr());
}

classid_t* ClassTable::GetInterfaces(intptr_t cid) const {
  ASSERT(IsValidIndex(cid));
  ASSERT(cid != kIllegalCid);
  if (IsTopLevelCid(cid)) {
    UNREACHABLE();
  }
  return classes_.LoadAt<kInterfacesIndex>(cid);
}

void ClassTable::SetInterfaces(intptr_t cid, classid_t* interfaces) {
  ASSERT(IsValidIndex(cid));
  ASSERT(cid != kIllegalCid);
  if (IsTopLevelCid(cid)) {
    UNREACHABLE();
  }
  classid_t* old_interfaces =
      classes_.LoadAt<kInterfacesIndex>(cid, std::memory_order_relaxed);
  if (old_interfaces != interfaces) {
    classes_.StoreAt<kInterfacesIndex>(cid, interfaces);
    allocator_->Free(old_interfaces);
  }
}

ArrayPtr ClassTable::GetInterfacesTA(intptr_t cid) const {
  ASSERT(IsValidIndex(cid));
  ASSERT(cid != kIllegalCid);
  if (IsTopLevelCid(cid)) {
    UNREACHABLE();
  }
  ArrayPtr interfaces_ta = classes_.LoadAt<kInterfacesTAIndex>(cid);
  return interfaces_ta == nullptr ? Array::null() : interfaces_ta;
}

void ClassTable::SetInterfacesTA(intptr_t cid, const Array& interfaces_ta) {
  ASSERT(IsValidIndex(cid));
  ASSERT(cid != kIllegalCid);
  if (IsTopLevelCid(cid)) {
    UNREACHABLE();
  }
  classes_.StoreAt<kInterfacesTAIndex>(cid, interfaces_ta.ptr());
}

void ClassTable::ClearSuperTables() {
  for (intptr_t i = 1; i < classes_.num_cids(); i++) {
    SetBases(i, nullptr);
    SetBasesTA(i, Object::null_array());
    SetInterfaces(i, nullptr);
    SetInterfacesTA(i, Object::null_array());
  }
}

#endif  // !defined(DART_PRECOMPILED_RUNTIME)

void ClassTable::Validate() {
  Class& cls = Class::Handle();
  for (intptr_t cid = kNumPredefinedCids; cid < classes_.num_cids(); cid++) {
    // Some of the class table entries maybe nullptr as we create some
    // top level classes but do not add them to the list of anonymous
    // classes in a library if there are no top level fields or functions.
    // Since there are no references to these top level classes they are
    // not written into a full snapshot and will not be recreated when
    // we read back the full snapshot. These class slots end up with nullptr
    // entries.
    if (HasValidClassAt(cid)) {
      cls = At(cid);
      ASSERT(cls.IsClass());
#if defined(DART_PRECOMPILER)
      // Precompiler can drop classes and set their id() to kIllegalCid.
      // It still leaves them in the class table so dropped program
      // structure could still be accessed while writing debug info.
      ASSERT((cls.id() == cid) || (cls.id() == kIllegalCid));
#else
      ASSERT(cls.id() == cid);
#endif  // defined(DART_PRECOMPILER)
    }
  }
}

void ClassTable::Print() {
  Class& cls = Class::Handle();
  String& name = String::Handle();

  for (intptr_t i = 1; i < classes_.num_cids(); i++) {
    if (!HasValidClassAt(i)) {
      continue;
    }
    cls = At(i);
    if (cls.ptr() != nullptr) {
      name = cls.Name();
      OS::PrintErr("%" Pd ": %s\n", i, name.ToCString());
    }
  }
}

#if defined(DART_PRECOMPILER)
void ClassTable::PrintObjectLayout(const char* filename) {
  Class& cls = Class::Handle();
  Array& fields = Array::Handle();
  Field& field = Field::Handle();

  JSONWriter js;
  js.OpenArray();
  for (intptr_t i = ClassId::kObjectCid; i < classes_.num_cids(); i++) {
    if (!HasValidClassAt(i)) {
      continue;
    }
    cls = At(i);
    ASSERT(!cls.IsNull());
    ASSERT(cls.id() != kIllegalCid);
    ASSERT(cls.is_finalized());  // Precompiler already finalized all classes.
    ASSERT(!cls.IsTopLevel());
    js.OpenObject();
    js.PrintProperty("class", cls.UserVisibleNameCString());
    js.PrintProperty("size", cls.target_instance_size());
    js.OpenArray("fields");
    fields = cls.fields();
    if (!fields.IsNull()) {
      for (intptr_t i = 0, n = fields.Length(); i < n; ++i) {
        field ^= fields.At(i);
        js.OpenObject();
        js.PrintProperty("field", field.UserVisibleNameCString());
        if (field.is_static()) {
          js.PrintPropertyBool("static", true);
        } else {
          js.PrintProperty("offset", field.TargetOffset());
        }
        js.CloseObject();
      }
    }
    js.CloseArray();
    js.CloseObject();
  }
  js.CloseArray();

  auto file_open = Dart::file_open_callback();
  auto file_write = Dart::file_write_callback();
  auto file_close = Dart::file_close_callback();
  if ((file_open == nullptr) || (file_write == nullptr) ||
      (file_close == nullptr)) {
    OS::PrintErr("warning: Could not access file callbacks.");
    return;
  }

  void* file = file_open(filename, /*write=*/true);
  if (file == nullptr) {
    OS::PrintErr("warning: Failed to write object layout: %s\n", filename);
    return;
  }

  char* output = nullptr;
  intptr_t output_length = 0;
  js.Steal(&output, &output_length);
  file_write(output, output_length, file);
  free(output);
  file_close(file);
}
#endif  // defined(DART_PRECOMPILER)

#if !defined(PRODUCT) || defined(FORCE_INCLUDE_SAMPLING_HEAP_PROFILER)
void ClassTable::PopulateUserVisibleNames() {
  Class& cls = Class::Handle();
  for (intptr_t i = 0; i < classes_.num_cids(); ++i) {
    if (HasValidClassAt(i) && UserVisibleNameFor(i) == nullptr) {
      cls = At(i);
      cls.SetUserVisibleNameInClassTable();
    }
  }
}
#endif  // !defined(PRODUCT) || defined(FORCE_INCLUDE_SAMPLING_HEAP_PROFILER)

#if !defined(PRODUCT)

void ClassTable::PrintToJSONObject(JSONObject* object) {
  Class& cls = Class::Handle();
  object->AddProperty("type", "ClassList");
  {
    JSONArray members(object, "classes");
    for (intptr_t i = ClassId::kObjectCid; i < classes_.num_cids(); i++) {
      if (HasValidClassAt(i)) {
        cls = At(i);
        members.AddValue(cls);
      }
    }
  }
}

void ClassTable::AllocationProfilePrintJSON(JSONStream* stream, bool internal) {
  Isolate* isolate = Isolate::Current();
  ASSERT(isolate != nullptr);
  auto isolate_group = isolate->group();
  Heap* heap = isolate_group->heap();
  ASSERT(heap != nullptr);
  JSONObject obj(stream);
  obj.AddProperty("type", "AllocationProfile");
  if (isolate_group->last_allocationprofile_accumulator_reset_timestamp() !=
      0) {
    obj.AddPropertyF(
        "dateLastAccumulatorReset", "%" Pd64 "",
        isolate_group->last_allocationprofile_accumulator_reset_timestamp());
  }
  if (isolate_group->last_allocationprofile_gc_timestamp() != 0) {
    obj.AddPropertyF("dateLastServiceGC", "%" Pd64 "",
                     isolate_group->last_allocationprofile_gc_timestamp());
  }

  if (internal) {
    JSONObject heaps(&obj, "_heaps");
    {
      heap->PrintToJSONObject(Heap::kNew, &heaps);
    }
    {
      heap->PrintToJSONObject(Heap::kOld, &heaps);
    }
  }

  {
    JSONObject memory(&obj, "memoryUsage");
    {
      heap->PrintMemoryUsageJSON(&memory);
    }
  }

  Thread* thread = Thread::Current();
  CountObjectsVisitor visitor(thread, NumCids());
  {
    HeapIterationScope iter(thread);
    iter.IterateObjects(&visitor);
    isolate->group()->VisitWeakPersistentHandles(&visitor);
  }

  {
    JSONArray arr(&obj, "members");
    Class& cls = Class::Handle();
    for (intptr_t i = 3; i < classes_.num_cids(); i++) {
      if (!HasValidClassAt(i)) continue;

      cls = At(i);
      if (cls.IsNull()) continue;

      JSONObject obj(&arr);
      obj.AddProperty("type", "ClassHeapStats");
      obj.AddProperty("class", cls);
      intptr_t count = visitor.new_count_[i] + visitor.old_count_[i];
      intptr_t size = visitor.new_size_[i] + visitor.old_size_[i];
      obj.AddProperty64("instancesAccumulated", count);
      obj.AddProperty64("accumulatedSize", size);
      obj.AddProperty64("instancesCurrent", count);
      obj.AddProperty64("bytesCurrent", size);

      if (internal) {
        {
          JSONArray new_stats(&obj, "_new");
          new_stats.AddValue(visitor.new_count_[i]);
          new_stats.AddValue(visitor.new_size_[i]);
          new_stats.AddValue(visitor.new_external_size_[i]);
        }
        {
          JSONArray old_stats(&obj, "_old");
          old_stats.AddValue(visitor.old_count_[i]);
          old_stats.AddValue(visitor.old_size_[i]);
          old_stats.AddValue(visitor.old_external_size_[i]);
        }
      }
    }
  }
}
#endif  // !PRODUCT

ClassTableAllocator::ClassTableAllocator()
    : pending_freed_(new MallocGrowableArray<std::pair<void*, Deleter>>()) {}

ClassTableAllocator::~ClassTableAllocator() {
  FreePending();
  delete pending_freed_;
}

void ClassTableAllocator::Free(ClassTable* ptr) {
  if (ptr != nullptr) {
    pending_freed_->Add(std::make_pair(
        ptr, [](void* ptr) { delete static_cast<ClassTable*>(ptr); }));
  }
}

void ClassTableAllocator::Free(void* ptr) {
  if (ptr != nullptr) {
    pending_freed_->Add(std::make_pair(ptr, nullptr));
  }
}

void ClassTableAllocator::FreePending() {
  while (!pending_freed_->is_empty()) {
    auto [ptr, deleter] = pending_freed_->RemoveLast();
    if (deleter == nullptr) {
      free(ptr);
    } else {
      deleter(ptr);
    }
  }
}

}  // namespace dart
