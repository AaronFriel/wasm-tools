;; RUN: wast --assert default --snapshot tests/snapshots % -f gc,cm-gc

;; Tuple with <= 16 flat values flattens into individual parameters.
(component
  (type $tup (tuple string bool))

  (core type $string (array i8))
  (core type $ty (func (param (ref $string) i32)))

  (import "i" (instance $i
                (export "ty" (type $tup' (eq $tup)))
                (export "f" (func (param "x" $tup')))))
  (core func (canon lower (func $i "f") gc string-encoding=utf8))
  (core func (canon lower (func $i "f") gc string-encoding=utf8 (core-type $ty)))
)

;; Tuple inside a list boxes fields into an immutable core struct.
(component
  (type $tup (tuple string bool))
  (type $list (list $tup))

  (core type $string (array i8))
  (core type $tup (struct (field (ref $string))
                          (field i8)))
  (core type $list (array (ref $tup)))
  (core type $ty (func (param (ref $list))))

  (import "i" (instance $i
                (export "ty" (type $list' (eq $list)))
                (export "f" (func (param "x" $list')))))
  (core func (canon lower (func $i "f") gc string-encoding=utf8))
  (core func (canon lower (func $i "f") gc string-encoding=utf8 (core-type $ty)))
)

(assert_invalid
  (component
    (type $tup (tuple string bool))
    (type $list (list $tup))

    (core type $string (array i8))
    (core type $tup (struct (field (ref $string))))
    (core type $list (array (ref $tup)))
    (core type $ty (func (param (ref $list))))

    (import "i" (instance $i
                          (export "ty" (type $list' (eq $list)))
                          (export "f" (func (param "x" $list')))))
    (core func (canon lower (func $i "f") gc string-encoding=utf8 (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

(assert_invalid
  (component
    (type $tup (tuple string bool))
    (type $list (list $tup))

    (core type $string (array i8))
    (core type $tup (struct (field (ref $string))
                            (field i8)
                            (field i8)))
    (core type $list (array (ref $tup)))
    (core type $ty (func (param (ref $list))))

    (import "i" (instance $i
                          (export "ty" (type $list' (eq $list)))
                          (export "f" (func (param "x" $list')))))
    (core func (canon lower (func $i "f") gc string-encoding=utf8 (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

(assert_invalid
  (component
    (type $tup (tuple string bool))

    (core type $ty (func (param i32)))

    (import "i" (instance $i
                          (export "ty" (type $tup' (eq $tup)))
                          (export "f" (func (param "x" $tup')))))
    (core func (canon lower (func $i "f") gc string-encoding=utf8 (core-type $ty)))
  )
  "declared core type has `[I32]` parameter types, but actual lowering has"
)
