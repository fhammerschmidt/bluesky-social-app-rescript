let hasWebCodecs = BrowserVideo.hasWebCodecs

let asset = (file, blobUrl, mimeType, width, height, duration) =>
  dict{
    "uri": JsValue.toUnknown(blobUrl),
    "file": JsValue.toUnknown(file),
    "mimeType": JsValue.toUnknown(mimeType),
    "width": JsValue.toUnknown(width),
    "height": JsValue.toUnknown(height),
    "duration": JsValue.toUnknown(duration),
  }

type metadataLog = {width: float, height: float, duration: Nullable.t<float>}
type startLog = {fileName: string, fileSize: float, mimeType: string, hasWebCodecs: bool}
type failure = {safeMessage: JsPromise.reason}
type probeContext = {file: ExpoFileSystem.browserFile, blobUrl: string, input: MediaBunny.input}
type fileContext = {file: ExpoFileSystem.browserFile, blobUrl: string}

let metadataLog = (result): metadataLog => {
  width: ExpoImagePicker.width(result),
  height: ExpoImagePicker.height(result),
  duration: ExpoImagePicker.duration(result),
}

// Input construction happens before the try, and disposal runs even on error.
let probe = NativeControl.createPreparedAwaitRecoveryWithOptions(
  context => context,
  _ => None,
  (_, _) => (),
  (context: probeContext) =>
    Promise.all2((
      MediaBunny.primaryVideoTrack(context.input),
      MediaBunny.computeDuration(context.input),
    )),
  (context, (video, duration)) =>
    switch video {
    | Nullable.Value(track) =>
      asset(
        context.file,
        context.blobUrl,
        ExpoFileSystem.browserMimeType(context.file),
        MediaBunny.displayWidth(track),
        MediaBunny.displayHeight(track),
        Nullable.make(duration * 1000.),
      )
    | _ => JsExn.throw(JsError.make("No video track found"))
    },
  (_, reason) => JsExn.throw(reason),
  {guardPreparation: false, onFinally: context => MediaBunny.dispose(context.input)},
)

let getWithWebCodecs = JsPromise.assimilatedAsync(async (context: fileContext) => {
  let module_ = await VideoCompressionWebHelpers.loadMediaBunny()
  let input = MediaBunny.createInput(module_, BrowserMedia.blobOfFile(context.file))
  probe({file: context.file, blobUrl: context.blobUrl, input})
})

let getWithBrowserAPIs = (context: fileContext) =>
  JsPromise.makeRaw((resolve, reject) => {
    let {file, blobUrl} = context
    let mimeType = ExpoFileSystem.browserMimeType(file)
    let onError = message => {
      BrowserCanvas.revokeObjectURL(blobUrl)
      reject(JsPromise.Error(JsError.make(message)))
    }
    if mimeType === "image/gif" {
      let image = BrowserCanvas.makeImage()
      BrowserCanvas.setImageOnLoad(image, () => {
        resolve(
          asset(
            file,
            blobUrl,
            "image/gif",
            BrowserCanvas.imageWidth(image),
            BrowserCanvas.imageHeight(image),
            Nullable.null,
          ),
        )
      })
      BrowserCanvas.setImageErrorValue(image, _ => onError("Failed to load GIF"))
      BrowserCanvas.setImageSrc(image, blobUrl)
    } else {
      let video = BrowserVideo.createElement(#video)
      BrowserVideo.setPreload(video, #metadata)
      BrowserVideo.setSrc(video, blobUrl)
      BrowserVideo.setOnLoadedMetadata(video, () => {
        resolve(
          asset(
            file,
            blobUrl,
            ExpoFileSystem.browserMimeType(file),
            BrowserVideo.videoWidth(video),
            BrowserVideo.videoHeight(video),
            Nullable.make(BrowserVideo.duration(video) * 1000.),
          ),
        )
      })
      BrowserVideo.setOnError(video, () => onError("Failed to load video metadata"))
    }
  })

let tryWebCodecs = NativeControl.createPreparedAwaitRecovery(
  context => context,
  _ => None,
  (_, _) => (),
  getWithWebCodecs,
  (_, result) => {
    Logger.logger.debug("metadata: WebCodecs succeeded", Some(metadataLog(result)))
    Some(result)
  },
  (_, error) => {
    Logger.logger.warn(
      "metadata: WebCodecs failed, using fallback",
      Some(({safeMessage: error}: failure)),
    )
    None
  },
)

let fromUri = async (_, _) =>
  JsExn.throw(JsError.make("getVideoMetadata was passed a uri, when on web it should be a File"))

let fromFile = async file => {
  let blob = BrowserMedia.blobOfFile(file)
  let blobUrl = BrowserCanvas.createObjectURL(blob)
  Logger.logger.debug(
    "metadata: starting",
    Some(
      (
        {
          fileName: ExpoFileSystem.browserName(file),
          fileSize: BrowserMedia.blobSize(blob),
          mimeType: ExpoFileSystem.browserMimeType(file),
          hasWebCodecs: hasWebCodecs(),
        }: startLog
      ),
    ),
  )
  let context = {file, blobUrl}
  let webCodecs = if hasWebCodecs() {
    await tryWebCodecs(context)
  } else {
    None
  }
  switch webCodecs {
  | Some(result) => result
  | None =>
    let result = await getWithBrowserAPIs(context)
    Logger.logger.debug("metadata: browser API succeeded", Some(metadataLog(result)))
    result
  }
}
