(module $M2
  (type $JSExternWrapper <...>)
  (global $S.short_shared (import "S" "short_shared") (ref $JSExternWrapper))
  (table $M.cross-module-funcs-0 (import "M" "cross-module-funcs-0") 8 funcref)
  (elem $M.cross-module-funcs-0
    (set 1 (ref.func $useD2Short))
    (set 4 (ref.func $useD2Long)))
  (@binaryen.inline 0)
  (func $useD2Long (result (ref $JSExternWrapper))
    i32.const 7
    call_indirect (result (ref $JSExternWrapper))
  )
  (@binaryen.inline 0)
  (func $useD2Short (result (ref $JSExternWrapper))
    global.get $S.short_shared
  )
)