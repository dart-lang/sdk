(module $M1
  (type $JSExternWrapper <...>)
  (global $.short_shared (import "" "short_shared") (ref extern))
  (table $M.cross-module-funcs-0 (import "M" "cross-module-funcs-0") 7 funcref)
  (global $"\"short_shared\"" (ref $JSExternWrapper)
    (i32.const 67)
    (i32.const 0)
    (global.get $.short_shared)
    (struct.new $JSExternWrapper))
  (elem $M.cross-module-funcs-0
    (set 0 (ref.func $useD1Short))
    (set 3 (ref.func $useD1Long)))
  (@binaryen.inline 0)
  (func $useD1Long (result (ref $JSExternWrapper))
    i32.const 6
    call_indirect (result (ref $JSExternWrapper))
  )
  (@binaryen.inline 0)
  (func $useD1Short (result (ref $JSExternWrapper))
    global.get $"\"short_shared\""
  )
)