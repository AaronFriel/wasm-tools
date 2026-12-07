;; RUN: wast --assert default --snapshot tests/snapshots % -f gc,cm-gc,cm-async

(component
  (type $future (future bool))

  (core type $ty (func (param (ref extern))))

  (import "i" (instance $i
                        (export "f" (func (param "x" $future)))))
  (core func (canon lower (func $i "f") gc string-encoding=utf8))
  (core func (canon lower (func $i "f") gc string-encoding=utf8 (core-type $ty)))
)

(assert_invalid
  (component
    (type $future (future bool))

    (core type $ty (func (param anyref)))

    (import "i" (instance $i
                          (export "f" (func (param "x" $future)))))
    (core func (canon lower (func $i "f") gc string-encoding=utf8 (core-type $ty)))
  )
  "declared core type has `[Ref(anyref)]` parameter types, but actual lowering has `[Ref((ref extern))]` parameter types"
)
