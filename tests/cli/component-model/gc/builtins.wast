;; RUN: wast --assert default --snapshot tests/snapshots % -f gc,cm-gc,cm-async,cm-more-async-builtins,cm-forward,cm-error-context,memory64,cm64

;; array.new-array, array.new-memory, array.new-table
(component
  (core type $mut-bytes (array (mut i8)))
  (core type $imm-bytes (array i8))
  (core type $imm-f64s (array f64))
  (core type $imm-externs (array externref))

  (core module $m
    (memory (export "mem") 1)
    (memory (export "mem64") i64 1)
    (table (export "tbl") 1 externref)
    (table (export "tbl64") i64 1 externref)
  )
  (core instance $i (instantiate $m))
  (alias core export $i "mem" (core memory $mem))
  (alias core export $i "mem64" (core memory $mem64))
  (alias core export $i "tbl" (core table $tbl))
  (alias core export $i "tbl64" (core table $tbl64))

  (core func $arr-copy (canon array.new-array $imm-bytes $mut-bytes))
  (core func $arr-mem (canon array.new-memory $imm-bytes $mem))
  (core func $arr-mem64 (canon array.new-memory $imm-f64s $mem64))
  (core func $arr-tbl (canon array.new-table $imm-externs $tbl))
  (core func $arr-tbl64 (canon array.new-table $imm-externs $tbl64))

  (core module $user
    (type $mut-bytes (array (mut i8)))
    (type $imm-bytes (array i8))
    (type $imm-f64s (array f64))
    (type $imm-externs (array externref))
    (import "b" "copy" (func (param (ref null $mut-bytes) i32 i32) (result (ref $imm-bytes))))
    (import "b" "mem" (func (param i32 i32) (result (ref $imm-bytes))))
    (import "b" "mem64" (func (param i64 i32) (result (ref $imm-f64s))))
    (import "b" "tbl" (func (param i32 i32) (result (ref $imm-externs))))
    (import "b" "tbl64" (func (param i64 i32) (result (ref $imm-externs))))
  )
  (core instance (instantiate $user
    (with "b" (instance
      (export "copy" (func $arr-copy))
      (export "mem" (func $arr-mem))
      (export "mem64" (func $arr-mem64))
      (export "tbl" (func $arr-tbl))
      (export "tbl64" (func $arr-tbl64))
    ))
  ))
)

;; array.new-array element mismatch rejected
(assert_invalid
  (component
    (core type $dst (array i8))
    (core type $src (array i16))
    (core func (canon array.new-array $dst $src))
  )
  "`array.new-array` source element type `i16` does not match destination element type `i8`"
)

;; array.new-memory non-byte-sized element rejected
(assert_invalid
  (component
    (core type $dst (array externref))
    (core module $m (memory (export "mem") 1))
    (core instance $i (instantiate $m))
    (core func (canon array.new-memory $dst (core memory $i "mem")))
  )
  "`array.new-memory` destination element type `externref` does not have a defined byte size"
)

;; array.new-table mismatched element type rejected
(assert_invalid
  (component
    (core type $dst (array externref))
    (core module $m (table (export "tbl") 1 funcref))
    (core instance $i (instantiate $m))
    (core func (canon array.new-table $dst (core table $i "tbl")))
  )
  "`array.new-table` table element type `funcref` does not match destination element type `externref`"
)

;; gc.resource.{new,drop,rep} with (rep (ref any)) and i32 rep
(component
  (core module $m
    (func (export "dtor") (param (ref any)))
    (func (export "borrow_any") (param (ref any)))
  )
  (core instance $i (instantiate $m))
  (type $r-any (resource (rep (ref any)) (dtor (core func $i "dtor"))))
  (export $r-any-exp "r" (type $r-any))
  (type $r-i32 (resource (rep i32)))

  (core func $r-any-new (canon gc.resource.new $r-any))
  (core func $r-any-drop (canon gc.resource.drop $r-any))
  (core func $r-any-rep (canon gc.resource.rep $r-any))
  (core func $r-i32-new (canon gc.resource.new $r-i32))
  (core func $r-i32-drop (canon gc.resource.drop $r-i32))
  (core func $r-i32-rep (canon gc.resource.rep $r-i32))

  (func (export "borrow-any") (param "x" (borrow $r-any-exp))
    (canon lift (core func $i "borrow_any") gc))

  (core module $user
    (import "r" "any-new" (func (param (ref any)) (result (ref extern))))
    (import "r" "any-drop" (func (param (ref extern))))
    (import "r" "any-rep" (func (param (ref extern)) (result (ref any))))
    (import "r" "i32-new" (func (param i32) (result (ref extern))))
    (import "r" "i32-drop" (func (param (ref extern))))
    (import "r" "i32-rep" (func (param (ref extern)) (result i32)))
  )
  (core instance (instantiate $user
    (with "r" (instance
      (export "any-new" (func $r-any-new))
      (export "any-drop" (func $r-any-drop))
      (export "any-rep" (func $r-any-rep))
      (export "i32-new" (func $r-i32-new))
      (export "i32-drop" (func $r-i32-drop))
      (export "i32-rep" (func $r-i32-rep))
    ))
  ))
)

;; Concrete struct ref is not valid as resource rep (only i32, i64, or (ref any))
(assert_invalid
  (component
    (core type $s (struct (field i32)))
    (type $r (resource (rep (ref $s))))
  )
  "resources can only be represented by `i32`, `i64`, or `(ref any)`"
)

;; borrow of (rep (ref any)) resource without `gc` option rejected
(assert_invalid
  (component
    (core module $m
      (func (export "f") (param (ref any)))
    )
    (core instance $i (instantiate $m))
    (type $r (resource (rep (ref any))))
    (func (export "f") (param "x" (borrow $r))
      (canon lift (core func $i "f")))
  )
  "cannot pass `borrow` of resource with `(ref any)` representation without `gc` canonical option"
)

