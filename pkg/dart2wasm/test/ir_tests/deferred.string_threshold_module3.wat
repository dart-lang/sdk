(module $M3
  (type $JSExternWrapper <...>)
  (global $.long_shared13 (import "" "long_shared13") (ref extern))
  (global $"\"long_shared13\"" (ref $JSExternWrapper)
    (i32.const 67)
    (i32.const 0)
    (global.get $.long_shared13)
    (struct.new $JSExternWrapper))
  (@binaryen.inline 0)
  (func $checkIdentical (param $var0 (ref $JSExternWrapper)) (param $var1 (ref $JSExternWrapper)) (result i32)
    local.get $var0
    local.get $var1
    ref.eq
  )
)