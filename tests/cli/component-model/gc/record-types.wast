;; RUN: wast --assert default --snapshot tests/snapshots % -f gc,cm-gc

;; Record with <= 16 flat values flattens into individual parameters.
(component
  (type $record (record (field "a" bool)
                        (field "b" u8)
                        (field "c" s8)
                        (field "d" u16)
                        (field "e" s16)
                        (field "f" u32)
                        (field "g" s32)
                        (field "h" u64)
                        (field "i" s64)
                        (field "j" f32)
                        (field "k" f64)
                        (field "l" char)
                        (field "m" string)))

  (core type $string (array i8))
  (core type $ty (func (param i32 i32 i32 i32 i32 i32 i32 i64 i64 f32 f64 i32 (ref $string))))

  (import "i" (instance $i
                (export "ty" (type $record' (eq $record)))
                (export "f" (func (param "x" $record')))))
  (core func (canon lower (func $i "f") gc string-encoding=utf8))
  (core func (canon lower (func $i "f") gc string-encoding=utf8 (core-type $ty)))
)

;; Record inside a list boxes fields into an immutable core struct.
(component
  (type $record (record (field "a" bool)
                        (field "b" u8)
                        (field "c" s8)
                        (field "d" u16)
                        (field "e" s16)
                        (field "f" u32)
                        (field "g" s32)
                        (field "h" u64)
                        (field "i" s64)
                        (field "j" f32)
                        (field "k" f64)
                        (field "l" char)
                        (field "m" string)))
  (type $list (list $record))

  (core type $string (array i8))
  (core type $record (struct (field i8)
                             (field i8)
                             (field i8)
                             (field i16)
                             (field i16)
                             (field i32)
                             (field i32)
                             (field i64)
                             (field i64)
                             (field f32)
                             (field f64)
                             (field i32)
                             (field (ref $string))))
  (core type $list (array (ref $record)))
  (core type $ty (func (param (ref $list))))

  (import "i" (instance $i
                (export "r" (type $record' (eq $record)))
                (type $list' (list $record'))
                (export "ty" (type $list'' (eq $list')))
                (export "f" (func (param "x" $list'')))))
  (core func (canon lower (func $i "f") gc string-encoding=utf8))
  (core func (canon lower (func $i "f") gc string-encoding=utf8 (core-type $ty)))
)

(assert_invalid
  (component
    (type $record (record (field "a" bool)))

    (core type $record (struct (field i8)
                               (field i8)))
    (core type $list (array (ref $record)))
    (core type $ty (func (param (ref $list))))

    (import "i" (instance $i
                  (export "r" (type $record' (eq $record)))
                  (type $list (list $record'))
                  (export "ty" (type $list' (eq $list)))
                  (export "f" (func (param "x" $list')))))
    (core func (canon lower (func $i "f") gc string-encoding=utf8 (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

(assert_invalid
  (component
    (type $record (record (field "a" bool)
                          (field "b" bool)))

    (core type $record (struct (field i8)))
    (core type $list (array (ref $record)))
    (core type $ty (func (param (ref $list))))

    (import "i" (instance $i
                  (export "r" (type $record' (eq $record)))
                  (type $list (list $record'))
                  (export "ty" (type $list' (eq $list)))
                  (export "f" (func (param "x" $list')))))
    (core func (canon lower (func $i "f") gc string-encoding=utf8 (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

(assert_invalid
  (component
    (type $record (record (field "a" bool)
                          (field "b" bool)))

    (core type $ty (func (param i32)))

    (import "i" (instance $i
                  (export "ty" (type $record' (eq $record)))
                  (export "f" (func (param "x" $record')))))
    (core func (canon lower (func $i "f") gc string-encoding=utf8 (core-type $ty)))
  )
  "declared core type has `[I32]` parameter types, but actual lowering has `[I32, I32]` parameter types"
)
