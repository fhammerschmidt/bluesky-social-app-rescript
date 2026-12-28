let getMenuSourceViewTag = (trigger, event: option<DialogTypes.openOptions>) =>
  switch SourceViewTag.getNativeViewTag(trigger) {
  | Some(tag) => Some(tag)
  | None =>
    let? Some(event) = event
    switch SourceViewTag.getNativeViewTag(SourceViewTag.currentTarget(event)) {
    | Some(tag) => Some(tag)
    | None =>
      switch SourceViewTag.getNativeViewTag(SourceViewTag.target(event)) {
      | Some(tag) => Some(tag)
      | None =>
        SourceViewTag.nativeEvent(event)->Option.flatMap(event =>
          SourceViewTag.getNativeViewTag(SourceViewTag.nativeTarget(event))
        )
      }
    }
  }
