(module $M
  (@binaryen.removable.if.unused)
  (func $"wasm:js-string.equals (import)" (import "wasm:js-string" "equals") (param externref externref) (result i32))
  (table $cross-module-funcs-0 (export "cross-module-funcs-0") 7 funcref)
  (elem $cross-module-funcs-0
    (set 5 (ref.func $"wasm:js-string.equals (import)")))
)