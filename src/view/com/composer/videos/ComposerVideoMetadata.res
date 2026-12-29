let mimeFromUri = uri => {
  let? Some(result) = /\.([^.?#/]+)(?:[?#]|$)/->RegExp.exec(uri)
  switch result->RegExp.Result.matches {
  | [Some(extension)] =>
    try {
      Some(VideoUtil.extToMime(extension))
    } catch {
    | _ => None
    }
  | _ => None
  }
}

let fromUri = async (uri, fallbackMimeType) => {
  let metadata = await BlueskyVideoCompressor.probe(uri)
  let mimeType = switch mimeFromUri(uri) {
  | Some(mimeType) => mimeType
  | None => fallbackMimeType->Nullable.toOption->Option.getOr(metadata.mimeType)
  }
  dict{
    "uri": JsValue.toUnknown(uri),
    "mimeType": JsValue.toUnknown(mimeType),
    "fileSize": JsValue.toUnknown(metadata.fileSize),
    "width": JsValue.toUnknown(metadata.width),
    "height": JsValue.toUnknown(metadata.height),
    // The native probe reports seconds, the picker uses milliseconds.
    "duration": JsValue.toUnknown(metadata.duration * 1000.),
  }
}

let fromFile = async _ =>
  JsExn.throw(JsError.make("getVideoMetadata was passed a File, when on native it should be a uri"))

let hasWebCodecs = () => false
