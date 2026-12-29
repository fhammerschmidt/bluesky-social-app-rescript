type instance

type options = {fileName: string, format: [#jpg], quality: float, height: float, width: float}
type props = {ref: React.ref<Nullable.t<instance>>, options: options, children: React.element}

// The string literal is part of the type and emitted as a real dynamic import
// for Metro's dependency discovery, not an arbitrary untyped runtime path.
@val
external loadModule: @as("react-native-view-shot") _ => promise<
  React.dynamicallyImportedModule<props>,
> = "import"

@get @return(nullable)
external captureMethod: instance => option<unit => promise<string>> = "capture"

@send external capture: instance => promise<string> = "capture"

type captureProps = {ref: ReactRef.t<instance>, children: React.element}

@val
external loadCaptureModule: @as("react-native-view-shot") _ => promise<
  React.dynamicallyImportedModule<captureProps>,
> = "import"

type pngOptions = {
  format: [#png],
  result: [#tmpfile],
  width: float,
  height: float,
  sizeUnit: [#px],
}

@module("react-native-view-shot")
external captureRef: (React.ref<Nullable.t<NativeView.node>>, pngOptions) => promise<string> =
  "captureRef"

@module("react-native-view-shot") external releaseCapture: string => unit = "releaseCapture"

@val @scope("Reflect")
external callCapture: (unit => promise<string>, instance, array<unit>) => promise<string> = "apply"

type dataUriOptions = {result: [#"data-uri"]}

@module("react-native-view-shot")
external captureDataUri: (
  React.ref<Nullable.t<NativeView.node>>,
  dataUriOptions,
) => promise<string> = "captureRef"
