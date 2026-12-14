The files in this folder have the following dependencies.
Arrow means depends on, invert arrows for includes.

```
                           Call & CallbackMarshaller
                                       ↓
                           NativeCallingConvention
                             ↓         ↓
                             ↓    NativeLocation
(Interop with frontend)      ↓         ↓
AbstractType             ←  NativeType
ClassId                  ←
```

The conversions between these classes and the IL types `Representation` and
`Location` are in `runtime/vm/compiler/ffi`.

The other files stand on themselves.
