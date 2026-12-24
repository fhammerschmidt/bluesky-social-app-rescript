type photoPermission = {requestPhotoAccessIfNeeded: unit => promise<bool>}
type videoPermission = {requestVideoAccessIfNeeded: unit => promise<bool>}
type cameraPermission = {requestCameraAccessIfNeeded: unit => promise<option<bool>>}

module ExpoMediaLibrary = Bindings.ExpoMediaLibrary
module ExpoCamera = Bindings.ExpoCamera

@module("#/env") external isWeb: bool = "IS_WEB"
// The app's Alert module retains the platform-specific implementation.
type alertButton = {text: string, style?: [#cancel], onPress?: unit => promise<unit>}

@module("#/view/com/util/Alert") @scope("Alert")
external alert: (string, string, array<alertButton>) => unit = "alert"

let openPermissionAlert = permission =>
  alert(
    "Permission needed",
    `Bluesky does not have permission to access your ${permission}.`,
    [
      {text: "Cancel", style: #cancel},
      {text: "Open Settings", onPress: () => Bindings.NativeApi.Linking.openSettings()},
    ],
  )

let requestLibraryAccess = async (response, requestPermission, permission) => {
  // Web uses the browser file picker; it does not need OS permission.
  if isWeb {
    true
  } else {
    switch response {
    | Nullable.Value(res) if ExpoMediaLibrary.granted(res) => true
    | Nullable.Value(res)
      if Bindings.JsValue.isTruthy(res) &&
      ExpoMediaLibrary.status(res) != #undetermined &&
      !ExpoMediaLibrary.canAskAgain(res) =>
      openPermissionAlert(permission)
      false
    | _ =>
      let res = await requestPermission()
      let canAskAgain = ExpoMediaLibrary.canAskAgain(res)
      let granted = ExpoMediaLibrary.granted(res)
      let status = ExpoMediaLibrary.status(res)
      if !canAskAgain && status == #undetermined {
        openPermissionAlert(permission)
      }
      granted
    }
  }
}

let usePhotoLibraryPermission = () => {
  let (response, requestPermission, _) = MediaLibrary.usePermissions(
    Some({granularPermissions: [#photo]}),
  )
  let requestPhotoAccessIfNeeded = () =>
    requestLibraryAccess(response, requestPermission, "photo library")
  {requestPhotoAccessIfNeeded: requestPhotoAccessIfNeeded}
}

let useVideoLibraryPermission = () => {
  let (response, requestPermission, _) = MediaLibrary.usePermissions(
    Some({granularPermissions: [#video]}),
  )
  let requestVideoAccessIfNeeded = () =>
    requestLibraryAccess(response, requestPermission, "video library")
  {requestVideoAccessIfNeeded: requestVideoAccessIfNeeded}
}

let useCameraPermission = () => {
  let (response, requestPermission) = ExpoCamera.useCameraPermissionsNullable()
  let requestCameraAccessIfNeeded = async () =>
    switch response {
    | Nullable.Value(res) if ExpoCamera.granted(res) => Some(true)
    | Nullable.Value(res)
      if Bindings.JsValue.isTruthy(res) &&
      ExpoCamera.status(res) != #undetermined &&
      !ExpoCamera.canAskAgain(res) =>
      openPermissionAlert("camera")
      Some(false)
    | _ =>
      switch await requestPermission() {
      | Nullable.Value(res) => Some(ExpoCamera.granted(res))
      | _ => None
      }
    }
  {requestCameraAccessIfNeeded: requestCameraAccessIfNeeded}
}
