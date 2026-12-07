;; RUN: wast --assert default --snapshot tests/snapshots % -f gc,cm-gc

;; >16 parameters box into an immutable core struct under #773.
(component
  (core module $m
    (type $string (array i8))
    (type $list (array i64))
    (type $record (struct (field i32) (field f32)))
    (type $tuple (struct (field i8) (field i16)))
    (type $params (struct
      (field i8)           ;; bool
      (field i8)           ;; s8
      (field i8)           ;; u8
      (field i16)          ;; s16
      (field i16)          ;; u16
      (field i32)          ;; s32
      (field i32)          ;; u32
      (field i64)          ;; s64
      (field i64)          ;; u64
      (field f32)          ;; f32
      (field f64)          ;; f64
      (field (ref $string));; string
      (field i8)           ;; enum
      (field i8)           ;; flags
      (field (ref $list))  ;; list
      (field (ref $record));; record
      (field (ref extern)) ;; (own resource)
      (field i32)          ;; (borrow resource) - local rep
      (field (ref $tuple)) ;; tuple
    ))

    (func (export "f") (param (ref $params)))
  )

  (core instance $i (instantiate $m))

  (type $enum' (enum "a" "b" "c"))
  (export $enum "enum" (type $enum'))

  (type $flags' (flags "d" "e" "f"))
  (export $flags "flags" (type $flags'))

  (type $list' (list u64))
  (export $list "list" (type $list'))

  (type $record' (record (field "g" u32) (field "h" f32)))
  (export $record "record" (type $record'))

  (type $resource' (resource (rep i32)))
  (export $resource "resource" (type $resource'))

  (type $tuple' (tuple u8 u16))
  (export $tuple "tuple" (type $tuple'))

  (func (export "f") (param "p0" bool)
                     (param "p1" s8)
                     (param "p2" u8)
                     (param "p3" s16)
                     (param "p4" u16)
                     (param "p5" s32)
                     (param "p6" u32)
                     (param "p7" s64)
                     (param "p8" u64)
                     (param "p9" f32)
                     (param "p10" f64)
                     (param "p11" string)
                     (param "p12" $enum)
                     (param "p13" $flags)
                     (param "p14" $list)
                     (param "p15" $record)
                     (param "p16" (own $resource))
                     (param "p17" (borrow $resource))
                     (param "p18" $tuple)
    (canon lift (core func $i "f") gc)
  )
)
