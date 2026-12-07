;; RUN: wast --assert default --snapshot tests/snapshots % -f gc,cm-gc

(component
  (type $enum (enum "a" "b" "c"))

  (core type $ty (func (param i32)))

  (import "i" (instance $i
                (export "ty" (type $enum' (eq $enum)))
                (export "f" (func (param "x" $enum')))))
  (core func (canon lower (func $i "f") gc string-encoding=utf8 (core-type $ty)))
)

(assert_invalid
  (component
    (type $enum (enum "a" "b" "c"))

    (core type $ty (func (param anyref)))

    (import "i" (instance $i
                  (export "ty" (type $enum' (eq $enum)))
                  (export "f" (func (param "x" $enum')))))
    (core func (canon lower (func $i "f") gc string-encoding=utf8 (core-type $ty)))
  )
  "declared core type has `[Ref(anyref)]` parameter types, but actual lowering has `[I32]` parameter types"
)
