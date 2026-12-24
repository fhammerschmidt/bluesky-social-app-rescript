module File = Bindings.ExpoFileSystem

type logger
@module("#/logger") external logger: logger = "logger"
type saveError = {message: Bindings.JsPromise.reason}
@send external logError: (logger, string, saveError) => unit = "error"

@module("#/lib/strings/errors")
external isCancelledError: Bindings.JsPromise.reason => bool = "isCancelledError"

@module("#/env") external isIos: bool = "IS_IOS"

type devicePlan = {
  isIos: unit => bool,
  shareTemp: (string, string, string) => promise<unit>,
  pickDirectory: unit => promise<File.directory>,
  writeFile: (File.directory, string, string, string) => promise<unit>,
  failed: Bindings.JsPromise.reason => bool,
}

@module("./manipNativeControl")
external createSaveToDevice: devicePlan => (string, string, string) => promise<bool> =
  "createSaveToDevice"

let saveToDevice = createSaveToDevice({
  isIos: () => isIos,
  shareTemp: (filename, encoded, mimeType) =>
    ManipNativeFile.withTempFile(filename, encoded, async tmpFileUrl =>
      await Bindings.ExpoSharing.shareAsync(tmpFileUrl, {uti: mimeType})
    ),
  pickDirectory: () => File.pickDirectory(),
  writeFile: (directory, filename, encoded, mimeType) => {
    let file = File.createFile(directory, filename, mimeType)
    File.writeString(file, encoded, {encoding: File.base64Encoding})
  },
  failed: reason =>
    if isCancelledError(reason) {
      false
    } else {
      logError(logger, "Error occurred while saving file", {message: reason})
      false
    },
})
