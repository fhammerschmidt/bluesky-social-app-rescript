module B = Bindings.BrowserCanvas
module V = Bindings.JsValue
module Blob = Bindings.BrowserMedia

let releaseCanvas = canvas => {
  canvas->B.setWidth(0.)
  canvas->B.setHeight(0.)
}

let createCanvas = (width, height) => {
  let canvas = B.createElement(#canvas)
  canvas->B.setWidth(width)
  canvas->B.setHeight(height)
  let context = switch canvas->B.getContext(#"2d") {
  | Some(context) => context
  | None => JsError.throwWithMessage("Could not create a canvas")
  }
  context->B.setSmoothingQuality(#high)
  (canvas, context)
}

let decodeWithImage = async (blob, source: MediaImageTypes.imageMeta) => {
  let url = B.createObjectURL(blob)
  try {
    let image = B.makeImage()
    image->B.setImageSrc(url)
    await image->B.decodeImage
    let naturalWidth = image->B.naturalWidth
    let width = V.isTruthy(naturalWidth) ? naturalWidth : source.width
    let naturalHeight = image->B.naturalHeight
    let height = V.isTruthy(naturalHeight) ? naturalHeight : source.height
    let (canvas, context) = createCanvas(width, height)
    try {
      context->B.drawImage(B.Image(image), 0., 0., canvas->B.width, canvas->B.height)
      await B.canvasBitmap(canvas)
    } finally {
      releaseCanvas(canvas)
    }
  } finally {
    B.revokeObjectURL(url)
  }
}

// JS async returns assimilate a returned Promise. The result is always a bitmap,
// whether the original branch returns an awaited bitmap or the fallback Promise.
// Preserve the exact distinct return/await paths without adding microtasks.
@instanceOf("Promise") type pendingBitmap = promise<B.bitmap>
@unboxed type decodeReturn = Immediate(B.bitmap) | Pending(pendingBitmap)
external normalizeDecode: promise<decodeReturn> => promise<B.bitmap> = "%identity"

let decodeRaw = async (source: MediaImageTypes.imageMeta) => {
  let blob = await (await Bindings.Fetch.fetchUrl(source.path))->Bindings.Fetch.blob
  if blob->Blob.blobType == "image/svg+xml" {
    Pending(decodeWithImage(blob, source))
  } else {
    try {
      Immediate(await B.decodeBitmap(blob, {imageOrientation: #"from-image"}))
    } catch {
    | _ => Pending(decodeWithImage(blob, source))
    }
  }
}

let decode = source => normalizeDecode(decodeRaw(source))

let releaseSource = source =>
  switch source {
  | B.Canvas(canvas) => releaseCanvas(canvas)
  | _ => ()
  }

let draw = (image, longSide) => {
  let scale = Math.min(longSide /. Math.max(image->B.bitmapWidth, image->B.bitmapHeight), 1.)
  let width = Math.max(1., Math.round(image->B.bitmapWidth *. scale))
  let height = Math.max(1., Math.round(image->B.bitmapHeight *. scale))
  // Progressive halving retains detail on browsers with poor large downsampling.
  let source = ref(B.Bitmap(image))
  let sourceWidth = ref(image->B.bitmapWidth)
  let sourceHeight = ref(image->B.bitmapHeight)
  while sourceWidth.contents /. 2. >= width && sourceHeight.contents /. 2. >= height {
    sourceWidth := Math.round(sourceWidth.contents /. 2.)
    sourceHeight := Math.round(sourceHeight.contents /. 2.)
    let (half, context) = createCanvas(sourceWidth.contents, sourceHeight.contents)
    context->B.drawImage(source.contents, 0., 0., sourceWidth.contents, sourceHeight.contents)
    releaseSource(source.contents)
    source := B.Canvas(half)
  }
  let (canvas, context) = createCanvas(width, height)
  context->B.setFillStyle("#ffffff")
  context->B.fillRect(0., 0., width, height)
  context->B.drawImage(source.contents, 0., 0., width, height)
  releaseSource(source.contents)
  canvas
}

let encode = (canvas, quality) =>
  Promise.make((resolve, reject) => canvas->B.toBlob(blob =>
      switch blob {
      | Nullable.Value(blob) => resolve(blob)
      | _ => reject(JsError.make("Could not encode the image"))
      }
    , "image/jpeg", quality /. 100.))

let findEncoding = async (canvas, maxBytes) => {
  let search = QualitySearch.createQualitySearch(maxBytes)
  let quality = ref(search.nextQuality())
  while true {
    switch quality.contents {
    | Nullable.Value(q) =>
      let blob = await encode(canvas, q)
      search.record(q, blob->Blob.blobSize, blob)
      quality := search.nextQuality()
    | _ => break
    }
  }
  search.best
}

let compressToFit = async (
  source: MediaImageTypes.imageMeta,
  options: MediaImageTypes.compressionOptions,
): MediaImageTypes.pickerImage => {
  let maxDimension = options->MediaImageTypes.maxDimension
  let maxSize = options->MediaImageTypes.maxSize
  let image = await decode(source)
  let result = ref(None)
  try {
    let longSide = ref(
      Math.min(Math.max(image->B.bitmapWidth, image->B.bitmapHeight), maxDimension),
    )
    let attempt = ref(0)
    while attempt.contents < 4 {
      let canvas = draw(image, longSide.contents)
      try {
        let fit = await findEncoding(canvas, maxSize)
        switch fit {
        | Nullable.Value(fit) =>
          result := Some({
            MediaImageTypes.path: B.createObjectURL(fit.payload),
            width: canvas->B.width,
            height: canvas->B.height,
            mime: "image/jpeg",
            size: fit.size,
          })
          break
        | _ => longSide := Math.floor(Math.max(canvas->B.width, canvas->B.height) *. 0.8)
        }
      } finally {
        releaseCanvas(canvas)
      }
      attempt := attempt.contents + 1
    }
  } finally {
    image->B.closeBitmap
  }
  switch result.contents {
  | Some(result) => result
  | None => JsError.throwWithMessage("Unable to compress image")
  }
}
