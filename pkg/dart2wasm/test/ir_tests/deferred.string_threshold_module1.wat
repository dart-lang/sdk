(module $M1
  (type $JSExternWrapper <...>)
  (global $"\"short_main\"" (import "M" "global0") (ref $JSExternWrapper))
  (global $.short_single (import "" "short_single") (ref extern))
  (global $S.short_shared (import "S" "short_shared") (ref $JSExternWrapper))
  (table $M.cross-module-funcs-0 (import "M" "cross-module-funcs-0") 8 funcref)
  (global $"\"short_single\"" (ref $JSExternWrapper)
    (i32.const 67)
    (i32.const 0)
    (global.get $.short_single)
    (struct.new $JSExternWrapper))
  (elem $M.cross-module-funcs-0
    (set 0 (ref.func $useD1Short))
    (set 3 (ref.func $useD1Long))
    (set 5 (ref.func $useD1Main))
    (set 6 (ref.func $useD1Single)))
  (@binaryen.inline 0)
  (func $useD1Long (result (ref $JSExternWrapper))
    i32.const 7
    call_indirect (result (ref $JSExternWrapper))
  )
  (@binaryen.inline 0)
  (func $useD1Main (result (ref $JSExternWrapper))
    global.get $"\"short_main\""
  )
  (@binaryen.inline 0)
  (func $useD1Short (result (ref $JSExternWrapper))
    global.get $S.short_shared
  )
  (@binaryen.inline 0)
  (func $useD1Single (result (ref $JSExternWrapper))
    global.get $"\"short_single\""
  )
)