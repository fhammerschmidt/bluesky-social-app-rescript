type cameraImage = {path: string, mime: string, size: float, width: float, height: float}

let openPicker: Nullable.t<dict<unknown>> => promise<array<PickerShared.pickerImage>>
let openUnifiedPicker: PickerShared.unifiedOptions => promise<Bindings.ExpoImagePicker.result>
let openCamera: dict<unknown> => promise<option<cameraImage>>
let openCropper: dict<unknown> => promise<cameraImage>
