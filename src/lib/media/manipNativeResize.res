module File = Bindings.ExpoFileSystem
module Image = Bindings.ExpoImageManipulator
module NativeFile = ManipNativeFile

type downloadOptions = {uri: string, maxDimension: float, maxSize: float, timeout: float}
type downloadRequest = {uri: string, destName: string, timeout: float}

type downloadContext = {
  request: downloadRequest,
  tempDir: File.directory,
  controller: Bindings.Abort.controller,
  timedOut: ref<bool>,
  timeoutId: Bindings.Timer.timeoutId,
}

// Download into a temporary directory to keep the response MIME-derived file
// extension. The native control catches/rethrows the original rejection value.
let runDownload = Bindings.NativeControl.createAwaitTransformGuard(
  (request: downloadRequest): downloadContext => {
    let tempDir = File.makeDirectory(File.cache, `${request.destName}-download`)
    File.createDirectory(tempDir, {intermediates: true})
    let controller = Bindings.Abort.make()
    let timedOut = ref(false)
    let timeoutId = Bindings.Timer.setTimeout(() => {
      timedOut := true
      Bindings.Abort.abort(controller)
    }, request.timeout)
    {request, tempDir, controller, timedOut, timeoutId}
  },
  context =>
    File.download(
      context.request.uri,
      context.tempDir,
      {
        idempotent: true,
        signal: Bindings.Abort.signal(context.controller),
      },
    ),
  (context, downloaded) => {
    let ext = NativeFile.extFromMime(File.fileMimeType(downloaded))
    let cache = File.cache
    let filename = switch ext {
    | Some(ext) if Bindings.JsValue.isTruthy(ext) => `${context.request.destName}.${ext}`
    | _ => `${context.request.destName}.bin`
    }
    let destination = File.makeChildFile(cache, filename)
    {Bindings.NativeControl.pending: File.move(downloaded, destination), value: destination}
  },
  (_, destination) => NativeFile.normalizePath(File.uri(destination)),
  (context, reason) => {
    if context.timedOut.contents {
      JsError.throwWithMessage("Failed to download image - timed out")
    } else {
      Bindings.NativeControl.raiseReason(reason)
    }
  },
  context => {
    Bindings.Timer.clearTimeout(context.timeoutId)
    NativeFile.safeDelete(File.directoryUri(context.tempDir))
  },
)

let downloadImage = (uri, destName, timeout) => runDownload({uri, destName, timeout})

// This initial render originally calls the app module with exactly one arg.
@module("./imageManipulator")
external renderInitial: string => promise<Image.imageResult> = "renderImage"

type resizedImage = {path: string, mime: string, size: float, width: float, height: float}

let doResize = async (localUri, options: MediaImageTypes.compressionOptions) => {
  // Render once to get the dimensions of native files before resizing.
  let imageRes = await renderInitial(localUri)
  let newDimensions = MediaUtil.getResizedDimensions(
    {width: imageRes.width, height: imageRes.height},
    options.maxDimension,
  )
  let minQualityPercentage = ref(0.)
  let maxQualityPercentage = ref(101.) // exclusive
  let newDataUri: ref<option<resizedImage>> = ref(None)
  let intermediateUris = []
  // On any failure none of the intermediate images can be retained. This
  // completion flag gives the same cleanup as the old catch/rethrow without
  // inspecting or replacing arbitrary native rejection reasons.
  let completed = ref(false)
  try {
    while maxQualityPercentage.contents - minQualityPercentage.contents > 1. {
      let qualityPercentage = Math.round(
        (maxQualityPercentage.contents + minQualityPercentage.contents) / 2.,
      )
      let resizeRes = await ImageManipulator.renderImage(
        localUri,
        Nullable.make(context =>
          Bindings.JsValue.toUnknown(Image.resize(context, newDimensions :> Image.dimensions))
        ),
        Nullable.make({Image.format: Image.jpeg, compress: qualityPercentage / 100.}),
      )
      intermediateUris->Array.push(resizeRes.uri)->ignore
      let file = File.make(resizeRes.uri)
      if !File.exists(file) {
        JsError.throwWithMessage("The image manipulation library failed to create a new image.")
      }
      if File.size(file) < options.maxSize {
        minQualityPercentage := qualityPercentage
        newDataUri := Some({
          path: NativeFile.normalizePath(resizeRes.uri),
          mime: "image/jpeg",
          size: File.size(file),
          width: resizeRes.width,
          height: resizeRes.height,
        })
      } else {
        maxQualityPercentage := qualityPercentage
      }
    }
    switch newDataUri.contents {
    | Some(image) =>
      completed := true
      image
    | None =>
      JsError.throwWithMessage(
        `This image is too big! We couldn't compress it down to ${Bindings.JsValue.toString(
            options.maxSize,
          )} bytes`,
      )
    }
  } finally {
    if !completed.contents {
      newDataUri := None
    }
    NativeFile.safeDelete(imageRes.uri)
    Bindings.NativeControl.forOfArray(intermediateUris, interimUri => {
      let retainedPath = newDataUri.contents->Option.map(image => image.path)
      if retainedPath !== Some(NativeFile.normalizePath(interimUri)) {
        NativeFile.safeDelete(interimUri)
      }
    })
  }
}

let compressIfNeeded = async (image: MediaImageTypes.pickerImage, options) => {
  let maxDimension = MediaImageTypes.maxDimension(options)
  let maxSize = MediaImageTypes.maxSize(options)
  if image.size < maxSize {
    image
  } else {
    let resized = await doResize(NativeFile.normalizePath(image.path), {maxDimension, maxSize})
    let movedPath = await NativeFile.moveToPermanentPath(resized.path, ".jpg", None)
    let finalImage = {...resized, path: movedPath}
    (finalImage :> MediaImageTypes.pickerImage)
  }
}

let downloadAndResize = async (options: downloadOptions) => {
  let valid = Bindings.NativeControl.tryCatchSync(
    () => {
      Bindings.Url.make(options.uri)->ignore
      true
    },
    reason => {
      Bindings.JsValue.consoleError3("Invalid URI", options.uri, reason)
      false
    },
  )
  if !valid {
    None
  } else {
    let path = await downloadImage(
      options.uri,
      Bindings.JsValue.toString(Bindings.NativeUuid.v4()),
      options.timeout,
    )
    try {
      let image = await doResize(
        path,
        {maxDimension: options.maxDimension, maxSize: options.maxSize},
      )
      Some(image :> MediaImageTypes.pickerImage)
    } finally {
      NativeFile.safeDelete(path)
    }
  }
}
