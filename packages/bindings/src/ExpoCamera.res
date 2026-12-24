type permission = {granted: bool, status: ExpoMediaLibrary.permissionStatus, canAskAgain: bool}
@get external granted: permission => bool = "granted"
@get external status: permission => ExpoMediaLibrary.permissionStatus = "status"
@get external canAskAgain: permission => bool = "canAskAgain"
type barcodeResult = {data: Nullable.t<string>}
type barcodeScannerSettings = {barcodeTypes: array<[#qr]>}

@module("expo-camera")
external useCameraPermissions: unit => (Nullable.t<permission>, unit => promise<permission>) =
  "useCameraPermissions"

// The existing hook checks the updated native response with optional chaining.
@module("expo-camera")
external useCameraPermissionsNullable: unit => (
  Nullable.t<permission>,
  unit => promise<Nullable.t<permission>>,
) = "useCameraPermissions"

type props = {
  style: NativeStyle.t,
  facing: [#back],
  barcodeScannerSettings: barcodeScannerSettings,
  onBarcodeScanned: option<barcodeResult => unit>,
}

@module("expo-camera") external make: React.component<props> = "CameraView"
