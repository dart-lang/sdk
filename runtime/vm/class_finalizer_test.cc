// Copyright (c) 2012, the Dart project authors.  Please see the AUTHORS file
// for details. All rights reserved. Use of this source code is governed by a
// BSD-style license that can be found in the LICENSE file.

#include <memory>
#include <set>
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

static void AssertClassIdsContent(const classid_t* actual,
                                  const std::vector<intptr_t>& expected) {
  static_assert(ClassTable::kBasesLengthIndex ==
                ClassTable::kInterfacesLengthIndex);
  static_assert(ClassTable::kBasesFirstElementIndex ==
                ClassTable::kInterfacesFirstElementIndex);
  if (expected.empty()) {
    EXPECT(actual == nullptr);
    return;
  }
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

static std::string TypeArgumentsArrayToString(Zone* zone, const Array& ta) {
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
  EXPECT_VALID(TestCase::LoadTestScript(kScriptChars, /*resolver=*/nullptr));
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

  AssertClassIdsContent(class_table->GetBases(A.id()),
                        {ClassId::kInstanceCid, A.id()});
  AssertClassIdsContent(class_table->GetBases(B.id()),
                        {ClassId::kInstanceCid, A.id(), B.id()});
  AssertClassIdsContent(class_table->GetBases(C.id()),
                        {ClassId::kInstanceCid, A.id(), B.id(), C.id()});
  AssertClassIdsContent(class_table->GetBases(D.id()),
                        {ClassId::kInstanceCid, A.id(), D.id()});
  AssertClassIdsContent(class_table->GetBases(E.id()),
                        {ClassId::kInstanceCid, E.id()});
  AssertClassIdsContent(class_table->GetBases(F.id()),
                        {ClassId::kInstanceCid, E.id(), F.id()});
  AssertClassIdsContent(class_table->GetBases(G.id()),
                        {ClassId::kInstanceCid, E.id(), F.id(), G.id()});
  AssertClassIdsContent(class_table->GetBases(H.id()),
                        {ClassId::kInstanceCid, E.id(), F.id(), H.id()});
  AssertClassIdsContent(class_table->GetBases(P.id()),
                        {ClassId::kInstanceCid, E.id(), F.id(), P.id()});
  AssertClassIdsContent(class_table->GetBases(I.id()),
                        {ClassId::kInstanceCid, E.id(), I.id()});
  AssertClassIdsContent(class_table->GetBases(J.id()),
                        {ClassId::kInstanceCid, E.id(), I.id(), J.id()});
  AssertClassIdsContent(class_table->GetBases(K.id()),
                        {ClassId::kInstanceCid, K.id()});
  AssertClassIdsContent(class_table->GetBases(L.id()),
                        {ClassId::kInstanceCid, K.id(), L.id()});
  AssertClassIdsContent(class_table->GetBases(M.id()),
                        {ClassId::kInstanceCid, K.id(), L.id(), M.id()});
  AssertClassIdsContent(class_table->GetBases(N.id()),
                        {ClassId::kInstanceCid, K.id(), N.id()});
  AssertClassIdsContent(class_table->GetBases(Q.id()),
                        {ClassId::kInstanceCid, A.id(), Q.id()});

  auto check_ta = [&](const Class& cls, const char* expected) {
    const Array& bases_ta =
        Array::Handle(zone, class_table->GetBasesTA(cls.id()));
    EXPECT_STREQ(expected, TypeArgumentsArrayToString(zone, bases_ta).c_str());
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
  check_ta(N, "[null, sentinel, sentinel]");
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
    AssertClassIdsContent(class_table->GetBases(A.id()),
                          {ClassId::kInstanceCid, A.id()});
    AssertClassIdsContent(class_table->GetBases(B.id()),
                          {ClassId::kInstanceCid, A.id(), B.id()});
    AssertClassIdsContent(class_table->GetBases(C.id()),
                          {ClassId::kInstanceCid, A.id(), B.id(), C.id()});
    AssertClassIdsContent(class_table->GetBases(M.id()),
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

TEST_CASE(SuperclassInterfaceTables_Simple) {
  const char* kScriptChars =
      "class A<P> {}\n"
      "class B<S, T> {}\n"
      "class C<U, V> implements B<Map<int, V>, U> {}\n"
      "class D<X> implements C<List<X>, Set<X>>, A<Map<int, X>> {}\n"
      "class E<T> implements D<int> {}\n"
      "class F implements E<int> {}";

  // First setup the script and compile the script.
  EXPECT_VALID(TestCase::LoadTestScript(kScriptChars, /*resolver=*/nullptr));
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

  {
    SafepointWriteRwLocker ml(thread, thread->isolate_group()->program_lock());
    ClassFinalizer::FinalizeClass(A);
    ClassFinalizer::FinalizeClass(B);
    ClassFinalizer::FinalizeClass(C);
    ClassFinalizer::FinalizeClass(D);
    ClassFinalizer::FinalizeClass(E);
    ClassFinalizer::FinalizeClass(F);
  }

  auto interfaces_A = class_table->GetInterfaces(A.id());
  AssertClassIdsContent(interfaces_A, {});
  auto interfaces_B = class_table->GetInterfaces(B.id());
  AssertClassIdsContent(interfaces_B, {});
  auto interfaces_C = class_table->GetInterfaces(C.id());
  AssertClassIdsContent(interfaces_C, {B.id()});
  auto interfaces_D = class_table->GetInterfaces(D.id());
  AssertClassIdsContent(interfaces_D, {C.id(), B.id(), A.id()});
  auto interfaces_E = class_table->GetInterfaces(E.id());
  AssertClassIdsContent(interfaces_E, {D.id(), C.id(), B.id(), A.id()});
  auto interfaces_F = class_table->GetInterfaces(F.id());
  AssertClassIdsContent(interfaces_F, {E.id(), D.id(), C.id(), B.id(), A.id()});

  auto check_ta = [&](const Class& cls, const char* expected) {
    const Array& interfaces_ta =
        Array::Handle(zone, class_table->GetInterfacesTA(cls.id()));
    EXPECT_STREQ(expected,
                 TypeArgumentsArrayToString(zone, interfaces_ta).c_str());
  };
  check_ta(A, "[]");
  EXPECT(class_table->GetInterfacesTA(A.id()) == Object::empty_array().ptr());
  check_ta(B, "[]");
  EXPECT(class_table->GetInterfacesTA(B.id()) == Object::empty_array().ptr());
  check_ta(C, "[<Type: Map<int, X1>, TypeParameter: X0>]");
  check_ta(D,
           "[<Type: List<X0>, Type: Set<X0>>, "
           "<Type: Map<int, Set<X0>>, Type: List<X0>>, "
           "<Type: Map<int, X0>>]");
  check_ta(E,
           "[<Type: int>, "
           "<Type: List<int>, Type: Set<int>>, "
           "<Type: Map<int, Set<int>>, Type: List<int>>, "
           "<Type: Map<int, int>>]");
  check_ta(F,
           "[<Type: int>, "
           "<Type: int>, "
           "<Type: List<int>, Type: Set<int>>, "
           "<Type: Map<int, Set<int>>, Type: List<int>>, "
           "<Type: Map<int, int>>]");

  // Verify cloning deep-copies the malloc'ed interfaces arrays.
  {
    std::unique_ptr<ClassTable> cloned(class_table->Clone());
    EXPECT(cloned->GetInterfaces(A.id()) == nullptr);
    EXPECT(cloned->GetInterfaces(F.id()) != class_table->GetInterfaces(F.id()));
    AssertClassIdsContent(cloned->GetInterfaces(F.id()),
                          {E.id(), D.id(), C.id(), B.id(), A.id()});
    cloned->SetInterfaces(F.id(), nullptr);
    EXPECT(cloned->GetInterfaces(F.id()) == nullptr);
  }
  AssertClassIdsContent(class_table->GetInterfaces(F.id()),
                        {E.id(), D.id(), C.id(), B.id(), A.id()});
  AssertClassIdsContent(class_table->GetInterfaces(D.id()),
                        {C.id(), B.id(), A.id()});

  if (!FLAG_interpreter) {
    // Verify ClassTable::Remap updates cids inside interfaces arrays
    // and keeps kInterfacesTAIndex aligned when sorting. SortClasses clears
    // ICData arrays and is not supported for bytecode.
    ClassFinalizer::SortClasses();
    AssertClassIdsContent(class_table->GetInterfaces(A.id()), {});
    AssertClassIdsContent(class_table->GetInterfaces(C.id()), {B.id()});
    AssertClassIdsContent(class_table->GetInterfaces(D.id()),
                          {C.id(), B.id(), A.id()});
    AssertClassIdsContent(class_table->GetInterfaces(E.id()),
                          {D.id(), C.id(), B.id(), A.id()});
    AssertClassIdsContent(class_table->GetInterfaces(F.id()),
                          {E.id(), D.id(), C.id(), B.id(), A.id()});
    check_ta(A, "[]");
    check_ta(B, "[]");
    check_ta(C, "[<Type: Map<int, X1>, TypeParameter: X0>]");
    check_ta(D,
             "[<Type: List<X0>, Type: Set<X0>>, "
             "<Type: Map<int, Set<X0>>, Type: List<X0>>, "
             "<Type: Map<int, X0>>]");
    check_ta(E,
             "[<Type: int>, "
             "<Type: List<int>, Type: Set<int>>, "
             "<Type: Map<int, Set<int>>, Type: List<int>>, "
             "<Type: Map<int, int>>]");
    check_ta(F,
             "[<Type: int>, "
             "<Type: int>, "
             "<Type: List<int>, Type: Set<int>>, "
             "<Type: Map<int, Set<int>>, Type: List<int>>, "
             "<Type: Map<int, int>>]");
  }
}

TEST_CASE(SuperclassInterfaceTables_HierarchyAndEdges) {
  const char* kScriptChars =
      "class I<T> {}\n"
      "class J<T> {}\n"
      "class K<T> {}\n"
      "\n"
      "// Inherited interfaces via extends + shifted type parameter indices.\n"
      "class GenBase<T> implements I<List<T>> {}\n"
      "class ConcreteSub extends GenBase<int> {}\n"
      "class ConcreteSub2 extends ConcreteSub {}\n"
      "class GenSub<U> extends GenBase<Map<int, U>> {}\n"
      "class SameSub<T> extends GenBase<T> {}\n"
      "class RawSub extends GenBase {}\n"
      "class DirectSub<U> extends GenBase<int> implements J<U> {}\n"
      "class RedundantImpl extends GenBase<int> implements I<List<int>> {}\n"
      "class PlainBase {}\n"
      "class PlainSub extends PlainBase {}\n"
      "\n"
      "// Implemented interface with generic superclass chain.\n"
      "class SGrandBase<T> implements I<T> {}\n"
      "class SBase<T> extends SGrandBase<Set<T>> implements K<T> {}\n"
      "class ImplClass<U> extends SBase<List<U>> implements J<U> {}\n"
      "class NonGenImpl extends SBase<String> {}\n"
      "class UserOfGen<V> implements ImplClass<V> {}\n"
      "class UserOfNonGen implements NonGenImpl {}\n"
      "\n"
      "// Interface whose superclass is already in `bases` (no duplicate).\n"
      "class ImplOverlap extends SBase<int> {}\n"
      "class Overlap extends SBase<int> implements ImplOverlap {}\n"
      "\n"
      "// Mixin application.\n"
      "mixin Mix<T> { }\n"
      "class WithMixin<U> with Mix<List<U>> {}\n"
      "\n"
      "// Raw / dynamic type arguments.\n"
      "class RawI implements I {}\n"
      "class RawI2 extends RawI {}\n"
      "class RawImplClass implements ImplClass {}\n"
      "class DynImplClass implements ImplClass<dynamic> {}\n"
      "\n"
      "// Diamond hierarchy (deduplication).\n"
      "class DLeft implements I<int> {}\n"
      "class DRight implements I<int> {}\n"
      "class DLeaf implements DLeft, DRight {}\n";

  EXPECT_VALID(TestCase::LoadTestScript(kScriptChars, /*resolver=*/nullptr));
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
  Class& I = lookup("I");
  Class& J = lookup("J");
  Class& K = lookup("K");
  Class& GenBase = lookup("GenBase");
  Class& ConcreteSub = lookup("ConcreteSub");
  Class& ConcreteSub2 = lookup("ConcreteSub2");
  Class& GenSub = lookup("GenSub");
  Class& SameSub = lookup("SameSub");
  Class& RawSub = lookup("RawSub");
  Class& DirectSub = lookup("DirectSub");
  Class& RedundantImpl = lookup("RedundantImpl");
  Class& PlainBase = lookup("PlainBase");
  Class& PlainSub = lookup("PlainSub");
  Class& SGrandBase = lookup("SGrandBase");
  Class& SBase = lookup("SBase");
  Class& ImplClass = lookup("ImplClass");
  Class& NonGenImpl = lookup("NonGenImpl");
  Class& UserOfGen = lookup("UserOfGen");
  Class& UserOfNonGen = lookup("UserOfNonGen");
  Class& ImplOverlap = lookup("ImplOverlap");
  Class& Overlap = lookup("Overlap");
  Class& Mix = lookup("Mix");
  Class& WithMixin = lookup("WithMixin");
  Class& RawI = lookup("RawI");
  Class& RawI2 = lookup("RawI2");
  Class& RawImplClass = lookup("RawImplClass");
  Class& DynImplClass = lookup("DynImplClass");
  Class& DLeft = lookup("DLeft");
  Class& DRight = lookup("DRight");
  Class& DLeaf = lookup("DLeaf");

  {
    SafepointWriteRwLocker ml(thread, isolate_group->program_lock());
    ClassFinalizer::FinalizeClass(ConcreteSub2);
    ClassFinalizer::FinalizeClass(GenSub);
    ClassFinalizer::FinalizeClass(SameSub);
    ClassFinalizer::FinalizeClass(RawSub);
    ClassFinalizer::FinalizeClass(DirectSub);
    ClassFinalizer::FinalizeClass(RedundantImpl);
    ClassFinalizer::FinalizeClass(PlainSub);
    ClassFinalizer::FinalizeClass(UserOfGen);
    ClassFinalizer::FinalizeClass(UserOfNonGen);
    ClassFinalizer::FinalizeClass(Overlap);
    ClassFinalizer::FinalizeClass(WithMixin);
    ClassFinalizer::FinalizeClass(RawI2);
    ClassFinalizer::FinalizeClass(RawImplClass);
    ClassFinalizer::FinalizeClass(DynImplClass);
    ClassFinalizer::FinalizeClass(DLeaf);
  }

  auto check_ta = [&](const Class& cls, const char* expected) {
    const Array& interfaces_ta =
        Array::Handle(zone, class_table->GetInterfacesTA(cls.id()));
    EXPECT_STREQ(expected,
                 TypeArgumentsArrayToString(zone, interfaces_ta).c_str());
  };

  // Inherited interfaces via extends.
  AssertClassIdsContent(class_table->GetInterfaces(GenBase.id()), {I.id()});
  check_ta(GenBase, "[<Type: List<X0>>]");

  AssertClassIdsContent(class_table->GetInterfaces(ConcreteSub.id()), {I.id()});
  check_ta(ConcreteSub, "[<Type: List<int>>]");
  EXPECT(class_table->GetInterfacesTA(ConcreteSub.id()) !=
         class_table->GetInterfacesTA(GenBase.id()));

  // Subclass without direct interfaces reuses superclass's immutable
  // interfaces_ta Array directly while keeping an owned copy of interfaces.
  AssertClassIdsContent(class_table->GetInterfaces(ConcreteSub2.id()),
                        {I.id()});
  check_ta(ConcreteSub2, "[<Type: List<int>>]");
  EXPECT(class_table->GetInterfacesTA(ConcreteSub2.id()) ==
         class_table->GetInterfacesTA(ConcreteSub.id()));
  EXPECT(class_table->GetInterfaces(ConcreteSub2.id()) !=
         class_table->GetInterfaces(ConcreteSub.id()));

  AssertClassIdsContent(class_table->GetInterfaces(GenSub.id()), {I.id()});
  check_ta(GenSub, "[<Type: List<Map<int, C1X0>>>]");
  EXPECT(class_table->GetInterfacesTA(GenSub.id()) !=
         class_table->GetInterfacesTA(GenBase.id()));

  // Overlapping type parameters preserve identical canonical entries and share
  // super's interfaces_ta Array directly.
  AssertClassIdsContent(class_table->GetInterfaces(SameSub.id()), {I.id()});
  check_ta(SameSub, "[<Type: List<X0>>]");
  EXPECT(class_table->GetInterfacesTA(SameSub.id()) ==
         class_table->GetInterfacesTA(GenBase.id()));

  // Raw subclass instantiates super's uninstantiated <List<X0>> to <List>.
  AssertClassIdsContent(class_table->GetInterfaces(RawSub.id()), {I.id()});
  check_ta(RawSub, "[<Type: List>]");
  EXPECT(class_table->GetInterfacesTA(RawSub.id()) !=
         class_table->GetInterfacesTA(GenBase.id()));

  // Inherited `I<List<int>>` seeded from `super` comes before direct interface
  // `J<U>` (U at shifted index C1X0).
  AssertClassIdsContent(class_table->GetInterfaces(DirectSub.id()),
                        {I.id(), J.id()});
  check_ta(DirectSub, "[<Type: List<int>>, <TypeParameter: C1X0>]");

  // Direct interface already inherited from superclass is deduplicated.
  AssertClassIdsContent(class_table->GetInterfaces(RedundantImpl.id()),
                        {I.id()});
  check_ta(RedundantImpl, "[<Type: List<int>>]");

  // Subclass with no direct interfaces extending a superclass with no
  // interfaces takes the empty fast path.
  AssertClassIdsContent(class_table->GetInterfaces(PlainBase.id()), {});
  check_ta(PlainBase, "[]");
  EXPECT(class_table->GetInterfacesTA(PlainBase.id()) ==
         Object::empty_array().ptr());
  AssertClassIdsContent(class_table->GetInterfaces(PlainSub.id()), {});
  check_ta(PlainSub, "[]");
  EXPECT(class_table->GetInterfacesTA(PlainSub.id()) ==
         Object::empty_array().ptr());

  // Implemented interface with generic superclass chain: each entry stores only
  // the class's OWN type parameters (length == NumTypeParameters).
  // Superclass chain is visited before direct interfaces.
  AssertClassIdsContent(
      class_table->GetInterfaces(UserOfGen.id()),
      {ImplClass.id(), SBase.id(), SGrandBase.id(), I.id(), K.id(), J.id()});
  check_ta(UserOfGen,
           "[sentinel, <Type: List<X0>>, <Type: Set<List<X0>>>, "
           "<Type: Set<List<X0>>>, <Type: List<X0>>, sentinel]");

  AssertClassIdsContent(
      class_table->GetInterfaces(UserOfNonGen.id()),
      {NonGenImpl.id(), SBase.id(), SGrandBase.id(), I.id(), K.id()});
  check_ta(UserOfNonGen,
           "[null, <Type: String>, <Type: Set<String>>, "
           "<Type: Set<String>>, <Type: String>]");

  // `SBase` and `SGrandBase` are already in `bases[Overlap]`, so only
  // `I`, `K` (inherited from `SBase`), and `ImplOverlap`.
  AssertClassIdsContent(class_table->GetInterfaces(Overlap.id()),
                        {I.id(), K.id(), ImplOverlap.id()});
  check_ta(Overlap, "[<Type: Set<int>>, <Type: int>, null]");

  // Mixin application includes `Mix` on `WithMixin` with its own type param
  // and shares `interfaces_ta` with the anonymous mixin application superclass.
  AssertClassIdsContent(class_table->GetInterfaces(WithMixin.id()), {Mix.id()});
  check_ta(WithMixin, "[<Type: List<X0>>]");
  const Class& with_mixin_super =
      Class::Handle(zone, WithMixin.SuperClass(class_table));
  EXPECT(class_table->GetInterfacesTA(WithMixin.id()) ==
         class_table->GetInterfacesTA(with_mixin_super.id()));

  // Raw / dynamic type arguments canonicalize all-dynamic vectors to null.
  AssertClassIdsContent(class_table->GetInterfaces(RawI.id()), {I.id()});
  check_ta(RawI, "[null]");
  AssertClassIdsContent(class_table->GetInterfaces(RawI2.id()), {I.id()});
  check_ta(RawI2, "[null]");
  EXPECT(class_table->GetInterfacesTA(RawI2.id()) ==
         class_table->GetInterfacesTA(RawI.id()));

  AssertClassIdsContent(
      class_table->GetInterfaces(RawImplClass.id()),
      {ImplClass.id(), SBase.id(), SGrandBase.id(), I.id(), K.id(), J.id()});
  check_ta(RawImplClass,
           "[null, <Type: List>, <Type: Set<List<dynamic>>>, "
           "<Type: Set<List<dynamic>>>, <Type: List>, null]");

  AssertClassIdsContent(
      class_table->GetInterfaces(DynImplClass.id()),
      {ImplClass.id(), SBase.id(), SGrandBase.id(), I.id(), K.id(), J.id()});
  check_ta(DynImplClass,
           "[null, <Type: List>, <Type: Set<List<dynamic>>>, "
           "<Type: Set<List<dynamic>>>, <Type: List>, null]");

  // Diamond: `I` must appear only once.
  AssertClassIdsContent(class_table->GetInterfaces(DLeaf.id()),
                        {DLeft.id(), I.id(), DRight.id()});
  check_ta(DLeaf, "[null, <Type: int>, null]");
}

TEST_CASE(SuperclassInterfaceTables_UninstantiatedIdentitySentinel) {
  const char* kScriptChars =
      "class I<T> {}\n"
      "class J<T> {}\n"
      "class PairI<T, U> {}\n"
      "class IdBase<T> implements I<T> {}\n"
      "class IdSameSub<U> extends IdBase<U> {}\n"
      "class IdExtSub<U, V> extends IdBase<U> {}\n"
      "class IdConcreteSub extends IdBase<int> {}\n"
      "class IdRawSub extends IdBase {}\n"
      "class IdRawPrefixSub<V> extends IdBase<dynamic> {}\n"
      "class IdGenSub<U> extends IdBase<List<U>> {}\n"
      "class IdWithDirect<U> extends IdBase<U> implements J<List<U>> {}\n"
      "class IdConcreteWithDirect extends IdBase<int> implements J<String> {}\n"
      "class IdGenWithDirect<U> extends IdBase<List<U>> implements J<U> {}\n"
      "class IdRawWithDirect extends IdBase implements J<int> {}\n"
      "class NullableId<T> implements I<T?> {}\n"
      "class SwapBase<A, B> implements I<B> {}\n"
      "class SwapSub<T> extends SwapBase<T, T> {}\n"
      "class PairId<T, U> implements PairI<T, U> {}\n"
      "class PairConcrete extends PairId<int, String> {}\n"
      "class PairPartial<T> extends PairId<T, String> {}\n";

  EXPECT_VALID(TestCase::LoadTestScript(kScriptChars, /*resolver=*/nullptr));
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
  Class& IdBase = lookup("IdBase");
  Class& IdSameSub = lookup("IdSameSub");
  Class& IdExtSub = lookup("IdExtSub");
  Class& IdConcreteSub = lookup("IdConcreteSub");
  Class& IdRawSub = lookup("IdRawSub");
  Class& IdRawPrefixSub = lookup("IdRawPrefixSub");
  Class& IdGenSub = lookup("IdGenSub");
  Class& IdWithDirect = lookup("IdWithDirect");
  Class& IdConcreteWithDirect = lookup("IdConcreteWithDirect");
  Class& IdGenWithDirect = lookup("IdGenWithDirect");
  Class& IdRawWithDirect = lookup("IdRawWithDirect");
  Class& NullableId = lookup("NullableId");
  Class& SwapBase = lookup("SwapBase");
  Class& SwapSub = lookup("SwapSub");
  Class& PairId = lookup("PairId");
  Class& PairConcrete = lookup("PairConcrete");
  Class& PairPartial = lookup("PairPartial");

  {
    SafepointWriteRwLocker ml(thread, isolate_group->program_lock());
    ClassFinalizer::FinalizeClass(IdSameSub);
    ClassFinalizer::FinalizeClass(IdExtSub);
    ClassFinalizer::FinalizeClass(IdConcreteSub);
    ClassFinalizer::FinalizeClass(IdRawSub);
    ClassFinalizer::FinalizeClass(IdRawPrefixSub);
    ClassFinalizer::FinalizeClass(IdGenSub);
    ClassFinalizer::FinalizeClass(IdWithDirect);
    ClassFinalizer::FinalizeClass(IdConcreteWithDirect);
    ClassFinalizer::FinalizeClass(IdGenWithDirect);
    ClassFinalizer::FinalizeClass(IdRawWithDirect);
    ClassFinalizer::FinalizeClass(NullableId);
    ClassFinalizer::FinalizeClass(SwapSub);
    ClassFinalizer::FinalizeClass(PairConcrete);
    ClassFinalizer::FinalizeClass(PairPartial);
  }

  auto check_ta = [&](const Class& cls, const char* expected) {
    const Array& interfaces_ta =
        Array::Handle(zone, class_table->GetInterfacesTA(cls.id()));
    EXPECT_STREQ(expected,
                 TypeArgumentsArrayToString(zone, interfaces_ta).c_str());
  };

  check_ta(IdBase, "[sentinel]");
  check_ta(IdSameSub, "[sentinel]");
  EXPECT(class_table->GetInterfacesTA(IdSameSub.id()) ==
         class_table->GetInterfacesTA(IdBase.id()));
  check_ta(IdExtSub, "[sentinel]");
  EXPECT(class_table->GetInterfacesTA(IdExtSub.id()) ==
         class_table->GetInterfacesTA(IdBase.id()));
  check_ta(IdConcreteSub, "[<Type: int>]");
  check_ta(IdRawSub, "[null]");
  check_ta(IdRawPrefixSub, "[null]");
  check_ta(IdGenSub, "[<Type: List<C1X0>>]");
  check_ta(IdWithDirect, "[sentinel, <Type: List<X0>>]");
  check_ta(IdConcreteWithDirect, "[<Type: int>, <Type: String>]");
  check_ta(IdGenWithDirect, "[<Type: List<C1X0>>, <TypeParameter: C1X0>]");
  check_ta(IdRawWithDirect, "[null, <Type: int>]");
  check_ta(NullableId, "[<TypeParameter: X0?>]");
  check_ta(SwapBase, "[<TypeParameter: X1>]");
  // `T` in `SwapSub<T> extends SwapBase<T, T>` sits at index 1 (`C1X0`),
  // so it is not an uninstantiated identity from index 0.
  check_ta(SwapSub, "[<TypeParameter: C1X0>]");
  check_ta(PairId, "[sentinel]");
  check_ta(PairConcrete, "[<Type: int, Type: String>]");
  check_ta(PairPartial, "[<TypeParameter: C2X0, Type: String>]");

  // Also verify bases_ta normalizes uninstantiated identity vectors to
  // Object::sentinel() for strict superclasses (e.g. IdSameSub, IdExtSub)
  // while preserving non-identity entries (IdConcreteSub, IdGenSub, SwapSub).
  auto check_bases_ta = [&](const Class& cls, const char* expected) {
    const Array& bases_ta =
        Array::Handle(zone, class_table->GetBasesTA(cls.id()));
    EXPECT_STREQ(expected, TypeArgumentsArrayToString(zone, bases_ta).c_str());
  };
  check_bases_ta(IdSameSub, "[null, sentinel, sentinel]");
  check_bases_ta(IdExtSub, "[null, sentinel, sentinel]");
  check_bases_ta(IdConcreteSub, "[null, <Type: int>, sentinel]");
  check_bases_ta(IdRawSub, "[null, null, sentinel]");
  check_bases_ta(IdRawPrefixSub, "[null, null, sentinel]");
  check_bases_ta(IdGenSub, "[null, <Type: List<C1X0>>, sentinel]");
  check_bases_ta(
      SwapSub, "[null, <TypeParameter: C1X0, TypeParameter: C1X0>, sentinel]");
  check_bases_ta(PairConcrete, "[null, <Type: int, Type: String>, sentinel]");
  check_bases_ta(PairPartial,
                 "[null, <TypeParameter: C2X0, Type: String>, sentinel]");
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
  // populated bases/bases_ta and interfaces/interfaces_ta tables with matching
  // invariants.
  Class& cls = Class::Handle(zone);
  Class& super = Class::Handle(zone);
  Class& iface_cls = Class::Handle(zone);
  Array& bases_ta = Array::Handle(zone);
  Array& interfaces_ta = Array::Handle(zone);
  Object& elem = Object::Handle(zone);
  TypeArguments& tas = TypeArguments::Handle(zone);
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

    std::set<classid_t> seen_cids;
    super = cls.ptr();
    for (intptr_t i = ClassTable::kBasesFirstElementIndex + len - 1;
         i >= ClassTable::kBasesFirstElementIndex; i--) {
      EXPECT(!super.IsNull());
      EXPECT_EQ(super.id(), static_cast<intptr_t>(bases[i]));
      EXPECT(seen_cids.insert(bases[i]).second);
      super = super.SuperClass();
    }
    EXPECT(super.IsNull());

    bases_ta = class_table->GetBasesTA(cid);
    EXPECT(!bases_ta.IsNull());
    EXPECT(bases_ta.IsOld());
    EXPECT_EQ(len, bases_ta.Length());
    EXPECT(bases_ta.At(len - 1) == Object::sentinel().ptr());
    for (intptr_t i = 0; i < len - 1; i++) {
      const classid_t base_cid = bases[ClassTable::kBasesFirstElementIndex + i];
      iface_cls = class_table->At(base_cid);
      elem = bases_ta.At(i);
      if (elem.ptr() == Object::sentinel().ptr()) {
        EXPECT_GT(iface_cls.NumTypeParameters(thread), 0);
      } else if (!elem.IsNull()) {
        EXPECT(elem.IsTypeArguments());
        tas ^= elem.ptr();
        EXPECT(tas.IsOld());
        EXPECT(tas.IsCanonical());
        EXPECT_EQ(iface_cls.NumTypeParameters(thread), tas.Length());
        EXPECT(tas.IsInstantiated() || !tas.IsUninstantiatedIdentity());
      }
    }

    const classid_t* interfaces = class_table->GetInterfaces(cid);
    interfaces_ta = class_table->GetInterfacesTA(cid);
    EXPECT(!interfaces_ta.IsNull());
    EXPECT(interfaces_ta.IsOld());
    if (interfaces == nullptr) {
      EXPECT(interfaces_ta.ptr() == Object::empty_array().ptr());
    } else {
      const intptr_t iface_len = interfaces[ClassTable::kInterfacesLengthIndex];
      EXPECT_GE(iface_len, 1);
      EXPECT_EQ(iface_len, interfaces_ta.Length());
      for (intptr_t i = 0; i < iface_len; i++) {
        const classid_t iface_cid =
            interfaces[ClassTable::kInterfacesFirstElementIndex + i];
        EXPECT(class_table->HasValidClassAt(iface_cid));
        // No duplicates and disjoint from `bases`.
        EXPECT(seen_cids.insert(iface_cid).second);
        iface_cls = class_table->At(iface_cid);
        elem = interfaces_ta.At(i);
        if (elem.ptr() == Object::sentinel().ptr()) {
          EXPECT_GT(iface_cls.NumTypeParameters(thread), 0);
        } else if (!elem.IsNull()) {
          EXPECT(elem.IsTypeArguments());
          tas ^= elem.ptr();
          EXPECT(tas.IsOld());
          EXPECT(tas.IsCanonical());
          EXPECT_EQ(iface_cls.NumTypeParameters(thread), tas.Length());
          EXPECT(tas.IsInstantiated() || !tas.IsUninstantiatedIdentity());
        }
      }
    }
  }

  // Internal-only VM classes must not be populated, and GetBasesTA /
  // GetInterfacesTA must return Array::null() (never raw nullptr) for
  // unpopulated entries.
  EXPECT(class_table->GetBases(kClassCid) == nullptr);
  bases_ta = class_table->GetBasesTA(kClassCid);
  EXPECT(bases_ta.IsNull());
  EXPECT(class_table->GetInterfaces(kClassCid) == nullptr);
  interfaces_ta = class_table->GetInterfacesTA(kClassCid);
  EXPECT(interfaces_ta.IsNull());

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
  const Class& double_cls = lookup_core("double");
  EXPECT(!double_cls.IsNull());
  const Class& string_cls = lookup_core("String");
  EXPECT(!string_cls.IsNull());
  const Class& comparable_cls = lookup_core("Comparable");
  EXPECT(!comparable_cls.IsNull());
  const Class& pattern_cls = lookup_core("Pattern");
  EXPECT(!pattern_cls.IsNull());
  const Class& function_cls = lookup_core("Function");
  EXPECT(!function_cls.IsNull());

  AssertClassIdsContent(class_table->GetBases(kInstanceCid), {kInstanceCid});
  AssertClassIdsContent(class_table->GetBases(kBoolCid),
                        {kInstanceCid, kBoolCid});
  AssertClassIdsContent(class_table->GetBases(kNullCid),
                        {kInstanceCid, kNullCid});
  AssertClassIdsContent(class_table->GetBases(kDoubleCid),
                        {kInstanceCid, kDoubleCid});
  AssertClassIdsContent(class_table->GetBases(kSmiCid),
                        {kInstanceCid, kIntegerCid, kSmiCid});
  AssertClassIdsContent(class_table->GetBases(kMintCid),
                        {kInstanceCid, kIntegerCid, kMintCid});
  AssertClassIdsContent(class_table->GetBases(kOneByteStringCid),
                        {kInstanceCid, string_base.id(), kOneByteStringCid});
  AssertClassIdsContent(class_table->GetBases(kTwoByteStringCid),
                        {kInstanceCid, string_base.id(), kTwoByteStringCid});
  AssertClassIdsContent(class_table->GetBases(kClosureCid),
                        {kInstanceCid, kClosureCid});
  AssertClassIdsContent(class_table->GetBases(num_cls.id()),
                        {kInstanceCid, num_cls.id()});
  AssertClassIdsContent(class_table->GetBases(int_cls.id()),
                        {kInstanceCid, num_cls.id(), int_cls.id()});
  AssertClassIdsContent(class_table->GetBases(string_cls.id()),
                        {kInstanceCid, string_cls.id()});
  AssertClassIdsContent(class_table->GetBases(comparable_cls.id()),
                        {kInstanceCid, comparable_cls.id()});
  EXPECT(class_table->GetBases(kArrayCid) != nullptr);
  EXPECT(class_table->GetBases(kImmutableArrayCid) != nullptr);
  EXPECT(class_table->GetBases(kGrowableObjectArrayCid) != nullptr);

  // Spot-check superinterface chains, including those inherited via `extends`.
  auto check_iface_ta = [&](intptr_t cid, const char* expected) {
    const Array& ta = Array::Handle(zone, class_table->GetInterfacesTA(cid));
    EXPECT_STREQ(expected, TypeArgumentsArrayToString(zone, ta).c_str());
  };
  AssertClassIdsContent(class_table->GetInterfaces(kInstanceCid), {});
  check_iface_ta(kInstanceCid, "[]");
  AssertClassIdsContent(class_table->GetInterfaces(num_cls.id()),
                        {comparable_cls.id()});
  check_iface_ta(num_cls.id(), "[<Type: num>]");
  AssertClassIdsContent(class_table->GetInterfaces(int_cls.id()),
                        {comparable_cls.id()});
  check_iface_ta(int_cls.id(), "[<Type: num>]");
  EXPECT(class_table->GetInterfacesTA(int_cls.id()) ==
         class_table->GetInterfacesTA(num_cls.id()));
  AssertClassIdsContent(class_table->GetInterfaces(kIntegerCid),
                        {int_cls.id(), num_cls.id(), comparable_cls.id()});
  check_iface_ta(kIntegerCid, "[null, null, <Type: num>]");
  AssertClassIdsContent(class_table->GetInterfaces(kSmiCid),
                        {int_cls.id(), num_cls.id(), comparable_cls.id()});
  check_iface_ta(kSmiCid, "[null, null, <Type: num>]");
  EXPECT(class_table->GetInterfacesTA(kSmiCid) ==
         class_table->GetInterfacesTA(kIntegerCid));
  AssertClassIdsContent(class_table->GetInterfaces(kDoubleCid),
                        {double_cls.id(), num_cls.id(), comparable_cls.id()});
  check_iface_ta(kDoubleCid, "[null, null, <Type: num>]");
  AssertClassIdsContent(
      class_table->GetInterfaces(kOneByteStringCid),
      {string_cls.id(), comparable_cls.id(), pattern_cls.id()});
  check_iface_ta(kOneByteStringCid, "[null, <Type: String>, null]");
  EXPECT(class_table->GetInterfacesTA(kOneByteStringCid) ==
         class_table->GetInterfacesTA(string_base.id()));
  // `_Closure` implements `Function`.
  AssertClassIdsContent(class_table->GetInterfaces(kClosureCid),
                        {function_cls.id()});
  check_iface_ta(kClosureCid, "[null]");
}

}  // namespace dart
