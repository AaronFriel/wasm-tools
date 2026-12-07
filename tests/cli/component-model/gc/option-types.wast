;; RUN: wast --assert default --snapshot tests/snapshots % -f gc,cm-gc

;; Basic lowering without explicit core-type.
(component
  (type $opt (option u32))

  (import "i" (instance $i
                (export "ty" (type $opt' (eq $opt)))
                (export "f" (func (param "x" $opt') (result $opt')))))
  (core func (canon lower (func $i "f") gc))
)

;; Explicit #773 rec group matching (canon lower).
(component
  (type $opt (option u32))

  (core rec
    (type $base (sub (struct (field i8))))
    (type $none (sub final $base (struct (field i8))))
    (type $some (sub final $base (struct (field i8) (field i32))))
  )
  (core type $ty (func (param (ref $base)) (result (ref $base))))

  (import "i" (instance $i
                (export "ty" (type $opt' (eq $opt)))
                (export "f" (func (param "x" $opt') (result $opt')))))
  (core func (canon lower (func $i "f") gc (core-type $ty)))
)

;; Lift with nullable param and concrete $some result.
(component
  (type $opt' (option u32))
  (export $opt "opt" (type $opt'))

  (core module $m
    (rec
      (type $base (sub (struct (field i8))))
      (type $none (sub final $base (struct (field i8))))
      (type $some (sub final $base (struct (field i8) (field i32))))
    )
    (func (export "f") (param (ref null $base)) (result (ref $some)) unreachable)
  )
  (core instance $i (instantiate $m))
  (func (export "f") (param "x" $opt) (result $opt)
    (canon lift (core func $i "f") gc))
)

;; Non-final case rejected.
(assert_invalid
  (component
    (type $opt' (option u32))
    (export $opt "opt" (type $opt'))

    (core module $m
      (rec
        (type $base (sub (struct (field i8))))
        (type $none (sub $base (struct (field i8))))
        (type $some (sub final $base (struct (field i8) (field i32))))
      )
      (func (export "f") (param (ref $base)))
    )
    (core instance $i (instantiate $m))
    (func (export "f") (param "x" $opt)
      (canon lift (core func $i "f") gc))
  )
  "lowered parameter types"
)

;; Unexpected empty struct.
(assert_invalid
  (component
    (type $opt (option u32))

    (core type $opt (struct))
    (core type $ty (func (param (ref $opt))))

    (import "i" (instance $i
                          (export "ty" (type $opt' (eq $opt)))
                          (export "f" (func (param "x" $opt')))))
    (core func (canon lower (func $i "f") gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

;; Lowering into a non-struct.
(assert_invalid
  (component
    (type $opt (option u32))

    (core type $ty (func (param externref)))

    (import "i" (instance $i
                          (export "ty" (type $opt' (eq $opt)))
                          (export "f" (func (param "x" $opt')))))
    (core func (canon lower (func $i "f") gc (core-type $ty)))
  )
  "declared core type has `[Ref(externref)]` parameter types, but actual lowering has"
)
