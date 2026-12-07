;; RUN: wast --assert default --snapshot tests/snapshots % -f gc,cm-gc

(component
  (core type $ty (func (param (ref extern))))

  (import "i" (instance $i
                        (export "r" (type $resource (sub resource)))
                        (export "f" (func (param "x" (own $resource))))))
  (core func (canon lower (func $i "f") gc string-encoding=utf8))
  (core func (canon lower (func $i "f") gc string-encoding=utf8 (core-type $ty)))
)

(assert_invalid
  (component
     (core type $ty (func (param externref)))

     (import "i" (instance $i
                           (export "r" (type $resource (sub resource)))
                           (export "f" (func (param "x" (own $resource))))))
     (core func (canon lower (func $i "f") gc string-encoding=utf8 (core-type $ty)))
  )
  "declared core type has `[Ref(externref)]` parameter types, but actual lowering has `[Ref((ref extern))]` parameter types"
)

(assert_invalid
  (component
     (core type $ty (func (param anyref)))

     (import "i" (instance $i
                           (export "r" (type $resource (sub resource)))
                           (export "f" (func (param "x" (own $resource))))))
     (core func (canon lower (func $i "f") gc string-encoding=utf8 (core-type $ty)))
  )
  "declared core type has `[Ref(anyref)]` parameter types, but actual lowering has `[Ref((ref extern))]` parameter types"
)

(component
  (core type $ty (func (param (ref extern))))

  (import "i" (instance $i
                        (export "r" (type $resource (sub resource)))
                        (export "f" (func (param "x" (borrow $resource))))))
  (core func (canon lower (func $i "f") gc string-encoding=utf8))
  (core func (canon lower (func $i "f") gc string-encoding=utf8 (core-type $ty)))
)

(assert_invalid
  (component
     (core type $ty (func (param externref)))

     (import "i" (instance $i
                           (export "r" (type $resource (sub resource)))
                           (export "f" (func (param "x" (borrow $resource))))))
     (core func (canon lower (func $i "f") gc string-encoding=utf8 (core-type $ty)))
  )
  "declared core type has `[Ref(externref)]` parameter types, but actual lowering has `[Ref((ref extern))]` parameter types"
)

(assert_invalid
  (component
     (core type $ty (func (param anyref)))

     (import "i" (instance $i
                           (export "r" (type $resource (sub resource)))
                           (export "f" (func (param "x" (borrow $resource))))))
     (core func (canon lower (func $i "f") gc string-encoding=utf8 (core-type $ty)))
  )
  "declared core type has `[Ref(anyref)]` parameter types, but actual lowering has `[Ref((ref extern))]` parameter types"
)
