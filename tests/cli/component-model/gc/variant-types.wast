;; RUN: wast --assert default --snapshot tests/snapshots % -f gc,cm-gc

;; Basic lowering without explicit core-type.
(component
  (type $variant (variant (case "a" bool)
                          (case "b" bool)
                          (case "c" u8)))

  (import "i" (instance $i
                (export "ty" (type $variant' (eq $variant)))
                (export "f" (func (param "x" $variant') (result $variant')))))
  (core func $f (canon lower (func $i "f") gc))
)

;; Explicit #773 rec group matching (canon lower).
(component
  (type $variant (variant (case "a" bool)
                          (case "b" bool)
                          (case "c" u8)))

  (core rec
    (type $base (sub (struct (field i8))))
    (type $case0 (sub final $base (struct (field i8) (field i8))))
    (type $case1 (sub final $base (struct (field i8) (field i8))))
    (type $case2 (sub final $base (struct (field i8) (field i8))))
  )
  (core type $ty (func (param (ref $base)) (result (ref $base))))

  (import "i" (instance $i
                (export "ty" (type $variant' (eq $variant)))
                (export "f" (func (param "x" $variant') (result $variant')))))
  (core func (canon lower (func $i "f") gc (core-type $ty)))
)

;; Lift accepting nullable base param and returning concrete case subtype.
(component
  (type $variant' (variant (case "a" bool)
                           (case "b" bool)
                           (case "c" u8)))
  (export $variant "variant" (type $variant'))

  (core module $m
    (rec
      (type $base (sub (struct (field i8))))
      (type $case0 (sub final $base (struct (field i8) (field i8))))
      (type $case1 (sub final $base (struct (field i8) (field i8))))
      (type $case2 (sub final $base (struct (field i8) (field i8))))
    )
    (func (export "f") (param (ref null $base)) (result (ref $case0)) unreachable)
  )
  (core instance $i (instantiate $m))
  (func (export "f") (param "x" $variant) (result $variant)
    (canon lift (core func $i "f") gc))
)

;; Missing discriminant / cases in struct.
(assert_invalid
  (component
    (type $variant (variant (case "a" bool)
                            (case "b" bool)
                            (case "c" u8)))

    (core type $variant (struct))
    (core type $ty (func (param (ref $variant))))

    (import "i" (instance $i
                          (export "ty" (type $variant' (eq $variant)))
                          (export "f" (func (param "x" $variant')))))
    (core func (canon lower (func $i "f") gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

;; Mutable field in variant struct rejected.
(assert_invalid
  (component
    (type $variant' (variant (case "a" bool)
                             (case "b" u8)))
    (export $variant "variant" (type $variant'))

    (core module $m
      (rec
        (type $base (sub (struct (field (mut i8)))))
        (type $case0 (sub final $base (struct (field (mut i8)) (field i8))))
        (type $case1 (sub final $base (struct (field (mut i8)) (field i8))))
      )
      (func (export "f") (param (ref $base)))
    )
    (core instance $i (instantiate $m))
    (func (export "f") (param "x" $variant)
      (canon lift (core func $i "f") gc))
  )
  "lowered parameter types"
)

;; Lowering into a non-struct.
(assert_invalid
  (component
    (type $variant (variant (case "a" bool)
                            (case "b" bool)
                            (case "c" u8)))

    (core type $ty (func (param externref)))

    (import "i" (instance $i
                          (export "ty" (type $variant' (eq $variant)))
                          (export "f" (func (param "x" $variant')))))
    (core func (canon lower (func $i "f") gc (core-type $ty)))
  )
  "declared core type has `[Ref(externref)]` parameter types, but actual lowering has"
)
