module Canvas = Bindings.BrowserCanvas
module BrowserMedia = Bindings.BrowserMedia

type downloadOptions = {uri: string, maxDimension: float, maxSize: float, timeout: float}
type resizedImage = {path: string, mime: string, size: float, width: float, height: float}

type resizeOptions = {
  width: float,
  height: float,
  quality: float,
  mode: [#contain | #cover | #stretch],
}

let getImageDim = async path => {
  let img = Canvas.createImageElement(#img)
  let promise = Promise.make((resolve, reject) => {
    Canvas.setImageLoadValue(img, resolve)
    Canvas.setImageErrorValue(img, reject)
  })
  Canvas.setImageSrc(img, path)
  let _ = await promise
  {MediaUtil.width: Canvas.imageWidth(img), height: Canvas.imageHeight(img)}
}

let createResizedImage = (dataUri, {width, height, quality, mode}) =>
  Promise.make((resolve, reject) => {
    let img = Canvas.createImageElement(#img)
    Canvas.addImageLoadListener(img, #load, () => {
      let canvas = Canvas.createElement(#canvas)
      switch Canvas.getContext(canvas, #"2d") {
      | Some(context) if Bindings.JsValue.isTruthy(context) =>
        let scale = if mode == #cover {
          Canvas.imageWidth(img) < Canvas.imageHeight(img)
            ? width / Canvas.imageWidth(img)
            : height / Canvas.imageHeight(img)
        } else if mode == #contain {
          Canvas.imageWidth(img) > Canvas.imageHeight(img)
            ? width / Canvas.imageWidth(img)
            : height / Canvas.imageHeight(img)
        } else {
          1.
        }
        let w = Canvas.imageWidth(img) * scale
        let h = Canvas.imageHeight(img) * scale
        Canvas.setWidth(canvas, w)
        Canvas.setHeight(canvas, h)
        Canvas.drawImage(context, Canvas.Image(img), 0., 0., w, h)
        resolve(Canvas.toDataURLQuality(canvas, "image/jpeg", quality))
      | _ => reject(Bindings.JsValue.toUnknown(JsError.make("Failed to resize image")))
      }
    })
    Canvas.addImageErrorListener(img, #error, event => reject(Canvas.imageError(event)))
    Canvas.setImageSrc(img, dataUri)
  })

let doResize = async (dataUri, options: MediaImageTypes.compressionOptions) => {
  let sourceDims = await getImageDim(dataUri)
  let newDimensions = MediaUtil.getResizedDimensions(sourceDims, options.maxDimension)
  let newDataUri = ref(None)
  let minQualityPercentage = ref(0.)
  let maxQualityPercentage = ref(101.) // exclusive
  while maxQualityPercentage.contents - minQualityPercentage.contents > 1. {
    let qualityPercentage = Math.round(
      (maxQualityPercentage.contents + minQualityPercentage.contents) / 2.,
    )
    let tempDataUri = await createResizedImage(
      dataUri,
      {
        width: newDimensions.width,
        height: newDimensions.height,
        quality: qualityPercentage / 100.,
        mode: #contain,
      },
    )
    if MediaUtil.getDataUriSize(tempDataUri) < options.maxSize {
      minQualityPercentage := qualityPercentage
      newDataUri := Some(tempDataUri)
    } else {
      maxQualityPercentage := qualityPercentage
    }
  }
  switch newDataUri.contents {
  | Some(path) if Bindings.JsValue.isTruthy(path) =>
    let resized: resizedImage = {
      path,
      mime: "image/jpeg",
      size: MediaUtil.getDataUriSize(path),
      width: newDimensions.width,
      height: newDimensions.height,
    }
    (resized :> MediaImageTypes.pickerImage)
  | _ => JsError.throwWithMessage("Failed to compress image")
  }
}

let compressIfNeeded = async (image: MediaImageTypes.pickerImage, options) => {
  let maxDimension = MediaImageTypes.maxDimension(options)
  let maxSize = MediaImageTypes.maxSize(options)
  if image.size < maxSize {
    image
  } else {
    await doResize(image.path, {maxDimension, maxSize})
  }
}

let downloadAndResize = async (options: downloadOptions) => {
  let controller = Bindings.Abort.make()
  let timeout = options.timeout
  let timer = Bindings.Timer.setTimeout(
    () => Bindings.Abort.abort(controller),
    Bindings.JsValue.isTruthy(timeout) ? timeout : 5000.,
  )
  // Retain original fetch semantics, including no AbortSignal argument.
  let response = await Bindings.Fetch.fetchUrl(options.uri)
  let body = await Bindings.Fetch.blob(response)
  Bindings.Timer.clearTimeout(timer)
  let dataUri = await MediaUtil.blobToDataUri(body)
  await doResize(dataUri, {maxDimension: options.maxDimension, maxSize: options.maxSize})
}

let shareImageModal = async _ => JsError.throwWithMessage("TODO")

let downloadUrl = (href, filename) => {
  let anchor = BrowserMedia.createAnchor(#a)
  BrowserMedia.setAnchorHref(anchor, href)
  BrowserMedia.setAnchorDownload(anchor, filename)
  BrowserMedia.setAnchorDisplay(BrowserMedia.anchorStyle(anchor), "none")
  BrowserMedia.appendAnchor(BrowserMedia.documentBody, anchor)->ignore
  BrowserMedia.clickAnchor(anchor)
  BrowserMedia.removeAnchor(BrowserMedia.documentBody, anchor)->ignore
}

/** On web, use the CDN download preset and trigger a browser download. */
let saveImageToMediaLibrary = async options => {
  let downloadUri = MediaUtil.convertCdnPreset(options["uri"], #download)
  let segments = String.split(downloadUri, "/")
  let filename = `bluesky-${Bindings.JsArray.at(segments, -1)->Option.getOr("undefined")}.jpg`
  downloadUrl(downloadUri, filename)
}

let saveBytesToDisk = async (filename, bytes, mimeType) => {
  let blob = BrowserMedia.blobFromBytes([bytes], {mime: mimeType})
  let url = Canvas.createObjectURL(blob)
  downloadUrl(url, filename)
  // Firefox requires a small delay.
  Bindings.Timer.setTimeout(() => Canvas.revokeObjectURL(url), 100.)->ignore
  true
}

let safeDelete = () => ()
