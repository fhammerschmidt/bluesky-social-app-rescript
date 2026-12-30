type cameraImage = MediaImageTypes.pickerImage
type nativeCameraImage = {path: string, mime: string, size: float, width: float, height: float}

let compress = (file, width, height) => {
  let image: nativeCameraImage = {
    path: ExpoFileSystem.uri(file),
    mime: "image/jpeg",
    size: ExpoFileSystem.size(file),
    width,
    height,
  }
  Manip.compressIfNeeded(image :> cameraImage, Constants.\"IMAGE_SIZE_CONFIG_2K_1MB")
}

let missingFile = () => JsExn.throw(JsError.make("Failed to get file info"))

/* Android's emulator cannot reach the iOS simulator photo library. Use the
 * bundled JPEG to survive Maestro's clearState / pm clear between flows. */
let getAndroidFile = async () => {
  let asset = ExpoAsset.fromModule(
    ExpoAsset.requireAsset("../../../assets/images/welcome-modal-bg.jpg"),
  )
  let _ = await ExpoAsset.download(asset)
  let file = switch ExpoAsset.localUri(asset) {
  | Nullable.Value(uri) => ExpoFileSystem.make(uri)
  | _ => missingFile()
  }
  if !ExpoFileSystem.exists(file) {
    missingFile()
  }
  // Real bundled dimensions, used only for the downstream aspect ratio.
  await compress(file, 1432., 1025.)
}

let getFile = async () =>
  if AppEnv.isAndroid {
    await getAndroidFile()
  } else {
    let imagesDir =
      ExpoFileSystem.directoryUri(ExpoFileSystem.document)
      ->String.replaceRegExp(/\/?$/, "/")
      ->String.split("/")
      ->Array.slice(~start=0, ~end=-6)
      ->Array.concat(["Media", "DCIM", "100APPLE"])
      ->Array.join("/")
    let file =
      ExpoFileSystem.directoryFromUri(imagesDir)
      ->ExpoFileSystem.list
      ->Array.findMap(item =>
        switch item {
        | ExpoFileSystem.ListedFile(file)
          if (file :> ExpoFileSystem.file)->ExpoFileSystem.name->String.endsWith(".JPG") =>
          Some(file :> ExpoFileSystem.file)
        | _ => None
        }
      )
    switch file {
    | Some(file) if ExpoFileSystem.exists(file) => await compress(file, 4288., 2848.)
    | _ => missingFile()
    }
  }

let openPicker = async _options => {
  let image = await getFile()
  [image :> PickerShared.pickerImage]
}

let openUnifiedPicker = async _options => {
  let file = await getFile()
  let asset = dict{
    "type": JsValue.toUnknown("image"),
    "uri": JsValue.toUnknown(file.path),
    "mimeType": JsValue.toUnknown(file.mime),
    ...JsObject.omitBabelRest(file, []),
  }
  ExpoImagePicker.fromSuccess({assets: [asset], canceled: false})
}

let openCamera = async _options => Some(await getFile())

// This E2E override supplies only the original format, not the normal picker
// labels; preserve the caller's open cropper options.
let openCropper = async options => {
  let item = await BlueskyImageCropTool.openCropper(
    dict{...options, "format": JsValue.toUnknown("jpeg")},
  )
  let image: nativeCameraImage = {
    path: item.path,
    mime: item.mimeType,
    size: item.size,
    width: item.width,
    height: item.height,
  }
  (image :> cameraImage)
}
