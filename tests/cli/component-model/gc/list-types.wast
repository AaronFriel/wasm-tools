;; RUN: wast --assert default --snapshot tests/snapshots % -f gc,cm-gc

(component
  (type $list (list string))

  (core type $string (array i8))
  (core type $list (array (ref $string)))
  (core type $ty (func (param (ref $list))))

  (import "i" (instance $i
                (export "ty" (type $list' (eq $list)))
                (export "f" (func (param "x" $list')))))
  (core func (canon lower (func $i "f") gc string-encoding=utf8 (core-type $ty)))
)

(assert_invalid
  (component
    (type $list (list string))

    (core type $ty (func (param i32)))

    (import "i" (instance $i
                          (export "ty" (type $list' (eq $list)))
                          (export "f" (func (param "x" $list')))))
    (core func (canon lower (func $i "f") gc string-encoding=utf8 (core-type $ty)))
  )
  "declared core type has `[I32]` parameter types, but actual lowering has"
)

;; map<K, V> lowers as list<tuple<K, V>> under #773.
(component
  (type $m (map string u32))
  (import "f" (func $f (param "m" $m) (result $m)))
  (core func $lf (canon lower (func $f) gc string-encoding=utf8))

  (core module $user
    (type $str (array i8))
    (type $entry (struct (field (ref $str)) (field i32)))
    (type $map (array (ref $entry)))
    (import "a" "f" (func (param (ref $map)) (result (ref $map))))
  )
  (core instance (instantiate $user (with "a" (instance (export "f" (func $lf))))))
)
