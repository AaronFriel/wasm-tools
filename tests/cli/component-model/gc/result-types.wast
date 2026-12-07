;; RUN: wast --assert default --snapshot tests/snapshots % -f gc,cm-gc

;; Basic lowering without explicit core-type.
(component
  (type $result (result u32 (error u8)))

  (import "i" (instance $i
                (export "ty" (type $result' (eq $result)))
                (export "f" (func (param "x" $result') (result $result')))))
  (core func (canon lower (func $i "f") gc))
)

;; Explicit #773 rec group matching (canon lower).
(component
  (type $result (result u32 (error u8)))

  (core rec
    (type $base (sub (struct (field i8))))
    (type $ok (sub final $base (struct (field i8) (field i32))))
    (type $err (sub final $base (struct (field i8) (field i8))))
  )
  (core type $ty (func (param (ref $base)) (result (ref $base))))

  (import "i" (instance $i
                (export "ty" (type $result' (eq $result)))
                (export "f" (func (param "x" $result') (result $result')))))
  (core func (canon lower (func $i "f") gc (core-type $ty)))
)

;; Lift accepting nullable base param and returning concrete ok subtype.
(component
  (type $result' (result u32 (error u8)))
  (export $result "result" (type $result'))

  (core module $m
    (rec
      (type $base (sub (struct (field i8))))
      (type $ok (sub final $base (struct (field i8) (field i32))))
      (type $err (sub final $base (struct (field i8) (field i8))))
    )
    (func (export "f") (param (ref null $base)) (result (ref $ok)) unreachable)
  )
  (core instance $i (instantiate $m))
  (func (export "f") (param "x" $result) (result $result)
    (canon lift (core func $i "f") gc))
)

;; Unexpected fields in struct type.
(assert_invalid
  (component
    (type $result (result u32 (error u8)))

    (core type $result (struct (field i8) (field i8)))
    (core type $ty (func (param (ref $result))))

    (import "i" (instance $i
                          (export "ty" (type $result' (eq $result)))
                          (export "f" (func (param "x" $result')))))
    (core func (canon lower (func $i "f") gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

;; Lowering into a non-struct.
(assert_invalid
  (component
    (type $result (result u32 (error u8)))

    (core type $ty (func (param externref)))

    (import "i" (instance $i
                          (export "ty" (type $result' (eq $result)))
                          (export "f" (func (param "x" $result')))))
    (core func (canon lower (func $i "f") gc (core-type $ty)))
  )
  "declared core type has `[Ref(externref)]` parameter types, but actual lowering has"
)
