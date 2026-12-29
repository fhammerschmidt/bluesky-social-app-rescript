type ref = React.ref<Null.t<ComposerLifecycle.cancelRef>>

let cancel = (ref: ref) =>
  switch ref.current {
  | Null.Value(cancel) => cancel.onPressCancel()
  | Null => ()
  }

@get external themeName: RescriptUi.theme => [#light | #dark | #dim] = "name"
