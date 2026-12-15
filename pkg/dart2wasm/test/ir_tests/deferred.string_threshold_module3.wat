(module $M3
  (type $JSExternWrapper <...>)
  (global $.long_shared_string_constant_that_exceeds_the_minimum_length_threshold_so_it_is_deduplicated_into_a_single_shared_deferred_wasm_module_across_deferred_imports (import "" "long_shared_string_constant_that_exceeds_the_minimum_length_threshold_so_it_is_deduplicated_into_a_single_shared_deferred_wasm_module_across_deferred_imports") (ref extern))
  (global $"\"long_shared_string_constant_th<...>\"" (ref $JSExternWrapper)
    (i32.const 67)
    (i32.const 0)
    (global.get $.long_shared_string_constant_that_exceeds_the_minimum_length_threshold_so_it_is_deduplicated_into_a_single_shared_deferred_wasm_module_across_deferred_imports)
    (struct.new $JSExternWrapper))
)