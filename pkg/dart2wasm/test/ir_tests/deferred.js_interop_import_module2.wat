(module $M2
  (type $JSExternWrapper <...>)
  (func $"dart2wasm.N (import)" (import "dart2wasm" "N") (param externref) (result externref))
  (table $M.cross-module-funcs-0 (import "M" "cross-module-funcs-0") 5 funcref)
  (elem $M.cross-module-funcs-0
    (set 1 (ref.func $useD2)))
  (@binaryen.inline 0)
  (func $useD2 (param $var0 (ref $JSExternWrapper)) (result (ref $JSExternWrapper))
    block $label0 (result (ref $JSExternWrapper))
      local.get $var0
      struct.get $JSExternWrapper $_externRef
      call $"dart2wasm.N (import)"
      i32.const 3
      call_indirect (param externref) (result (ref null $JSExternWrapper))
      br_on_non_null $label0
      i32.const 4
      call_indirect 
      unreachable
    end $label0
  )
)