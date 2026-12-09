// Copyright (c) 2026, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#include "vm/compiler/aot/precompiler.h"

#include "vm/image_snapshot.h"
#include "vm/object.h"
#include "vm/object_store.h"
#include "vm/symbols.h"
#include "vm/unit_test.h"

namespace dart {

#if defined(DART_PRECOMPILER) && !defined(TARGET_ARCH_IA32)

// Regression test for https://github.com/dart-lang/sdk/issues/65132.
// Ensures that "new" is never generated as an obfuscated name, which would
// corrupt deobfuscation of constructor names (e.g. "new Thing") in DWARF and
// static symbol tables.
ISOLATE_UNIT_TEST_CASE(Obfuscator_DoesNotGenerateNew) {
  Zone* const zone = thread->zone();
  IsolateGroup* const isolate_group = thread->isolate_group();

  Dart_IsolateFlags api_flags;
  isolate_group->FlagsCopyTo(&api_flags);
  api_flags.obfuscate = true;
  isolate_group->FlagsCopyFrom(api_flags);

  const String& thing = String::Handle(zone, Symbols::New(thread, "Thing"));
  String& obfuscated_thing = String::Handle(zone);

  {
    Obfuscator obfuscator(thread, String::Handle(zone));

    const String& new_sym = String::Handle(zone, Symbols::New(thread, "new"));
    const String& renamed_new =
        String::Handle(zone, obfuscator.Rename(new_sym));
    EXPECT(renamed_new.Equals(new_sym));

    obfuscated_thing = obfuscator.Rename(thing, /*atomic=*/true);
    EXPECT(!obfuscated_thing.Equals(thing));
  }

  // Position NextName() immediately before "new" via the saved obfuscation_map
  // state (slot 0 holds the last used rename in little-endian base-52 order)
  // to verify NewAtomicRename skips "new".
  const Array& saved_state =
      Array::Handle(zone, isolate_group->object_store()->obfuscation_map());
  saved_state.SetAt(0, String::Handle(zone, String::New("mew")));
  {
    Obfuscator obfuscator(thread, String::Handle(zone));
    const String& input = String::Handle(zone, Symbols::New(thread, "member"));
    const String& renamed =
        String::Handle(zone, obfuscator.Rename(input, /*atomic=*/true));
    EXPECT(!renamed.Equals("new"));
    EXPECT(renamed.Equals("oew"));
  }

  isolate_group->set_obfuscation_map(Obfuscator::SerializeMap(thread));
  isolate_group->object_store()->set_obfuscation_map(Array::Handle(zone));

  const Trie<const char>* trie =
      ImageWriter::CreateReverseObfuscationTrie(thread);
  EXPECT_NOTNULL(trie);
  if (trie == nullptr) {
    return;
  }

  // "new" should not appear as an obfuscated target in the reverse trie.
  EXPECT(trie->Lookup("new") == nullptr);

  // Deobfuscating a constructor name must keep the "new " prefix intact.
  const char* obfuscated_ctor =
      OS::SCreate(zone, "new %s", obfuscated_thing.ToCString());
  const char* deobfuscated =
      ImageWriter::Deobfuscate(zone, trie, obfuscated_ctor);
  EXPECT_STREQ("new Thing", deobfuscated);
}

#endif  // defined(DART_PRECOMPILER) && !defined(TARGET_ARCH_IA32)

}  // namespace dart
