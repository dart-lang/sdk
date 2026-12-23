(module $M
  (type $JSExternWrapper <...>)
  (global $.short_main (import "" "short_main") (ref extern))
  (table $cross-module-funcs-0 (export "cross-module-funcs-0") 8 funcref)
  (global $"\"short_main\"" (ref $JSExternWrapper)
    (i32.const 67)
    (i32.const 0)
    (global.get $.short_main)
    (struct.new $JSExternWrapper))
  (func $$boxString (export "$boxString") (param $var0 (ref extern)) (result (ref $JSExternWrapper))
    i32.const 67
    i32.const 0
    local.get $var0
    struct.new $JSExternWrapper
  )
)