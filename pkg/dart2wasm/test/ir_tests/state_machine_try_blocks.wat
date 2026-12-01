(module $M
  (type $"<context file:///.../state_machine_try_blocks.dart:14:39>" <...>)
  (type $"<context file:///.../state_machine_try_blocks.dart:25:41>" <...>)
  (type $#Top <...>)
  (type $BoxedInt <...>)
  (type $JSExternWrapper <...>)
  (type $JavaScriptStack <...>)
  (type $Object <...>)
  (type $_InterfaceType <...>)
  (type $_SyncStarIterable <...>)
  (rec
    (type $_SyncStarIterator <...>)
    (type $_SuspendState <...>)
    (type $type0 <...>)
  )
  (type $_Type <...>)
  (tag $WebAssembly.JSTag (import "WebAssembly" "JSTag") (param externref))
  (tag $tag0 (param (ref $#Top) (ref $Object)))
  (global $"\"dart error\"" (ref $JSExternWrapper) <...>)
  (global $1 (ref $BoxedInt) <...>)
  (global $2 (ref $BoxedInt) <...>)
  (global $3 (ref $BoxedInt) <...>)
  (global $4 (ref $BoxedInt) <...>)
  (global $5 (ref $BoxedInt) <...>)
  (global $_InterfaceType (ref $_InterfaceType) <...>)
  (global $_InterfaceType (ref $_InterfaceType) <...>)
  (global $global0 (ref $type0) <...>)
  (global $global2 (ref $type0) <...>)
  (func $"testStateMachineTryCatch inner" (param $var0 (ref $_SuspendState)) (param $var1 (ref null $#Top)) (param $var2 (ref null $Object)) (result i32)
    (local $context (ref null $"<context file:///.../state_machine_try_blocks.dart:14:39>"))
    (local $targetIndex i32)
    (local $var3 (ref null $"<context file:///.../state_machine_try_blocks.dart:14:39>"))
    (local $var4 (ref $Object))
    (local $var5 (ref $#Top))
    (local $var6 externref)
    (local $var7 (ref $Object))
    (local $var8 (ref $#Top))
    (local $var9 externref)
    (local $var10 (ref $#Top))
    (local $var11 (ref $Object))
    (local $var12 (ref $Object))
    (local $var13 (ref $#Top))
    (local $var14 externref)
    (local $var15 (ref $Object))
    (local $var16 (ref $#Top))
    (local $var17 externref)
    (local $var18 (ref $Object))
    (local $var19 (ref $#Top))
    (local $var20 externref)
    (local $var21 (ref $Object))
    (local $var22 (ref $#Top))
    (local $var23 externref)
    ;; Iterable<int> testStateMachineTryCatch🎯() sync* { file:///.../state_machine_try_blocks.dart:14
    local.get $var0
    struct.get $_SuspendState $_targetIndex
    local.set $targetIndex
    loop $label0 i32
      block $label1
        block $label2
          block $label3
            block $label4
              block $label5
                block $label6
                  block $label7
                    block $label8
                      block $label9
                        local.get $targetIndex
                        br_table $label9 $label8 $label7 $label6 $label5 $label4 $label3 $label2 $label1
                      end $label9
                      local.get $var0
                      struct.get $_SuspendState $_context
                      ref.cast null $"<context file:///.../state_machine_try_blocks.dart:14:39>"
                      local.set $context
                      struct.new_default $"<context file:///.../state_machine_try_blocks.dart:14:39>"
                      local.set $var3
                      ;; <unmapped>
                      local.get $var3
                      i64.const 0
                      struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field0
                      block $label10
                        block $label11 (result (ref $#Top)) (result (ref $Object))
                          block $label12 (result externref)
                            try_table $label13 (catch $tag0 $label11) (catch $WebAssembly.JSTag $label12)
                              ;;   🎯try {    file:///.../state_machine_try_blocks.dart:15
                              block $label14
                                block $label15 (result (ref $#Top)) (result (ref $Object))
                                  block $label16 (result externref)
                                    try_table $label17 (catch $tag0 $label15) (catch $WebAssembly.JSTag $label16)
                                      ;;     🎯yield 1; file:///.../state_machine_try_blocks.dart:16
                                      local.get $var0
                                      struct.get $_SuspendState $_iterator
                                      ;;     yield 🎯1;
                                      global.get $1
                                      ;;     🎯yield 1;
                                      struct.set $_SyncStarIterator $_current
                                      local.get $var0
                                      local.get $var3
                                      struct.set $_SuspendState $_context
                                      local.get $var0
                                      i32.const 1
                                      struct.set $_SuspendState $_targetIndex
                                      i32.const 1
                                      return
                                    end
                                    unreachable
                                  end $label16
                                  local.tee $var6
                                  call $boxJsException
                                  local.set $var5
                                  local.get $var6
                                  call $jsExceptionStackTrace
                                  local.set $var4
                                  local.get $var0
                                  local.get $var5
                                  struct.set $_SuspendState $_currentException
                                  local.get $var0
                                  local.get $var4
                                  struct.set $_SuspendState $_currentExceptionStackTrace
                                  br $label7
                                end $label15
                                local.set $var4
                                local.set $var5
                                local.get $var0
                                local.get $var5
                                struct.set $_SuspendState $_currentException
                                local.get $var0
                                local.get $var4
                                struct.set $_SuspendState $_currentExceptionStackTrace
                                br $label7
                              end
                              br $label10
                            end
                            unreachable
                          end $label12
                          local.tee $var9
                          call $boxJsException
                          local.set $var8
                          local.get $var9
                          call $jsExceptionStackTrace
                          local.set $var7
                          local.get $var3
                          i64.const 2
                          struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field0
                          local.get $var3
                          local.get $var8
                          struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field1
                          local.get $var3
                          local.get $var7
                          struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field2
                          local.get $var0
                          local.get $var8
                          struct.set $_SuspendState $_currentException
                          local.get $var0
                          local.get $var7
                          struct.set $_SuspendState $_currentExceptionStackTrace
                          br $label4
                        end $label11
                        local.set $var7
                        local.set $var8
                        local.get $var3
                        i64.const 2
                        struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field0
                        local.get $var3
                        local.get $var8
                        struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field1
                        local.get $var3
                        local.get $var7
                        struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field2
                        local.get $var0
                        local.get $var8
                        struct.set $_SuspendState $_currentException
                        local.get $var0
                        local.get $var7
                        struct.set $_SuspendState $_currentExceptionStackTrace
                        br $label4
                      end $label10
                    end $label8
                    block $label18
                      block $label19 (result (ref $#Top)) (result (ref $Object))
                        block $label20 (result externref)
                          try_table $label21 (catch $tag0 $label19) (catch $WebAssembly.JSTag $label20)
                            local.get $var0
                            struct.get $_SuspendState $_context
                            ref.cast null $"<context file:///.../state_machine_try_blocks.dart:14:39>"
                            local.set $var3
                            ;;     throw 🎯"dart error"; file:///.../state_machine_try_blocks.dart:17
                            global.get $"\"dart error\""
                            ;;     🎯throw "dart error";
                            local.set $var10
                            call $StackTrace.current
                            local.set $var11
                            local.get $var3
                            i64.const 2
                            struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field0
                            local.get $var3
                            local.get $var10
                            struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field1
                            local.get $var3
                            local.get $var11
                            struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field2
                            local.get $var10
                            local.get $var11
                            call $Error._throw
                            unreachable
                            ;;   🎯try {      file:///.../state_machine_try_blocks.dart:15
                          end
                          unreachable
                        end $label20
                        local.tee $var14
                        call $boxJsException
                        local.set $var13
                        local.get $var14
                        call $jsExceptionStackTrace
                        local.set $var12
                        local.get $var3
                        i64.const 2
                        struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field0
                        local.get $var3
                        local.get $var13
                        struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field1
                        local.get $var3
                        local.get $var12
                        struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field2
                        local.get $var0
                        local.get $var13
                        struct.set $_SuspendState $_currentException
                        local.get $var0
                        local.get $var12
                        struct.set $_SuspendState $_currentExceptionStackTrace
                        br $label7
                      end $label19
                      local.set $var12
                      local.set $var13
                      local.get $var3
                      i64.const 2
                      struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field0
                      local.get $var3
                      local.get $var13
                      struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field1
                      local.get $var3
                      local.get $var12
                      struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field2
                      local.get $var0
                      local.get $var13
                      struct.set $_SuspendState $_currentException
                      local.get $var0
                      local.get $var12
                      struct.set $_SuspendState $_currentExceptionStackTrace
                      br $label7
                    end
                  end $label7
                  block $label22
                    block $label23 (result (ref $#Top)) (result (ref $Object))
                      block $label24 (result externref)
                        try_table $label25 (catch $tag0 $label23) (catch $WebAssembly.JSTag $label24)
                          local.get $var3
                          local.get $var0
                          struct.get $_SuspendState $_currentException
                          ref.as_non_null
                          struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field3
                          local.get $var3
                          local.get $var0
                          struct.get $_SuspendState $_currentExceptionStackTrace
                          struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field4
                          ;;     🎯yield 2;   file:///.../state_machine_try_blocks.dart:19
                          local.get $var0
                          struct.get $_SuspendState $_iterator
                          ;;     yield 🎯2;
                          global.get $2
                          ;;     🎯yield 2;
                          struct.set $_SyncStarIterator $_current
                          local.get $var0
                          local.get $var3
                          struct.set $_SuspendState $_context
                          local.get $var0
                          i32.const 3
                          struct.set $_SuspendState $_targetIndex
                          i32.const 1
                          return
                        end
                        unreachable
                      end $label24
                      local.tee $var17
                      call $boxJsException
                      local.set $var16
                      local.get $var17
                      call $jsExceptionStackTrace
                      local.set $var15
                      local.get $var3
                      i64.const 2
                      struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field0
                      local.get $var3
                      local.get $var16
                      struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field1
                      local.get $var3
                      local.get $var15
                      struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field2
                      local.get $var0
                      local.get $var16
                      struct.set $_SuspendState $_currentException
                      local.get $var0
                      local.get $var15
                      struct.set $_SuspendState $_currentExceptionStackTrace
                      br $label4
                    end $label23
                    local.set $var15
                    local.set $var16
                    local.get $var3
                    i64.const 2
                    struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field0
                    local.get $var3
                    local.get $var16
                    struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field1
                    local.get $var3
                    local.get $var15
                    struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field2
                    local.get $var0
                    local.get $var16
                    struct.set $_SuspendState $_currentException
                    local.get $var0
                    local.get $var15
                    struct.set $_SuspendState $_currentExceptionStackTrace
                    br $label4
                  end
                end $label6
                block $label26
                  block $label27 (result (ref $#Top)) (result (ref $Object))
                    block $label28 (result externref)
                      try_table $label29 (catch $tag0 $label27) (catch $WebAssembly.JSTag $label28)
                        local.get $var0
                        struct.get $_SuspendState $_context
                        ref.cast null $"<context file:///.../state_machine_try_blocks.dart:14:39>"
                        local.set $var3
                        ;; <unmapped>
                        local.get $var3
                        struct.get $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field3
                        drop
                        local.get $var3
                        struct.get $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field4
                        drop
                        ;;   🎯try {          file:///.../state_machine_try_blocks.dart:15
                        br $label5
                      end
                      unreachable
                    end $label28
                    local.tee $var20
                    call $boxJsException
                    local.set $var19
                    local.get $var20
                    call $jsExceptionStackTrace
                    local.set $var18
                    local.get $var3
                    i64.const 2
                    struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field0
                    local.get $var3
                    local.get $var19
                    struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field1
                    local.get $var3
                    local.get $var18
                    struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field2
                    local.get $var0
                    local.get $var19
                    struct.set $_SuspendState $_currentException
                    local.get $var0
                    local.get $var18
                    struct.set $_SuspendState $_currentExceptionStackTrace
                    br $label4
                  end $label27
                  local.set $var18
                  local.set $var19
                  local.get $var3
                  i64.const 2
                  struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field0
                  local.get $var3
                  local.get $var19
                  struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field1
                  local.get $var3
                  local.get $var18
                  struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field2
                  local.get $var0
                  local.get $var19
                  struct.set $_SuspendState $_currentException
                  local.get $var0
                  local.get $var18
                  struct.set $_SuspendState $_currentExceptionStackTrace
                  br $label4
                end
              end $label5
              block $label30
                block $label31 (result (ref $#Top)) (result (ref $Object))
                  block $label32 (result externref)
                    try_table $label33 (catch $tag0 $label31) (catch $WebAssembly.JSTag $label32)
                      ;; <unmapped>
                      local.get $var3
                      i64.const 0
                      struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field0
                      br $label4
                    end
                    unreachable
                  end $label32
                  local.tee $var23
                  call $boxJsException
                  local.set $var22
                  local.get $var23
                  call $jsExceptionStackTrace
                  local.set $var21
                  local.get $var3
                  i64.const 2
                  struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field0
                  local.get $var3
                  local.get $var22
                  struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field1
                  local.get $var3
                  local.get $var21
                  struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field2
                  local.get $var0
                  local.get $var22
                  struct.set $_SuspendState $_currentException
                  local.get $var0
                  local.get $var21
                  struct.set $_SuspendState $_currentExceptionStackTrace
                  br $label4
                end $label31
                local.set $var21
                local.set $var22
                local.get $var3
                i64.const 2
                struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field0
                local.get $var3
                local.get $var22
                struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field1
                local.get $var3
                local.get $var21
                struct.set $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field2
                local.get $var0
                local.get $var22
                struct.set $_SuspendState $_currentException
                local.get $var0
                local.get $var21
                struct.set $_SuspendState $_currentExceptionStackTrace
                br $label4
              end
            end $label4
            ;;     🎯yield 3;                 file:///.../state_machine_try_blocks.dart:21
            local.get $var0
            struct.get $_SuspendState $_iterator
            ;;     yield 🎯3;
            global.get $3
            ;;     🎯yield 3;
            struct.set $_SyncStarIterator $_current
            local.get $var0
            local.get $var3
            struct.set $_SuspendState $_context
            local.get $var0
            i32.const 6
            struct.set $_SuspendState $_targetIndex
            i32.const 1
            return
          end $label3
          local.get $var0
          struct.get $_SuspendState $_context
          ref.cast null $"<context file:///.../state_machine_try_blocks.dart:14:39>"
          local.set $var3
          ;; <unmapped>
          local.get $var3
          struct.get $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field0
          drop
          local.get $var3
          struct.get $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field1
          drop
          local.get $var3
          struct.get $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field2
          drop
          local.get $var3
          struct.get $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field0
          i32.wrap_i64
          i32.eqz
          if
            br $label2
          end
          local.get $var3
          struct.get $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field0
          i32.wrap_i64
          i32.const 1
          i32.eq
          if
            local.get $var0
            i32.const 8
            struct.set $_SuspendState $_targetIndex
            i32.const 0
            return
          end
          local.get $var3
          struct.get $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field0
          i32.wrap_i64
          i32.const 2
          i32.eq
          if
            local.get $var3
            struct.get $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field1
            ref.as_non_null
            local.get $var3
            struct.get $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field2
            ref.as_non_null
            throw $tag0
          end
          local.get $var3
          struct.get $"<context file:///.../state_machine_try_blocks.dart:14:39>" $field0
          i32.wrap_i64
          i32.const 3
          i32.sub
          local.set $targetIndex
          br $label0
        end $label2
        ;; Iterable<int> testStateMachineTryCatch🎯() sync* { file:///.../state_machine_try_blocks.dart:14
      end $label1
      local.get $var0
      i32.const 8
      struct.set $_SuspendState $_targetIndex
      i32.const 0
      return
    end $label0
    return
  )
  (func $"testStateMachineTryCatchJs inner" (param $var0 (ref $_SuspendState)) (param $var1 (ref null $#Top)) (param $var2 (ref null $Object)) (result i32)
    (local $context (ref null $"<context file:///.../state_machine_try_blocks.dart:25:41>"))
    (local $targetIndex i32)
    (local $var3 (ref null $"<context file:///.../state_machine_try_blocks.dart:25:41>"))
    (local $var4 (ref $Object))
    (local $var5 (ref $#Top))
    (local $var6 externref)
    (local $var7 (ref $Object))
    (local $var8 (ref $#Top))
    (local $var9 externref)
    ;; Iterable<int> testStateMachineTryCatchJs🎯() sync* { file:///.../state_machine_try_blocks.dart:25
    local.get $var0
    struct.get $_SuspendState $_targetIndex
    local.set $targetIndex
    loop $label0 i32
      block $label1
        block $label2
          block $label3
            block $label4
              block $label5
                block $label6
                  local.get $targetIndex
                  br_table $label6 $label5 $label4 $label3 $label2 $label1
                end $label6
                local.get $var0
                struct.get $_SuspendState $_context
                ref.cast null $"<context file:///.../state_machine_try_blocks.dart:25:41>"
                local.set $context
                struct.new_default $"<context file:///.../state_machine_try_blocks.dart:25:41>"
                local.set $var3
                ;;   🎯try {                  file:///.../state_machine_try_blocks.dart:26
                block $label7
                  block $label8 (result (ref $#Top)) (result (ref $Object))
                    block $label9 (result externref)
                      try_table $label10 (catch $tag0 $label8) (catch $WebAssembly.JSTag $label9)
                        ;;     🎯yield 4;     file:///.../state_machine_try_blocks.dart:27
                        local.get $var0
                        struct.get $_SuspendState $_iterator
                        ;;     yield 🎯4;
                        global.get $4
                        ;;     🎯yield 4;
                        struct.set $_SyncStarIterator $_current
                        local.get $var0
                        local.get $var3
                        struct.set $_SuspendState $_context
                        local.get $var0
                        i32.const 1
                        struct.set $_SuspendState $_targetIndex
                        i32.const 1
                        return
                      end
                      unreachable
                    end $label9
                    local.tee $var6
                    call $boxJsException
                    local.set $var5
                    local.get $var6
                    call $jsExceptionStackTrace
                    local.set $var4
                    local.get $var0
                    local.get $var5
                    struct.set $_SuspendState $_currentException
                    local.get $var0
                    local.get $var4
                    struct.set $_SuspendState $_currentExceptionStackTrace
                    br $label4
                  end $label8
                  local.set $var4
                  local.set $var5
                  local.get $var0
                  local.get $var5
                  struct.set $_SuspendState $_currentException
                  local.get $var0
                  local.get $var4
                  struct.set $_SuspendState $_currentExceptionStackTrace
                  br $label4
                end
              end $label5
              block $label11
                block $label12 (result (ref $#Top)) (result (ref $Object))
                  block $label13 (result externref)
                    try_table $label14 (catch $tag0 $label12) (catch $WebAssembly.JSTag $label13)
                      local.get $var0
                      struct.get $_SuspendState $_context
                      ref.cast null $"<context file:///.../state_machine_try_blocks.dart:25:41>"
                      local.set $var3
                      ;;   🎯try {            file:///.../state_machine_try_blocks.dart:26
                      br $label2
                    end
                    unreachable
                  end $label13
                  local.tee $var9
                  call $boxJsException
                  local.set $var8
                  local.get $var9
                  call $jsExceptionStackTrace
                  local.set $var7
                  local.get $var0
                  local.get $var8
                  struct.set $_SuspendState $_currentException
                  local.get $var0
                  local.get $var7
                  struct.set $_SuspendState $_currentExceptionStackTrace
                  br $label4
                end $label12
                local.set $var7
                local.set $var8
                local.get $var0
                local.get $var8
                struct.set $_SuspendState $_currentException
                local.get $var0
                local.get $var7
                struct.set $_SuspendState $_currentExceptionStackTrace
                br $label4
              end
            end $label4
            local.get $var0
            struct.get $_SuspendState $_currentException
            ref.as_non_null
            global.get $_InterfaceType
            call $_isSubtype
            i32.eqz
            if
              local.get $var0
              struct.get $_SuspendState $_currentException
              ref.as_non_null
              local.get $var0
              struct.get $_SuspendState $_currentExceptionStackTrace
              ref.as_non_null
              throw $tag0
            end
            local.get $var3
            local.get $var0
            struct.get $_SuspendState $_currentException
            ref.cast $JSExternWrapper
            struct.set $"<context file:///.../state_machine_try_blocks.dart:25:41>" $field0
            local.get $var3
            local.get $var0
            struct.get $_SuspendState $_currentExceptionStackTrace
            struct.set $"<context file:///.../state_machine_try_blocks.dart:25:41>" $field1
            ;;     🎯yield 5;                 file:///.../state_machine_try_blocks.dart:29
            local.get $var0
            struct.get $_SuspendState $_iterator
            ;;     yield 🎯5;
            global.get $5
            ;;     🎯yield 5;
            struct.set $_SyncStarIterator $_current
            local.get $var0
            local.get $var3
            struct.set $_SuspendState $_context
            local.get $var0
            i32.const 3
            struct.set $_SuspendState $_targetIndex
            i32.const 1
            return
          end $label3
          local.get $var0
          struct.get $_SuspendState $_context
          ref.cast null $"<context file:///.../state_machine_try_blocks.dart:25:41>"
          local.set $var3
          ;; <unmapped>
          local.get $var3
          struct.get $"<context file:///.../state_machine_try_blocks.dart:25:41>" $field0
          drop
          local.get $var3
          struct.get $"<context file:///.../state_machine_try_blocks.dart:25:41>" $field1
          drop
          ;;   🎯try {                        file:///.../state_machine_try_blocks.dart:26
          br $label2
        end $label2
        ;; Iterable<int> testStateMachineTryCatchJs🎯() sync* { file:///.../state_machine_try_blocks.dart:25
      end $label1
      local.get $var0
      i32.const 5
      struct.set $_SuspendState $_targetIndex
      i32.const 0
      return
    end
    return
  )
  (func $Error._throw (param $var0 (ref $#Top)) (param $var1 (ref $Object)) <...>)
  (func $StackTrace.current (result (ref $JavaScriptStack)) <...>)
  (func $_isSubtype (param $o (ref null $#Top)) (param $t (ref $_Type)) (result i32) <...>)
  (func $boxJsException (param $ref externref) (result (ref $#Top)) <...>)
  (func $jsExceptionStackTrace (param $ref externref) (result (ref $JavaScriptStack)) <...>)
  (func $testStateMachineTryCatch (result (ref $Object))
    (local $var0 (ref null $"<context file:///.../state_machine_try_blocks.dart:14:39>"))
    ;; Iterable<int> 🎯testStateMachineTryCatch() sync* { file:///.../state_machine_try_blocks.dart:14
    struct.new_default $"<context file:///.../state_machine_try_blocks.dart:14:39>"
    local.set $var0
    i32.const 31
    i32.const 0
    global.get $_InterfaceType
    local.get $var0
    global.get $global0
    struct.new $_SyncStarIterable
    return
  )
  (func $testStateMachineTryCatchJs (result (ref $Object))
    (local $var0 (ref null $"<context file:///.../state_machine_try_blocks.dart:25:41>"))
    ;; Iterable<int> 🎯testStateMachineTryCatchJs() sync* { file:///.../state_machine_try_blocks.dart:25
    struct.new_default $"<context file:///.../state_machine_try_blocks.dart:25:41>"
    local.set $var0
    i32.const 31
    i32.const 0
    global.get $_InterfaceType
    local.get $var0
    global.get $global2
    struct.new $_SyncStarIterable
    return
  )
)