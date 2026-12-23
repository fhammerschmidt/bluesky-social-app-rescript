module Types = GifPickerTypes
module Ui = RescriptUi
module Style = Bindings.NativeStyle
module V = Bindings.JsValue
module Lingui = Bindings.Lingui
type props = {gif: Types.gif, onSelectGif: Types.gif => unit}

module TileButton = {
  type props = {
    label: string,
    onPress: unit => unit,
    style: Style.t,
    children: Ui.interaction => React.element,
  }

  @module("#/components/Button") external make: React.component<props> = "Button"
}

module Image = {
  type source = {uri: string}

  type props = {
    style: Style.t,
    source: source,
    contentFit: [#cover],
    accessibilityLabel: string,
    accessibilityHint: string,
    cachePolicy: [#none],
    accessibilityIgnoresInvertColors: bool,
  }

  @module("expo-image") external make: React.component<props> = "Image"
}

let \"GifPickerItem" = ({gif, onSelectGif}: props) => {
  let ax = PostUi.useAnalytics()
  let l = Lingui.useLingui().translate
  let t = Ui.useTheme()
  let aspectRatio = Types.aspectRatio(gif)
  let onPress = () => {
    ax->PostUi.metric("composer:gif:select", dict{})
    onSelectGif(gif)
  }
  <TileButton
    label={l(
      Lingui.msg({
        message: Lingui.macroTemplate`Select GIF "${Lingui.Text(gif.title)}"`,
        comment: "Accessibility label for an individual GIF tile in the picker grid. The placeholder is the GIF’s title from the provider.",
      }),
    )}
    onPress
    style={Ui.wFull}
  >
    {({pressed}) =>
      <Image
        style={Style.Array([
          Ui.wFull,
          Lists.roundedSm,
          Style.Object(t.atoms.bg_contrast_25),
          Style.Object(
            dict{
              "aspectRatio": V.toUnknown(aspectRatio),
              "opacity": V.toUnknown(pressed ? 0.85 : 1.),
              "transform": V.toUnknown([dict{"scale": pressed ? 0.97 : 1.}]),
            },
          ),
        ])}
        source={{uri: Utils.gifPreviewUrl(gif.media_formats.tinygif.url)}}
        contentFit=#cover
        accessibilityLabel={gif.title}
        accessibilityHint=""
        cachePolicy=#none
        accessibilityIgnoresInvertColors=true
      />}
  </TileButton>
}

let \"GifPickerItem" = React.component(\"GifPickerItem")
