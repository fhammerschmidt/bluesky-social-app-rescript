type cameraImage = MediaImageTypes.pickerImage

// Native camera/cropper return fields in observable source order.
type nativeCameraImage = {path: string, mime: string, size: float, width: float, height: float}

let openPicker = PickerShared.openPicker
let openUnifiedPicker = PickerShared.openUnifiedPicker

let openCamera = async customOptions => {
  let response = await ExpoImagePicker.launchCamera(
    dict{
      "mediaTypes": JsValue.toUnknown("images"),
      ...customOptions,
    },
  )
  if ExpoImagePicker.canceled(response) {
    None
  } else {
    let asset = ExpoImagePicker.requiredAssets(response)->Array.getUnsafe(0)
    let image: nativeCameraImage = {
      path: ExpoImagePicker.uri(asset),
      mime: ExpoImagePicker.mimeType(asset)->Nullable.toOption->Option.getOr("image/jpeg"),
      size: ExpoImagePicker.fileSize(asset)->Nullable.toOption->Option.getOr(0.),
      width: ExpoImagePicker.width(asset),
      height: ExpoImagePicker.height(asset),
    }
    Some(image :> cameraImage)
  }
}

let openCropper = async options => {
  let item = await BlueskyImageCropTool.openCropper(
    dict{
      "doneButtonText": JsValue.toUnknown(Lingui.t`Done`),
      "cancelButtonText": JsValue.toUnknown(Lingui.t`Cancel`),
      ...options,
      "format": JsValue.toUnknown("jpeg"),
    },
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