;; gc.handle-ref.{index,new,get}, gc.error-context.drop, gc.{stream,future,waitable-set,waitable,subtask}.*
(component
  (type $s (stream u32))
  (type $f (future string))

  (core func $hr-index (canon gc.handle-ref.index))
  (core func $hr-new (canon gc.handle-ref.new))
  (core func $hr-get (canon gc.handle-ref.get))

  (core func $ec-drop (canon gc.error-context.drop))

  (core func $s-new (canon gc.stream.new $s))
  (core func $s-cr-sync (canon gc.stream.cancel-read $s))
  (core func $s-cr-async (canon gc.stream.cancel-read $s async))
  (core func $s-cw-sync (canon gc.stream.cancel-write $s))
  (core func $s-cw-async (canon gc.stream.cancel-write $s async))
  (core func $s-dr (canon gc.stream.drop-readable $s))
  (core func $s-dw (canon gc.stream.drop-writable $s))
  (core func $s-fwd (canon gc.stream.forward $s))

  (core func $f-new (canon gc.future.new $f))
  (core func $f-cr-sync (canon gc.future.cancel-read $f))
  (core func $f-cr-async (canon gc.future.cancel-read $f async))
  (core func $f-cw-sync (canon gc.future.cancel-write $f))
  (core func $f-cw-async (canon gc.future.cancel-write $f async))
  (core func $f-dr (canon gc.future.drop-readable $f))
  (core func $f-dw (canon gc.future.drop-writable $f))
  (core func $f-fwd (canon gc.future.forward $f))

  (core func $ws-new (canon gc.waitable-set.new))
  (core func $ws-wait (canon gc.waitable-set.wait))
  (core func $ws-poll (canon gc.waitable-set.poll))
  (core func $ws-drop (canon gc.waitable-set.drop))
  (core func $w-join (canon gc.waitable.join))
  (core func $st-cancel-sync (canon gc.subtask.cancel))
  (core func $st-cancel-async (canon gc.subtask.cancel async))
  (core func $st-drop (canon gc.subtask.drop))

  (core module $user
    (import "b" "hr-index" (func (param (ref extern)) (result i32)))
    (import "b" "hr-new" (func (param i32) (result (ref extern))))
    (import "b" "hr-get" (func (param i32) (result externref)))
    (import "b" "ec-drop" (func (param (ref extern))))
    (import "b" "s-new" (func (result (ref extern) (ref extern))))
    (import "b" "s-cr-sync" (func (param (ref extern)) (result i32)))
    (import "b" "s-cr-async" (func (param (ref extern)) (result i32)))
    (import "b" "s-cw-sync" (func (param (ref extern)) (result i32)))
    (import "b" "s-cw-async" (func (param (ref extern)) (result i32)))
    (import "b" "s-dr" (func (param (ref extern))))
    (import "b" "s-dw" (func (param (ref extern))))
    (import "b" "s-fwd" (func (param (ref extern) (ref extern))))
    (import "b" "f-new" (func (result (ref extern) (ref extern))))
    (import "b" "f-cr-sync" (func (param (ref extern)) (result i32)))
    (import "b" "f-cr-async" (func (param (ref extern)) (result i32)))
    (import "b" "f-cw-sync" (func (param (ref extern)) (result i32)))
    (import "b" "f-cw-async" (func (param (ref extern)) (result i32)))
    (import "b" "f-dr" (func (param (ref extern))))
    (import "b" "f-dw" (func (param (ref extern))))
    (import "b" "f-fwd" (func (param (ref extern) (ref extern))))
    (import "b" "ws-new" (func (result (ref extern))))
    (import "b" "ws-wait" (func (param (ref extern)) (result i32 i32 externref)))
    (import "b" "ws-poll" (func (param (ref extern)) (result i32 i32 externref)))
    (import "b" "ws-drop" (func (param (ref extern))))
    (import "b" "w-join" (func (param (ref extern) externref)))
    (import "b" "st-cancel-sync" (func (param (ref extern)) (result i32)))
    (import "b" "st-cancel-async" (func (param (ref extern)) (result i32)))
    (import "b" "st-drop" (func (param (ref extern))))
  )
  (core instance (instantiate $user
    (with "b" (instance
      (export "hr-index" (func $hr-index))
      (export "hr-new" (func $hr-new))
      (export "hr-get" (func $hr-get))
      (export "ec-drop" (func $ec-drop))
      (export "s-new" (func $s-new))
      (export "s-cr-sync" (func $s-cr-sync))
      (export "s-cr-async" (func $s-cr-async))
      (export "s-cw-sync" (func $s-cw-sync))
      (export "s-cw-async" (func $s-cw-async))
      (export "s-dr" (func $s-dr))
      (export "s-dw" (func $s-dw))
      (export "s-fwd" (func $s-fwd))
      (export "f-new" (func $f-new))
      (export "f-cr-sync" (func $f-cr-sync))
      (export "f-cr-async" (func $f-cr-async))
      (export "f-cw-sync" (func $f-cw-sync))
      (export "f-cw-async" (func $f-cw-async))
      (export "f-dr" (func $f-dr))
      (export "f-dw" (func $f-dw))
      (export "f-fwd" (func $f-fwd))
      (export "ws-new" (func $ws-new))
      (export "ws-wait" (func $ws-wait))
      (export "ws-poll" (func $ws-poll))
      (export "ws-drop" (func $ws-drop))
      (export "w-join" (func $w-join))
      (export "st-cancel-sync" (func $st-cancel-sync))
      (export "st-cancel-async" (func $st-cancel-async))
      (export "st-drop" (func $st-drop))
    ))
  ))
)
