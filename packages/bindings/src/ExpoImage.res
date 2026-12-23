module Thumbnail = {
  type source = {uri: Nullable.t<string>}

  type props = {
    source: source,
    style: NativeStyle.t,
    accessibilityIgnoresInvertColors: bool,
    useAppleWebpCodec: bool,
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

module StringSource = {
  type props = {source: string, style: NativeStyle.t, accessibilityIgnoresInvertColors: bool}
  @module("expo-image") external make: React.component<props> = "Image"
}
