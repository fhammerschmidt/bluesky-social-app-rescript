let promise = ref(None)

// Share in-flight and successful imports, but let the video error boundary's
// retry button start a fresh import after failure. Metro also evicts failed
// bundle loads; retaining a rejected promise here would prevent that retry.
let loadHls = () =>
  switch promise.contents {
  | Some(pending) => pending
  | None =>
    let pending =
      Bindings.Hls.load()
      ->Bindings.JsPromise.thenMap(imported => imported.default)
      ->Bindings.JsPromise.catchMap(error => {
        promise := None
        Bindings.NativeControl.raiseReason(error)
      })
    promise := Some(pending)
    pending
  }
