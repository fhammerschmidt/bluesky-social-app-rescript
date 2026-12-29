type imageSource = {uri: string}

@tag("type")
type t =
  | @as("sfSymbol") SfSymbol({name: string, renderingMode: [#monochrome | #multicolor]})
  | @as("image") Image({source: imageSource, tinted: bool})

@module("react-native-nano-icons/symbols") external nativeSymbol: string => t = "nativeNanoSymbol"
