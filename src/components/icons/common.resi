// The app ALF provider is behind the TypeScript entrypoint; avoid a compiler cycle through RescriptUi and icon templates.
@module("#/alf") external useTheme: unit => AlfSdk.theme = "useTheme"
let sizes: dict<float>
let useCommonSVGProps: (NativeSvg.props, option<string>) => dict<unknown>
