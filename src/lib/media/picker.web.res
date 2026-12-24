type cameraImage = {path: string, mime: string, size: float, width: float, height: float}

let openPicker = PickerShared.openPicker
let openUnifiedPicker = PickerShared.openUnifiedPicker

let openCamera = async _ => JsError.throwWithMessage("openCamera is not supported on web")

let openCropper = async _ =>
  JsError.throwWithMessage("openCropper is not supported on web. Use EditImageDialog instead.")
