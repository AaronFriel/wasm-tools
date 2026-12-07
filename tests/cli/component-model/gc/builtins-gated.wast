;; RUN: wast --assert default --snapshot tests/snapshots % -f gc,cm-async,cm-more-async-builtins,cm-forward,cm-error-context

(assert_invalid
  (component
    (core type $dst (array i8))
    (core type $src (array (mut i8)))
    (core func (canon array.new-array $dst $src))
  )
  "`array.new-array` requires the `cm-gc` feature"
)

(assert_invalid
  (component
    (type $r (resource (rep i32)))
    (core func (canon gc.resource.new $r))
  )
  "`gc.resource.new` requires the `cm-gc` feature"
)

(assert_invalid
  (component
    (core func (canon gc.handle-ref.new))
  )
  "`gc.handle-ref.new` requires the `cm-gc` feature"
)

(assert_invalid
  (component
    (core func (canon gc.waitable-set.new))
  )
  "`gc.waitable-set.new` requires the `cm-gc` feature"
)

(assert_invalid
  (component
    (type $s (stream u8))
    (core func (canon gc.stream.new $s))
  )
  "`gc.stream.new` requires the `cm-gc` feature"
)

(assert_invalid
  (component
    (type $f (future u8))
    (core func (canon gc.future.new $f))
  )
  "`gc.future.new` requires the `cm-gc` feature"
)

(assert_invalid
  (component
    (core func (canon gc.error-context.drop))
  )
  "`gc.error-context.drop` requires the `cm-gc` feature"
)
