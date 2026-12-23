module File = Bindings.ExpoFileSystem

let getUriSize = uri => {
  let file = File.make(uri)
  if !(file->File.exists) {
    JsError.throwWithMessage("Failed to read image size")
  }
  Promise.resolve(file->File.size)
}
