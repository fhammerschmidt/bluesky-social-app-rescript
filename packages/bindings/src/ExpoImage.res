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
