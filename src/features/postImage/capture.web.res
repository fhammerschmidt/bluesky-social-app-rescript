type size = {width: float, height: float}

let captureView = (_view, _size: size) =>
  Bindings.JsPromise.rejectError(JsError.make("captureView is native only"))

let releaseCapturedView = _uri => ()
