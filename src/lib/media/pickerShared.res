module Picker = Bindings.ExpoImagePicker
module JsValue = Bindings.JsValue

type pickerImage = {mime: string, height: float, width: float, path: string, size: float}
type unifiedOptions = {selectionCountRemaining: float, videoMaxDurationMs: option<float>}
@module("#/env") external isIos: bool = "IS_IOS"
@module("#/lib/constants") external videoMaxDurationMs: float = "VIDEO_MAX_DURATION_MS"

let openPicker = async options => {
  let extra = options->Nullable.toOption->Option.getOr(dict{})
  let response = await Picker.launchImageLibraryOpen(
    dict{
      "exif": JsValue.toUnknown(false),
      "mediaTypes": JsValue.toUnknown(["images"]),
      "quality": JsValue.toUnknown(1.),
      "selectionLimit": JsValue.toUnknown(1.),
      ...extra,
      "shouldDownloadFromNetwork": JsValue.toUnknown(true),
      "legacy": JsValue.toUnknown(true),
      "preferredAssetRepresentationMode": JsValue.toUnknown(Picker.automaticMode),
    },
  )
  Picker.assets(response)
  ->Nullable.toOption
  ->Option.getOr([])
  ->Array.filter(asset => {
    switch Picker.mimeType(asset) {
    | Nullable.Value(mimeType) if String.startsWith(mimeType, "image/") => true
    | _ =>
      RescriptUi.Toast.show(
        React.string(Bindings.Lingui.t`Only image files are supported`),
        {kind: #warning},
      )
      false
    }
  })
  ->Array.map(image => {
    let mimeType = Picker.mimeType(image)
    {
      mime: switch mimeType {
      | Nullable.Value(mimeType) if JsValue.isTruthy(mimeType) => mimeType
      | _ => "image/jpeg"
      },
      height: Picker.height(image),
      width: Picker.width(image),
      path: Picker.uri(image),
      size: MediaUtil.getDataUriSize(Picker.uri(image)),
    }
  })
}

let openUnifiedPicker = async (options: unifiedOptions) => {
  let selectionCountRemaining = options.selectionCountRemaining
  let maxDuration = switch options.videoMaxDurationMs {
  | Some(value) => value
  | None => videoMaxDurationMs
  }
  await Picker.launchImageLibrary({
    exif: false,
    mediaTypes: [#images, #videos],
    quality: 1.,
    allowsMultipleSelection: true,
    legacy: true,
    // Web readers can validate file size before converting images to base64.
    base64: false,
    selectionLimit: isIos ? Some(selectionCountRemaining) : None,
    shouldDownloadFromNetwork: true,
    preferredAssetRepresentationMode: Picker.automaticMode,
    videoExportPreset: Picker.passthroughPreset,
    videoMaxDuration: maxDuration / 1000.,
  })
}
