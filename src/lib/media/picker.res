type cameraImage = {path: string, mime: string, size: float, width: float, height: float}

let openPicker = PickerShared.openPicker
let openUnifiedPicker = PickerShared.openUnifiedPicker

let openCamera = async customOptions => {
  let response = await Bindings.ExpoImagePicker.launchCamera(
    dict{
      "mediaTypes": Bindings.JsValue.toUnknown("images"),
      ...customOptions,
    },
  )
  if Bindings.ExpoImagePicker.canceled(response) {
    None
  } else {
    let asset = Bindings.ExpoImagePicker.requiredAssets(response)->Array.getUnsafe(0)
    Some({
      path: Bindings.ExpoImagePicker.uri(asset),
      mime: Bindings.ExpoImagePicker.mimeType(asset)->Nullable.toOption->Option.getOr("image/jpeg"),
      size: Bindings.ExpoImagePicker.fileSize(asset)->Nullable.toOption->Option.getOr(0.),
      width: Bindings.ExpoImagePicker.width(asset),
      height: Bindings.ExpoImagePicker.height(asset),
    })
  }
}

let openCropper = async options => {
  let item = await Bindings.BlueskyImageCropTool.openCropper(
    dict{
      "doneButtonText": Bindings.JsValue.toUnknown(Bindings.Lingui.t`Done`),
      "cancelButtonText": Bindings.JsValue.toUnknown(Bindings.Lingui.t`Cancel`),
      ...options,
      "format": Bindings.JsValue.toUnknown("jpeg"),
    },
  )
  {
    path: item.path,
    mime: item.mimeType,
    size: item.size,
    width: item.width,
    height: item.height,
  }
}
