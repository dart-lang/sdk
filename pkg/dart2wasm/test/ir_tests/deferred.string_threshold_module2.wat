(module $M2
  (type $JSExternWrapper <...>)
  (global $.short_shared (import "" "short_shared") (ref extern))
  (table $M.cross-module-funcs-0 (import "M" "cross-module-funcs-0") 7 funcref)
  (global $"\"short_shared\"" (ref $JSExternWrapper)
    (i32.const 67)
    (i32.const 0)
    (global.get $.short_shared)
    (struct.new $JSExternWrapper))
  (elem $M.cross-module-funcs-0
    (set 1 (ref.func $useD2Short))
    (set 2 (ref.func $checkIdentical))
    (set 4 (ref.func $useD2Long)))
  (@binaryen.inline 0)
  (func $checkIdentical (param $var0 (ref $JSExternWrapper)) (param $var1 (ref $JSExternWrapper)) (result i32)
    local.get $var0
    struct.get $JSExternWrapper $_externRef
    local.get $var1
    struct.get $JSExternWrapper $_externRef
    i32.const 5
    call_indirect (param externref externref) (result i32)
  )
  (@binaryen.inline 0)
  (func $useD2Long (result (ref $JSExternWrapper))
    i32.const 6
    call_indirect (result (ref $JSExternWrapper))
  )
  (@binaryen.inline 0)
  (func $useD2Short (result (ref $JSExternWrapper))
    global.get $"\"short_shared\""
  )
)