@module("#/env") external isNative: bool = "IS_NATIVE"
@module("./manip") external saveImage: {"uri": string} => promise<unit> = "saveImageToMediaLibrary"

// The iOS SDK call passes exactly one argument, not an extra undefined slot.
@module("./mediaLibrary")
external requestWriteOnly: bool => promise<Bindings.ExpoMediaLibrary.permissionResponse> =
  "requestPermissionsAsync"

let ensureNative = () => {
  if !isNative {
    JsError.throwWithMessage("useSaveImageToMediaLibrary is native only")
  }
}

let save = uri => saveImage({"uri": uri})

let showSaved = translate =>
  RescriptUi.Toast.showDefault(React.string(translate(Bindings.Lingui.msgTag`Image saved`)))

let showFailure = (translate, e) =>
  RescriptUi.Toast.show(
    React.string(
      translate(
        Bindings.Lingui.msgTag`Failed to save image: ${Bindings.Lingui.Text(
          Bindings.JsPromise.stringify(e),
        )}`,
      ),
    ),
    {kind: #error},
  )

let showDenied = translate =>
  RescriptUi.Toast.show(
    React.string(
      translate(
        Bindings.Lingui.msgTag`Permission to access your photo library was denied. Please enable it in your system settings.`,
      ),
    ),
    {kind: #error},
  )
