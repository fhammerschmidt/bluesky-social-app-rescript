type size = {width: float, height: float}

let captureView = async (view, {width, height}: size) => {
  let uri = await Bindings.ViewShot.captureRef(
    view,
    {format: #png, result: #tmpfile, width, height, sizeUnit: #px},
  )
  uri->String.startsWith("file://") ? uri : "file://" ++ uri
}

let releaseCapturedView = uri =>
  Bindings.ViewShot.releaseCapture(uri->String.replaceRegExp(/^file:\/\//, ""))
