/**
 * Measures the thumbnail on the JS thread. Fabric synchronously reads its
 * layout, without a UI-thread worklet.
 */
let measureThumb = thumbRef => {
  let rect = ref(Null.null)
  switch thumbRef->Nullable.toOption {
  | Some(thumbRef) =>
    switch thumbRef->Bindings.Reanimated.animatedRefCurrent {
    | Some(host) =>
      host->Bindings.Reanimated.measureHost((x, y, width, height, pageX, pageY) => {
        if width > 0. && height > 0. {
          rect := Null.make({Bindings.Reanimated.x, y, width, height, pageX, pageY})
        }
      })
    | None => ()
    }
  | None => ()
  }
  rect.contents
}
