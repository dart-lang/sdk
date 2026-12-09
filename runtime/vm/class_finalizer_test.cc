// Copyright (c) 2012, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#include <string>
#include <vector>

#include "platform/assert.h"
#include "vm/class_finalizer.h"
#include "vm/flags.h"
#include "vm/symbols.h"
#include "vm/unit_test.h"

namespace dart {

static ClassPtr CreateTestClass(const char* name) {
  Thread* thread = Thread::Current();
  const String& class_name = String::Handle(Symbols::New(thread, name));
  const Script& script = Script::Handle();
  const Class& cls = Class::Handle(Class::New(
      Library::Handle(), class_name, script, TokenPosition::kNoSource));
  cls.set_interfaces(Object::empty_array());
  SafepointWriteRwLocker ml(thread, thread->isolate_group()->program_lock());
  cls.set_is_declaration_loaded();
  cls.SetFunctions(Object::empty_array());
  cls.SetFields(Object::empty_array());
  return cls.ptr();
}

ISOLATE_UNIT_TEST_CASE(ClassFinalizer) {
  Zone* zone = thread->zone();
  auto isolate_group = thread->isolate_group();
  ObjectStore* object_store = isolate_group->object_store();
  const auto& pending_classes =
      GrowableObjectArray::Handle(zone, object_store->pending_classes());
  GrowableArray<const Class*> classes_1;
  classes_1.Add(&Class::Handle(CreateTestClass("BMW")));
  pending_classes.Add(*classes_1[0]);
  classes_1.Add(&Class::Handle(CreateTestClass("Porsche")));
  pending_classes.Add(*classes_1[1]);

  GrowableArray<const Class*> classes_2;
  classes_2.Add(&Class::ZoneHandle(CreateTestClass("Ferrari")));
  pending_classes.Add(*classes_2[0]);
  classes_2.Add(&Class::ZoneHandle(CreateTestClass("Fiat")));
  pending_classes.Add(*classes_2[1]);
  classes_2.Add(&Class::ZoneHandle(CreateTestClass("Alfa")));
  pending_classes.Add(*classes_2[2]);
  EXPECT(ClassFinalizer::ProcessPendingClasses());
  for (int i = 0; i < classes_1.length(); i++) {
    EXPECT(classes_1[i]->is_type_finalized());
  }
  for (int i = 0; i < classes_2.length(); i++) {
    EXPECT(classes_2[i]->is_type_finalized());
  }
  EXPECT(ClassFinalizer::AllClassesFinalized());
  EXPECT(ClassFinalizer::ProcessPendingClasses());
}

static void AssertBasesContent(const classid_t* actual,
                               const std::vector<intptr_t>& expected) {
  EXPECT(actual != nullptr);
  if (actual == nullptr) {
    return;
  }
  const classid_t expected_size = static_cast<classid_t>(expected.size());
  EXPECT_EQ(expected_size, actual[ClassTable::kBasesLengthIndex]);
  if (actual[ClassTable::kBasesLengthIndex] != expected_size) {
    return;
  }
  for (intptr_t i = 0; i < actual[ClassTable::kBasesLengthIndex]; i++) {
    EXPECT_EQ(
        expected[i],
        static_cast<intptr_t>(actual[ClassTable::kBasesFirstElementIndex + i]));
  }
}

static std::string BasesTAToString(Zone* zone, const Array& ta) {
  EXPECT(!ta.IsNull());
  EXPECT(ta.IsOld());
  std::string result = "[";
  Object& object = Object::Handle(zone);
  TypeArguments& tas = TypeArguments::Handle(zone);
  AbstractType& t = AbstractType::Handle(zone);
  for (intptr_t i = 0; i < ta.Length(); i++) {
    if (i > 0) {
      result += ", ";
    }
    object = ta.At(i);
    if (object.IsNull()) {
      result += "null";
    } else if (object.IsSentinel()) {
      result += "sentinel";
    } else {
      EXPECT(object.IsTypeArguments());
      tas ^= object.ptr();
      EXPECT(tas.IsOld());
      EXPECT(tas.IsCanonical());
      result += "<";
      for (intptr_t j = 0; j < tas.Length(); j++) {
        if (j > 0) {
          result += ", ";
        }
        t = tas.TypeAt(j);
        result += t.ToCString();
      }
      result += ">";
    }
  }
  result += "]";
  return result;
}

TEST_CASE(SuperclassBaseTables_Simple) {
  const char* kScriptChars =
      "class A<T> {}\n"
      "class B<S> extends A<List<S>> {}\n"
      "class C extends B<int> {}\n"
      "class D extends A<int> {}\n"
      "\n"
      "class E {}\n"
      "class F<U> extends E {}\n"
      "class G extends F {}\n"
      "class H extends F<List<H>> {}\n"
      "class P<T> extends F<dynamic> {}\n"
      "\n"
      "class I extends E {}\n"
      "class J extends I {}\n"
      "\n"
      "class K<S, T> {}\n"
      "class L<S, T, U> extends K<T, List<U>> {}\n"
      "class M<S, T> extends L<int, List<S>, Map<S, T>> {}\n"
      "\n"
      "class N<S, T> extends K<S, T> {}\n"
      "\n"
      "abstract class Q<T> extends A<List<T>> {}\n";
  // First setup the script and compile the script.
  TestCase::LoadTestScript(kScriptChars, /*resolver=*/nullptr);
  TransitionNativeToVM transition(thread);

  Zone* zone = thread->zone();
  auto isolate_group = thread->isolate_group();
  auto class_table = isolate_group->class_table();

  const String& name = String::Handle(zone, String::New(TestCase::url()));
  const Library& lib =
      Library::Handle(zone, Library::LookupLibrary(thread, name));
  EXPECT(!lib.IsNull());

  auto lookup = [&](const char* cls_name) -> Class& {
    return Class::Handle(zone, lib.LookupClass(String::Handle(
                                   zone, Symbols::New(thread, cls_name))));
  };
  Class& A = lookup("A");
  Class& B = lookup("B");
  Class& C = lookup("C");
  Class& D = lookup("D");
  Class& E = lookup("E");
  Class& F = lookup("F");
  Class& G = lookup("G");
  Class& H = lookup("H");
  Class& I = lookup("I");
  Class& J = lookup("J");
  Class& K = lookup("K");
  Class& L = lookup("L");
  Class& M = lookup("M");
  Class& N = lookup("N");
  Class& P = lookup("P");
  Class& Q = lookup("Q");
  // Verify Q is already populated on type finalization without FinalizeClass.
  EXPECT(Q.is_type_finalized());
  if (!FLAG_interpreter) {
    // Bytecode loading eagerly finalizes classes.
    EXPECT(!Q.is_finalized());
  }
  {
    SafepointWriteRwLocker ml(thread, isolate_group->program_lock());
    ClassFinalizer::FinalizeClass(C);
    ClassFinalizer::FinalizeClass(D);
    ClassFinalizer::FinalizeClass(G);
    ClassFinalizer::FinalizeClass(H);
    ClassFinalizer::FinalizeClass(P);
    ClassFinalizer::FinalizeClass(J);
    ClassFinalizer::FinalizeClass(M);
    ClassFinalizer::FinalizeClass(N);
  }

  AssertBasesContent(class_table->GetBases(A.id()),
                     {ClassId::kInstanceCid, A.id()});
  AssertBasesContent(class_table->GetBases(B.id()),
                     {ClassId::kInstanceCid, A.id(), B.id()});
  AssertBasesContent(class_table->GetBases(C.id()),
                     {ClassId::kInstanceCid, A.id(), B.id(), C.id()});
  AssertBasesContent(class_table->GetBases(D.id()),
                     {ClassId::kInstanceCid, A.id(), D.id()});
  AssertBasesContent(class_table->GetBases(E.id()),
                     {ClassId::kInstanceCid, E.id()});
  AssertBasesContent(class_table->GetBases(F.id()),
                     {ClassId::kInstanceCid, E.id(), F.id()});
  AssertBasesContent(class_table->GetBases(G.id()),
                     {ClassId::kInstanceCid, E.id(), F.id(), G.id()});
  AssertBasesContent(class_table->GetBases(H.id()),
                     {ClassId::kInstanceCid, E.id(), F.id(), H.id()});
  AssertBasesContent(class_table->GetBases(P.id()),
                     {ClassId::kInstanceCid, E.id(), F.id(), P.id()});
  AssertBasesContent(class_table->GetBases(I.id()),
                     {ClassId::kInstanceCid, E.id(), I.id()});
  AssertBasesContent(class_table->GetBases(J.id()),
                     {ClassId::kInstanceCid, E.id(), I.id(), J.id()});
  AssertBasesContent(class_table->GetBases(K.id()),
                     {ClassId::kInstanceCid, K.id()});
  AssertBasesContent(class_table->GetBases(L.id()),
                     {ClassId::kInstanceCid, K.id(), L.id()});
  AssertBasesContent(class_table->GetBases(M.id()),
                     {ClassId::kInstanceCid, K.id(), L.id(), M.id()});
  AssertBasesContent(class_table->GetBases(N.id()),
                     {ClassId::kInstanceCid, K.id(), N.id()});
  AssertBasesContent(class_table->GetBases(Q.id()),
                     {ClassId::kInstanceCid, A.id(), Q.id()});

  auto check_ta = [&](const Class& cls, const char* expected) {
    const Array& bases_ta =
        Array::Handle(zone, class_table->GetBasesTA(cls.id()));
    EXPECT_STREQ(expected, BasesTAToString(zone, bases_ta).c_str());
  };
  check_ta(A, "[null, sentinel]");
  check_ta(B, "[null, <Type: List<C1X0>>, sentinel]");
  check_ta(C, "[null, <Type: List<int>>, <Type: int>, sentinel]");
  check_ta(D, "[null, <Type: int>, sentinel]");
  check_ta(E, "[null, sentinel]");
  check_ta(F, "[null, null, sentinel]");
  check_ta(G, "[null, null, null, sentinel]");
  check_ta(H, "[null, null, <Type: List<H>>, sentinel]");
  check_ta(P, "[null, null, null, sentinel]");
  check_ta(I, "[null, null, sentinel]");
  check_ta(J, "[null, null, null, sentinel]");
  check_ta(K, "[null, sentinel]");
  check_ta(L, "[null, <TypeParameter: C2X1, Type: List<C2X2>>, sentinel]");
  check_ta(M,
           "[null, <Type: List<C5X0>, Type: List<Map<C5X0, C5X1>>>, "
           "<Type: int, Type: List<C5X0>, Type: Map<C5X0, C5X1>>, sentinel]");
  check_ta(N, "[null, <TypeParameter: X0, TypeParameter: X1>, sentinel]");
  check_ta(Q, "[null, <Type: List<C1X0>>, sentinel]");

  // Verify canonicalization shares identical TypeArguments vectors across
  // classes (both C->B<int> and D->A<int> hold canonical <int>).
  const Array& bases_ta_C =
      Array::Handle(zone, class_table->GetBasesTA(C.id()));
  const Array& bases_ta_D =
      Array::Handle(zone, class_table->GetBasesTA(D.id()));
  EXPECT(bases_ta_C.At(2) == bases_ta_D.At(1));

  if (!FLAG_interpreter) {
    // Verify ClassTable::Remap updates cids inside bases arrays when sorting.
    // SortClasses clears ICData arrays and is not supported for bytecode.
    ClassFinalizer::SortClasses();
    AssertBasesContent(class_table->GetBases(A.id()),
                       {ClassId::kInstanceCid, A.id()});
    AssertBasesContent(class_table->GetBases(B.id()),
                       {ClassId::kInstanceCid, A.id(), B.id()});
    AssertBasesContent(class_table->GetBases(C.id()),
                       {ClassId::kInstanceCid, A.id(), B.id(), C.id()});
    AssertBasesContent(class_table->GetBases(M.id()),
                       {ClassId::kInstanceCid, K.id(), L.id(), M.id()});
  }
}

ISOLATE_UNIT_TEST_CASE(SuperclassBaseTables_UnregisteredClass) {
  Zone* zone = thread->zone();
  const Library& core_lib = Library::Handle(zone, Library::CoreLibrary());
  const String& name =
      String::Handle(zone, Symbols::New(thread, "UnregisteredEvalClass"));
  const Class& cls = Class::Handle(
      zone, Class::New(core_lib, name, Script::Handle(zone),
                       TokenPosition::kNoSource, /*register_class=*/false));
  EXPECT_EQ(kIllegalCid, cls.id());
  cls.set_super_type(Type::Handle(zone, Type::ObjectType()));
  cls.set_interfaces(Object::empty_array());
  {
    SafepointWriteRwLocker ml(thread, thread->isolate_group()->program_lock());
    cls.set_is_declaration_loaded();
    cls.SetFunctions(Object::empty_array());
    cls.SetFields(Object::empty_array());
    // Finalizing types on an unregistered class (e.g., created during bytecode
    // expression evaluation) must not touch ClassTable super tables.
    ClassFinalizer::FinalizeTypesInClass(cls);
    ClassFinalizer::EnsureClassSuperTablesUpdated(thread, cls);
  }
}

ISOLATE_UNIT_TEST_CASE(SuperclassBaseTables_CoreClasses) {
  Zone* zone = thread->zone();
  IsolateGroup* isolate_group = thread->isolate_group();
  ClassTable* class_table = isolate_group->class_table();
  {
    SafepointWriteRwLocker ml(thread, isolate_group->program_lock());
    ClassFinalizer::EnsureAllClassSuperTablesUpdated(thread);
  }

  // Verify every type-finalized class loaded from the core snapshot has
  // populated bases and bases_ta tables with matching invariants.
  Class& cls = Class::Handle(zone);
  Class& super = Class::Handle(zone);
  Array& bases_ta = Array::Handle(zone);
  for (intptr_t cid = kInstanceCid; cid < class_table->NumCids(); cid++) {
    if (!class_table->HasValidClassAt(cid)) {
      continue;
    }
    cls = class_table->At(cid);
    if (!cls.is_type_finalized()) {
      continue;
    }
    const classid_t* bases = class_table->GetBases(cid);
    EXPECT(bases != nullptr);
    if (bases == nullptr) {
      continue;
    }
    const intptr_t len = bases[ClassTable::kBasesLengthIndex];
    EXPECT_GE(len, 1);
    EXPECT_EQ(cid, static_cast<intptr_t>(
                       bases[ClassTable::kBasesFirstElementIndex + len - 1]));

    super = cls.ptr();
    for (intptr_t i = ClassTable::kBasesFirstElementIndex + len - 1;
         i >= ClassTable::kBasesFirstElementIndex; i--) {
      EXPECT(!super.IsNull());
      EXPECT_EQ(super.id(), static_cast<intptr_t>(bases[i]));
      super = super.SuperClass();
    }
    EXPECT(super.IsNull());

    bases_ta = class_table->GetBasesTA(cid);
    EXPECT(!bases_ta.IsNull());
    EXPECT(bases_ta.IsOld());
    EXPECT_EQ(len, bases_ta.Length());
    EXPECT(bases_ta.At(len - 1) == Object::sentinel().ptr());
  }

  // Internal-only VM classes must not be populated, and GetBasesTA must return
  // Array::null() (never raw nullptr) for unpopulated entries.
  EXPECT(class_table->GetBases(kClassCid) == nullptr);
  bases_ta = class_table->GetBasesTA(kClassCid);
  EXPECT(bases_ta.IsNull());

  // Spot-check key predefined and abstract core classes explicitly.
  const Library& core_lib = Library::Handle(zone, Library::CoreLibrary());
  auto lookup_core = [&](const char* name) -> Class& {
    return Class::Handle(zone, core_lib.LookupClassAllowPrivate(String::Handle(
                                   zone, Symbols::New(thread, name))));
  };
  const Class& string_base = lookup_core("_StringBase");
  EXPECT(!string_base.IsNull());
  const Class& num_cls = lookup_core("num");
  EXPECT(!num_cls.IsNull());
  const Class& int_cls = lookup_core("int");
  EXPECT(!int_cls.IsNull());
  const Class& string_cls = lookup_core("String");
  EXPECT(!string_cls.IsNull());
  const Class& comparable_cls = lookup_core("Comparable");
  EXPECT(!comparable_cls.IsNull());

  AssertBasesContent(class_table->GetBases(kInstanceCid), {kInstanceCid});
  AssertBasesContent(class_table->GetBases(kBoolCid), {kInstanceCid, kBoolCid});
  AssertBasesContent(class_table->GetBases(kNullCid), {kInstanceCid, kNullCid});
  AssertBasesContent(class_table->GetBases(kDoubleCid),
                     {kInstanceCid, kDoubleCid});
  AssertBasesContent(class_table->GetBases(kSmiCid),
                     {kInstanceCid, kIntegerCid, kSmiCid});
  AssertBasesContent(class_table->GetBases(kMintCid),
                     {kInstanceCid, kIntegerCid, kMintCid});
  AssertBasesContent(class_table->GetBases(kOneByteStringCid),
                     {kInstanceCid, string_base.id(), kOneByteStringCid});
  AssertBasesContent(class_table->GetBases(kTwoByteStringCid),
                     {kInstanceCid, string_base.id(), kTwoByteStringCid});
  AssertBasesContent(class_table->GetBases(kClosureCid),
                     {kInstanceCid, kClosureCid});
  AssertBasesContent(class_table->GetBases(num_cls.id()),
                     {kInstanceCid, num_cls.id()});
  AssertBasesContent(class_table->GetBases(int_cls.id()),
                     {kInstanceCid, num_cls.id(), int_cls.id()});
  AssertBasesContent(class_table->GetBases(string_cls.id()),
                     {kInstanceCid, string_cls.id()});
  AssertBasesContent(class_table->GetBases(comparable_cls.id()),
                     {kInstanceCid, comparable_cls.id()});
  EXPECT(class_table->GetBases(kArrayCid) != nullptr);
  EXPECT(class_table->GetBases(kImmutableArrayCid) != nullptr);
  EXPECT(class_table->GetBases(kGrowableObjectArrayCid) != nullptr);
}

}  // namespace dart
