(module $M
  (type $JSExternWrapper <...>)
  (table $cross-module-funcs-0 (export "cross-module-funcs-0") 5 funcref)
  (elem $cross-module-funcs-0
    (set 2 (ref.func $WasmExternRef.nullRef))
    (set 3 (ref.func $JSValue.box))
    (set 4 (ref.func $_TypeError._throwNullCheckErrorWithCurrentStack)))
  (func $JSValue.box (param $var0 externref) (result (ref null $JSExternWrapper)) <...>)
  (func $WasmExternRef.nullRef (result externref) <...>)
  (func $_TypeError._throwNullCheckErrorWithCurrentStack  <...>)
)