;; RUN: wast --assert default --snapshot tests/snapshots % -f gc,cm-gc,cm-async

(component
  (import "f" (func $f (param "x" u32) (result u32)))
  (core func $f (canon lower (func $f) gc))
  (core module $m
    (import "a" "b" (func (param i32) (result i32)))
  )
  (core instance (instantiate $m (with "a" (instance (export "b" (func $f))))))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" u32) (result u32)))
    (core type $ty (func (param i32) (result i32)))
    (core func (canon lower (func $f) gc gc (core-type $ty)))
  )
  "canonical option `gc` is specified more than once"
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" u32) (result u32)))
    (core type $ty (func (param i32) (result i32)))
    (core func (canon lower (func $f) (core-type $ty)))
  )
  "cannot specify `core-type` without `gc`"
)

(component
  (import "f" (func $f (param "x" u32) (param "y" u32) (result u32)))
  (core type $ty (func (param i32 i32) (result i32)))
  (core func (canon lower (func $f) gc (core-type $ty)))
)

(assert_invalid
  (component
    (core module $m
      (memory (export "memory") 1)
      (func (export "f") (result i32) unreachable)
    )
    (core instance $i (instantiate $m))

    (core type $ty (func (result i32)))
    (func (export "f") (result u32)
      (canon lift (core func $i "f") gc (core-type $ty))
    )
  )
  "canonical option `core-type` is not allowed in `canon lift`"
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" u32) (param "y" u32) (result u32)))
    (core type $ty (func (param i64 i32) (result i32)))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "declared core type has `[I64, I32]` parameter types, but actual lowering has `[I32, I32]` parameter types"
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" u32) (param "y" u32) (result u32)))
    (core type $ty (func (param i32 i32) (result i64)))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "declared core type has `[I64]` result types, but actual lowering has `[I32]` result types"
)

;; Derived lowering without `core-type` fails module instantiation with wrong rec group / subtyping / finality.
(assert_invalid
  (component
    (import "f" (func $f (param "x" u32) (param "y" u32) (result u32)))
    (core func $f (canon lower (func $f) gc))

    (core module $m
      (rec
        (type (func))
        (type $ty (func (param i32 i32) (result i32)))
      )
      (import "a" "b" (func (type $ty)))
    )

    (core instance (instantiate $m (with "a" (instance (export "b" (func $f))))))
  )
  "type mismatch for export `b` of module instantiation argument `a`"
)

;; Non-canonical `core-type` (custom rec group, subtype, or non-final) is rejected under `gc`.
(assert_invalid
  (component
    (import "f" (func $f (param "x" u32) (param "y" u32) (result u32)))
    (core rec
      (type (func))
      (type $ty (func (param i32 i32) (result i32)))
    )
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "does not match lowered core type"
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" u32) (param "y" u32) (result u32)))
    (core type $super_ty (sub (func (param i32 i32) (result i32))))
    (core type $sub_ty (sub $super_ty (func (param i32 i32) (result i32))))
    (core func (canon lower (func $f) gc (core-type $sub_ty)))
  )
  "does not match lowered core type"
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" u32) (param "y" u32) (result u32)))
    (core type $ty (sub (func (param i32 i32) (result i32))))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "does not match lowered core type"
)

;; Derived `canon lower ... gc` has final singleton rec-group type, matching a matching core module type.
(component
  (import "f" (func $f (param "x" u32) (param "y" u32) (result u32)))
  (core func $f (canon lower (func $f) gc))

  (core module $m
    (type $ty (func (param i32 i32) (result i32)))
    (import "a" "b" (func (type $ty)))
  )

  (core instance (instantiate $m (with "a" (instance (export "b" (func $f))))))
)

;; Satisfying a non-final import with derived final singleton `canon lower ... gc` fails.
(assert_invalid
  (component
    (import "f" (func $f (param "x" u32) (param "y" u32) (result u32)))
    (core func $f (canon lower (func $f) gc))

    (core module $m
      (type $ty (sub (func (param i32 i32) (result i32))))
      (import "a" "b" (func (type $ty)))
    )

    (core instance (instantiate $m (with "a" (instance (export "b" (func $f))))))
  )
  "type mismatch for export `b` of module instantiation argument `a`"
)

(assert_invalid
  (component
    (core module $libc (memory (export "memory") 1))
    (core instance $libc (instantiate $libc))
    (type $future-type (future u8))
    (core func (canon future.write $future-type async gc (memory (core memory $libc "memory"))))
  )
  "cannot specify both `gc` and `memory` canonical options"
)

;; Recursion groups in component and instance types.
(component
  (type (component
    (core rec)
    (core rec
      (type $a (func))
      (type (struct (field (ref null $a))))
    )
  ))
  (type (instance
    (core type (func))
    (core rec (type $f (func)))
    (core type (func (param (ref $f))))
    (core type (module
      (alias outer 1 $f (type $g))
      (import "" "f" (func (type $g)))
      (import "" "g" (func))
    ))
  ))
)

;; Named types used in the globals and tables of a module type, both local and
;; outer-aliased.
(component
  (type (instance
    (core type $s (struct))
    (core type (module
      (alias outer 1 $s (type $outer))
      (type $local (struct))
      (import "" "g" (global (ref null $outer)))
      (import "" "t" (table 1 (ref null $local)))
      (export "g2" (global (mut (ref null $local))))
      (export "t2" (table 1 (ref null $outer)))
    ))
  ))
)
