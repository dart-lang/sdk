(module $M
  (type $#Top (sub (struct
    (field $#classId i32))))
  (type $BoxedInt (sub final $#Top (struct
    (field $#classId i32)
    (field $value i64))))
  (type $JSExternWrapper (sub $#Top (struct
    (field $#classId i32)
    (field $_externRef (ref extern)))))
  (func $"dart2wasm.M (import)" (import "dart2wasm" "M") (param externref) (result externref))
  (func $"dart2wasm.R (import)" (import "dart2wasm" "R") (param externref) (result externref))
  (global $"\"intValueNullable\"" (ref $JSExternWrapper) <...>)
  (global $"intValueNullable initialized" (mut i32) <...>)
  (global $intValueNullable (mut (ref null $BoxedInt)) <...>)
  (func $intValue implicit getter (result i64) <...>)
  (func $ktrue implicit getter (result i32) <...>)
  (func $_throwLateErrorFieldADI (param $var0 (ref $JSExternWrapper)) <...>)
  (func $jsifyInt (param $var0 i64) (result (ref extern)) <...>)
  (func $sinkInt (param $var0 i64) <...>)
  (func $sinkIntNullable (param $var0 (ref null $BoxedInt)) <...>)
  (@binaryen.inline 0)
  (func $testIntConstant
    i64.const 1
    call $jsifyInt
    call $"dart2wasm.R (import)"
    call $toDartInt
    call $sinkInt
  )
  (@binaryen.inline 0)
  (func $testIntConstantNullable
    ref.null noextern
    call $"dart2wasm.M (import)"
    call $toDartNullableInt
    call $sinkIntNullable
  )
  (@binaryen.inline 0)
  (func $testIntValue
    call $"intValue implicit getter"
    call $jsifyInt
    call $"dart2wasm.R (import)"
    call $toDartInt
    call $sinkInt
  )
  (@binaryen.inline 0)
  (func $testIntValueNullable
    (local $var0 (ref null $BoxedInt))
    global.get $"intValueNullable initialized"
    if (result (ref null $BoxedInt))
      global.get $intValueNullable
    else
      call $"ktrue implicit getter"
      if (result (ref null $BoxedInt))
        i32.const 58
        call $"intValue implicit getter"
        struct.new $BoxedInt
      else
        ref.null none
      end
      local.set $var0
      global.get $"intValueNullable initialized"
      if
        global.get $"\"intValueNullable\""
        call $_throwLateErrorFieldADI
        unreachable
      end
      local.get $var0
      global.set $intValueNullable
      i32.const 1
      global.set $"intValueNullable initialized"
      local.get $var0
    end
    local.tee $var0
    ref.is_null
    if (result externref)
      ref.null noextern
    else
      local.get $var0
      struct.get $BoxedInt $value
      call $jsifyInt
    end
    call $"dart2wasm.M (import)"
    call $toDartNullableInt
    call $sinkIntNullable
  )
  (func $toDartInt (param $var0 externref) (result i64) <...>)
  (func $toDartNullableInt (param $var0 externref) (result (ref null $BoxedInt)) <...>)
)