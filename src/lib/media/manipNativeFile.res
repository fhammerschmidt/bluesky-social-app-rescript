module File = Bindings.ExpoFileSystem

let normalizePath = path => path->String.startsWith("/") ? `file://${path}` : path

let safeDelete = path => {
  let normalizedPath = normalizePath(path)
  Bindings.NativeControl.tryCatchSync(
    () => {
      let info = File.info(normalizedPath)
      if Bindings.JsValue.isTruthy(info.isDirectory) {
        File.directoryFromUri(normalizedPath)->File.deleteDirectory
      } else if info.exists {
        File.make(normalizedPath)->File.delete
      }
    },
    reason => Bindings.JsValue.consoleError("Failed to delete file", reason),
  )
}

let getImageDim = path =>
  Promise.make((resolve, reject) =>
    Bindings.NativeApi.Image.getSize(
      path,
      (width, height) => resolve({MediaUtil.width, height}),
      reject,
    )
  )

let moveToPermanentPath = async (path, ext, destinationDirectory) => {
  // Evaluate the SDK cache getter only when the original default is used.
  let directory = switch destinationDirectory {
  | Some(directory) => directory
  | None => File.cache
  }
  let filename = Bindings.NativeUuid.v4()
  let destination = File.makeChildFile(directory, filename ++ ext)
  await File.copy(File.make(normalizePath(path)), destination)
  safeDelete(path)
  normalizePath(File.uri(destination))
}

let prepareShareDirectory = () => {
  let directory = File.makeDirectory(File.cache, "bsky-share")

  // The receiving Android app may read the previous share lazily.
  if File.directoryExists(directory) {
    Bindings.NativeControl.forOfArray(File.list(directory), entry =>
      safeDelete(File.itemUri(entry))
    )
  } else {
    File.createDirectory(directory, {intermediates: true})
  }
  directory
}

let withTempFile = async (filename, encoded, callback) => {
  // A directory keeps the original filename rather than a random string.
  let directory = File.makeDirectory(
    File.cache,
    Bindings.JsValue.toString(Bindings.NativeUuid.v4()),
  )
  File.createDirectory(directory, {intermediates: true})
  try {
    let file = File.makeChildFile(directory, filename)
    await File.writeString(file, encoded, {encoding: File.base64Encoding})
    await callback(File.uri(file))
  } finally {
    safeDelete(File.directoryUri(directory))
  }
}

let mimeToExt = dict{
  "image/jpeg": "jpg",
  "image/webp": "webp",
  "image/png": "png",
  "image/gif": "gif",
}

let extFromMime = mimeType =>
  switch mimeType {
  | Nullable.Value(mimeType) if Bindings.JsValue.isTruthy(mimeType) => mimeToExt->Dict.get(mimeType)
  | _ => None
  }
