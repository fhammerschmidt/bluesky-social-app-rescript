module Style = Bindings.NativeStyle
@module("#/env") external isWeb: bool = "IS_WEB"

@module("#/lib/media/util")
external convertCdnPreset: (string, [#avatar_thumbnail]) => string = "convertCdnPreset"

@get external pink: RescriptUi.palette => string = "pink"

module MediaInsetBorder = {
  type props = {style: Style.t}

  @module("#/components/MediaInsetBorder")
  external make: React.component<props> = "MediaInsetBorder"
}
