// Preserve Metro's literal, lazy asset require; @as supplies the static path.
@val
external lightSplash: @as("../../../assets/splash/splash.png") _ => NativeApi.Image.asset =
  "require"

@val
external darkSplash: @as("../../../assets/splash/splash-dark.png") _ => NativeApi.Image.asset =
  "require"

let splash = scheme => {
  let isLight = scheme === #light
  let source = isLight ? lightSplash() : darkSplash()

  (
    {
      image: NativeApi.Image.resolveAssetSource(source).uri,
      imageFullScreen: true,
      imageResizeMode: #cover,
      backgroundColor: isLight ? "#006AFF" : "#002861",
      spinner: {enabled: true, color: "#ffffff", size: #large},
    }: ExpoUpdates.reloadScreen
  )
}
