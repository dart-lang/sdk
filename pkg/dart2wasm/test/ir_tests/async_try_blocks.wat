(module $M
  (type $"<context file:///.../async_try_blocks.dart:17:31>" <...>)
  (type $"<context file:///.../async_try_blocks.dart:28:33>" <...>)
  (type $#Top <...>)
  (type $JSExternWrapper <...>)
  (type $JavaScriptStack <...>)
  (type $Object <...>)
  (type $_Future <...>)
  (type $_InterfaceType <...>)
  (type $_TopType <...>)
  (type $_Type <...>)
  (rec
    (type $type0 <...>)
    (type $_AsyncSuspendState <...>)
  )
  (tag $WebAssembly.JSTag (import "WebAssembly" "JSTag") (param externref))
  (tag $tag0 (param (ref $#Top) (ref $Object)))
  (global $"\"caught \"" (ref $JSExternWrapper) <...>)
  (global $"\"caught js \"" (ref $JSExternWrapper) <...>)
  (global $"\"dart error\"" (ref $JSExternWrapper) <...>)
  (global $"\"finally\"" (ref $JSExternWrapper) <...>)
  (global $"\"try js\"" (ref $JSExternWrapper) <...>)
  (global $"\"try\"" (ref $JSExternWrapper) <...>)
  (global $_InterfaceType (ref $_InterfaceType) <...>)
  (global $_TopType (ref $_TopType) <...>)
  (global $global0 (ref $type0) <...>)
  (global $global2 (ref $type0) <...>)
  (func $"testAsyncTryCatch inner" (param $var0 (ref $_AsyncSuspendState)) (param $var1 (ref null $#Top)) (param $var2 (ref null $#Top)) (param $var3 (ref null $Object)) (result (ref null $#Top))
    (local $context (ref null $"<context file:///.../async_try_blocks.dart:17:31>"))
    (local $targetIndex i32)
    (local $var4 (ref $#Top))
    (local $var5 (ref $Object))
    (local $var6 (ref $Object))
    (local $var7 (ref $#Top))
    (local $var8 externref)
    (local $var9 (ref $Object))
    (local $var10 (ref $#Top))
    (local $var11 externref)
    (local $var12 (ref $Object))
    (local $var13 (ref $#Top))
    (local $var14 externref)
    (local $var15 (ref $Object))
    (local $var16 (ref $#Top))
    (local $var17 externref)
    (local $var18 (ref $Object))
    (local $var19 (ref $#Top))
    (local $var20 externref)
    ;; Future<void> testAsyncTryCatch🎯() async { file:///.../async_try_blocks.dart:17
    local.get $var0
    struct.get $_AsyncSuspendState $_targetIndex
    local.set $targetIndex
    block $label0 (result (ref $#Top)) (result (ref $Object))
      block $label1 (result externref)
        try_table $label2 (catch $tag0 $label0) (catch $WebAssembly.JSTag $label1)
          loop $label3
            block $label4
              block $label5
                block $label6
                  block $label7
                    block $label8
                      block $label9
                        local.get $targetIndex
                        br_table $label9 $label8 $label7 $label6 $label5 $label4
                      end $label9
                      local.get $var0
                      struct.get $_AsyncSuspendState $_context
                      ref.cast null $"<context file:///.../async_try_blocks.dart:17:31>"
                      local.set $context
                      ;; <unmapped>
                      local.get $context
                      i64.const 0
                      struct.set $"<context file:///.../async_try_blocks.dart:17:31>" $field0
                      block $label10
                        block $label11 (result (ref $#Top)) (result (ref $Object))
                          block $label12 (result externref)
                            try_table $label13 (catch $tag0 $label11) (catch $WebAssembly.JSTag $label12)
                              ;;   🎯try {    file:///.../async_try_blocks.dart:18
                              block $label14
                                block $label15 (result (ref $#Top)) (result (ref $Object))
                                  block $label16 (result externref)
                                    try_table $label17 (catch $tag0 $label15) (catch $WebAssembly.JSTag $label16)
                                      ;;     print(🎯"try"); file:///.../async_try_blocks.dart:19
                                      global.get $"\"try\""
                                      ;;     🎯print("try");
                                      call $print
                                      ref.null none
                                      drop
                                      ;;     throw 🎯"dart error"; file:///.../async_try_blocks.dart:20
                                      global.get $"\"dart error\""
                                      ;;     🎯throw "dart error";
                                      local.set $var4
                                      call $StackTrace.current
                                      local.set $var5
                                      local.get $context
                                      i64.const 2
                                      struct.set $"<context file:///.../async_try_blocks.dart:17:31>" $field0
                                      local.get $context
                                      local.get $var4
                                      struct.set $"<context file:///.../async_try_blocks.dart:17:31>" $field1
                                      local.get $context
                                      local.get $var5
                                      struct.set $"<context file:///.../async_try_blocks.dart:17:31>" $field2
                                      local.get $var4
                                      local.get $var5
                                      call $Error._throw
                                      unreachable
                                      ;;   🎯try { file:///.../async_try_blocks.dart:18
                                    end
                                    unreachable
                                  end $label16
                                  local.tee $var8
                                  call $boxJsException
                                  local.set $var7
                                  local.get $var8
                                  call $jsExceptionStackTrace
                                  local.set $var6
                                  local.get $var0
                                  local.get $var7
                                  struct.set $_AsyncSuspendState $_currentException
                                  local.get $var0
                                  local.get $var6
                                  struct.set $_AsyncSuspendState $_currentExceptionStackTrace
                                  br $label8
                                end $label15
                                local.set $var6
                                local.set $var7
                                local.get $var0
                                local.get $var7
                                struct.set $_AsyncSuspendState $_currentException
                                local.get $var0
                                local.get $var6
                                struct.set $_AsyncSuspendState $_currentExceptionStackTrace
                                br $label8
                              end
                              br $label10
                            end
                            unreachable
                          end $label12
                          local.tee $var11
                          call $boxJsException
                          local.set $var10
                          local.get $var11
                          call $jsExceptionStackTrace
                          local.set $var9
                          local.get $context
                          i64.const 2
                          struct.set $"<context file:///.../async_try_blocks.dart:17:31>" $field0
                          local.get $context
                          local.get $var10
                          struct.set $"<context file:///.../async_try_blocks.dart:17:31>" $field1
                          local.get $context
                          local.get $var9
                          struct.set $"<context file:///.../async_try_blocks.dart:17:31>" $field2
                          local.get $var0
                          local.get $var10
                          struct.set $_AsyncSuspendState $_currentException
                          local.get $var0
                          local.get $var9
                          struct.set $_AsyncSuspendState $_currentExceptionStackTrace
                          br $label6
                        end $label11
                        local.set $var9
                        local.set $var10
                        local.get $context
                        i64.const 2
                        struct.set $"<context file:///.../async_try_blocks.dart:17:31>" $field0
                        local.get $context
                        local.get $var10
                        struct.set $"<context file:///.../async_try_blocks.dart:17:31>" $field1
                        local.get $context
                        local.get $var9
                        struct.set $"<context file:///.../async_try_blocks.dart:17:31>" $field2
                        local.get $var0
                        local.get $var10
                        struct.set $_AsyncSuspendState $_currentException
                        local.get $var0
                        local.get $var9
                        struct.set $_AsyncSuspendState $_currentExceptionStackTrace
                        br $label6
                      end $label10
                    end $label8
                    block $label18
                      block $label19 (result (ref $#Top)) (result (ref $Object))
                        block $label20 (result externref)
                          try_table $label21 (catch $tag0 $label19) (catch $WebAssembly.JSTag $label20)
                            local.get $context
                            local.get $var0
                            struct.get $_AsyncSuspendState $_currentException
                            ref.as_non_null
                            struct.set $"<context file:///.../async_try_blocks.dart:17:31>" $field3
                            local.get $context
                            local.get $var0
                            struct.get $_AsyncSuspendState $_currentExceptionStackTrace
                            struct.set $"<context file:///.../async_try_blocks.dart:17:31>" $field4
                            ;;     print(🎯"caught $e"); file:///.../async_try_blocks.dart:22
                            global.get $"\"caught \""
                            ;;     print("caught $🎯e");
                            local.get $context
                            struct.get $"<context file:///.../async_try_blocks.dart:17:31>" $field3
                            ;;     print(🎯"caught $e");
                            call $JSStringImpl._interpolate2
                            ;;     🎯print("caught $e");
                            call $print
                            ref.null none
                            drop
                            ;; <unmapped>
                            local.get $context
                            struct.get $"<context file:///.../async_try_blocks.dart:17:31>" $field3
                            drop
                            local.get $context
                            struct.get $"<context file:///.../async_try_blocks.dart:17:31>" $field4
                            drop
                            ;;   🎯try {      file:///.../async_try_blocks.dart:18
                            br $label7
                          end
                          unreachable
                        end $label20
                        local.tee $var14
                        call $boxJsException
                        local.set $var13
                        local.get $var14
                        call $jsExceptionStackTrace
                        local.set $var12
                        local.get $context
                        i64.const 2
                        struct.set $"<context file:///.../async_try_blocks.dart:17:31>" $field0
                        local.get $context
                        local.get $var13
                        struct.set $"<context file:///.../async_try_blocks.dart:17:31>" $field1
                        local.get $context
                        local.get $var12
                        struct.set $"<context file:///.../async_try_blocks.dart:17:31>" $field2
                        local.get $var0
                        local.get $var13
                        struct.set $_AsyncSuspendState $_currentException
                        local.get $var0
                        local.get $var12
                        struct.set $_AsyncSuspendState $_currentExceptionStackTrace
                        br $label6
                      end $label19
                      local.set $var12
                      local.set $var13
                      local.get $context
                      i64.const 2
                      struct.set $"<context file:///.../async_try_blocks.dart:17:31>" $field0
                      local.get $context
                      local.get $var13
                      struct.set $"<context file:///.../async_try_blocks.dart:17:31>" $field1
                      local.get $context
                      local.get $var12
                      struct.set $"<context file:///.../async_try_blocks.dart:17:31>" $field2
                      local.get $var0
                      local.get $var13
                      struct.set $_AsyncSuspendState $_currentException
                      local.get $var0
                      local.get $var12
                      struct.set $_AsyncSuspendState $_currentExceptionStackTrace
                      br $label6
                    end
                  end $label7
                  block $label22
                    block $label23 (result (ref $#Top)) (result (ref $Object))
                      block $label24 (result externref)
                        try_table $label25 (catch $tag0 $label23) (catch $WebAssembly.JSTag $label24)
                          ;; <unmapped>
                          local.get $context
                          i64.const 0
                          struct.set $"<context file:///.../async_try_blocks.dart:17:31>" $field0
                          br $label6
                        end
                        unreachable
                      end $label24
                      local.tee $var17
                      call $boxJsException
                      local.set $var16
                      local.get $var17
                      call $jsExceptionStackTrace
                      local.set $var15
                      local.get $context
                      i64.const 2
                      struct.set $"<context file:///.../async_try_blocks.dart:17:31>" $field0
                      local.get $context
                      local.get $var16
                      struct.set $"<context file:///.../async_try_blocks.dart:17:31>" $field1
                      local.get $context
                      local.get $var15
                      struct.set $"<context file:///.../async_try_blocks.dart:17:31>" $field2
                      local.get $var0
                      local.get $var16
                      struct.set $_AsyncSuspendState $_currentException
                      local.get $var0
                      local.get $var15
                      struct.set $_AsyncSuspendState $_currentExceptionStackTrace
                      br $label6
                    end $label23
                    local.set $var15
                    local.set $var16
                    local.get $context
                    i64.const 2
                    struct.set $"<context file:///.../async_try_blocks.dart:17:31>" $field0
                    local.get $context
                    local.get $var16
                    struct.set $"<context file:///.../async_try_blocks.dart:17:31>" $field1
                    local.get $context
                    local.get $var15
                    struct.set $"<context file:///.../async_try_blocks.dart:17:31>" $field2
                    local.get $var0
                    local.get $var16
                    struct.set $_AsyncSuspendState $_currentException
                    local.get $var0
                    local.get $var15
                    struct.set $_AsyncSuspendState $_currentExceptionStackTrace
                    br $label6
                  end
                end $label6
                ;;     print(🎯"finally");    file:///.../async_try_blocks.dart:24
                global.get $"\"finally\""
                ;;     🎯print("finally");
                call $print
                ref.null none
                drop
                ;; <unmapped>
                local.get $context
                struct.get $"<context file:///.../async_try_blocks.dart:17:31>" $field0
                drop
                local.get $context
                struct.get $"<context file:///.../async_try_blocks.dart:17:31>" $field1
                drop
                local.get $context
                struct.get $"<context file:///.../async_try_blocks.dart:17:31>" $field2
                drop
                local.get $context
                struct.get $"<context file:///.../async_try_blocks.dart:17:31>" $field0
                i32.wrap_i64
                i32.eqz
                if
                  br $label5
                end
                local.get $context
                struct.get $"<context file:///.../async_try_blocks.dart:17:31>" $field0
                i32.wrap_i64
                i32.const 1
                i32.eq
                if
                  local.get $var0
                  local.get $var0
                  struct.get $_AsyncSuspendState $_currentReturnValue
                  call $_AsyncSuspendState._complete
                  ref.null none
                  return
                end
                local.get $context
                struct.get $"<context file:///.../async_try_blocks.dart:17:31>" $field0
                i32.wrap_i64
                i32.const 2
                i32.eq
                if
                  local.get $context
                  struct.get $"<context file:///.../async_try_blocks.dart:17:31>" $field1
                  ref.as_non_null
                  local.get $context
                  struct.get $"<context file:///.../async_try_blocks.dart:17:31>" $field2
                  ref.as_non_null
                  throw $tag0
                end
                local.get $context
                struct.get $"<context file:///.../async_try_blocks.dart:17:31>" $field0
                i32.wrap_i64
                i32.const 3
                i32.sub
                local.set $targetIndex
                br $label3
              end $label5
              ;; Future<void> testAsyncTryCatch🎯() async { file:///.../async_try_blocks.dart:17
            end $label4
            local.get $var0
            ref.null $#Top
            call $_AsyncSuspendState._complete
            ref.null none
            return
          end $label3
        end
        unreachable
      end $label1
      local.tee $var20
      call $boxJsException
      local.set $var19
      local.get $var20
      call $jsExceptionStackTrace
      local.set $var18
      local.get $var0
      local.get $var19
      local.get $var18
      call $_AsyncSuspendState._completeError
      ref.null none
      return
    end $label0
    local.set $var18
    local.set $var19
    local.get $var0
    local.get $var19
    local.get $var18
    call $_AsyncSuspendState._completeError
    ref.null none
    return
  )
  (func $"testAsyncTryCatchJs inner" (param $var0 (ref $_AsyncSuspendState)) (param $var1 (ref null $#Top)) (param $var2 (ref null $#Top)) (param $var3 (ref null $Object)) (result (ref null $#Top))
    (local $context (ref null $"<context file:///.../async_try_blocks.dart:28:33>"))
    (local $targetIndex i32)
    (local $var4 (ref $Object))
    (local $var5 (ref $#Top))
    (local $var6 externref)
    (local $var7 (ref $Object))
    (local $var8 (ref $#Top))
    (local $var9 externref)
    ;; Future<void> testAsyncTryCatchJs🎯() async { file:///.../async_try_blocks.dart:28
    local.get $var0
    struct.get $_AsyncSuspendState $_targetIndex
    local.set $targetIndex
    block $label0 (result (ref $#Top)) (result (ref $Object))
      block $label1 (result externref)
        try_table $label2 (catch $tag0 $label0) (catch $WebAssembly.JSTag $label1)
          loop $label3
            block $label4
              block $label5
                block $label6
                  block $label7
                    local.get $targetIndex
                    br_table $label7 $label6 $label5 $label4
                  end $label7
                  local.get $var0
                  struct.get $_AsyncSuspendState $_context
                  ref.cast null $"<context file:///.../async_try_blocks.dart:28:33>"
                  local.set $context
                  ;;   🎯try {                file:///.../async_try_blocks.dart:29
                  block $label8
                    block $label9 (result (ref $#Top)) (result (ref $Object))
                      block $label10 (result externref)
                        try_table $label11 (catch $tag0 $label9) (catch $WebAssembly.JSTag $label10)
                          ;;     print(🎯"try js"); file:///.../async_try_blocks.dart:30
                          global.get $"\"try js\""
                          ;;     🎯print("try js");
                          call $print
                          ref.null none
                          drop
                          ;;   🎯try {        file:///.../async_try_blocks.dart:29
                          br $label5
                        end
                        unreachable
                      end $label10
                      local.tee $var6
                      call $boxJsException
                      local.set $var5
                      local.get $var6
                      call $jsExceptionStackTrace
                      local.set $var4
                      local.get $var0
                      local.get $var5
                      struct.set $_AsyncSuspendState $_currentException
                      local.get $var0
                      local.get $var4
                      struct.set $_AsyncSuspendState $_currentExceptionStackTrace
                      br $label6
                    end $label9
                    local.set $var4
                    local.set $var5
                    local.get $var0
                    local.get $var5
                    struct.set $_AsyncSuspendState $_currentException
                    local.get $var0
                    local.get $var4
                    struct.set $_AsyncSuspendState $_currentExceptionStackTrace
                    br $label6
                  end
                end $label6
                local.get $var0
                struct.get $_AsyncSuspendState $_currentException
                ref.as_non_null
                global.get $_InterfaceType
                call $_isSubtype
                i32.eqz
                if
                  local.get $var0
                  struct.get $_AsyncSuspendState $_currentException
                  ref.as_non_null
                  local.get $var0
                  struct.get $_AsyncSuspendState $_currentExceptionStackTrace
                  ref.as_non_null
                  throw $tag0
                end
                local.get $context
                local.get $var0
                struct.get $_AsyncSuspendState $_currentException
                ref.cast $JSExternWrapper
                struct.set $"<context file:///.../async_try_blocks.dart:28:33>" $field0
                local.get $context
                local.get $var0
                struct.get $_AsyncSuspendState $_currentExceptionStackTrace
                struct.set $"<context file:///.../async_try_blocks.dart:28:33>" $field1
                ;;     print(🎯"caught js $e"); file:///.../async_try_blocks.dart:34
                global.get $"\"caught js \""
                ;;     print("caught js $🎯e");
                local.get $context
                struct.get $"<context file:///.../async_try_blocks.dart:28:33>" $field0
                ;;     print(🎯"caught js $e");
                call $JSStringImpl._interpolate2
                ;;     🎯print("caught js $e");
                call $print
                ref.null none
                drop
                ;; <unmapped>
                local.get $context
                struct.get $"<context file:///.../async_try_blocks.dart:28:33>" $field0
                drop
                local.get $context
                struct.get $"<context file:///.../async_try_blocks.dart:28:33>" $field1
                drop
                ;;   🎯try {                  file:///.../async_try_blocks.dart:29
                br $label5
              end $label5
              ;; Future<void> testAsyncTryCatchJs🎯() async { file:///.../async_try_blocks.dart:28
            end $label4
            local.get $var0
            ref.null $#Top
            call $_AsyncSuspendState._complete
            ref.null none
            return
          end
        end
        unreachable
      end $label1
      local.tee $var9
      call $boxJsException
      local.set $var8
      local.get $var9
      call $jsExceptionStackTrace
      local.set $var7
      local.get $var0
      local.get $var8
      local.get $var7
      call $_AsyncSuspendState._completeError
      ref.null none
      return
    end $label0
    local.set $var7
    local.set $var8
    local.get $var0
    local.get $var8
    local.get $var7
    call $_AsyncSuspendState._completeError
    ref.null none
    return
  )
  (func $Error._throw (param $var0 (ref $#Top)) (param $var1 (ref $Object)) <...>)
  (func $JSStringImpl._interpolate2 (param $value1 (ref null $#Top)) (param $value2 (ref null $#Top)) (result (ref $JSExternWrapper)) <...>)
  (func $StackTrace.current (result (ref $JavaScriptStack)) <...>)
  (func $_AsyncSuspendState._complete (param $this (ref $_AsyncSuspendState)) (param $value (ref null $#Top)) <...>)
  (func $_AsyncSuspendState._completeError (param $this (ref $_AsyncSuspendState)) (param $error (ref $#Top)) (param $stackTrace (ref $Object)) <...>)
  (func $_isSubtype (param $o (ref null $#Top)) (param $t (ref $_Type)) (result i32) <...>)
  (func $_makeFuture (param $var0 (ref $_Type)) (result (ref $_Future)) <...>)
  (func $_newAsyncSuspendState (param $resume (ref $type0)) (param $context structref) (param $future (ref $_Future)) (result (ref $_AsyncSuspendState)) <...>)
  (func $boxJsException (param $ref externref) (result (ref $#Top)) <...>)
  (func $jsExceptionStackTrace (param $ref externref) (result (ref $JavaScriptStack)) <...>)
  (func $print (param $object (ref null $#Top)) <...>)
  (func $testAsyncTryCatch (result (ref $_Future))
    (local $var0 (ref null $"<context file:///.../async_try_blocks.dart:17:31>"))
    (local $asyncState (ref $_AsyncSuspendState))
    ;; Future<void> 🎯testAsyncTryCatch() async { file:///.../async_try_blocks.dart:17
    struct.new_default $"<context file:///.../async_try_blocks.dart:17:31>"
    local.set $var0
    global.get $global0
    local.get $var0
    global.get $_TopType
    call $_makeFuture
    call $_newAsyncSuspendState
    local.set $asyncState
    local.get $asyncState
    ref.null $#Top
    ref.null $#Top
    ref.null $Object
    call $"testAsyncTryCatch inner"
    drop
    local.get $asyncState
    struct.get $_AsyncSuspendState $_future
    return
  )
  (func $testAsyncTryCatchJs (result (ref $_Future))
    (local $var0 (ref null $"<context file:///.../async_try_blocks.dart:28:33>"))
    (local $asyncState (ref $_AsyncSuspendState))
    ;; Future<void> 🎯testAsyncTryCatchJs() async { file:///.../async_try_blocks.dart:28
    struct.new_default $"<context file:///.../async_try_blocks.dart:28:33>"
    local.set $var0
    global.get $global2
    local.get $var0
    global.get $_TopType
    call $_makeFuture
    call $_newAsyncSuspendState
    local.set $asyncState
    local.get $asyncState
    ref.null $#Top
    ref.null $#Top
    ref.null $Object
    call $"testAsyncTryCatchJs inner"
    drop
    local.get $asyncState
    struct.get $_AsyncSuspendState $_future
    return
  )
)