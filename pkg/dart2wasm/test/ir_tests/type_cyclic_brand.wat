(module $M
  (rec
    (type $Array<TreeA?> (array (field (mut (ref null $TreeA)))))
    (type $TreeA (sub final $Object (struct
      (field $#classId i32)
      (field $#identityHash (mut i32))
      (field $children (ref $Array<TreeA?>)))))
  )
  (rec
    (type $Array<TreeB?> (array (field (mut (ref null $TreeB)))))
    (type $TreeB (sub final $Object (struct
      (field $#classId i32)
      (field $#identityHash (mut i32))
      (field $children (ref $Array<TreeB?>)))))
  )
  (type $Object <...>)
)