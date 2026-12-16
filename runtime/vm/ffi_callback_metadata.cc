// Copyright (c) 2023, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#include "vm/ffi_callback_metadata.h"

#if defined(DART_HOST_OS_FUCHSIA)
#include <fidl/fuchsia.io/cpp/fidl.h>
#include <lib/fdio/directory.h>
#include <lib/fdio/io.h>
#include <zircon/process.h>
#include <zircon/status.h>
#include <zircon/syscalls.h>
#endif

#if defined(DART_TRY_REMAPPING_STUB_PAGE_FROM_FILE)
#include <errno.h>
#include <fcntl.h>
#include <sys/stat.h>
#include <unistd.h>

#include "platform/memory_sanitizer.h"
#include "platform/signal_blocker.h"
#endif

#include "vm/allocation.h"
#include "vm/compiler/assembler/disassembler.h"
#include "vm/dart_api_state.h"
#include "vm/flag_list.h"
#include "vm/object.h"
#include "vm/runtime_entry.h"
#include "vm/stub_code.h"
#include "vm/zone_text_buffer.h"

namespace dart {

#if defined(SIMULATOR_FFI) && defined(DART_INCLUDE_SIMULATOR)
extern "C" void SimulatorFfiCallbackTrampoline();
extern "C" void SimulatorFfiCallbackTrampolineEnd();

// Constants used in ffi_trampolines_*.S that can't be checked there, so
// update SimulatorFfiCallbackTrampoline in those files if any assert fails.
COMPILE_ASSERT(sizeof(CallbackContext) == 18 * sizeof(uword));
COMPILE_ASSERT(FfiCallbackMetadata::kDoRedirectedFfiCallback == 1);
#if defined(TARGET_ARCH_ARM64)
#if defined(DART_TARGET_OS_FUCHSIA)
COMPILE_ASSERT(FfiCallbackMetadata::kPageSize == 4 * KB);
COMPILE_ASSERT(FfiCallbackMetadata::NumCallbackTrampolinesPerPage() == 482);
#elif defined(DART_TARGET_OS_MACOS)
COMPILE_ASSERT(FfiCallbackMetadata::kPageSize == 16 * KB);
COMPILE_ASSERT(FfiCallbackMetadata::NumCallbackTrampolinesPerPage() == 2010);
#else
COMPILE_ASSERT(FfiCallbackMetadata::kPageSize == 64 * KB);
COMPILE_ASSERT(FfiCallbackMetadata::NumCallbackTrampolinesPerPage() == 8154);
#endif
#elif defined(TARGET_ARCH_RISCV64)
COMPILE_ASSERT(FfiCallbackMetadata::kPageSize == 4 * KB);
COMPILE_ASSERT(FfiCallbackMetadata::NumCallbackTrampolinesPerPage() == 484);
#elif defined(TARGET_ARCH_ARM)
COMPILE_ASSERT(FfiCallbackMetadata::kPageSize == 4 * KB);
COMPILE_ASSERT(FfiCallbackMetadata::NumCallbackTrampolinesPerPage() == 488);
#elif defined(TARGET_ARCH_RISCV32)
COMPILE_ASSERT(FfiCallbackMetadata::kPageSize == 4 * KB);
COMPILE_ASSERT(FfiCallbackMetadata::NumCallbackTrampolinesPerPage() == 484);
#endif
#endif  // defined(SIMULATOR_FFI)

#if defined(DART_TRY_REMAPPING_STUB_PAGE_FROM_FILE) && !defined(PRODUCT)
DEFINE_FLAG(
    charp,
    ffi_callbacks_must_remap,
    nullptr,
    "Fail instead of filling FFI callback trampoline pages by copying "
    "if they can't be mapped from the snapshot file (Linux and Android "
    "AOT only): 'procquery' finds the file using PROCMAP_QUERY with "
    "fallback to /proc/self/maps, 'procmaps' uses only /proc/self/maps.");
#endif  // defined(DART_TRY_REMAPPING_STUB_PAGE_FROM_FILE) && !defined(PRODUCT)

namespace {
uword RXAreaStart(VirtualMemory* page) {
  return page->start() + page->OffsetToExecutableAlias();
}
}  // namespace

FfiCallbackMetadata::FfiCallbackMetadata() {
#if defined(SIMULATOR_FFI) && defined(DART_INCLUDE_SIMULATOR)
  // Additional asserts for SimulatorFfiCallbackTrampoline
  // that can't be done at compile time.
  ASSERT_EQUAL(OFFSET_OF(CallbackContext, integer_arguments),
               0 * sizeof(uword));
  ASSERT_EQUAL(OFFSET_OF(CallbackContext, double_arguments), 8 * sizeof(uword));
  ASSERT_EQUAL(OFFSET_OF(CallbackContext, return_struct_pointer),
               16 * sizeof(uword));
  ASSERT_EQUAL(OFFSET_OF(CallbackContext, sp), 17 * sizeof(uword));
#endif
}

void FfiCallbackMetadata::EnsureStubPageLocked() {
  ASSERT(lock_.IsOwnedByCurrentThread());

#if defined(DART_HOST_OS_FUCHSIA)
  if (rx_vmo_ == ZX_HANDLE_INVALID) {
    int fd = -1;
    const char* path = "pkg/lib/ffi_callback_stub.bin";
    zx_status_t status =
        fdio_open3_fd(path,
                      static_cast<uint64_t>(fuchsia_io::kPermReadable |
                                            fuchsia_io::kPermExecutable),
                      &fd);
    if (status != ZX_OK) {
      FATAL("fdio_open3_fd(%s) failed: %s\n", path,
            zx_status_get_string(status));
    }
    status = fdio_get_vmo_exec(fd, &rx_vmo_);
    if (status != ZX_OK) {
      FATAL("fdio_get_vmo_exec failed %s\n", zx_status_get_string(status));
    }
    offset_of_first_trampoline_in_page_ =
        FfiCallbackMetadata::kUbsanTargetValidationPaddingSize;
  }
  return;
#endif

  if (stub_page_ != nullptr) {
    return;
  }

  ASSERT_LESS_OR_EQUAL(VirtualMemory::PageSize(), kPageSize);

  // Both compiled code and interpreted code use the same first-level
  // trampoline.
  const Code& trampoline_code = StubCode::FfiCallbackTrampoline();
  uword code_start = trampoline_code.EntryPoint();
  uword code_end = code_start + trampoline_code.Size();
#if defined(SIMULATOR_FFI) && defined(DART_INCLUDE_SIMULATOR)
  if (FLAG_use_simulator) {
    // Use the simulator's first-level trampoline instead, which
    // calls DoRedirectedFfiCallback ->
    // Simulator::DoRedirectedFfiTrampoline, which handles both
    // compiled and interpreted callbacks.
    code_start = reinterpret_cast<uword>(SimulatorFfiCallbackTrampoline);
    code_end = reinterpret_cast<uword>(SimulatorFfiCallbackTrampolineEnd);
  }
#endif
  ASSERT(code_start > 0);
  ASSERT(code_end > code_start);
  uword code_size = code_end - code_start;
  const uword page_start = code_start & ~(VirtualMemory::PageSize() - 1);
  ASSERT_LESS_OR_EQUAL((code_start - page_start) + code_size, RXMappingSize());

  // Stub page uses a tight (unaligned) bound for the end of the code area.
  // Otherwise we can read past the end of the code area when doing DuplicateRX.
  stub_page_ = VirtualMemory::ForImagePage(reinterpret_cast<void*>(page_start),
                                           code_end - page_start);

#if defined(DART_TRY_REMAPPING_STUB_PAGE_FROM_FILE) && !defined(PRODUCT)
  if (FLAG_ffi_callbacks_must_remap != nullptr) {
    if (strcmp(FLAG_ffi_callbacks_must_remap, "procmaps") == 0) {
      next_stub_page_source_ = StubPageSource::kProcMaps;
    } else if (strcmp(FLAG_ffi_callbacks_must_remap, "procquery") != 0) {
      FATAL("Unknown --ffi_callbacks_must_remap value: %s",
            FLAG_ffi_callbacks_must_remap);
    }
  }
#endif  // defined(DART_TRY_REMAPPING_STUB_PAGE_FROM_FILE) && !defined(PRODUCT)

  offset_of_first_trampoline_in_page_ =
      code_start - page_start +
      FfiCallbackMetadata::kUbsanTargetValidationPaddingSize;
}

FfiCallbackMetadata::~FfiCallbackMetadata() {
  // Unmap all the trampoline pages. 'VirtualMemory's are new-allocated.
  delete stub_page_;
  for (intptr_t i = 0; i < trampoline_pages_.length(); ++i) {
    delete trampoline_pages_[i];
  }
#if defined(DART_HOST_OS_FUCHSIA)
  zx_handle_close(rx_vmo_);
#elif defined(DART_TRY_REMAPPING_STUB_PAGE_FROM_FILE)
  if (stub_fd_ != -1) {
    Utils::Close(stub_fd_);
  }
#endif
}

void FfiCallbackMetadata::FillRuntimeFunction(VirtualMemory* page,
                                              uword index,
                                              void* function) {
  void** slot = reinterpret_cast<void**>(RXAreaStart(page) +
                                         RuntimeFunctionOffset(index));
  *slot = function;
}

FfiCallbackMetadata* FfiCallbackMetadata::Instance(Trampoline trampoline) {
  const uword start = MappingStart(trampoline);
  return *reinterpret_cast<FfiCallbackMetadata**>(
      start + RuntimeFunctionOffset(kGroupFfiCallbackMetadata));
}

VirtualMemory* FfiCallbackMetadata::AllocateTrampolinePageImpl() {
#if defined(DART_HOST_OS_FUCHSIA)
  zx_handle_t vmar = ZX_HANDLE_INVALID;
  zx_vaddr_t addr = 0;
  zx_vm_option_t align_flag = Utils::ShiftForPowerOfTwo(MappingAlignment())
                              << ZX_VM_ALIGN_BASE;
  ASSERT((ZX_VM_ALIGN_1KB <= align_flag) && (align_flag <= ZX_VM_ALIGN_4GB));
  zx_status_t status = zx_vmar_allocate(
      zx_vmar_root_self(),
      ZX_VM_CAN_MAP_SPECIFIC | ZX_VM_CAN_MAP_READ | ZX_VM_CAN_MAP_WRITE |
          ZX_VM_CAN_MAP_EXECUTE | align_flag,
      0, MappingSize(), &vmar, &addr);
  if (status != ZX_OK) {
    FATAL("zx_vmar_allocate failed: %s", zx_status_get_string(status));
  }

  zx_handle_t rw_vmo = ZX_HANDLE_INVALID;
  status = zx_vmo_create(RWMappingSize(), 0, &rw_vmo);
  if (status != ZX_OK) {
    FATAL("zx_vmo_create failed: %s", zx_status_get_string(status));
  }
  const char* name = "dart-ffi-callback-bss";
  zx_object_set_property(rw_vmo, ZX_PROP_NAME, name, strlen(name));

  zx_vaddr_t rx_addr = 0;
  status =
      zx_vmar_map(vmar, ZX_VM_SPECIFIC | ZX_VM_PERM_READ | ZX_VM_PERM_EXECUTE,
                  /*vmar_offset=*/0, rx_vmo_,
                  /*vmo_offset=*/0, RXMappingSize(), &rx_addr);
  if (status != ZX_OK) {
    FATAL("zx_vmar_map failed: %s", zx_status_get_string(status));
  }

  zx_vaddr_t rw_addr = 0;
  status =
      zx_vmar_map(vmar, ZX_VM_SPECIFIC | ZX_VM_PERM_READ | ZX_VM_PERM_WRITE,
                  /*vmar_offset=*/RXMappingSize(), rw_vmo,
                  /*vmo_offset=*/0, RWMappingSize(), &rw_addr);
  if (status != ZX_OK) {
    FATAL("zx_vmar_map failed: %s", zx_status_get_string(status));
  }

  zx_handle_close(rw_vmo);
  zx_handle_close(vmar);
  return VirtualMemory::Adopt(reinterpret_cast<void*>(addr), MappingSize());
#endif

#if defined(DART_HOST_OS_MACOS) && !defined(DART_PRECOMPILED_RUNTIME)
  // If we are not going to use vm_remap then we need to pass
  // is_executable=true so that pages get allocated with MAP_JIT flag or
  // using RX workarounds if necessary. Otherwise OS will kill us with a
  // codesigning violation if hardened runtime is enabled or we will simply
  // not be able to execute trampoline code.
  const bool is_executable = true;
#else
  // On other operating systems we either remap the RX stub page or flip RW->RX
  // as necessary.
  const bool is_executable = false;
#endif

  VirtualMemory* new_page = VirtualMemory::AllocateAligned(
      MappingSize(), MappingAlignment(), is_executable,
      "FfiCallbackMetadata::TrampolinePage");
  if (new_page == nullptr) {
    return nullptr;
  }

#if defined(DART_HOST_OS_MACOS) && defined(DART_PRECOMPILED_RUNTIME)
  if (!stub_page_->DuplicateRX(new_page)) {
    delete new_page;
    return nullptr;
  }
  return new_page;
#else

#if defined(DART_TRY_REMAPPING_STUB_PAGE_FROM_FILE)
  // First try from a stub-file if any.
  if (TryFindStubFile()) {
    if (MapStubBackingFileInto(new_page)) {
      return new_page;
    }

    // Mapping failed and unmapped new_page. Retry from scratch.
    return AllocateTrampolinePageImpl();
  }
#endif  // defined(DART_TRY_REMAPPING_STUB_PAGE_FROM_FILE)

  // We do not support remaping so simply fill it with code by copying the page.
  const intptr_t aligned_size =
      Utils::RoundUp(stub_page_->size(), VirtualMemory::PageSize());
  ASSERT(new_page->start() >= stub_page_->end() ||
         new_page->end() <= stub_page_->start());
  memcpy(new_page->address(), stub_page_->address(),  // NOLINT
         stub_page_->size());

  const int error =
      VirtualMemory::TryProtect(new_page->address(), aligned_size,
                                VirtualMemory::ShouldDualMapExecutablePages() ||
                                        !VirtualMemory::ExecutesGeneratedCode()
                                    ? VirtualMemory::kReadOnly
                                    : VirtualMemory::kReadExecute);
  if (error != 0) {
#if defined(DART_TRY_REMAPPING_STUB_PAGE_FROM_FILE)
    // Making anonymous memory executable can be prohibited (e.g. by SELinux
    // execmem restrictions). Try again using a slower method of quering
    // /proc/self/maps.
    if (error == EACCES) {
      next_stub_page_source_ = StubPageSource::kProcMaps;
      if (TryFindStubFile() && MapStubBackingFileInto(new_page)) {
        ASSERT(!VirtualMemory::ShouldDualMapExecutablePages());
        return new_page;
      }
    }
#endif

    const int kBufferSize = 1024;
    char error_buf[kBufferSize];
    FATAL("Failed to make FFI callback trampolines executable: %d (%s)", error,
          Utils::StrError(error, error_buf, kBufferSize));
  }
  if (VirtualMemory::ShouldDualMapExecutablePages()) {
    ASSERT(new_page->OffsetToExecutableAlias() != 0);
    VirtualMemory::Protect(
        reinterpret_cast<void*>(RXAreaStart(new_page) + RXMappingSize()),
        RWMappingSize(), VirtualMemory::kReadWrite);
  }
  return new_page;
#endif  // defined(DART_HOST_OS_MACOS) && defined(DART_PRECOMPILED_RUNTIME)
}

VirtualMemory* FfiCallbackMetadata::AllocateTrampolinePage() {
  auto new_page = AllocateTrampolinePageImpl();

#if !defined(PRODUCT) || defined(FORCE_INCLUDE_DISASSEMBLER)
  if (new_page != nullptr && FLAG_support_disassembler &&
      FLAG_disassemble_stubs) {
    DisassembleToStdout formatter;
    THR_Print("Code for duplicated stub 'FfiCallbackTrampoline' {\n");
    const uword code_start =
        RXAreaStart(new_page) + offset_of_first_trampoline_in_page_;
    Disassembler::Disassemble(code_start, code_start + kPageSize, &formatter,
                              /*comments=*/nullptr);
    THR_Print("}\n");
  }
#endif

  return new_page;
}

#if defined(DART_TRY_REMAPPING_STUB_PAGE_FROM_FILE)
// Opens the file backing |mapping|, which contains |stub_page|, and computes
// the offset of |stub_page| in it. When the AOT snapshot is mapped directly
// from an uncompressed entry inside an APK, the mapping refers to the APK.
// Returns -1 if the file is not available.
static int OpenStubBackingFile(VirtualMemory* stub_page,
                               const MemoryMapping& mapping,
                               uint64_t* out_file_offset) {
  if ((mapping.flags & MemoryMapping::kExec) == 0 || mapping.inode == 0 ||
      mapping.path == nullptr || mapping.path.get()[0] != '/') {
    return -1;
  }
  const int fd = static_cast<int>(TEMP_FAILURE_RETRY(
      open(mapping.path.get(), O_RDONLY | O_CLOEXEC | O_NONBLOCK)));
  if (fd < 0) {
    return -1;
  }
  // The file might have been replaced since it was mapped.
  struct stat st;
  if (fstat(fd, &st) != 0) {
    Utils::Close(fd);
    return -1;
  }
  // MSan only intercepts __fxstat, not fstat in glibc 2.33+.
  MSAN_UNPOISON(&st, sizeof(st));
  if (static_cast<uint64_t>(st.st_ino) != mapping.inode) {
    Utils::Close(fd);
    return -1;
  }
  *out_file_offset = mapping.offset + (stub_page->start() - mapping.start);
  return fd;
}

bool FfiCallbackMetadata::TryFindStubFile() {
  if (stub_fd_ >= 0) {
    return true;
  }

#if !defined(PRODUCT)
  const bool must_remap = FLAG_ffi_callbacks_must_remap != nullptr;
#else
  const bool must_remap = false;
#endif

  const uword address = stub_page_->start();
  switch (next_stub_page_source_) {
    case StubPageSource::kProcQuery: {
      MemoryMapping mapping;
      if (Utils::QueryProcessMemoryMapping(address, mapping)) {
        stub_fd_ = OpenStubBackingFile(stub_page_, mapping, &stub_file_offset_);
      }
      if (must_remap) {
        next_stub_page_source_ = StubPageSource::kProcMaps;
        if (stub_fd_ < 0) {
          // Retry immediately.
          return TryFindStubFile();
        }
      } else {
        next_stub_page_source_ = StubPageSource::kCopyAndProtect;
      }
      break;
    }

    case StubPageSource::kCopyAndProtect:
      break;

    case StubPageSource::kProcMaps: {
      ProcMapsIterator it;
      while (it.MoveNext()) {
        if (it.CurrentEnd() <= address) {
          continue;
        }
        if (it.CurrentStart() <= address) {
          stub_fd_ =
              OpenStubBackingFile(stub_page_, it.Current(), &stub_file_offset_);
        }
        break;
      }
      RELEASE_ASSERT(stub_fd_ >= 0 || !must_remap);
      next_stub_page_source_ = StubPageSource::kEverythingFailed;
      break;
    }

    case StubPageSource::kEverythingFailed:
      // The file found earlier could not be mapped.
      RELEASE_ASSERT(!must_remap);
      break;
  }

  return stub_fd_ >= 0;
}

bool FfiCallbackMetadata::MapStubBackingFileInto(VirtualMemory* page) {
  const intptr_t aligned_size =
      Utils::RoundUp(stub_page_->size(), VirtualMemory::PageSize());
  const bool remapped = VirtualMemory::MapFileInto(
      page->address(), aligned_size, stub_fd_, stub_file_offset_,
      VirtualMemory::kReadExecute);
  if (!remapped) {
    Utils::Close(stub_fd_);
    stub_fd_ = -1;
    delete page;
    return false;
  }
  return true;
}
#endif

void FfiCallbackMetadata::EnsureFreeListNotEmptyLocked() {
  ASSERT(lock_.IsOwnedByCurrentThread());
  EnsureStubPageLocked();

  if (free_list_head_ != nullptr) {
    return;
  }

  VirtualMemory* new_page = AllocateTrampolinePage();
  if (new_page == nullptr) {
    Exceptions::ThrowOOM();
  }
  trampoline_pages_.Add(new_page);

  // Fill in the runtime functions.
  FillRuntimeFunction(new_page, kGetFfiCallbackMetadata,
                      reinterpret_cast<void*>(DLRT_GetFfiCallbackMetadata));
#if defined(SIMULATOR_FFI) && defined(DART_INCLUDE_SIMULATOR)
  FillRuntimeFunction(new_page, kDoRedirectedFfiCallback,
                      reinterpret_cast<void*>(DoRedirectedFfiCallback));
#endif
  FillRuntimeFunction(new_page, kGroupFfiCallbackMetadata, this);

  // Add all the trampolines to the free list.
  const intptr_t trampolines_per_page = NumCallbackTrampolinesPerPage();
  MetadataEntry* metadata_entry = reinterpret_cast<MetadataEntry*>(
      RXAreaStart(new_page) + MetadataOffset());
  for (intptr_t i = 0; i < trampolines_per_page; ++i) {
    AddToFreeListLocked(&metadata_entry[i]);
  }
}

FfiCallbackMetadata::Trampoline FfiCallbackMetadata::CreateMetadataEntry(
    Isolate* target_isolate,
    IsolateGroup* target_isolate_group,
    TrampolineType trampoline_type,
    uword target_entry_point,
    PersistentHandle* function_handle,
    uint64_t context,
    MetadataEntry** list_head) {
  MutexLocker locker(&lock_);
  EnsureFreeListNotEmptyLocked();
  ASSERT(free_list_head_ != nullptr);
  MetadataEntry* entry = free_list_head_;
  free_list_head_ = entry->free_list_next_;
  if (free_list_head_ == nullptr) {
    ASSERT(free_list_tail_ == entry);
    free_list_tail_ = nullptr;
  }
  MetadataEntry* next_entry = *list_head;
  if (next_entry != nullptr) {
    ASSERT(next_entry->list_prev_ == nullptr);
    next_entry->list_prev_ = entry;
  }
  if (target_isolate != nullptr) {
    *entry = MetadataEntry(target_isolate, trampoline_type, target_entry_point,
                           function_handle, context, nullptr, next_entry);
  } else {
    ASSERT(target_isolate_group != nullptr);
    *entry =
        MetadataEntry(target_isolate_group, trampoline_type, target_entry_point,
                      function_handle, context, nullptr, next_entry);
  }
  *list_head = entry;
  return TrampolineOfMetadataEntry(entry);
}

void FfiCallbackMetadata::AddToFreeListLocked(MetadataEntry* entry) {
  ASSERT(lock_.IsOwnedByCurrentThread());
  if (free_list_tail_ == nullptr) {
    ASSERT(free_list_head_ == nullptr);
    free_list_head_ = free_list_tail_ = entry;
  } else {
    ASSERT(free_list_head_ != nullptr && free_list_tail_ != nullptr);
    ASSERT(!free_list_tail_->metadata()->IsLive());
    free_list_tail_->free_list_next_ = entry;
    free_list_tail_ = entry;
  }
  entry->metadata()->context_ = 0;
  entry->metadata()->function_handle_ = nullptr;
  entry->metadata()->target_isolate_ = nullptr;
  entry->free_list_next_ = nullptr;
}

void FfiCallbackMetadata::DeleteCallbackLocked(MetadataEntry* entry) {
  ASSERT(lock_.IsOwnedByCurrentThread());
  if (auto* const handle = entry->metadata()->function_handle()) {
    entry->metadata()->api_state()->FreePersistentHandle(handle);
  }
  if (entry->metadata()->trampoline_type_ != TrampolineType::kAsync &&
      entry->metadata()->context_ != 0) {
    ASSERT(entry->metadata()->target_isolate_ != nullptr);
    entry->metadata()->api_state()->FreePersistentHandle(
        entry->metadata()->closure_handle());
  }
  AddToFreeListLocked(entry);
}

void FfiCallbackMetadata::DeleteAllCallbacks(MetadataEntry** list_head) {
  MutexLocker locker(&lock_);
  for (MetadataEntry* entry = *list_head; entry != nullptr;) {
    MetadataEntry* next = entry->list_next();
    DeleteCallbackLocked(entry);
    entry = next;
  }
  *list_head = nullptr;
}

void FfiCallbackMetadata::DeleteCallback(Trampoline trampoline,
                                         MetadataEntry** list_head) {
  MutexLocker locker(&lock_);
  auto* entry = MetadataEntryOfTrampoline(trampoline);
  ASSERT(entry->metadata()->IsLive());
  auto* prev = entry->list_prev_;
  auto* next = entry->list_next_;
  if (prev != nullptr) {
    prev->list_next_ = next;
  } else {
    ASSERT(*list_head == entry);
    *list_head = next;
  }
  if (next != nullptr) {
    next->list_prev_ = prev;
  }
  DeleteCallbackLocked(entry);
}

bool FfiCallbackMetadata::IsInterpretedTrampolineEntryPoint(uword entry_point) {
#if defined(DART_INTERPRETED_FFI_CALLBACKS)
  return entry_point ==
         StubCode::InterpretedFfiCallbackTrampoline().EntryPoint();
#else
  return false;
#endif
}

uword FfiCallbackMetadata::GetEntryPoint(Zone* zone, const Function& function) {
#if defined(DART_INTERPRETED_FFI_CALLBACKS)
  // If the FFI callback trampoline has already been compiled, then defer to it.
  if (!function.HasCode()) {
    // In the AOT runtime, trampolines created at run time cannot be compiled.
    if (FLAG_precompiled_mode) {
      return StubCode::InterpretedFfiCallbackTrampoline().EntryPoint();
    }
    // Callbacks of closures and async callbacks have no static target.
    const auto& target = Function::Handle(zone, function.FfiCallbackTarget());
    if (!target.IsNull() && target.IsInterpreted()) {
      return StubCode::InterpretedFfiCallbackTrampoline().EntryPoint();
    }
  }
#endif
  const auto& code =
      Code::Handle(zone, FLAG_precompiled_mode ? function.CurrentCode()
                                               : function.EnsureHasCode());
  ASSERT(!code.IsNull());
  return code.EntryPoint();
}

PersistentHandle* FfiCallbackMetadata::CreatePersistentHandle(
    IsolateGroup* isolate_group,
    const Object& obj) {
  ASSERT(isolate_group != nullptr);
  auto* api_state = isolate_group->api_state();
  ASSERT(api_state != nullptr);
  auto* handle = api_state->AllocatePersistentHandle();
  handle->set_ptr(obj);
  return handle;
}

FfiCallbackMetadata::Trampoline FfiCallbackMetadata::CreateLocalFfiCallback(
    Isolate* isolate,
    IsolateGroup* isolate_group,
    Zone* zone,
    const Function& function,
    const Closure& closure,
    MetadataEntry** list_head) {
  PersistentHandle* handle = nullptr;
  if (closure.IsNull()) {
    // If the closure is null, it means the target is a static function, so is
    // baked into the trampoline and is an ordinary sync callback.
    ASSERT((isolate != nullptr && isolate_group == nullptr &&
            function.GetFfiCallbackKind() ==
                FfiCallbackKind::kIsolateLocalStaticCallback) ||
           (isolate == nullptr && isolate_group != nullptr &&
            function.GetFfiCallbackKind() ==
                FfiCallbackKind::kIsolateGroupBoundStaticCallback));
  } else {
    ASSERT((isolate != nullptr && isolate_group == nullptr &&
            function.GetFfiCallbackKind() ==
                FfiCallbackKind::kIsolateLocalClosureCallback) ||
           (isolate == nullptr && isolate_group != nullptr &&
            function.GetFfiCallbackKind() ==
                FfiCallbackKind::kIsolateGroupBoundClosureCallback));

    if (function.GetFfiCallbackKind() ==
        FfiCallbackKind::kIsolateGroupBoundClosureCallback) {
      closure.EnsureDeeplyImmutable(zone);
    }

    auto* const handle_isolate_group =
        isolate != nullptr ? isolate->group() : isolate_group;
    handle = CreatePersistentHandle(handle_isolate_group, closure);
  }
  return CreateSyncFfiCallbackImpl(isolate, isolate_group, zone, function,
                                   handle, list_head);
}

FfiCallbackMetadata::Trampoline FfiCallbackMetadata::CreateSyncFfiCallbackImpl(
    Isolate* isolate,
    IsolateGroup* isolate_group,
    Zone* zone,
    const Function& function,
    PersistentHandle* closure,
    MetadataEntry** list_head) {
  TrampolineType trampoline_type = isolate != nullptr
                                       ? TrampolineType::kSync
                                       : TrampolineType::kSyncIsolateGroupBound;

#if defined(TARGET_ARCH_IA32)
  // On ia32, store the stack delta that we need to use when returning.
  const intptr_t stack_return_delta =
      function.FfiCSignatureReturnsStruct() && CallingConventions::kUsesRet4
          ? compiler::target::kWordSize
          : 0;
  if (stack_return_delta != 0) {
    ASSERT(stack_return_delta == 4);
    trampoline_type = isolate != nullptr
                          ? TrampolineType::kSyncStackDelta4
                          : TrampolineType::kSyncIsolateGroupBoundStackDelta4;
  }
#endif

  PersistentHandle* function_handle = nullptr;
  const uword target_entry_point = GetEntryPoint(zone, function);
#if defined(DART_INTERPRETED_FFI_CALLBACKS)
  if (IsInterpretedTrampolineEntryPoint(target_entry_point)) {
    auto* const handle_isolate_group =
        isolate != nullptr ? isolate->group() : isolate_group;
    function_handle = CreatePersistentHandle(handle_isolate_group, function);
  }
#endif
  return CreateMetadataEntry(isolate, isolate_group, trampoline_type,
                             target_entry_point, function_handle,
                             reinterpret_cast<uint64_t>(closure), list_head);
}

FfiCallbackMetadata::Trampoline FfiCallbackMetadata::CreateAsyncFfiCallback(
    Isolate* isolate,
    Zone* zone,
    const Function& send_function,
    Dart_Port send_port,
    MetadataEntry** list_head) {
  ASSERT(send_function.GetFfiCallbackKind() == FfiCallbackKind::kAsyncCallback);
  IsolateGroup* const isolate_group = nullptr;
  PersistentHandle* function_handle = nullptr;
  const uword target_entry_point = GetEntryPoint(zone, send_function);
#if defined(DART_INTERPRETED_FFI_CALLBACKS)
  if (IsInterpretedTrampolineEntryPoint(target_entry_point)) {
    auto* const handle_isolate_group =
        isolate != nullptr ? isolate->group() : isolate_group;
    function_handle =
        CreatePersistentHandle(handle_isolate_group, send_function);
  }
#endif
  return CreateMetadataEntry(isolate, isolate_group, TrampolineType::kAsync,
                             target_entry_point, function_handle,
                             static_cast<uint64_t>(send_port), list_head);
}

FfiCallbackMetadata::Trampoline FfiCallbackMetadata::TrampolineOfMetadataEntry(
    MetadataEntry* metadata_entry) const {
  const uword start = MappingStart(reinterpret_cast<uword>(metadata_entry));
  MetadataEntry* metadata_entries =
      reinterpret_cast<MetadataEntry*>(start + MetadataOffset());
  const uword index = metadata_entry - metadata_entries;
  return start + offset_of_first_trampoline_in_page_ +
         index * kNativeCallbackTrampolineSize;
}

FfiCallbackMetadata::MetadataEntry*
FfiCallbackMetadata::MetadataEntryOfTrampoline(Trampoline trampoline) const {
  const uword start = MappingStart(trampoline);
  MetadataEntry* metadata_entries =
      reinterpret_cast<MetadataEntry*>(start + MetadataOffset());
  const uword index =
      (trampoline - start - offset_of_first_trampoline_in_page_) /
      kNativeCallbackTrampolineSize;
  return &metadata_entries[index];
}

FfiCallbackMetadata::Metadata
FfiCallbackMetadata::LookupMetadataForTrampolineUnlocked(
    Trampoline trampoline) const {
  return *MetadataEntryOfTrampoline(trampoline)->metadata();
}

ApiState* FfiCallbackMetadata::Metadata::api_state() const {
  return (is_isolate_group_bound() ? target_isolate_group_
                                   : target_isolate_->group())
      ->api_state();
}

}  // namespace dart
