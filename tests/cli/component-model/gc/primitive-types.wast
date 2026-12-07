;; RUN: wast --assert default --snapshot tests/snapshots % -f gc,cm-gc

;; bool

(component
  (import "f" (func $f (param "x" bool)))
  (core type $ty (func (param i32)))
  (core func (canon lower (func $f) gc (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" bool)))
    (core type $ty (func (param anyref)))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

(component
  (import "f" (func $f (param "x" (list bool))))
  (core type $list (array i8))
  (core type $ty (func (param (ref $list))))
  (core func (canon lower (func $f) gc (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" (list bool))))
    (core type $list (array i32))
    (core type $ty (func (param (ref $list))))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

;; u8

(component
  (import "f" (func $f (param "x" u8)))
  (core type $ty (func (param i32)))
  (core func (canon lower (func $f) gc (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" u8)))
    (core type $ty (func (param anyref)))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

(component
  (import "f" (func $f (param "x" (list u8))))
  (core type $list (array i8))
  (core type $ty (func (param (ref $list))))
  (core func (canon lower (func $f) gc (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" (list u8))))
    (core type $list (array i32))
    (core type $ty (func (param (ref $list))))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

;; s8

(component
  (import "f" (func $f (param "x" s8)))
  (core type $ty (func (param i32)))
  (core func (canon lower (func $f) gc (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" s8)))
    (core type $ty (func (param anyref)))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

(component
  (import "f" (func $f (param "x" (list s8))))
  (core type $list (array i8))
  (core type $ty (func (param (ref $list))))
  (core func (canon lower (func $f) gc (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" (list s8))))
    (core type $list (array i32))
    (core type $ty (func (param (ref $list))))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

;; u16

(component
  (import "f" (func $f (param "x" u16)))
  (core type $ty (func (param i32)))
  (core func (canon lower (func $f) gc (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" u16)))
    (core type $ty (func (param anyref)))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

(component
  (import "f" (func $f (param "x" (list u16))))
  (core type $list (array i16))
  (core type $ty (func (param (ref $list))))
  (core func (canon lower (func $f) gc (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" (list u16))))
    (core type $list (array i32))
    (core type $ty (func (param (ref $list))))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

;; s16

(component
  (import "f" (func $f (param "x" s16)))
  (core type $ty (func (param i32)))
  (core func (canon lower (func $f) gc (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" s16)))
    (core type $ty (func (param anyref)))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

(component
  (import "f" (func $f (param "x" (list s16))))
  (core type $list (array i16))
  (core type $ty (func (param (ref $list))))
  (core func (canon lower (func $f) gc (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" (list s16))))
    (core type $list (array i32))
    (core type $ty (func (param (ref $list))))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

;; u32

(component
  (import "f" (func $f (param "x" u32)))
  (core type $ty (func (param i32)))
  (core func (canon lower (func $f) gc (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" u32)))
    (core type $ty (func (param anyref)))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

(component
  (import "f" (func $f (param "x" (list u32))))
  (core type $list (array i32))
  (core type $ty (func (param (ref $list))))
  (core func (canon lower (func $f) gc (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" (list u32))))
    (core type $list (array anyref))
    (core type $ty (func (param (ref $list))))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

;; s32

(component
  (import "f" (func $f (param "x" s32)))
  (core type $ty (func (param i32)))
  (core func (canon lower (func $f) gc (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" s32)))
    (core type $ty (func (param anyref)))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

(component
  (import "f" (func $f (param "x" (list s32))))
  (core type $list (array i32))
  (core type $ty (func (param (ref $list))))
  (core func (canon lower (func $f) gc (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" (list s32))))
    (core type $list (array anyref))
    (core type $ty (func (param (ref $list))))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

;; u64

(component
  (import "f" (func $f (param "x" u64)))
  (core type $ty (func (param i64)))
  (core func (canon lower (func $f) gc (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" u64)))
    (core type $ty (func (param anyref)))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

(component
  (import "f" (func $f (param "x" (list u64))))
  (core type $list (array i64))
  (core type $ty (func (param (ref $list))))
  (core func (canon lower (func $f) gc (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" (list u64))))
    (core type $list (array anyref))
    (core type $ty (func (param (ref $list))))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

;; s64

(component
  (import "f" (func $f (param "x" s64)))
  (core type $ty (func (param i64)))
  (core func (canon lower (func $f) gc (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" s64)))
    (core type $ty (func (param anyref)))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

(component
  (import "f" (func $f (param "x" (list s64))))
  (core type $list (array i64))
  (core type $ty (func (param (ref $list))))
  (core func (canon lower (func $f) gc (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" (list s64))))
    (core type $list (array anyref))
    (core type $ty (func (param (ref $list))))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

;; f32

(component
  (import "f" (func $f (param "x" f32)))
  (core type $ty (func (param f32)))
  (core func (canon lower (func $f) gc (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" f32)))
    (core type $ty (func (param anyref)))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

(component
  (import "f" (func $f (param "x" (list f32))))
  (core type $list (array f32))
  (core type $ty (func (param (ref $list))))
  (core func (canon lower (func $f) gc (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" (list f32))))
    (core type $list (array anyref))
    (core type $ty (func (param (ref $list))))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

;; f64

(component
  (import "f" (func $f (param "x" f64)))
  (core type $ty (func (param f64)))
  (core func (canon lower (func $f) gc (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" f64)))
    (core type $ty (func (param anyref)))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

(component
  (import "f" (func $f (param "x" (list f64))))
  (core type $list (array f64))
  (core type $ty (func (param (ref $list))))
  (core func (canon lower (func $f) gc (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" (list f64))))
    (core type $list (array anyref))
    (core type $ty (func (param (ref $list))))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

;; char

(component
  (import "f" (func $f (param "x" char)))
  (core type $ty (func (param i32)))
  (core func (canon lower (func $f) gc (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" char)))
    (core type $ty (func (param anyref)))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

(component
  (import "f" (func $f (param "x" (list char))))
  (core type $list (array i32))
  (core type $ty (func (param (ref $list))))
  (core func (canon lower (func $f) gc (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" (list char))))
    (core type $list (array anyref))
    (core type $ty (func (param (ref $list))))
    (core func (canon lower (func $f) gc (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

;; utf8 strings

(component
  (import "f" (func $f (param "x" string)))
  (core type $s (array i8))
  (core type $ty (func (param (ref $s))))
  (core func (canon lower (func $f) gc string-encoding=utf8 (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" string)))
    (core type $ty (func (param anyref)))
    (core func (canon lower (func $f) gc string-encoding=utf8 (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

(component
  (import "f" (func $f (param "x" (list string))))
  (core type $s (array i8))
  (core type $list (array (ref $s)))
  (core type $ty (func (param (ref $list))))
  (core func (canon lower (func $f) gc string-encoding=utf8 (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" (list string))))
    (core type $list (array anyref))
    (core type $ty (func (param (ref $list))))
    (core func (canon lower (func $f) gc string-encoding=utf8 (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

;; utf16 strings

(component
  (import "f" (func $f (param "x" string)))
  (core type $s (array i16))
  (core type $ty (func (param (ref $s))))
  (core func (canon lower (func $f) gc string-encoding=utf16 (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" string)))
    (core type $ty (func (param anyref)))
    (core func (canon lower (func $f) gc string-encoding=utf16 (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

(component
  (import "f" (func $f (param "x" (list string))))
  (core type $s (array i16))
  (core type $list (array (ref $s)))
  (core type $ty (func (param (ref $list))))
  (core func (canon lower (func $f) gc string-encoding=utf16 (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" (list string))))
    (core type $list (array anyref))
    (core type $ty (func (param (ref $list))))
    (core func (canon lower (func $f) gc string-encoding=utf16 (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

;; compact utf16 strings (#773 uses `(ref array)`)

(component
  (import "f" (func $f (param "x" string)))
  (core type $ty (func (param (ref array))))
  (core func (canon lower (func $f) gc string-encoding=latin1+utf16))
  (core func (canon lower (func $f) gc string-encoding=latin1+utf16 (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" string)))
    (core type $ty (func (param anyref)))
    (core func (canon lower (func $f) gc string-encoding=latin1+utf16 (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)

(component
  (import "f" (func $f (param "x" (list string))))
  (core type $list (array (ref array)))
  (core type $ty (func (param (ref $list))))
  (core func (canon lower (func $f) gc string-encoding=latin1+utf16))
  (core func (canon lower (func $f) gc string-encoding=latin1+utf16 (core-type $ty)))
)

(assert_invalid
  (component
    (import "f" (func $f (param "x" (list string))))
    (core type $list (array anyref))
    (core type $ty (func (param (ref $list))))
    (core func (canon lower (func $f) gc string-encoding=latin1+utf16 (core-type $ty)))
  )
  "parameter types, but actual lowering has"
)
