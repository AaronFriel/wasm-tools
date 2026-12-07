;; RUN: wast --assert default --snapshot tests/snapshots % -f gc,cm-gc,cm-async,cm-error-context

;; Async lift with callback + gc returns (i32, externref) and callback takes (i32, i32, externref) -> (i32, externref).
(component
  (core module $m
    (type $str (array i8))
    (func (export "cb") (param i32 i32 externref) (result i32 externref) unreachable)
    (func (export "f") (param (ref $str)) (result i32 externref) unreachable)
  )
  (core instance $i (instantiate $m))
  (func (export "f") async (param "s" string) (result string)
    (canon lift (core func $i "f") async gc (callback (core func $i "cb"))))
)

;; Wrong callback signature (missing externref) rejected under gc.
(assert_invalid
  (component
    (core module $m
      (func (export "cb") (param i32 i32 i32) (result i32) unreachable)
      (func (export "f") (result i32 externref) unreachable)
    )
    (core instance $i (instantiate $m))
    (func (export "f") async (result u32)
      (canon lift (core func $i "f") async gc (callback (core func $i "cb"))))
  )
  "canonical option `callback` uses a core function with an incorrect signature"
)

;; Async lower with >4 params + out-param result struct (gc_async_results_type).
(component
  (import "f" (func $f async
    (param "a" u32) (param "b" u32) (param "c" u32) (param "d" u32) (param "e" u32)
    (result string)))
  (core func $lf (canon lower (func $f) async gc string-encoding=utf8))

  (core module $user
    (type $str (array i8))
    (type $params (struct (field i32) (field i32) (field i32) (field i32) (field i32)))
    (type $out (struct (field (mut (ref null $str)))))
    (import "a" "f" (func (param (ref $params) (ref $out)) (result i32 externref)))
  )
  (core instance (instantiate $user (with "a" (instance (export "f" (func $lf))))))
)

;; Async lower with out-param for primitive result.
(component
  (import "f" (func $f async (param "a" u32) (result u32)))
  (core func $lf (canon lower (func $f) async gc))

  (core module $user
    (type $out (struct (field (mut i32))))
    (import "a" "f" (func (param i32 (ref $out)) (result i32 externref)))
  )
  (core instance (instantiate $user (with "a" (instance (export "f" (func $lf))))))
)

;; task.return with gc, stream.{read,write}, future.{read,write}, error-context.{new,debug-message}
(component
  (type $s (stream u16))
  (type $f (future string))

  (core func $tr-str (canon task.return (result string) gc string-encoding=utf8))
  (core func $sr (canon stream.read $s async gc))
  (core func $sw (canon stream.write $s async gc))
  (core func $fr (canon future.read $f async gc string-encoding=utf8))
  (core func $fw (canon future.write $f async gc string-encoding=utf8))
  (core func $ec-new (canon error-context.new gc string-encoding=utf8))
  (core func $ec-dbg (canon error-context.debug-message gc string-encoding=utf8))
  (core func $ec-dbg-compact (canon error-context.debug-message gc string-encoding=latin1+utf16))

  (core module $user
    (type $str (array i8))
    (type $s-read-arr (array (mut i16)))
    (type $s-write-arr (array i16))
    (type $f-read-out (struct (field (mut (ref null $str)))))
    (import "a" "tr" (func (param (ref $str))))
    (import "a" "sr" (func (param (ref extern) (ref $s-read-arr) i32 i32) (result i32)))
    (import "a" "sw" (func (param (ref extern) (ref $s-write-arr) i32 i32) (result i32)))
    (import "a" "fr" (func (param (ref extern) (ref $f-read-out)) (result i32)))
    (import "a" "fw" (func (param (ref extern) (ref $str)) (result i32)))
    (import "a" "ec-new" (func (param (ref $str)) (result (ref extern))))
    (import "a" "ec-dbg" (func (param (ref extern)) (result (ref $str))))
    (import "a" "ec-dbg-c" (func (param (ref extern)) (result (ref array))))
  )
  (core instance (instantiate $user
    (with "a" (instance
      (export "tr" (func $tr-str))
      (export "sr" (func $sr))
      (export "sw" (func $sw))
      (export "fr" (func $fr))
      (export "fw" (func $fw))
      (export "ec-new" (func $ec-new))
      (export "ec-dbg" (func $ec-dbg))
      (export "ec-dbg-c" (func $ec-dbg-compact))
    ))
  ))
)

;; Reject mutable list array, non-final record, gc + realloc, and nullable result on canon lift.
(assert_invalid
  (component
    (core module $m
      (type $list (array (mut i32)))
      (func (export "f") (param (ref $list)))
    )
    (core instance $i (instantiate $m))
    (func (export "f") (param "x" (list u32))
      (canon lift (core func $i "f") gc))
  )
  "lowered parameter types"
)

(assert_invalid
  (component
    (core module $m
      (type $s (sub (array i32)))
      (func (export "f") (param (ref $s)))
    )
    (core instance $i (instantiate $m))
    (func (export "f") (param "x" (list u32))
      (canon lift (core func $i "f") gc))
  )
  "lowered parameter types"
)

(assert_invalid
  (component
    (core module $m
      (type $s (array i8))
      (func (export "f") (result (ref null $s)) unreachable)
    )
    (core instance $i (instantiate $m))
    (func (export "f") (result string)
      (canon lift (core func $i "f") gc string-encoding=utf8))
  )
  "lowered result types"
)

(assert_invalid
  (component
    (core module $m
      (func (export "realloc") (param i32 i32 i32 i32) (result i32) unreachable)
      (func (export "f") (result i32) unreachable)
    )
    (core instance $i (instantiate $m))
    (func (export "f") (result u32)
      (canon lift (core func $i "f") gc (realloc (core func $i "realloc"))))
  )
  "canonical option `realloc` requires `memory` to also be specified"
)
