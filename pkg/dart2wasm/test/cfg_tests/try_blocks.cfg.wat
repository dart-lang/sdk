(module $M
  (type $#Top <...>)
  (type $Object <...>)
  (tag $WebAssembly.JSTag (import "WebAssembly" "JSTag") (param externref))
  (tag $tag0 (param (ref $#Top) (ref $Object)))
  (func $boxJsException (param $ref externref) (result (ref $#Top)) <...>)
  (func $mayThrow (param $var0 i64) <...>)
  (@binaryen.inline 0)
  (func $tryCatchRethrow (param $var0 i64) (result (ref null $#Top))
    (local $var1 i64)
    (local $var2 nullref)
    (local $var3 (ref null $#Top))
    (local $var4 i32)
    (local $var5 exnref)
    ;;   v16 = 🎯Constant(0)
    i64.const 0
    local.set $var1
    ;;   v26 = 🎯Constant(null)
    ref.null none
    local.set $var2
    ;;   🎯TryEntry(try-body: B2, catch-block: B3)
    block $label0
      block $label1 (result externref) (result (ref exn))
        block $label2 (result (ref $#Top)) (result (ref $Object)) (result (ref exn))
          try_table $label3 (catch_ref $tag0 $label2) (catch_ref $WebAssembly.JSTag $label1)
            ;;   🎯DirectCall mayThrow(v1)
            local.get $var0
            call $mayThrow
            ref.null none
            drop
            ;;   🎯Return(v26)
            local.get $var2
            return
          end
          unreachable
        end $label2
        ;; 🎯B3 = CatchBlock()
        local.set $var5
        drop
        local.set $var3
        br $label0
      end $label1
      local.set $var5
      call $boxJsException
      local.set $var3
    end $label0
    ;;   v17 = 🎯Comparison int <(v1, v16)
    local.get $var0
    local.get $var1
    i64.lt_s
    local.set $var4
    block $label4
      block $label5
        ;;   🎯Branch(v17, true: B18, false: B19)
        local.get $var4
        br_if $label5
        br $label4
      end $label5
      ;;   🎯Throw(v9, v10)
      local.get $var5
      throw_ref
    end $label4
    ;;   🎯Return(v9)
    local.get $var3
    return
  )
  (@binaryen.inline 0)
  (func $tryCatchSimple (param $var0 i64) (result i64)
    (local $var1 i64)
    (local $var2 i64)
    (local $var3 i64)
    (local $var4 i64)
    (local $var5 i64)
    ;;   v2 = 🎯Constant(10)
    i64.const 10
    local.set $var1
    ;;   v9 = 🎯Constant(20)
    i64.const 20
    local.set $var2
    ;;   v12 = 🎯Constant(1)
    i64.const 1
    local.set $var3
    ;;   v31 = 🎯Constant(-1)
    i64.const -1
    local.set $var4
    ;;   🎯TryEntry(try-body: B4, catch-block: B5)
    block $label0
      block $label1 (result externref)
        block $label2 (result (ref $#Top)) (result (ref $Object))
          try_table $label3 (catch $tag0 $label2) (catch $WebAssembly.JSTag $label1)
            ;;   🎯ExceptionalInput(local, v2)
            local.get $var1
            local.set $var5
            ;;   🎯DirectCall mayThrow(v1)
            local.get $var0
            call $mayThrow
            ref.null none
            drop
            ;;   🎯ExceptionalInput(local, v9)
            local.get $var2
            local.set $var5
            ;;   v32 = 🎯BinaryIntOp +(v1, v31)
            local.get $var0
            local.get $var4
            i64.add
            local.set $var4
            ;;   🎯DirectCall mayThrow(v32)
            local.get $var4
            call $mayThrow
            ref.null none
            drop
            ;;   🎯Return(v9)
            local.get $var2
            return
          end
          unreachable
        end $label2
        ;; 🎯B5 = CatchBlock()
        drop
        drop
        br $label0
      end $label1
      drop
    end $label0
    ;;   v28 = 🎯Parameter(local)
    local.get $var5
    local.set $var2
    ;;   v24 = 🎯BinaryIntOp +(v28, v12)
    local.get $var2
    local.get $var3
    i64.add
    local.set $var3
    ;;   🎯Return(v24)
    local.get $var3
    return
  )
  (@binaryen.inline 0)
  (func $tryFinally (param $var0 i64) (result i64)
    (local $var1 i64)
    (local $var2 i64)
    (local $var3 i64)
    (local $var4 i32)
    (local $var5 exnref)
    ;;   v2 = 🎯Constant(0)
    i64.const 0
    local.set $var1
    ;;   v14 = 🎯Constant(10)
    i64.const 10
    local.set $var2
    ;;   v39 = 🎯Constant(20)
    i64.const 20
    local.set $var3
    ;;   v1 = 🎯Parameter(x)
    block $label0
      block $label1
        ;;   🎯TryEntry(try-body: B4, catch-block: B5)
        block $label2
          block $label3 (result externref) (result (ref exn))
            block $label4 (result (ref $#Top)) (result (ref $Object)) (result (ref exn))
              try_table $label5 (catch_ref $tag0 $label4) (catch_ref $WebAssembly.JSTag $label3)
                ;;   v8 = 🎯Comparison int ==(v1, v2)
                local.get $var0
                local.get $var1
                i64.eq
                local.set $var4
                block $label6
                  block $label7
                    ;;   🎯Branch(v8, true: B9, false: B10)
                    local.get $var4
                    br_if $label7
                    br $label6
                  end $label7
                  ;;   🎯Goto(B15)
                  br $label1
                end $label6
                ;;   🎯DirectCall mayThrow(v1)
                local.get $var0
                call $mayThrow
                ref.null none
                drop
                ;;   🎯Goto(B19)
                br $label0
              end
              unreachable
            end $label4
            ;; 🎯B5 = CatchBlock()
            local.set $var5
            drop
            drop
            br $label2
          end $label3
          local.set $var5
          drop
        end $label2
        ;;   🎯DirectCall mayThrow(v2)
        local.get $var1
        call $mayThrow
        ref.null none
        drop
        ;;   🎯Throw(v21, v22)
        local.get $var5
        throw_ref
      end $label1
      ;;   🎯DirectCall mayThrow(v2)
      local.get $var1
      call $mayThrow
      ref.null none
      drop
      ;;   🎯Return(v14)
      local.get $var2
      return
    end $label0
    ;;   🎯DirectCall mayThrow(v2)
    local.get $var1
    call $mayThrow
    ref.null none
    drop
    ;;   🎯Return(v39)
    local.get $var3
    return
  )
)