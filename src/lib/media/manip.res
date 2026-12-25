module NativeFile = ManipNativeFile

type downloadOptions = MediaImageTypes.downloadOptions
let compressIfNeeded = ManipNativeResize.compressIfNeeded
let downloadAndResize = ManipNativeResize.downloadAndResize
let getImageDim = NativeFile.getImageDim
let safeDelete = NativeFile.safeDelete

let shareImageModal = async options => {
  let uri = options["uri"]
  if await ExpoSharing.isAvailable() {
    let shareDirectory = NativeFile.prepareShareDirectory()
    let downloadedPath = await ManipNativeResize.downloadImage(
      uri,
      JsValue.toString(NativeUuid.v4()),
      15000.,
    )
    let jpegUri = ref(None)
    let imagePath = ref(None)
    let didShare = ref(false)
    try {
      let jpeg = await ImageManipulator.renderImage(
        downloadedPath,
        Nullable.undefined,
        Nullable.make({
          ExpoImageManipulator.format: ExpoImageManipulator.jpeg,
          compress: 1.,
        }),
      )
      let uri = jpeg.uri
      jpegUri := Some(uri)
      let path = await NativeFile.moveToPermanentPath(uri, ".jpg", Some(shareDirectory))
      imagePath := Some(path)
      await ExpoSharing.shareAsync(path, {mimeType: "image/jpeg", uti: "image/jpeg"})
      didShare := true
    } finally {
      safeDelete(downloadedPath)
      switch jpegUri.contents {
      | Some(uri) if JsValue.isTruthy(uri) => safeDelete(uri)
      | _ => ()
      }
      switch imagePath.contents {
      | Some(path) if JsValue.isTruthy(path) && !didShare.contents => safeDelete(path)
      | _ => ()
      }
    }
  }
}

type logger
@module("#/logger") external logger: logger = "logger"
type reason = JsPromise.reason
type logInfo = {safeMessage: reason}
type logError = {message: string}
@unboxed type logMessage = Error(JsError.t) | Text(string)
@send external info: (logger, string, logInfo) => unit = "info"
@send external error: (logger, logMessage, logError) => unit = "error"
@module("#/env") external isAndroid: bool = "IS_ANDROID"

type albumPlan = {
  download: string => promise<string>,
  move: string => promise<string>,
  isAndroid: unit => bool,
  getAlbum: unit => promise<Null.t<ExpoMediaLibrary.album>>,
  createAssetInAlbum: (string, ExpoMediaLibrary.album) => promise<ExpoMediaLibrary.asset>,
  createAlbum: string => promise<ExpoMediaLibrary.album>,
  createAsset: string => promise<ExpoMediaLibrary.asset>,
  assetFailed: reason => unit,
  albumFailed: reason => unit,
  failed: reason => unit,
  cleanup: string => unit,
}

@module("./manipNativeControl")
external createSaveImage: albumPlan => {"uri": string} => promise<unit> = "createSaveImage"

// The SDK distinguishes one argument from two; preserve both call forms.
@module("./mediaLibrary") @scope("Asset")
external createAsset: string => promise<ExpoMediaLibrary.asset> = "create"

let albumName = "Bluesky"

/** Saves the CDN download preset to the device's media library. */
let saveImageToMediaLibrary = createSaveImage({
  download: uri =>
    ManipNativeResize.downloadImage(
      MediaUtil.convertCdnPreset(uri, #download),
      JsValue.toString(NativeUuid.v4()),
      20000.,
    ),
  move: path => NativeFile.moveToPermanentPath(path, ".jpg", None),
  isAndroid: () => isAndroid,
  getAlbum: () => MediaLibrary.\"Album".get(albumName),
  createAssetInAlbum: (path, album) => MediaLibrary.\"Asset".create(path, Some(album)),
  createAlbum: path => MediaLibrary.\"Album".create(albumName, [path]),
  createAsset: path => createAsset(path),
  assetFailed: reason => info(logger, "Failed to create asset", {safeMessage: reason}),
  albumFailed: reason =>
    info(logger, "Failed to create asset in a fresh album", {safeMessage: reason}),
  failed: reason =>
    error(
      logger,
      switch reason {
      | JsPromise.Error(err) => Error(err)
      | _ => Text(JsPromise.stringify(reason))
      },
      {message: "Failed to save image to media library"},
    ),
  cleanup: path => safeDelete(path),
})

let saveBytesToDisk = async (filename, bytes, mimeType) => {
  let binary = ref("")
  for byte of JsBytes.asIterable(bytes) {
    binary := binary.contents ++ JsValue.fromCharCode(byte)
  }
  let encoded = JsValue.base64EncodeBinary(binary.contents)
  await ManipNativeSave.saveToDevice(filename, encoded, mimeType)
}
