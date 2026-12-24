type permission = {granted: bool}
type barcodeResult = {data: Nullable.t<string>}
type barcodeScannerSettings = {barcodeTypes: array<[#qr]>}

@module("expo-camera")
external useCameraPermissions: unit => (Nullable.t<permission>, unit => promise<permission>) =
  "useCameraPermissions"

type props = {
  style: NativeStyle.t,
  facing: [#back],
  barcodeScannerSettings: barcodeScannerSettings,
  onBarcodeScanned: option<barcodeResult => unit>,
}

@module("expo-camera") external make: React.component<props> = "CameraView"
