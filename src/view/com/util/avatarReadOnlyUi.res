module Style = Bindings.NativeStyle
@module("#/env") external isWeb: bool = "IS_WEB"

@get external pink: RescriptUi.palette => string = "pink"

module MediaInsetBorder = {
  type props = {style: Style.t}

  @module("#/components/MediaInsetBorder")
  external make: React.component<props> = "MediaInsetBorder"
}
